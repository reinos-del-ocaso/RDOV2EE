#!/usr/bin/env python3
"""rdo.py - herramientas de solo lectura para trabajar en el modulo Reinos del Ocaso (RDOV2EE).

Pensado para que un agente (Claude Code, o la API de Claude con tool use) consulte el modulo
sin cargar los .nss completos: indice por sistema, busqueda de simbolos, grafo de includes,
validador de las tablas de criaturas (rs_ade.nss) contra los blueprints (.utc) y calculadoras
del RandomSpawn (FAE) y del premio de combate (sobrenivel).

Solo biblioteca estandar. NUNCA modifica scripts del modulo: lo unico que escribe es la
carpeta indice/ junto a este skill (comando `indice`).

Uso:  python3 -I rdo.py <comando> [opciones]      (python3 -I rdo.py --ayuda)
Todos los comandos aceptan --json para salida estructurada.
Los .nss del modulo estan en Windows-1252: se leen con ese codec y no hay que reescribirlos
con herramientas UTF-8.
"""
import argparse
import fnmatch
import json
import math
import re
import struct
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ENC = "cp1252"
SKILL_DIR = Path(__file__).resolve().parent.parent
REPO = Path(__file__).resolve().parents[4]          # <repo>/.claude/skills/rdo-modulo/scripts/rdo.py
SRC = REPO / "src"
INDICE_DIR = SKILL_DIR / "indice"

# --- sistemas del modulo: nombre -> patrones de archivo (en src/, minusculas) -------------------
SISTEMAS = {
    "rs":    ["rs_*.nss"],                                   # RandomSpawn: nucleo, DMC, FGE, vida, ADE
    "sge":   ["sge*.nss"],                                   # Scripts Generadores de Encuentros (uno por zona)
    "ips":   ["ips*.nss"],                                   # Item Properties System
    "qst":   ["qst*.nss"],                                   # Misiones de NPC
    "spc":   ["spc_*.nss", "experience_inc.nss"],            # Sistema Premio Combate (XP y loot)
    "rw":    ["rw_*.nss"],                                   # RandomWay
    "otros": ["muerte*.nss", "mercenario*.nss", "troll_*.nss", "heartbeat_inc.nss", "mod_*.nss"],
}

TIPOS = r"void|int|float|string|object|location|effect|itemproperty|json|vector|talent|action|event|struct\s+\w+"
RE_FUNC = re.compile(r"^(" + TIPOS + r")\s+(\w+)\s*\(([^;(){}]*)\)\s*\{", re.M)
RE_STRUCT = re.compile(r"^struct\s+(\w+)\s*\{", re.M)
RE_CONST = re.compile(r"^\s*const\s+(int|float|string|object)\s+(\w+)\s*=\s*([^;/]*)", re.M)
RE_INCLUDE = re.compile(r'^\s*#include\s+"([^"]+)"', re.M | re.I)
RE_DMD = re.compile(r'^(?P<com>\s*//\s*)?\s*\w+\s*\+=\s*"(?P<cr>\d{3}),(?P<tipo>[A-Za-z]),(?P<d1>\d{3}),(?P<d2>\d{3}),'
                    r'(?P<q>[^,"]{8}),(?P<res>[^"]*)"\s*;?(?P<resto>.*)$')


# --------------------------------------------------------------------------------------------
# utilidades
# --------------------------------------------------------------------------------------------
def leer(path):
    return Path(path).read_bytes().decode(ENC, errors="replace")


def archivos_src():
    return {p.name.lower(): p for p in SRC.glob("*.nss")}


def sistema_de(nombre):
    n = nombre.lower()
    for s, pats in SISTEMAS.items():
        if any(fnmatch.fnmatch(n, p) for p in pats):
            return s
    return None


def commit():
    try:
        return subprocess.run(["git", "-C", str(REPO), "rev-parse", "--short", "HEAD"], capture_output=True,
                              text=True, timeout=10).stdout.strip() or "?"
    except Exception:
        return "?"


