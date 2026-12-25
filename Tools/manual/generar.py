#!/usr/bin/env python3
"""Genera el manual estatico (docs/) con clases, dotes, conjuros y dominios del modulo.

Uso: python3 -I Tools/manual/generar.py --2da DIR_DEL_HAK [--2da DIR_PRC8] --2da DIR_JUEGO_BASE --tlk rdo_prc8.tlk --dialog dialog.tlk
Los --2da se miran en orden (primero el hak del modulo, despues los de PRC8). dialog.tlk es el del juego en español.
"""
import argparse, difflib, html, os, re, shlex, struct, sys, unicodedata

ap = argparse.ArgumentParser()
ap.add_argument("--2da", dest="dirs", action="append", required=True)
ap.add_argument("--tlk", required=True)
ap.add_argument("--dialog", required=True)
ap.add_argument("--salida", default=os.path.join(os.path.dirname(__file__), "..", "..", "docs"))
A = ap.parse_args()

_cache = {}
def tabla(nombre):
    """filas {numero: {columna: valor}} de un 2da, o {} si no existe. '****' queda como ''."""
    nombre = nombre.lower()
    if nombre not in _cache:
        d = {}
        for carpeta in A.dirs:
            ruta = os.path.join(carpeta, nombre + ".2da")
            if os.path.exists(ruta):
                lineas = open(ruta, encoding="cp1252", errors="replace").read().split("\n")
                cols = [c.lower() for c in lineas[2].split()]
                for l in lineas[3:]:
                    try:
                        t = shlex.split(l, posix=True)
                        d[int(t[0])] = {c: ("" if v == "****" else v) for c, v in zip(cols, t[1:])}
                    except (ValueError, IndexError):
                        pass
                break
        _cache[nombre] = d
    return _cache[nombre]

def leer_tlk(ruta):
    b = open(ruta, "rb").read()
    _, n, ini = struct.unpack("<III", b[8:20])
    def texto(i):
        if i >= n:
            return ""
        f, _, _, _, o, largo, _ = struct.unpack("<I16sIIIIf", b[20 + 40 * i:60 + 40 * i])
        return b[ini + o:ini + o + largo].decode("cp1252", "replace") if f & 1 else ""
    return texto
base, propio = leer_tlk(A.dialog), leer_tlk(A.tlk)

def num(v, d=None):
    try:
        return int(v, 0)
    except (ValueError, TypeError):
        return d

def T(v):
    """texto de un strref"""
    n = num(v)
    if n is None:
        return ""
    s = propio(n - 16777216) if n >= 16777216 else base(n)
    s = re.sub(r"</?c[^>]{0,6}>", "", s).strip()
    return "" if s.startswith("****") or s == "Bad Strref" else s

E = html.escape
def parrafos(s):
    return "".join("<p>%s</p>" % E(p.strip()).replace("\n", "<br>") for p in re.split(r"\n\s*\n", s.replace("\r", "")) if p.strip())

def orden(s):
    return "".join(c for c in unicodedata.normalize("NFD", s.lower()) if not unicodedata.combining(c))

FEAT, CLASES, SPELLS = tabla("feat"), tabla("classes"), tabla("spells")
def nom_dote(i):
    return T(FEAT.get(i, {}).get("feat"))
def nom_clase(i):
    return T(CLASES.get(i, {}).get("name"))

JUGABLES = {i: r for i, r in CLASES.items() if r.get("playerclass") == "1" and nom_clase(i)}
BASICAS = [i for i in JUGABLES if i <= 10]

# ---------------------------------------------------------------- dotes visibles
dotes_de_clase = {}     # clase -> [(dote, lista, nivel)]
for i, r in JUGABLES.items():
    dotes_de_clase[i] = [(num(x.get("featindex")), x.get("list"), num(x.get("grantedonlevel"), -1))
                         for x in tabla(r["featstable"]).values() if num(x.get("featindex")) is not None]
visibles = {i for i, r in FEAT.items() if r.get("allclassescanuse") == "1"}
for l in dotes_de_clase.values():
    visibles |= {d for d, _, _ in l}
