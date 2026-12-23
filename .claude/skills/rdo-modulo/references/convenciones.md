# Convenciones del repositorio RDOV2EE

## Archivos y codificacion

- Todo el modulo esta suelto en `src/` (~16.000 archivos): `.nss` (4262), **`.ncs` compilados versionados** (3897), blueprints `.utc` (2432 criaturas) / `.uti` (2424 items) / `.utp`,
  areas `.are .git .gic`, dialogos `.dlg`. `contenido/` (hak, tlk) esta en `.gitignore`: solo en el PC.
- Los `.nss` estan en **Windows-1252 con finales de linea CRLF** (los tildes y la `ñ` aparecen como un byte, no como UTF-8). Consecuencias:
  - Las herramientas de edicion UTF-8 (Edit/Write) se niegan a modificarlos o los corrompen. Para cambiar un `.nss` existente: scripts que lean/escriban en `cp1252` conservando `\r\n`,
    o un editor que respete la codificacion. No convertir a UTF-8.
  - Para **leer**, usar `rdo.py leer` (decodifica) en vez de `cat`.
- **Cobrar oro**: comprobar `GetGold` **antes** y cobrar; **nunca** volver a comparar `GetGold` despues de `TakeGoldFromCreature`: el cobro es diferido y sigue mostrando el valor anterior (se cobraba sin entregar el servicio; paso en `guardia_inc`, la forja y la identificacion al examinar). Antes de dar por bueno un cobro nuevo: `grep -A4 "TakeGoldFromCreature(" | grep "GetGold"`.
- **Escapes en textos NWScript**: no usar `\r` ni `\t`: el compilador los toma como las letras `r` y `t` (asi se borraban esas letras al poner nombre con `/nombre`, arreglado 12/2026). `\n` si funciona.
- Los blueprints `.utc/.uti` son GFF binario (`UTC V3.28`): se leen con `rdo.py utc <resref>`; no se editan a mano.
- Los nombres de resref tienen **maximo 16 caracteres**, minusculas en disco. Los scripts de evento son de ~6 lineas y solo incluyen y llaman a una funcion `*_inc`.

## Compilacion y publicacion

- GitHub Actions `Compilar y publicar modulo` (`.github/workflows/modulo.yml`): en cada PR compila todos los scripts con `main`/`StartingConditional`
  (`Tools/ci/compilar.sh`, `nwn_script_comp`, contra los datos del juego de la imagen `urothis/nwserver`), y en `main` empaqueta el `.mod` (`Tools/ci/empaquetar.sh`)
  y publica una Release con la version de `Tools/version.txt` (`2.0`) y parche autoincrementado. Solo si cambia `src/**`.
- Un script falla si no se genera su `.ncs`. Los que ya no compilaban estan en `Tools/compile_ignore.txt` (sobre todo `prc_*`); si arreglas uno, sacalo de la lista.
- `Tools/include/` trae los includes base del juego para compilar sin instalacion.
- `terraform/` levanta el servidor (settings.tml, `sincronizar.sh`); no tocarlo al trabajar en scripts.
- Flujo de trabajo observado: ramas por tema (`xp-sobrenivel-cr-bajo`, `qst-cr-efectivo`), PR #N y merge a `main`.

## Estilo

- Comentarios y nombres en espanol; prefijos por sistema (`RS_`, `SPC_`/`SisPremioCombate_`, `IPS_`, `QST_`). Los cambios recientes se marcan con `// (12/2026)` y la razon.
- Constantes de nombres de variables locales terminan en `_PN` (propiedad de area), `_VN` (variable). Las variables locales son cortas a proposito (`RSmcrsi`, `QSTcrOrig`).
- Los includes son por nombre sin extension y **no distinguen mayusculas** (`#include "RS_sgeTools"` = `rs_sgetools.nss`).
- NWScript no tiene sobrecarga de funciones: un parametro nuevo en una funcion con muchos llamadores se agrega al final con valor por defecto (como hace `RS_generarGrupo`).
- **Leto no existe en EE** (`Leto_addScriptToPCStack` no hace nada). Para mover o devolver rangos de habilidad usar `RDO_habilidadLiberar` (`rdo_nwnx_inc`, plugin Creature). Las dotes gratuitas ya vienen por 2DA. Las subrazas usan `RDO_caracteristicaAjustar`, `RDO_doteAgregar` y `RDO_doteQuitar` desde `RDO_subrazaAplicar`: tambien a PJ ya creados, una sola vez (tabla `rdo_subraza` en la base de campana `rdo_subrazas`, por UUID); rehacer habilidades y quitar dotes solo con XP 0 y nivel 1. Las dotes de dominio las da `Domains_applyDomainPowers` (`domains_inc`) al entrar. El enano artico toma apariencia de gnomo y talla pequena en `Races_onEnter`.
- **Nombres con comillas** (`rdo_nomileg_inc`): el PJ elige otro nombre en una ventana NUI (`NWNX_Creature_SetOriginalName`, requiere reingresar). Mientras tanto `mod_onenter` corta antes de prepararlo (sin heartbeat ni persistencia), y `mentrada`, `gatein` y `mod_onleave` lo ignoran. Registro en la base de campana `rdo_nombres`.

## Checklist antes de dar un cambio por bueno

1. `python3 -I .claude/skills/rdo-modulo/scripts/rdo.py incluye <archivo>` -> que mas se recompila/afecta.
2. Si tocaste `rs_ade.nss`: `rdo.py ade-validar` no debe sumar errores nuevos (descriptor de 40 caracteres, orden de CR, resref de <=16, blueprint existente).
3. Si tocaste constantes de XP o de poder: recalcular casos con `rdo.py sobrenivel` y `rdo.py fae`.
4. El CI compila en el PR; los `.ncs` de `src/` los regenera el empaquetado, no editarlos.
5. Regenerar el indice (`rdo.py indice`) y commitear `indice/` si cambiaron firmas.

## Esconderse a simple vista propio

Dote 3646 de `feat.2da` -> hechizo 840 de `spells.2da` -> `hide_in_plain2.nss` (antes 1089/823, que chocan con PRC8). Las tablas viven en `rdo_top_v1e.hak`, fuera del repo.
La dan `cls_feat_shadow` (nivel 1) y `cls_feat_rang` (nivel 17) en lugar de la 433 del juego; `RdlC_cambiarEsconderse` convierte a los personajes ya creados.
Si al mezclar con PRC8 otra clase de jugador recibe la 433, cambiarla por la 3646.

## Teletransporte propio (12/2026)

- `rdo_tp_inc.nss` es comun a `sp_teleport` (nivel 5), `sp_grtr_teleport` (7) y `sp_telecircle` (9, OnEnter `rdo_telecirc_a`). Destino: la ultima runa activada (`mod_onactivate`, campana `Teleport`/`loc`).
- No usar los de PRC (`spinc_teleport`, `prc_inc_teleport`, lugares de Teleport Options): se van con PRC8.
- Frenos en `RDO_TP_puede`: conjuros 2889/2898, variable `PRC_DISABLE_CREATURE_TELEPORT` en la criatura, `PRC_DISABLE_TELEPORTATION_IN_AREA` en el area (1 = no salir, 2 = no llegar), disparadores `PHS_SPELL_NO_TELEPORT`.
- Los ImpactScript (spells.2da 2878, 2879, 2894, 2895) estan en `rdo_top_v1e.hak`.
- Pendiente: Dimensional Anchor (2889) y Lock (2898) no tienen ImpactScript y sus `sp_dimens_*` no compilan.

## Idioma

- Todo texto que vea el jugador va en espanol (mensajes de script y TLK).