def salida(obj, args, texto):
    if getattr(args, "json", False):
        print(json.dumps(obj, ensure_ascii=False, indent=1))
    else:
        print(texto)


def sin_bloques(txt):
    """Blanquea los /* ... */ conservando los saltos de linea (los numeros de linea no cambian)."""
    return re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), txt, flags=re.S)


def cabecera(txt):
    m = re.search(r"/\*(.*?)\*/", txt[:3000], re.S)
    if not m:
        return ""
    lineas = [re.sub(r"^[\s*\-=_/]+|[\s*\-=_/]+$", "", l) for l in m.group(1).splitlines()]
    lineas = [l for l in lineas if l]
    return " | ".join(lineas[:4])[:260]


def analizar_nss(path):
    txt = leer(path)
    cod = sin_bloques(txt)          # codigo vivo: sin bloques /* */ (los //  ya no calzan por los anclajes ^)
    linea = lambda pos: txt.count("\n", 0, pos) + 1
    funcs = [{"n": m.group(2), "r": m.group(1), "p": " ".join(m.group(3).split())[:140], "l": linea(m.start())}
             for m in RE_FUNC.finditer(cod)]
    consts = [{"n": m.group(2), "t": m.group(1), "v": m.group(3).strip()[:40], "l": linea(m.start())}
              for m in RE_CONST.finditer(cod)]
    structs = [{"n": m.group(1), "l": linea(m.start())} for m in RE_STRUCT.finditer(cod)]
    incs = [i.lower() for i in RE_INCLUDE.findall(cod)]
    areas = ""
    m = re.search(r"areas? (?:this script is asociated with|asociad\w+)[^\n]*\n(.*?)\*{5,}", txt, re.S | re.I)
    if m:
        areas = "; ".join(l.strip() for l in m.group(1).splitlines() if l.strip())[:220]
    ades = sorted(set(re.findall(r"\bADE_\w+", re.sub(r"//[^\n]*", "", cod))))
    return {"lineas": txt.count("\n") + 1, "cab": cabecera(txt), "inc": incs, "f": funcs, "c": consts,
            "s": structs, "areas": areas, "ade": ades}


# --------------------------------------------------------------------------------------------
# lector minimo de GFF binario (.utc) -> ChallengeRating real del blueprint
# --------------------------------------------------------------------------------------------
class GFF:
    def __init__(self, data):
        if len(data) < 56:
            raise ValueError("GFF truncado")
        (self.tipo, self.ver) = struct.unpack_from("4s4s", data, 0)
        (self.so, self.sc, self.fo, self.fc, self.lo, self.lc, self.fdo, self.fds, self.fio, self.fis,
         self.lio, self.lis) = struct.unpack_from("<12I", data, 8)
        self.d = data

    def etiqueta(self, i):
        return self.d[self.lo + 16 * i: self.lo + 16 * i + 16].split(b"\0")[0].decode("ascii", "replace")

    def campos(self, idx_struct):
        t, off, n = struct.unpack_from("<3I", self.d, self.so + 12 * idx_struct)
        if n == 0:
            return []
        if n == 1:
            return [off]
        base = self.fio + off
        return list(struct.unpack_from(f"<{n}I", self.d, base))

    def valor(self, idx_campo):
        t, lab, off = struct.unpack_from("<3I", self.d, self.fo + 12 * idx_campo)
        raw = self.d[self.fo + 12 * idx_campo + 8: self.fo + 12 * idx_campo + 12]
        fd = self.fdo + off
        if t in (0, 1):
            return raw[0]
        if t == 2:
            return struct.unpack("<H", raw[:2])[0]
        if t == 3:
            return struct.unpack("<h", raw[:2])[0]
        if t == 4:
            return struct.unpack("<I", raw)[0]
        if t == 5:
            return struct.unpack("<i", raw)[0]
        if t == 8:
            return struct.unpack("<f", raw)[0]
        if t == 10:
            n = struct.unpack_from("<I", self.d, fd)[0]
            return self.d[fd + 4: fd + 4 + n].decode(ENC, "replace")
        if t == 11:
            n = self.d[fd]
            return self.d[fd + 1: fd + 1 + n].decode(ENC, "replace")
        if t == 12:
            _, strref, cnt = struct.unpack_from("<3I", self.d, fd)
            p = fd + 12
            if cnt:
                _, ln = struct.unpack_from("<2I", self.d, p)
                return self.d[p + 8: p + 8 + ln].decode(ENC, "replace")
            return ""
        if t == 14:
            return ("struct", off)
        if t == 15:
            p = self.lio + off
            n = struct.unpack_from("<I", self.d, p)[0]
            return ("lista", list(struct.unpack_from(f"<{n}I", self.d, p + 4)) if n else [])
        return None

    def struct_a_dict(self, idx):
        out = {}
        for c in self.campos(idx):
            lab = struct.unpack_from("<I", self.d, self.fo + 12 * c + 4)[0]
            out[self.etiqueta(lab)] = self.valor(c)
        return out