for i, r in tabla("racialtypes").items():
    if r.get("playerrace") == "1" and r.get("featstable"):
        visibles |= {num(x.get("featindex")) for x in tabla(r["featstable"]).values()}
dominios = {i: r for i, r in tabla("domains").items() if T(r.get("name"))}
visibles |= {num(r.get("grantedfeat")) for r in dominios.values()}

# (12/2026) fuera del manual lo que nadie elige: marcas de progresion de lanzamiento o invocacion del PRC (masterfeats 122 y 125)
# y las dotes-conjuro (filas 10000-19499), que son botones de cada conjuro
MARCAS = {i for i, r in FEAT.items() if r.get("masterfeat") in ("122", "125") or 10000 <= i < 19500}
visibles -= MARCAS

# una sola entrada por (nombre, descripcion): los radiales repiten filas
canon, por_texto = {}, {}
for i in sorted(x for x in visibles if x is not None and nom_dote(x)):
    clave = (nom_dote(i), T(FEAT[i].get("description")))
    canon[i] = por_texto.setdefault(clave, i)
DOTES = sorted(set(canon.values()), key=lambda i: orden(nom_dote(i)))

# (12/2026) las dotes que solo repiten lo mismo por arma, escuela, habilidad, etc. salen como una sola entrada con sus opciones;
# si lo que hace cada opcion es distinto (descripciones poco parecidas) quedan separadas
VARIANTE = re.compile(r"^(.*?)\s*(?::\s*(.+)|\((.+)\))$")
def partir(n):
    m = VARIANTE.match(n)
    return (m.group(1), m.group(2) or m.group(3)) if m else (n, "")
def huella(i, opcion):
    t = T(FEAT[i].get("description")).lower()
    for w in [opcion.lower()] + [w for w in opcion.lower().split() if len(w) > 3]:
        if w:
            t = t.replace(w, "")
    return re.sub(r"[\d\s+]+", " ", t)
def parecidas(a, b):
    m = difflib.SequenceMatcher(None, a, b, autojunk=False)
    return m.real_quick_ratio() >= 0.8 and m.quick_ratio() >= 0.8 and m.ratio() >= 0.8
familias = {}
for i in DOTES:
    familia, opcion = partir(nom_dote(i))
    if opcion:
        familias.setdefault(familia, []).append((i, opcion))
grupo, opciones = {}, {}        # dote -> entrada que la representa; entrada -> [(dote, opcion)]
for familia, l in familias.items():
    clases_ = []
    for i, opcion in l:
        h = huella(i, opcion)
        for c in clases_:
            if parecidas(c[0], h):
                c[1].append((i, opcion))
                break
        else:
            clases_.append((h, [(i, opcion)]))
    for _, miembros in clases_:
        if len(miembros) >= 3:
            opciones[miembros[0][0]] = miembros
            for i, _ in miembros:
                grupo[i] = miembros[0][0]
def nom_entrada(i):
    return partir(nom_dote(i))[0] if i in opciones else nom_dote(i)
canon = {d: grupo.get(c, c) for d, c in canon.items()}
DOTES = sorted(set(canon.values()), key=lambda i: orden(nom_entrada(i)))

def enlace_dote(i, desde=""):
    n = nom_dote(i)
    if not n:
        return ""
    return '<a href="dotes.html#d%d">%s</a>' % (canon[i], E(n)) if i in canon else E(n)

def enlace_entrada(i):
    return '<a href="dotes.html#d%d">%s</a>' % (i, E(nom_entrada(i)))

def requisitos_entrada(i):
    """requisitos de una entrada condensada: los comunes, y el nombre generico cuando cambia la opcion"""
    if i not in opciones:
        return requisitos_dote(FEAT[i])
    listas_ = []
    for d, opcion in opciones[i]:
        l = []
        for x in requisitos_dote(FEAT[d]):
            x = re.sub(r">([^<]*?)\s*(?::\s*%s|\(%s\))</a>" % (re.escape(E(opcion)), re.escape(E(opcion))), r">\1 (la misma opción)</a>", x)
            if "(la misma opción)" in x:
                x = re.sub(r'href="dotes\.html#d\d+">([^<]*) \(la misma opción\)', lambda m: 'href="dotes.html#d%d">%s (la misma opción)' % (
                    next((canon[k] for k in canon if partir(nom_dote(k))[0] == html.unescape(m.group(1))), i), m.group(1)), x)
            l.append(x)
        listas_.append(l)
    comunes = [x for x in listas_[0] if all(x in l for l in listas_)]
    if any(len(l) != len(comunes) for l in listas_):
        comunes.append("otros según la opción")
    return comunes

