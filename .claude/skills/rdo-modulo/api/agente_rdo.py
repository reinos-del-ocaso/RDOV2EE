#!/usr/bin/env python3
"""Agente minimo para consultar/analizar el modulo RDOV2EE por la API de Claude (tool use).

- El skill (SKILL.md + references/) va como prompt de sistema con cache (se paga entero una vez; luego ~10 %).
- Las herramientas (tools.json) ejecutan scripts/rdo.py en modo solo lectura: el modelo pide lo que necesita
  (buscar, leer una funcion, validar rs_ade...) en lugar de recibir archivos enteros.
- No escribe nada en el repositorio. Para aplicar cambios usa Claude Code con el skill, no esta capa.

Uso:
    pip install anthropic
    export ANTHROPIC_API_KEY=...
    python3 api/agente_rdo.py "Por que una hormiga CR3 puede salir en un area CR9?"
    python3 api/agente_rdo.py --json "Valida rs_ade y resume los errores" > respuesta.json
Variables: RDO_MODEL (por defecto claude-sonnet-5-5), RDO_MAX_VUELTAS (por defecto 12).
No probado contra la API en vivo desde el entorno donde se genero (sin clave): probar con una consulta corta primero.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SKILL = AQUI.parent
REPO = SKILL.parents[1]
RDO = SKILL / "scripts" / "rdo.py"
MODELO = os.environ.get("RDO_MODEL", "claude-sonnet-5-5")
MAX_VUELTAS = int(os.environ.get("RDO_MAX_VUELTAS", "12"))
MAX_SALIDA = 24000          # caracteres devueltos al modelo por herramienta (evita respuestas enormes)
SISTEMAS = {"rs", "sge", "spc", "ips", "qst", "rw", "otros"}
NOMBRE = re.compile(r"^[A-Za-z0-9_.\-]{1,80}$")


def contexto_sistema():
    """SKILL.md (sin frontmatter) + referencias. No incluye indice/: eso se consulta con las herramientas."""
    partes = [(SKILL / "SKILL.md").read_text(encoding="utf-8").split("---", 2)[-1].strip()]
    for p in sorted((SKILL / "references").glob("*.md")):
        partes.append(f"\n\n<referencia archivo=\"{p.name}\">\n{p.read_text(encoding='utf-8')}\n</referencia>")
    intro = ("Eres un asistente tecnico del modulo Reinos del Ocaso (NWN:EE). Responde en espanol. Consulta el codigo con las herramientas, "
             "no de memoria; cita archivo:linea. Si algo no esta verificado en el codigo, dilo. No tienes acceso de escritura.\n\n")
    return intro + "".join(partes)


def _s(a, k, obligatorio=True):
    v = a.get(k)
    if v is None:
        if obligatorio:
            raise ValueError(f"falta {k}")
        return None
    v = str(v)
    if not NOMBRE.match(v) or v.startswith("-"):
        raise ValueError(f"valor no permitido en {k}")
    return v


def _n(a, k, lo, hi, tipo=int, defecto=None):
    v = a.get(k, defecto)
    if v is None:
        return None
    v = tipo(v)
    if not lo <= v <= hi:
        raise ValueError(f"{k} fuera de rango [{lo}, {hi}]")
    return v


def argv_de(nombre, a):
    """Traduce una llamada de herramienta a argumentos de rdo.py. Todo valor se valida: nunca pasa por un shell."""
    if nombre == "rdo_sistema":
        s = _s(a, "nombre")
        if s not in SISTEMAS:
            raise ValueError("sistema desconocido")
        return ["sistema", s]
    if nombre == "rdo_buscar":
        texto = str(a["texto"]).strip()
        if not texto or texto.startswith("-") or len(texto) > 100:
            raise ValueError("texto no permitido")
        r = ["buscar", texto, "--max", str(_n(a, "max", 1, 80, defecto=30))]
        if a.get("sistema"):
            if a["sistema"] not in SISTEMAS:
                raise ValueError("sistema desconocido")
            r += ["--sistema", a["sistema"]]
        if a.get("solo_def"):
            r.append("--solo-def")
        return r
    if nombre == "rdo_leer":
        r = ["leer", _s(a, "archivo")]
        if a.get("funcion"):
            r += ["--funcion", _s(a, "funcion")]
        for k in ("desde", "hasta"):
            if a.get(k) is not None:
                r += [f"--{k}", str(_n(a, k, 1, 100000))]
        return r
    if nombre == "rdo_incluye":
        return ["incluye", _s(a, "archivo")]
    if nombre == "rdo_ade_validar":
        r = ["ade-validar", "--max", "40"]
        if a.get("umbral") is not None:
            r += ["--umbral", str(_n(a, "umbral", 0, 10, float))]
        return r
    if nombre == "rdo_utc":
        return ["utc", _s(a, "resref")]
    if nombre == "rdo_fae":
        r = ["fae", str(_n(a, "cr_criatura", 0, 40)), str(_n(a, "cr_encuentro", 1, 40))]
        if a.get("poder_encuentro") is not None:
            r += ["--poder-encuentro", str(_n(a, "poder_encuentro", 0.05, 10, float))]
        if a.get("fae_min") is not None:
            r += ["--fae-min", str(_n(a, "fae_min", 0, 1, float))]
        return r
    if nombre == "rdo_sobrenivel":
        return ["sobrenivel", str(_n(a, "nivel_party", 1, 40)), str(_n(a, "cr", 1, 40))]
    raise ValueError(f"herramienta desconocida: {nombre}")


def ejecutar(nombre, entrada):
    try:
        cmd = [sys.executable, "-I", str(RDO)] + argv_de(nombre, entrada)
        p = subprocess.run(cmd, cwd=str(REPO), capture_output=True, text=True, timeout=120)
        salida = (p.stdout or "") + (("\n[stderr] " + p.stderr) if p.returncode else "")
        return salida[:MAX_SALIDA] + ("\n[salida truncada]" if len(salida) > MAX_SALIDA else ""), p.returncode != 0
    except Exception as e:  # argumentos invalidos, timeout...
        return f"error: {e}", True


def consultar(pregunta):
    import anthropic                                # import tardio: el resto del modulo no lo necesita
    cliente = anthropic.Anthropic()
    tools = json.loads((AQUI / "tools.json").read_text(encoding="utf-8"))
    sistema = [{"type": "text", "text": contexto_sistema(), "cache_control": {"type": "ephemeral"}}]
    mensajes = [{"role": "user", "content": pregunta}]
    uso = {"entrada": 0, "salida": 0, "cache_lectura": 0, "cache_escritura": 0, "vueltas": 0}
    for _ in range(MAX_VUELTAS):
        r = cliente.messages.create(model=MODELO, max_tokens=4096, system=sistema, tools=tools, messages=mensajes)
        uso["vueltas"] += 1
        uso["entrada"] += r.usage.input_tokens
        uso["salida"] += r.usage.output_tokens
        uso["cache_lectura"] += getattr(r.usage, "cache_read_input_tokens", 0) or 0
        uso["cache_escritura"] += getattr(r.usage, "cache_creation_input_tokens", 0) or 0
        mensajes.append({"role": "assistant", "content": r.content})
        if r.stop_reason != "tool_use":
            texto = "".join(b.text for b in r.content if b.type == "text")
            return {"respuesta": texto, "uso": uso}
        resultados = []
        for b in r.content:
            if b.type == "tool_use":
                salida, es_error = ejecutar(b.name, b.input or {})
                resultados.append({"type": "tool_result", "tool_use_id": b.id, "content": salida, "is_error": es_error})
        mensajes.append({"role": "user", "content": resultados})
    return {"respuesta": "[se alcanzo RDO_MAX_VUELTAS sin respuesta final]", "uso": uso}


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--json"]
    if not args:
        sys.exit(__doc__)
    res = consultar(" ".join(args))
    if "--json" in sys.argv:
        print(json.dumps(res, ensure_ascii=False, indent=1))
    else:
        print(res["respuesta"])
        print(f"\n[uso: {res['uso']}]", file=sys.stderr)