_cache_utc = {}


def leer_utc(resref):
    """Devuelve dict con cr, cr_adj, hd, tag, nombre; o None si no hay blueprint."""
    r = resref.strip().lower()
    if r in _cache_utc:
        return _cache_utc[r]
    p = SRC / f"{r}.utc"
    res = None
    if p.exists():
        try:
            g = GFF(p.read_bytes())
            top = g.struct_a_dict(0)
            hd = 0
            lista = top.get("ClassList")
            if isinstance(lista, tuple):
                for si in lista[1]:
                    hd += g.struct_a_dict(si).get("ClassLevel", 0) or 0
            res = {"cr": round(float(top.get("ChallengeRating", -1)), 2), "cr_adj": top.get("CRAdjust", 0),
                   "hd": hd, "tag": top.get("Tag", ""), "nombre": top.get("FirstName", "")}
        except Exception as e:  # blueprint ilegible: lo informamos sin romper el resto
            res = {"error": str(e)}
    _cache_utc[r] = res
    return res


# --------------------------------------------------------------------------------------------
# comando: indice
# --------------------------------------------------------------------------------------------
def construir_indice():
    todos = archivos_src()
    stems = {n[:-4]: n for n in todos}
    archivos = {}
    for nombre, path in sorted(todos.items()):
        s = sistema_de(nombre)
        if not s:
            continue
        a = analizar_nss(path)
        a["sis"] = s
        a["inc"] = [i for i in a["inc"] if i in stems]      # solo includes del propio modulo
        archivos[nombre] = a
    incluidoPor = defaultdict(list)
    for n, a in archivos.items():
        for i in a["inc"]:
            incluidoPor[i + ".nss"].append(n)
    return archivos, incluidoPor


def tabla_ade(archivos):
    """Parsea rs_ade.nss: funciones ADE_* con sus descriptores y quien las usa."""
    p = SRC / "rs_ade.nss"
    txt = sin_bloques(leer(p))     # lo que esta dentro de /* */ (FUERA DE USO) no cuenta
    funcs = []
    actual = None
    for n, linea in enumerate(txt.splitlines(), 1):
        m = re.match(r"^string\s+(ADE_\w+)\s*\(\s*\)\s*\{", linea)
        if m:
            actual = {"fn": m.group(1), "linea": n, "dmds": []}
            funcs.append(actual)
            continue
        if actual is None:
            continue
        m = RE_DMD.match(linea)
        if m:
            actual["dmds"].append({
                "linea": n, "activo": m.group("com") is None, "cr": int(m.group("cr")), "tipo": m.group("tipo"),
                "res": m.group("res").strip(), "res_largo": len(m.group("res").rstrip()),
                "ancho": 23 + len(m.group("res")),      # 23 = "CCC,T,DDD,EEE,????????," ; total esperado 40
                "coment": m.group("resto").strip().lstrip("/ ").strip()[:120]})
    usos = defaultdict(list)
    for nombre, a in archivos.items():
        for fn in a["ade"]:
            usos[fn].append(nombre[:-4])
    return funcs, usos