def enlace_clase(i):
    return '<a href="clase-%d.html">%s</a>' % (i, E(nom_clase(i))) if i in JUGABLES else E(nom_clase(i) or "clase %d" % i)

HABIL = {i: T(r.get("name")) for i, r in tabla("skills").items()}
CARAC = (("minstr", "Fuerza"), ("mindex", "Destreza"), ("mincon", "Constitución"), ("minint", "Inteligencia"),
         ("minwis", "Sabiduría"), ("mincha", "Carisma"))

def requisitos_dote(r):
    q = []
    if num(r.get("minattackbonus")):
        q.append("Ataque base +%s" % r["minattackbonus"])
    q += ["%s %s" % (n, r[c]) for c, n in CARAC if num(r.get(c))]
    if num(r.get("minspelllvl")):
        q.append("Lanzar conjuros de nivel %s" % r["minspelllvl"])
    q += [x for x in (enlace_dote(num(r.get(c), -1)) for c in ("prereqfeat1", "prereqfeat2")) if x]
    ors = [x for x in (enlace_dote(num(r.get("orreqfeat%d" % k), -1)) for k in range(5)) if x]
    if ors:
        q.append("una de: " + ", ".join(dict.fromkeys(ors)))
    for h, v in (("reqskill", "reqskillminranks"), ("reqskill2", "reqskillminranks2")):
        n = HABIL.get(num(r.get(h), -1))
        if n:
            q.append("%s %s rangos" % (E(n), r.get(v) or "1"))
    if num(r.get("minlevel")):
        c = num(r.get("minlevelclass"))
        q.append("Nivel %s%s" % (r["minlevel"], " de " + E(nom_clase(c)) if c is not None else ""))
    if num(r.get("minfortsave")):
        q.append("Salvación de Fortaleza +%s" % r["minfortsave"])
    if r.get("prereqepic") == "1":
        q.append("Épica (nivel 21)")
    return q

# ---------------------------------------------------------------- conjuros
NATIVAS = {1: "bard", 2: "cleric", 3: "druid", 6: "paladin", 7: "ranger", 9: "wiz_sorc", 10: "wiz_sorc"}
listas = {}             # clase -> {nivel: {conjuro}}
def anotar(c, nivel, s):
    if nivel is None or s is None or s not in SPELLS or not T(SPELLS[s].get("name")):
        return
    m = num(SPELLS[s].get("master"))
    if m is not None and T(SPELLS.get(m, {}).get("name")):
        s = m       # las variantes de un radial se muestran en el conjuro principal
    listas.setdefault(c, {}).setdefault(nivel, set()).add(s)
for c, r in JUGABLES.items():
    if c in NATIVAS:
        for s, x in SPELLS.items():
            anotar(c, num(x.get(NATIVAS[c])), s)
        continue
    sufijo = r["featstable"].lower().replace("cls_feat_", "")
    filas = tabla("cls_spcr_" + sufijo)
    columna = "spellid"
    if not filas:
        filas, columna = tabla("cls_spell_" + sufijo), "realspellid"
    for x in filas.values():
        anotar(c, num(x.get("level")), num(x.get(columna)))

en_dominios = {}
for d, r in dominios.items():
    for n in range(1, 10):
        s = num(r.get("level_%d" % n))
        if s is not None and T(SPELLS.get(s, {}).get("name")):
            en_dominios.setdefault(s, []).append((d, n))
CONJ = {s for l in listas.values() for v in l.values() for s in v} | set(en_dominios)
canon_c, por_texto = {}, {}
for s in sorted(CONJ):
    canon_c[s] = por_texto.setdefault((T(SPELLS[s].get("name")), T(SPELLS[s].get("spelldesc"))), s)

