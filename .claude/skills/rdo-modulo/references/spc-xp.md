# Sistema Premio Combate (SPC): XP y loot

Archivos: `spc_*.nss`, `experience_inc.nss`. Indice: `indice/spc.md`. Autor original: Inquisidor. La curva de XP de jugadores
se reescribio el 18/12/2026 (PR #2, `xp-sobrenivel-cr-bajo`; commits `5c3a0312`, `72bb981c`, `209ce0d1`).

## Piezas

| archivo | rol |
|---|---|
| `spc_itf.nss` | constantes: `SPC_PREMIO_XP_NOMINAL = 50.0` (XP por miembro al vencer un encuentro de dificultad relativa 1), cofres, propiedades de area (`SPCCwtl` waypoints de cofres, `SPCsapd` pena de descanso en carpas/tabernas) |
| `spc_inc.nss` | `SisPremioCombate_onPerception/onDamage/onDeath`, `darExperienciaAMiembros(...)`, XP transitoria vs persistente |
| `spc_cre_ondeath.nss` | handler onDeath de las criaturas del RS: aqui se aplica el factor de sobrenivel (L104) |
| `spc_poderrel_inc.nss` | **curvas de poder**: la del SGE (`SisPremioCombate_poderRelativoSujeto`, NO tocar: la usan SGE, RandomWay, subrazas y perdida de items) y la nueva de jugadores (`SPC_*`, solo XP) |
| `spc_cofre_inc.nss`, `spc_c*.nss` | cofres de tesoro, trampas, cerraduras |
| `experience_inc.nss` | `Experience_dar`, tabla de XP persistente, `MODULE_MAX_CR` |

## Curva de jugadores (spc_poderrel_inc.nss L141+)

- `SPC_poderRelativoJugador(x, y) = 2^((x-y)/(2 + y/4))`: los niveles necesarios para duplicar el poder son `2 + CR/4`.
- Party de referencia de **4 lugares**; los vacios se llenan con **fantasmas** de nivel `nivelMayor - 5`, con minimo 3 solo si el CR del encuentro es menor que el nivel del miembro mas alto, y nunca mas que ese nivel (`SPC_FANTASMA_*`).
- `SPC_calcularParty` -> `nivelParty` = nivel equivalente al poder medio del party (incluye fantasmas). Solo cuentan PJs y mercenarios de taberna presentes en el area; los summons no.
- **Brecha** (`SPC_factorBrecha`): sin pena hasta 5 niveles por debajo del party, 50 % a 8, cero a 11 (`SPC_BRECHA_SIN_PENA=5`, `SPC_BRECHA_CERO=11`).
- **Sobrenivel** (`SPC_factorSobrenivel(d, CR)`), con `d = nivelParty - CR`:
  `factor = e^(-0.0387 * escala * d^2)`, `escala = (13/CR)^0.65` si CR < 13, si no 1. Sin corte a 0.
  Tabla (premio que queda): CR 4: d1 92 %, d2 72, d3 47, d4 26, d5 12, d6 5 | CR 8: d3 62, d5 27 | CR 13+: d3 71, d5 38.
  Calcular: `rdo.py sobrenivel <nivelParty> <CR>`.

## Ejemplo verificado (solo el factor de sobrenivel)

Party nivel 9 contra la hormiga trabajadora (CR 3): d=6, escala=(13/3)^0.65=2.62 -> factor = 0.027 (2.7 %).
**El XP que recibe un jugador es ese factor multiplicado por varias cosas mas** (premio nominal 50, fraccion de aporte del encuentro, dificultad relativa, brecha,
tope por jugador `PREMIO_INDIVIDUAL_TOPE_POR_DEFECTO`, tope por criatura `SEtFP`). Esa cadena esta en `SisPremioCombate_darExperienciaAMiembros` (`spc_inc.nss` L69)
y en `spc_cre_ondeath.nss`; **todavia no esta trazada en este skill**. Para investigar un XP inesperado: `rdo.py leer spc_inc --funcion SisPremioCombate_darExperienciaAMiembros`.

## XP transitoria

La XP de combate se acumula como **transitoria** (`SPC_xpTransitoriaPorMil_VN`, en milesimas, respaldada en la campana `tempxp`).
`SisPremioCombate_onPcSuccessfullyRest` (`spc_inc.nss` L332) decide que pasa al descansar:
- Mansion de Mordenkainen (tag `MordenkainensMagnificentMansion`): pierde **6 %** de la transitoria.
- Area con `Cr`=0 y `SPCsapd` (carpa o taberna aislada): pierde **9 %**. (El comentario de `spc_itf.nss` para `SPCsapd` dice 6 %: no coincide con el codigo.)
- Area con `Cr`=0 sin `SPCsapd` (poblado): la transitoria pasa a persistente via `Experience_dar`, salvo que el PJ ya tenga XP para subir de nivel: ahi no convierte ("No puedes ganar mas XP hasta que subas de nivel").
- Cualquier otra area: solo refresca el valor; los druidas en areas naturales convierten `15 % * nivelesDruida / nivel`.

## Acoplamientos a tener en cuenta

- `spc_inc` marca "completada" la mision a quien recibe XP del jefe (variables `QSTid`/`QSTest`, ver `qst.md`).
- `ips_property_inc` incluye `spc_itf` (maldiciones de items).
- Cambiar una constante de `spc_itf.nss` afecta XP, cofres e IPS a la vez: `rdo.py incluye spc_itf`.

## Pergaminos de magos (12/2026)

`rdo_perg_inc.nss` (lo llama `spc_cre_ondeath`, junto al botin RTG, solo si hubo premio): un NPC con niveles de Mago tiene `RDO_PERGAMINO_CHANCE` (5 %) de dejar un pergamino de nivel 1 al maximo que puede lanzar (niveles de mago e Inteligencia), lo tenga o no. Las listas (`prc_scr_*`, en `prc8_misc.hak`) salen de `spells.2da` (Wiz_Sorc, sin subconjuros) y `des_crft_scroll.2da`: regenerarlas si cambian los conjuros. No cuentan hechiceros ni niveles de prestigio.