def cmd_indice(args):
    archivos, incluidoPor = construir_indice()
    INDICE_DIR.mkdir(parents=True, exist_ok=True)
    por_sis = defaultdict(list)
    for n, a in archivos.items():
        por_sis[a["sis"]].append(n)

    meta = {"commit": commit(), "archivos": len(archivos)}
    (INDICE_DIR / "modulo.json").write_text(
        json.dumps({"meta": meta, "archivos": archivos, "incluidoPor": incluidoPor}, ensure_ascii=False,
                   separators=(",", ":")), encoding="utf-8")

    for s, nombres in por_sis.items():
        L = [f"# Indice de `{s}` (generado de {meta['commit']}; regenerar: `python3 -I scripts/rdo.py indice`)", ""]
        if s == "sge":
            L.append("Un SGE = un script por zona. Formato: `sge<zona>`: areas | arreglos ADE usados | lineas")
            L.append("")
            for n in nombres:
                a = archivos[n]
                L.append(f"- `{n[:-4]}`: {a['areas'] or a['cab'][:90]} | {', '.join(x[4:] for x in a['ade']) or '-'} | {a['lineas']}l")
        else:
            for n in nombres:
                a = archivos[n]
                L.append(f"## {n} ({a['lineas']} lineas)")
                if a["cab"]:
                    L.append(f"_{a['cab']}_")
                if a["inc"]:
                    L.append("incluye: " + ", ".join(a["inc"]))
                for f in a["f"]:
                    L.append(f"- L{f['l']} `{f['r']} {f['n']}({f['p']})`")
                for st in a["s"]:
                    L.append(f"- L{st['l']} struct `{st['n']}`")
                if a["c"]:
                    L.append("consts: " + ", ".join(f"{c['n']}" for c in a["c"][:40]) + (" ..." if len(a["c"]) > 40 else ""))
                L.append("")
        (INDICE_DIR / f"{s}.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    funcs, usos = tabla_ade(archivos)
    L = [f"# Arreglos de criaturas (rs_ade.nss) - generado de {meta['commit']}", "",
         "Formato DMD: `CCC,T,DDD,EEE,????????,resref` (CR declarado, tipo M/S/L, ...). Ver references/rs-sge.md.", "",
         "| funcion | linea | CRs activos | n | usada por |", "|---|---|---|---|---|"]
    for f in funcs:
        act = [d for d in f["dmds"] if d["activo"]]
        crs = sorted({d["cr"] for d in act})
        u = usos.get(f["fn"], [])
        L.append(f"| `{f['fn']}` | {f['linea']} | {','.join(map(str, crs)) or '-'} | {len(act)} | "
                 f"{', '.join(u[:6])}{' +' + str(len(u) - 6) if len(u) > 6 else ''}{'**(sin uso)**' if not u else ''} |")
    (INDICE_DIR / "ade.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    resumen = {s: len(v) for s, v in por_sis.items()}
    salida({"ok": True, "archivos": len(archivos), "por_sistema": resumen, "ade_funciones": len(funcs)}, args,
           f"Indice generado en {INDICE_DIR} -> {len(archivos)} archivos: {resumen}; {len(funcs)} funciones ADE")


def cargar_indice():
    p = INDICE_DIR / "modulo.json"
    if not p.exists():
        cmd_indice(argparse.Namespace(json=False))
    return json.loads(p.read_text(encoding="utf-8"))


# --------------------------------------------------------------------------------------------
# comandos de consulta
# --------------------------------------------------------------------------------------------
def cmd_sistema(args):
    ix = cargar_indice()
    nombres = [n for n, a in ix["archivos"].items() if a["sis"] == args.nombre]
    if not nombres:
        sys.exit(f"sistema desconocido: {args.nombre}. Validos: {', '.join(SISTEMAS)}")
    obj = [{"archivo": n, "lineas": ix["archivos"][n]["lineas"], "cab": ix["archivos"][n]["cab"][:120],
            "funciones": [f["n"] for f in ix["archivos"][n]["f"]]} for n in nombres]
    texto = "\n".join(f"{o['archivo']:32} {o['lineas']:5}l  {o['cab'][:80]}" for o in obj)
    salida(obj, args, texto)


def cmd_buscar(args):
    ix = cargar_indice()
    pat = re.compile(args.texto if args.regex else re.escape(args.texto), re.I)
    defs, usos = [], []
    for nombre, a in ix["archivos"].items():
        if args.sistema and a["sis"] != args.sistema:
            continue
        for f in a["f"]:
            if pat.search(f["n"]):
                defs.append({"archivo": nombre, "linea": f["l"], "def": f"{f['r']} {f['n']}({f['p']})"})
        for c in a["c"]:
            if pat.search(c["n"]):
                defs.append({"archivo": nombre, "linea": c["l"], "def": f"const {c['t']} {c['n']} = {c['v']}"})
    if not args.solo_def:
        for nombre, path in sorted(archivos_src().items()):
            if args.sistema and sistema_de(nombre) != args.sistema:
                continue
            if not args.sistema and not sistema_de(nombre):
                continue
            for n, l in enumerate(leer(path).splitlines(), 1):
                if pat.search(l) and len(usos) < args.max:
                    usos.append({"archivo": nombre, "linea": n, "texto": l.strip()[:160]})
    texto = "DEFINICIONES\n" + "\n".join(f"  {d['archivo']}:{d['linea']}  {d['def']}" for d in defs[:60])
    if usos:
        texto += "\nUSOS (max %d)\n" % args.max + "\n".join(f"  {u['archivo']}:{u['linea']}  {u['texto']}" for u in usos)
    salida({"definiciones": defs, "usos": usos}, args, texto)


def cmd_incluye(args):
    ix = cargar_indice()
    nombre = args.archivo.lower()
    nombre = nombre if nombre.endswith(".nss") else nombre + ".nss"
    directo = sorted(ix["incluidoPor"].get(nombre, []))
    # cierre transitivo: todo lo que se rompe si cambia 'nombre'
    vistos, cola = set(), list(directo)
    while cola:
        x = cola.pop()
        if x in vistos:
            continue
        vistos.add(x)
        cola.extend(ix["incluidoPor"].get(x, []))
    obj = {"archivo": nombre, "incluyen_directo": directo, "afectados_transitivo": sorted(vistos)}
    salida(obj, args, f"{nombre}\n directo ({len(directo)}): {', '.join(directo[:30])}\n"
                      f" transitivo ({len(vistos)}): {', '.join(sorted(vistos)[:60])}")


def cmd_leer(args):
    """Lee un rango de lineas (o una funcion entera) de un .nss, ya en UTF-8. Tope: 250 lineas por llamada."""
    nombre = args.archivo.lower()
    nombre = nombre if nombre.endswith(".nss") else nombre + ".nss"
    if not re.fullmatch(r"[a-z0-9_]+\.nss", nombre) or not (SRC / nombre).is_file():
        sys.exit(f"archivo inexistente o nombre no permitido: {args.archivo}")
    lineas = leer(SRC / nombre).splitlines()
    desde, hasta = args.desde, args.hasta
    if args.funcion:
        a = analizar_nss(SRC / nombre)
        fs = [f for f in a["f"] if f["n"].lower() == args.funcion.lower()]
        if not fs:
            sys.exit(f"{args.funcion} no esta definida en {nombre} (usa `buscar`)")
        desde = fs[-1]["l"]
        prof, visto, hasta = 0, False, desde
        for i in range(desde - 1, len(lineas)):
            l = re.sub(r'"(?:[^"\\]|\\.)*"', '""', re.sub(r"//.*", "", lineas[i]))
            prof += l.count("{") - l.count("}")
            visto = visto or "{" in l
            hasta = i + 1
            if visto and prof <= 0:
                break
    desde = max(1, desde or 1)
    hasta = min(len(lineas), hasta or desde + 79)
    truncado = hasta - desde + 1 > 250
    if truncado:
        hasta = desde + 249
    cuerpo = [f"{n}: {lineas[n - 1]}" for n in range(desde, hasta + 1)]
    obj = {"archivo": nombre, "desde": desde, "hasta": hasta, "total_lineas": len(lineas), "truncado": truncado,
           "lineas": cuerpo}
    pie = f"\n[truncado a 250 lineas; sigue en {hasta + 1}]" if truncado else ""
    salida(obj, args, f"# {nombre} L{desde}-{hasta} de {len(lineas)}\n" + "\n".join(cuerpo) + pie)


# --------------------------------------------------------------------------------------------
# comando: ade-validar
# --------------------------------------------------------------------------------------------
def cmd_ade_validar(args):
    archivos, _ = construir_indice()
    funcs, usos = tabla_ade(archivos)
    err, avi, inf = [], [], []
    for f in funcs:
        act = [d for d in f["dmds"] if d["activo"]]
        ultimo = -1
        vistos = defaultdict(int)
        for d in act:
            ref = {"fn": f["fn"], "linea": d["linea"], "res": d["res"], "cr": d["cr"]}
            if d["ancho"] != 40:
                err.append({**ref, "msg": f"descriptor de {d['ancho']} caracteres (debe ser 40: el parser usa offsets fijos y desplaza todos los siguientes)"})
            if d["res_largo"] > 16:
                err.append({**ref, "msg": f"resref de {d['res_largo']} caracteres (maximo 16 en NWN): no existe tal blueprint"})
            if d["tipo"] not in "MSL":
                err.append({**ref, "msg": f"tipo '{d['tipo']}' no es M/S/L"})
            if d["cr"] < ultimo:
                err.append({**ref, "msg": f"orden: CR {d['cr']} va despues de CR {ultimo} (deben ir en CR creciente)"})
            ultimo = max(ultimo, d["cr"])
            bp = leer_utc(d["res"])
            if bp is None:
                r = d["res"].lower()
                if r.startswith("vr_"):
                    err.append({**ref, "msg": "criatura vr_ sin blueprint en src/ pero el descriptor sigue activo (el commit 085c562f comento los vr_ de otras tablas)"})
                elif re.match(r"^(nw_|x0_|x1_|x2_|x3_|zep_)", r):
                    inf.append({**ref, "msg": "sin blueprint en src/: se asume del juego base o de un hak"})
                else:
                    avi.append({**ref, "msg": "sin blueprint en src/ (puede estar en un hak o en el .mod; verificar)"})
            elif "error" in bp:
                avi.append({**ref, "msg": "blueprint ilegible: " + bp["error"]})
            else:
                delta = bp["cr"] - d["cr"]
                if abs(delta) >= args.umbral:
                    avi.append({**ref, "cr_blueprint": bp["cr"], "delta": round(delta, 2), "hd": bp["hd"],
                                "msg": f"CR declarado {d['cr']} vs CR del blueprint {bp['cr']} (delta {delta:+.1f})"})
            vistos[d["res"]] += 1
            m = re.search(r"\bcr\s*(\d+)\b", d["coment"], re.I)
            if m and int(m.group(1)) != d["cr"]:
                inf.append({**ref, "msg": f"el comentario dice CR{m.group(1)} pero se declara {d['cr']}"})
        for r, n in vistos.items():
            if n > 1 and not args.sin_duplicados:
                inf.append({"fn": f["fn"], "res": r, "msg": f"{r} repetido {n} veces (puede ser intencional: pesa mas en el sorteo)"})
        if act and not usos.get(f["fn"]):
            inf.append({"fn": f["fn"], "msg": "funcion sin uso en ningun SGE/DMC"})
        if not act:
            inf.append({"fn": f["fn"], "msg": "sin descriptores activos"})
    resumen = {"funciones": len(funcs), "descriptores_activos": sum(1 for f in funcs for d in f["dmds"] if d["activo"]),
               "errores": len(err), "avisos": len(avi), "info": len(inf)}
    obj = {"resumen": resumen, "errores": err, "avisos": avi, "info": inf}
    def agrupar(lista):
        """Compacta el texto: una linea por (funcion, mensaje) con el rango de lineas y los resrefs."""
        grupos = {}
        for x in lista:
            grupos.setdefault((x.get("fn", ""), x["msg"]), []).append(x)
        out = []
        for (fn, msg), xs in grupos.items():
            ls = [x["linea"] for x in xs if "linea" in x]
            rango = (f"L{min(ls)}-{max(ls)}" if len(ls) > 1 and min(ls) != max(ls) else f"L{ls[0]}") if ls else ""
            rs = [x["res"] for x in xs if "res" in x]
            ej = ", ".join(rs[:3]) + (f" +{len(rs) - 3}" if len(rs) > 3 else "")
            out.append(f"  {fn} {rango} ({len(xs)}) {msg}" + (f"  [{ej}]" if rs else ""))
        return out
    texto = [f"RESUMEN {resumen}", "ERRORES (rompen el spawn o el orden requerido):"] + agrupar(err)
    texto += [f"AVISOS (CR declarado vs blueprint, delta >= {args.umbral}):"] + agrupar(avi)[:args.max]
    if args.info:
        texto += ["INFO:"] + agrupar(inf)[:args.max]
    salida(obj, args, "\n".join(texto))


def cmd_utc(args):
    bp = leer_utc(args.resref)
    salida(bp, args, json.dumps(bp, ensure_ascii=False) if bp else f"no existe {args.resref}.utc")


# --------------------------------------------------------------------------------------------
# calculadoras (replican el codigo NWScript; actualizar si cambian las constantes)
# --------------------------------------------------------------------------------------------
K1, K2 = -0.0798878, 23   # spc_poderrel_inc.nss


def poder_relativo_sujeto(nx, ny):
    d = nx - ny
    if d >= K2:
        f = 2.0 * K2
    elif d <= -K2:
        f = 0.5 / K2
    else:
        f = (K2 + d) / (K2 - d)
    return f * (K1 + nx) / (K1 + ny)


def cmd_fae(args):
    """FAE = poderRelativoSujeto(crDmd, dificultad) / poderRelativoEncuentro (rs_sgetools.nss, RS_generarGrupo)."""
    p = poder_relativo_sujeto(args.cr_criatura, args.cr_encuentro)
    fae = p / args.poder_encuentro
    n_lleno = 1.0 / fae if fae > 0 else math.inf
    elegible = fae >= args.fae_min
    obj = {"cr_criatura": args.cr_criatura, "cr_encuentro": args.cr_encuentro, "poder_encuentro": args.poder_encuentro,
           "poder_relativo": round(p, 4), "fae": round(fae, 4), "criaturas_para_llenar_el_encuentro": round(n_lleno, 1),
           "elegible_por_filtro_min": elegible, "filtro_fae_min": args.fae_min}
    texto = (f"criatura CR{args.cr_criatura} en encuentro CR{args.cr_encuentro}: FAE={fae:.3f} "
             f"(~{n_lleno:.1f} criaturas llenan el encuentro); filtroFaeCriaturaMin={args.fae_min} -> "
             f"{'ELEGIBLE' if elegible else 'descartada (FAE bajo)'}")
    salida(obj, args, texto)


def cmd_sobrenivel(args):
    """Factor de sobrenivel del premio de combate (SPC_factorSobrenivel, spc_poderrel_inc.nss)."""
    COEF, REF, EXP = 0.0387, 13.0, 0.65
    d = args.nivel_party - args.cr
    esc = (REF / args.cr) ** EXP if 0 < args.cr < REF else 1.0
    f = 1.0 if d <= 0 else math.exp(-COEF * esc * d * d)
    nominal = 50.0   # SPC_PREMIO_XP_NOMINAL
    obj = {"nivel_party": args.nivel_party, "cr": args.cr, "diferencia": d, "factor_sobrenivel": round(f, 4),
           "xp_nominal_por_miembro": nominal, "xp_aprox_si_fae_1_y_dificultad_1": round(nominal * f, 1)}
    texto = (f"party nivel {args.nivel_party} vs CR{args.cr}: d={d}, factor sobrenivel={f:.3f} "
             f"(solo ese factor; el XP final tambien depende de la dificultad relativa, el FAE y la brecha del party)")
    salida(obj, args, texto)


# --------------------------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(prog="rdo.py", description=__doc__.split("\n\n")[0])
    sp = ap.add_subparsers(dest="cmd", required=True)

    def nuevo(nombre, f, ayuda):
        p = sp.add_parser(nombre, help=ayuda)
        p.add_argument("--json", action="store_true", help="salida JSON")
        p.set_defaults(f=f)
        return p

    nuevo("indice", cmd_indice, "regenera indice/*.md y indice/modulo.json")
    p = nuevo("sistema", cmd_sistema, "lista los archivos de un sistema")
    p.add_argument("nombre", choices=list(SISTEMAS))
    p = nuevo("buscar", cmd_buscar, "definiciones y usos de un simbolo/texto")
    p.add_argument("texto"); p.add_argument("--regex", action="store_true"); p.add_argument("--sistema", choices=list(SISTEMAS))
    p.add_argument("--solo-def", action="store_true"); p.add_argument("--max", type=int, default=40)
    p = nuevo("incluye", cmd_incluye, "quien incluye un archivo (directo y transitivo)")
    p.add_argument("archivo")
    p = nuevo("leer", cmd_leer, "lee lineas o una funcion de un .nss (UTF-8, max 250 lineas)")
    p.add_argument("archivo"); p.add_argument("--desde", type=int); p.add_argument("--hasta", type=int)
    p.add_argument("--funcion", help="nombre de una funcion: devuelve su definicion completa")
    p = nuevo("ade-validar", cmd_ade_validar, "valida rs_ade.nss contra los blueprints .utc")
    p.add_argument("--umbral", type=float, default=2.0, help="delta de CR (blueprint - declarado) que se avisa")
    p.add_argument("--max", type=int, default=60); p.add_argument("--info", action="store_true")
    p.add_argument("--sin-duplicados", action="store_true")
    p = nuevo("utc", cmd_utc, "CR real, HD y tag de un blueprint"); p.add_argument("resref")
    p = nuevo("fae", cmd_fae, "FAE de una criatura en un encuentro (RandomSpawn)")
    p.add_argument("cr_criatura", type=int); p.add_argument("cr_encuentro", type=int)
    p.add_argument("--poder-encuentro", type=float, default=1.0, help="poderRelativoEncuentro (1.0 spawn inicial)")
    p.add_argument("--fae-min", type=float, default=0.16, help="filtroFaeCriaturaMin de RS_generarGrupo")
    p = nuevo("sobrenivel", cmd_sobrenivel, "factor de sobrenivel del premio de combate")
    p.add_argument("nivel_party", type=int); p.add_argument("cr", type=int)

    args = ap.parse_args()
    if not SRC.is_dir():
        sys.exit(f"no encuentro src/ en {REPO}")
    args.f(args)


if __name__ == "__main__":
    main()