def enlace_conj(s):
    return '<a href="conjuros.html#c%d">%s</a>' % (canon_c[s], E(T(SPELLS[s]["name"]))) if s in canon_c else E(T(SPELLS[s].get("name")))

# ---------------------------------------------------------------- paginas
SALIDA = os.path.abspath(A.salida)
os.makedirs(SALIDA, exist_ok=True)
MENU = '<nav><a href="index.html">Inicio</a><a href="clases.html">Clases</a><a href="dotes.html">Dotes</a><a href="conjuros.html">Conjuros</a><a href="dominios.html">Dominios</a></nav>'
def pagina(archivo, titulo, cuerpo, buscar=False):
    b = '<input type="search" id="buscar" placeholder="Buscar por nombre…" autofocus>' if buscar else ""
    j = '<script src="buscar.js"></script>' if buscar else ""
    with open(os.path.join(SALIDA, archivo), "w", encoding="utf-8", newline="\n") as f:
        f.write('<!doctype html>\n<html lang="es"><head><meta charset="utf-8">'
                '<meta name="viewport" content="width=device-width,initial-scale=1">'
                '<meta http-equiv="Content-Security-Policy" content="default-src \'self\'; img-src data:">'
                '<link rel="icon" href="data:,"><link rel="stylesheet" href="estilo.css">'
                '<title>%s · Reinos del Ocaso</title></head><body>%s<main><h1>%s</h1>%s\n%s\n</main>%s</body></html>\n'
                % (E(titulo), MENU, E(titulo), b, cuerpo, j))

