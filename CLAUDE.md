# RDOV2EE - Reinos del Ocaso (modulo de Neverwinter Nights: Enhanced Edition)

Todo el modulo esta suelto en `src/`. Para trabajar en **RandomSpawn / SGE / tablas rs_ade, XP (SPC), items (IPS) o misiones (QST)** usa el skill
`.claude/skills/rdo-modulo` (`SKILL.md`): trae indice, referencias por sistema y `scripts/rdo.py` para buscar y leer solo lo necesario.

Lo imprescindible:
- Los `.nss` son **Windows-1252 con CRLF**. No los edites ni conviertas con herramientas UTF-8. Para leer: `python3 -I .claude/skills/rdo-modulo/scripts/rdo.py leer <archivo> --funcion <f>`.
- No leas `rs_ade.nss` (3.000 lineas), `qst_inc.nss`, `ips_property_inc.nss` enteros: usa `indice/<sistema>.md` y `rdo.py buscar`.
- **Actualiza el skill (`.claude/skills/rdo-modulo`) en el mismo PR cada vez que aportes a un sistema**, para que la proxima sesion no relea el codigo.
- El servidor usa NWNX:EE (solo plugin Creature); usa `rdo_nwnx_inc.nss` y mantene siempre el metodo de respaldo.
- Antes de cada push: `git fetch` + `git pull` y verificar si el PR sigue abierto (si ya se mergeo y no hay otro, abrir uno nuevo; nunca a `main` directo).
- Los `.ncs` son compilados; el CI (`.github/workflows/modulo.yml`) compila todo en cada PR. Ramas por tema y PR a `main`.
- Cada descriptor de `rs_ade.nss` mide 40 caracteres y las tablas no-Variado van ordenadas por CR: valida con `rdo.py ade-validar`.

## Reglas de trabajo (del responsable del repo)
- **Git**: todo cambio va por pull request, nunca directo a `main`. Mientras haya un PR abierto se sigue trabajando sobre ese mismo PR (un unico PR abierto): cada PR nuevo genera una version del modulo y eso implica un reinicio del servidor.
- **No mergear a `main`** (ni siquiera el propio PR) salvo que el responsable lo pida de forma clara.
- **Secretos**: el repo es publico. No commitear claves ni `.env`; `clave_dm` y `clave_admin` de Terraform son sensibles (el compose usa `${CLAVE_DM}` y `${CLAVE_ADMIN}`).
- **Blueprints faltantes**: pueden estar en los haks; ignorar las advertencias "sin blueprint en src/" de `rdo.py ade-validar`.
