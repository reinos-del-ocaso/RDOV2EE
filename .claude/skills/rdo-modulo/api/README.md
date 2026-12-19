# Llamar al skill por API

Dos formas, segun cuanto control quieras:

## 1. Agente listo (`agente_rdo.py`)

```bash
pip install anthropic
export ANTHROPIC_API_KEY=...
python3 .claude/skills/rdo-modulo/api/agente_rdo.py "Por que una hormiga CR3 puede salir en un area CR9?"
```

- Prompt de sistema = `SKILL.md` + `references/*.md` (~25 KB), marcado con `cache_control` (cache efimero): el costo grande se paga una vez.
- Herramientas = `tools.json` -> `scripts/rdo.py` en solo lectura: `rdo_buscar`, `rdo_leer`, `rdo_sistema`, `rdo_incluye`, `rdo_ade_validar`, `rdo_utc`, `rdo_fae`, `rdo_sobrenivel`.
- Los argumentos se validan (listas blancas, rangos, nada pasa por un shell), la salida de cada herramienta se corta a 24.000 caracteres y hay tope de vueltas (`RDO_MAX_VUELTAS`).
- Modelo: `RDO_MODEL` (por defecto `claude-sonnet-5-5`). `--json` devuelve respuesta y uso de tokens (`cache_lectura` te dice cuanto se ahorro).

Estado: el codigo se reviso y compila, pero **no se probo contra la API en vivo** (se genero sin clave). Probar primero con una pregunta corta.

## 2. Tus propias herramientas (otro backend, otro lenguaje)

`tools.json` es una lista de definiciones en el formato de la Messages API (`name`, `description`, `input_schema`). Cada una equivale a un subcomando de `rdo.py` con `--json`:

| herramienta | comando |
|---|---|
| `rdo_sistema` | `rdo.py sistema <nombre> --json` |
| `rdo_buscar` | `rdo.py buscar <texto> [--sistema S] [--solo-def] --json` |
| `rdo_leer` | `rdo.py leer <archivo> [--funcion F \| --desde N --hasta M] --json` |
| `rdo_incluye` | `rdo.py incluye <archivo> --json` |
| `rdo_ade_validar` | `rdo.py ade-validar [--umbral N] --json` |
| `rdo_utc` | `rdo.py utc <resref> --json` |
| `rdo_fae` | `rdo.py fae <crCriatura> <crEncuentro> [--poder-encuentro X] --json` |
| `rdo_sobrenivel` | `rdo.py sobrenivel <nivelParty> <CR> --json` |

## Ahorro de tokens (por que esto y no pegar los archivos)

Tamanos medidos en bytes; tokens estimados a ~3,4 bytes/token (orden de magnitud, no exacto):

| que | si se pega entero | con el skill |
|---|---|---|
| `rs_ade.nss` (199 KB) | ~58.000 | `indice/ade.md` (~3.700) o `rdo.py leer ... --funcion` (unos cientos) |
| `rs_sgetools.nss` (59 KB) | ~17.000 | una funcion: ~1.000-2.000 |
| `qst_inc.nss` (89 KB) | ~26.000 | `indice/qst.md` (~1.400) + la funcion pedida |
| `ips_property_inc.nss` (100 KB) | ~29.000 | `indice/ips.md` (~7.200, todo IPS) + la funcion pedida |
| contexto fijo del modulo | repetido en cada consulta | `SKILL.md` + `references/` (~7.400): se cachea, las lecturas siguientes cuestan ~10 % |

Regenerar el indice tras cambiar firmas o agregar archivos: `python3 -I .claude/skills/rdo-modulo/scripts/rdo.py indice`.