def tabla_html(cab, filas):
    return '<div class="tabla"><table><tr>%s</tr>%s</table></div>' % (
        "".join("<th>%s</th>" % c for c in cab),
        "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % c for c in f) for f in filas))

def requisitos_clase(r):
    filas = tabla(r.get("prereqtable", "")) if r.get("prereqtable") else {}
    g, q, especial = {}, [], False
    for x in filas.values():
        g.setdefault((x.get("reqtype") or "").upper(), []).append((num(x.get("reqparam1")), num(x.get("reqparam2"))))
    for tipo, vs in g.items():
        if tipo == "BAB":
            q.append("Ataque base +%d" % vs[0][0])
        elif tipo == "FEAT":
            q += [enlace_dote(a) for a, _ in vs if a is not None]
        elif tipo == "FEATOR":
            l = [x for x in dict.fromkeys(enlace_dote(a) for a, _ in vs if a is not None) if x]
            if l:
                q.append("una de estas dotes: " + ", ".join(l))
        elif tipo == "SKILL":
            q += ["%s %s rangos" % (E(HABIL.get(a) or "habilidad"), b) for a, b in vs]
        elif tipo in ("ARCSPELL", "DIVSPELL", "SPELL"):
            que = {"ARCSPELL": "arcanos", "DIVSPELL": "divinos", "SPELL": ""}[tipo]
            q += ["Lanzar conjuros %s de nivel %s" % (que, a) for a, _ in vs if a is not None]
        elif tipo == "RACE":
            l = [T(tabla("racialtypes").get(a, {}).get("name")) for a, _ in vs]
            jug = [n for (a, _), n in zip(vs, l) if n and tabla("racialtypes").get(a, {}).get("playerrace") == "1"]
            q.append("Raza: " + E(", ".join(dict.fromkeys(jug or [n for n in l if n]))))
        elif tipo == "CLASSOR":
            q.append("Niveles en: " + " o ".join(enlace_clase(a) for a, _ in vs if nom_clase(a)))
        elif tipo == "CLASSNOT":
            q.append("No compatible con: " + ", ".join(enlace_clase(a) for a, _ in vs if nom_clase(a)))
        else:
            especial = True
    if especial:
        q.append("Requisitos especiales (ver la descripción)")
    return q

def pagina_clase(c, r):
    base_ = c <= 10
    maximo = num(r.get("maxlevel")) or 20
    maximo = min(maximo, 20 if base_ else 40)
    atk, sal, gan = tabla(r["attackbonustable"]), tabla(r["savingthrowtable"]), tabla(r.get("spellgaintable", "") or "-")
    auto = {}
    for d, l, n in dotes_de_clase[c]:
        if l == "3" and n > 0 and nom_dote(d) and d not in MARCAS:
            auto.setdefault(n, []).append(d)
    niveles_conj = [k for k in range(10) if any((f.get("spelllevel%d" % k) or "") != "" for f in gan.values())]
    filas = []
    for n in range(1, maximo + 1):
        a = atk.get(n - 1, {}).get("bab", "")
        s = sal.get(n - 1, {})
        g = gan.get(n - 1, {})
        filas.append([n, "+" + a if a else "", s.get("fortsave", ""), s.get("refsave", ""), s.get("willsave", ""),
                      ", ".join({nom_dote(d): enlace_dote(d) for d in auto.get(n, [])}.values())]
                     + [g.get("spelllevel%d" % k) or "—" for k in niveles_conj])
    cab = ["Nivel", "Ataque", "Fort", "Ref", "Vol", "Dotes que gana"] + ["C%d" % k for k in niveles_conj]
    h = [parrafos(T(r.get("description")))]
    q = requisitos_clase(r)
    if q:
        h.append("<h2>Requisitos</h2><ul>%s</ul>" % "".join("<li>%s</li>" % x for x in q))
    datos = ["Dado de golpe: d%s" % r.get("hitdie", "?"), "Puntos de habilidad por nivel: %s + Int" % r.get("skillpointbase", "?"),
             "Nivel máximo: %d" % maximo]
    habs = sorted({HABIL[num(x.get("skillindex"))] for x in tabla(r["skillstable"]).values()
                   if x.get("classskill") == "1" and HABIL.get(num(x.get("skillindex")))}, key=orden)
    h.append("<h2>Datos</h2><ul>%s</ul><h3>Habilidades de clase</h3><p>%s</p>" % (
        "".join("<li>%s</li>" % x for x in datos), E(", ".join(habs))))
    h.append("<h2>Progresión</h2>" + tabla_html(cab, filas))
    bonus = {num(x.get("featindex")) for x in tabla(r.get("bonusfeatstable", "") or "-").values()} if r.get("bonusfeatstable") else set()
    bonus |= {d for d, l, _ in dotes_de_clase[c] if l in ("1", "2")}
    bonus = sorted({canon[d] for d in bonus if d in canon}, key=lambda i: orden(nom_entrada(i)))
    if bonus:
        h.append("<h2>Dotes de clase que se pueden elegir</h2><p>%s</p>" % ", ".join(enlace_entrada(i) for i in bonus))
    if c in listas:
        h.append("<h2>Conjuros</h2>" + "".join("<h3>Nivel %d</h3><p>%s</p>" % (
            n, ", ".join(enlace_conj(s) for s in sorted(listas[c][n], key=lambda s: orden(T(SPELLS[s]["name"])))))
            for n in sorted(listas[c])))
    pagina("clase-%d.html" % c, nom_clase(c), "".join(h))

for c, r in JUGABLES.items():
    pagina_clase(c, r)

def lista_clases(ids):
    return '<ul class="columnas">%s</ul>' % "".join("<li>%s</li>" % enlace_clase(i) for i in sorted(ids, key=lambda i: orden(nom_clase(i))))
pagina("clases.html", "Clases", "<h2>Clases base</h2>" + lista_clases(BASICAS)
       + "<h2>Clases de prestigio</h2>" + lista_clases([i for i in JUGABLES if i not in BASICAS]))

TIPOS = {"1": "Combate", "2": "Combate activas", "3": "Defensivas", "4": "Mágicas", "5": "De clase y raza", "6": "Otras"}
quien = {}
for c, l in dotes_de_clase.items():
    for d, _, _ in l:
        if d in canon:
            quien.setdefault(canon[d], set()).add(c)
modos = {}      # dote -> {(clase, "a" la da la clase | "e" se puede elegir)}
for c, l in dotes_de_clase.items():
    for d, lista, _ in l:
        if d in canon and lista in ("0", "1", "2", "3"):
            modos.setdefault(canon[d], set()).add((c, "a" if lista == "3" else "e"))
generales = {canon[d] for d in canon if FEAT[d].get("allclassescanuse") == "1"}
grupos = {}
for i in DOTES:
    grupos.setdefault(TIPOS.get(FEAT[i].get("toolscategories"), "Otras"), []).append(i)
h = ['<p class="indice">%s</p>' % " · ".join('<a href="#t%d">%s (%d)</a>' % (k, t, len(grupos[t])) for k, t in enumerate(TIPOS.values()) if t in grupos)]
for k, t in enumerate(TIPOS.values()):
    if t not in grupos:
        continue
    h.append('<section><h2 id="t%d">%s</h2>' % (k, t))
    for i in grupos[t]:
        r = FEAT[i]
        q = requisitos_entrada(i)
        cl = sorted(quien.get(i, ()), key=lambda c: orden(nom_clase(c)))
        h.append('<article id="d%d" data-n="%s" data-cl="%s" data-t="%d" data-g="%d" data-ep="%d"><h3>%s</h3>%s%s%s</article>' % (
            i, E(orden(" ".join(nom_dote(d) for d, _ in opciones[i]) if i in opciones else nom_dote(i))), " ".join("%d:%s" % x for x in sorted(modos.get(i, ()))), k, i in generales,
            r.get("prereqepic") == "1", E(nom_entrada(i)),
            '<p class="req"><b>Requisitos:</b> %s</p>' % "; ".join(q) if q else "",
            ('<p class="clases"><b>Opciones (%d):</b> %s</p>' % (len(opciones[i]), E(", ".join(sorted({o for _, o in opciones[i]}, key=orden))))
             + "<p>Se elige una opción por dote; como ejemplo, la descripción de <b>%s</b>:</p>" % E(opciones[i][0][1]) if i in opciones else "")
            + parrafos(T(r.get("description"))),
            '<p class="clases"><b>Clases:</b> %s</p>' % ", ".join(enlace_clase(c) for c in cl) if cl else ""))
    h.append("</section>")
con_dotes = sorted({c for v in modos.values() for c, _ in v}, key=lambda c: orden(nom_clase(c)))
filtros = ('<p class="filtros"><label>Clase <select id="dclase"><option value="">Todas</option>%s</select></label>'
           '<label>Tipo <select id="tipo"><option value="">Todos</option>%s</select></label>'
           '<label>Se obtiene <select id="como"><option value="">Como sea</option><option value="a">La da la clase</option>'
           '<option value="e">Elegible de clase</option><option value="g">General</option></select></label>'
           '<label>Épicas <select id="epica"><option value="">Todas</option><option value="0">Sin épicas</option>'
           '<option value="1">Solo épicas</option></select></label></p><p id="total"></p>') % (
    "".join('<option value="%d">%s</option>' % (c, E(nom_clase(c))) for c in con_dotes),
    "".join('<option value="%d">%s</option>' % (k, t) for k, t in enumerate(TIPOS.values()) if t in grupos))
pagina("dotes.html", "Dotes", filtros + "".join(h), buscar=True)

donde = {}
for c, l in listas.items():
    for n, v in l.items():
        for s in v:
            donde.setdefault(canon_c[s], set()).add((c, n))
ESCUELA = {"A": "Abjuración", "C": "Conjuración", "D": "Adivinación", "E": "Encantamiento", "V": "Evocación", "I": "Ilusión",
           "N": "Nigromancia", "T": "Transmutación", "G": "Universal"}
h = []
for s in sorted(set(canon_c.values()), key=lambda s: orden(T(SPELLS[s]["name"]))):
    r = SPELLS[s]
    niv = sorted(donde.get(s, ()), key=lambda x: orden(nom_clase(x[0])))
    dom = [(d, n) for x, k in canon_c.items() if k == s for d, n in en_dominios.get(x, [])]
    datos = ", ".join("%s %d" % (enlace_clase(c), n) for c, n in niv)
    if dom:
        datos += ("; " if datos else "") + "dominios: " + ", ".join('<a href="dominios.html#m%d">%s</a> %d' % (d, E(T(dominios[d]["name"])), n) for d, n in dict.fromkeys(dom))
    escuela = ESCUELA.get(r.get("school", ""))
    h.append('<article id="c%d" data-n="%s" data-niv="%s"><h3>%s</h3><p class="req">%s<b>Nivel:</b> %s</p>%s</article>' % (
        s, E(orden(T(r["name"]))), " ".join("%d:%d" % x for x in niv), E(T(r["name"])),
        "<b>Escuela:</b> %s · " % escuela if escuela else "", datos, parrafos(T(r.get("spelldesc")))))
lanzan = sorted({c for v in donde.values() for c, _ in v}, key=lambda c: orden(nom_clase(c)))
filtros = ('<p class="filtros"><label>Clase <select id="clase"><option value="">Todas</option>%s</select></label>'
           '<label>Nivel <select id="nivel"><option value="">Todos</option>%s</select></label>'
           '<label>Ordenar por <select id="orden"><option value="nombre">Nombre</option><option value="nivel">Nivel</option>'
           '<option value="clase">Clase y nivel</option></select></label></p><p id="total"></p>') % (
    "".join('<option value="%d">%s</option>' % (c, E(nom_clase(c))) for c in lanzan),
    "".join('<option>%d</option>' % n for n in range(10)))
pagina("conjuros.html", "Conjuros", filtros + '<div id="lista">' + "".join(h) + "</div>", buscar=True)

h = []
for d, r in sorted(dominios.items(), key=lambda x: orden(T(x[1]["name"]))):
    f = num(r.get("grantedfeat"))
    l = "".join("<li>Nivel %d: %s</li>" % (n, enlace_conj(num(r["level_%d" % n]))) for n in range(1, 10)
                if num(r.get("level_%d" % n)) in SPELLS and T(SPELLS[num(r["level_%d" % n])].get("name")))
    h.append('<article id="m%d" data-n="%s"><h3>%s</h3>%s%s<ul>%s</ul></article>' % (
        d, E(orden(T(r["name"]))), E(T(r["name"])), parrafos(T(r.get("description"))),
        '<p><b>Poder:</b> %s</p>' % enlace_dote(f) if f is not None and nom_dote(f) else "", l))
pagina("dominios.html", "Dominios", "".join(h), buscar=True)

pagina("index.html", "Manual del jugador", '<p>Clases, dotes, conjuros y dominios disponibles en Reinos del Ocaso.</p><ul>'
       '<li><a href="clases.html">Clases</a> (%d)</li><li><a href="dotes.html">Dotes</a> (%d)</li>'
       '<li><a href="conjuros.html">Conjuros</a> (%d)</li><li><a href="dominios.html">Dominios</a> (%d)</li></ul>'
       % (len(JUGABLES), len(DOTES), len(set(canon_c.values())), len(dominios)))

with open(os.path.join(SALIDA, "estilo.css"), "w") as f:
    f.write("""body{margin:0;font:16px/1.5 Georgia,serif;background:#191512;color:#e8e0d0}
nav{position:sticky;top:0;background:#2a221b;padding:.6em 1em;display:flex;gap:1.2em;flex-wrap:wrap;border-bottom:1px solid #6b5636}
main{max-width:60em;margin:0 auto;padding:1em}a{color:#e0b36a}h1,h2,h3{color:#f0d9a8;line-height:1.2}
article{border-top:1px solid #3d3227;scroll-margin-top:3.5em}h2{scroll-margin-top:3em}
.req,.clases{font-size:.9em;color:#c9bda6}.tabla{overflow-x:auto}table{border-collapse:collapse;font-size:.9em}
th,td{border:1px solid #4a3d2e;padding:.25em .5em;vertical-align:top}th{background:#2a221b}
ul.columnas{columns:14em}.filtros{display:flex;gap:1em;flex-wrap:wrap}select{font:inherit;background:#2a221b;color:inherit;border:1px solid #6b5636;padding:.3em}input[type=search]{width:100%;box-sizing:border-box;padding:.6em;font:inherit;background:#2a221b;color:inherit;border:1px solid #6b5636}
""")
with open(os.path.join(SALIDA, "buscar.js"), "w") as f:
    f.write("""(function(){
  var todos=Array.prototype.slice.call(document.querySelectorAll('article'));
  var buscar=document.getElementById('buscar'), clase=document.getElementById('clase'),
      nivel=document.getElementById('nivel'), orden=document.getElementById('orden'),
      lista=document.getElementById('lista'), total=document.getElementById('total');
  function normal(t){return t.normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').toLowerCase();}
  // [clase, nivel] de un conjuro que cumplen los filtros elegidos
  function pares(a){
    return (a.dataset.niv||'').split(' ').filter(Boolean).map(function(p){return p.split(':');})
      .filter(function(p){return (!clase.value||p[0]===clase.value)&&(!nivel.value||p[1]===nivel.value);});
  }
  var nombreClase={};
  if(clase) Array.prototype.forEach.call(clase.options,function(o){nombreClase[o.value]=o.text;});
  function clave(a){
    var p=pares(a);
    if(orden.value==='nivel') return p.length?Math.min.apply(null,p.map(function(x){return +x[1];})):99;
    var k=p.map(function(x){return normal(nombreClase[x[0]]||'')+' '+x[1];}).sort();
    return k.length?k[0]:'~';
  }
  var dclase=document.getElementById('dclase'), tipo=document.getElementById('tipo'),
      como=document.getElementById('como'), epica=document.getElementById('epica');
  // TRUE si la dote cumple los filtros de la pagina de dotes
  function dote(a){
    if(tipo.value&&a.dataset.t!==tipo.value) return false;
    if(epica.value&&a.dataset.ep!==epica.value) return false;
    if(como.value==='g') return a.dataset.g==='1'&&(!dclase.value||(' '+a.dataset.cl).indexOf(' '+dclase.value+':')>=0);
    if(!dclase.value&&!como.value) return true;
    return (a.dataset.cl||'').split(' ').filter(Boolean).map(function(p){return p.split(':');})
      .some(function(p){return (!dclase.value||p[0]===dclase.value)&&(!como.value||p[1]===como.value);});
  }
  function aplicar(){
    var q=normal(buscar.value), n=0;
    todos.forEach(function(a){
      var filtra=clase&&(clase.value||nivel.value);
      a.hidden=a.dataset.n.indexOf(q)<0||!!(filtra&&!pares(a).length);
      if(dclase&&!a.hidden) a.hidden=!dote(a);
      if(!a.hidden) n++;
    });
    if(lista){
      var por=orden.value;
      todos.slice().sort(function(a,b){
        if(por!=='nombre'){var x=clave(a),y=clave(b); if(x<y) return -1; if(x>y) return 1;}
        return a.dataset.n.localeCompare(b.dataset.n);
      }).forEach(function(a){lista.appendChild(a);});
      total.textContent=n+' conjuros';
    }
    if(dclase) total.textContent=n+' dotes';
    document.querySelectorAll('section').forEach(function(s){s.hidden=!s.querySelector('article:not([hidden])');});
  }
  buscar.addEventListener('input',aplicar);
  if(dclase){
    [dclase,tipo,como,epica].forEach(function(x){x.addEventListener('change',aplicar);});
    // un enlace a una dote oculta por los filtros los limpia
    window.addEventListener('hashchange',function(){
      var a=document.getElementById(location.hash.slice(1));
      if(a&&a.hidden){[buscar,dclase,tipo,como,epica].forEach(function(x){x.value='';}); aplicar(); a.scrollIntoView();}
    });
    aplicar();
  }
  if(clase){
    clase.addEventListener('change',function(){if(clase.value) orden.value='nivel'; aplicar();});
    nivel.addEventListener('change',aplicar); orden.addEventListener('change',aplicar);
    aplicar();
  }
})();
""")
open(os.path.join(SALIDA, ".nojekyll"), "w").close()
print("clases", len(JUGABLES), "dotes", len(DOTES), "conjuros", len(set(canon_c.values())), "dominios", len(dominios))
