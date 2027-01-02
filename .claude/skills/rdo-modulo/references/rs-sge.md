# RandomSpawn (RS), SGE y tablas de criaturas (ADE)

Archivos: `rs_*.nss` (77), `sge*.nss` (189 zonas), todo en `src/`. Autores originales: Inquisidor y Lobofiel.
Indices: `indice/rs.md`, `indice/sge.md` (zona -> areas -> tablas ADE usadas), `indice/ade.md` (cada tabla: CRs, cantidad, quien la usa).

## Flujo de un encuentro

1. El **area** tiene variables locales (`rs_itf.nss`): `Cr` (grado de desafio), `RSmcrsi` (modificador del CR del spawn inicial), `RSmps` (modificador del periodo), `RSspa` (script de preparacion).
2. El motor llama al **SGE** de la zona (`sge<zona>.nss`, ~10 lineas): `RS_getDatosSGE()` -> elige una tabla `ADE_*_get()` -> llama a un generador.
3. `RS_getDatosSGE_sinUbicacion` (`rs_sgeinterface.nss`) arma `struct RS_DatosSGE`:
   - `dificultadEncuentro` = `Cr` del area (+ `RSmcrsi` en el spawn inicial; se ajusta por el factor de transito del area).
   - `poderRelativoEncuentro`: 1.0 en el spawn inicial y en el primer refuerzo (`RS_PODER_RELATIVO_*` = 1.0, cambiado de 2.0 en 12/2026); despojos 0.5; crece con el numero de refuerzo; si la dificultad pasa de 12 se multiplica por `1 + 0.12*(dif-12)`.
4. El generador (`rs_sgetools.nss`) crea criaturas hasta acumular **FAE ~ 1.0** y las marca con `RS_marcarCriatura`.
5. La criatura muerta entra al **SPC** (ver `spc-xp.md`), que usa el FAE guardado para repartir el premio.

## Generadores (`rs_sgetools.nss`)

| funcion | usa tabla | que hace |
|---|---|---|
| `RS_generarGrupo(datos, arregloDMDs, faeBuscado=1.0, tol=0.08, ignoranMax=1, filtroFaeMax=1.1, ignoranMin=0, filtroFaeMin=0.16)` | DMD (ordenada por CR) | sortea criaturas elegibles hasta llegar a `faeBuscado`; completa con la mas cercana |
| `RS_generarSolitario(datos, arreglo, fae=1.0, tol=0.2)` | DMD | una sola criatura, la mas cercana al FAE pedido (busqueda binaria) |
| `RS_generarMezclado(datos, arregloDVDs, faeMaximo=1.1, faeBuscado=1.0, tol=0.1)` | DVD ("Variado") | mezcla grupos de distinto tipo; no exige orden |
| `RS_generarGrupoHomogeneo`, `RS_generarCriatura` | - | una plantilla, N copias |
| `RS_ArregloDMDs_sumar(a, b)` | - | une dos tablas manteniendo el orden por CR |

**FAE** de una criatura = `SisPremioCombate_poderRelativoSujeto(crDmd, dificultadEncuentro) / poderRelativoEncuentro`
(`spc_poderrel_inc.nss`, constantes K1=-0.0798878, K2=23). Calcularlo: `rdo.py fae <crCriatura> <crEncuentro>`.
Ejemplo verificado: hormiga trabajadora `in001` (CR 3) en un encuentro CR 9 -> FAE 0.192 (~5 hormigas llenan el encuentro).

Filtros de `RS_generarGrupo` (por criatura, sobre su FAE):
- `filtroFaeCriaturaMin` = 0.16: se descartan criaturas con FAE menor. **0.192 > 0.16 -> la hormiga CR3 SI es elegible en un area CR 9.** Subir el minimo reduce cuantas criaturas debiles pueden salir.
- `filtroFaeCriaturaMax` = 1.1 (era 0.5 hasta 12/2026): no hay tope de medio encuentro por criatura; no volver a ponerlo. Se descartan las de FAE mayor (las `ignoranFiltroFaeCriaturaMax` primeras lo ignoran; los lideres con sequito tambien).
- `RSlidExceso_<plantilla>` (float, variable de area puesta por el SGE): mas margen que 0.2 para el sequito de ese lider; en `RS_generarVariado` el premio se reparte para no dar XP extra. Ej. `sgebensewer` con `ratdire002`.
- El `fta` negativo baja el CR objetivo: en zonas muy negativas las tablas pueden quedarse sin criaturas elegibles.
- Lideres (`L`): salen solo si entran al menos 2 seguidores en el FAE que falta; el sequito completa el grupo. El relleno final no usa lideres.

## Reparto del CR por el mapa (`Cr` y `fta`, 12/2026)

El CR efectivo (`Cr` x (100+`fta`)/100) sube de a 1 por mapa al alejarse de las ciudades. Reglas para no romperlo al tocar o agregar un area:

- Entre mapas de superficie vecinos: diferencia maxima 1. Al bajar de la superficie a una cueva: hasta 2. Dentro de una cueva: 1.
- Minimos alrededor de cada ciudad: Trommel, Brosna y Tobaro 6; Sholo 5; Bria 4; istmo de Ornal 3. M'ror cuenta como ciudad aunque este vacia; Galanodel (dentro del Bosque de los Susurros) esta sin conectar y no influye.
- Se ajusta el `fta`, no el `Cr` base. Excepciones ya hechas: `bosquedelossu020` (Cr 21) y `area041` (Cr 6).
- Areas con numero delante del nombre o `fta` -100 (Rashemi, Viento Helado, Brizuela) quedaron fuera.

- Karak Kadrim (1/2027): `karakk004` 8, `karakk003` 9, `karakk0` 10, `karakk001` 11, `karakk002`/`kkbank`/`templomoradinydu` 12, `kkjail` 13; Salas del Descanso `kktombs001..003` 13, 14 y 15; falla `kkabyss001..018` 12 a 14 (+1 cada dos mapas). Si el base no alcanza, subir el `Cr` base en vez de usar `fta` positivo.
- SGE de Karak Kadrim (`karak_sge_inc`): `sgekarak` (ciudad, 8 mapas) y `sgekarakfalla` (18 cavernas). `KK_salidaCercana` mira la transicion a menos de 30 m (Salas del Descanso: muertos; bocas de la falla: fauna; mazmorras: enanos cautivos). Los siervos llevan "(dominado)" (`rs_fge_dominado` por `onCreatureGeneratedHL`). En la falla se decide ademas por el nombre del area (Lava, cristales, Asentamiento). Pedido: sin drañas, drow, azotamentes (rivales de los contempladores) ni arañas/alimañas (`sgecriptas` salta DungeonCity en `kktombs*`). Gólems y contempladores salen solos; el contemplador tambien en la falla, en las cavernas con elementales; nunca dos gólems ni dos contempladores vivos por mapa (`RDOgolem`/`RDObeholder`).
- Facciones de Karak Kadrim (`Repute.fac`): 25 Contempladores, 26 Golems (hostil a todos menos golems y Kadrim), 27 Kadrim (amiga de los jugadores). Se asignan con `KK_faccion` (`karak_fac_inc`) copiando la de un blueprint (`rdo_fac_beh/gol/kad`).
- Liberacion (`rdo_liberar`, OnSpellCastAt del siervo): claridad (21), mente en blanco menor (95) y normal (117), proteccion contra el mal (138) y romper encantamiento (1806). El enano pasa a Kadrim, dice una frase, sigue al lanzador como henchman (sin tag de mercenario: no afecta la XP) y se despide cerca de una salida a un mapa con CR >= 6; al irse da la XP como si lo hubieran vencido y la misma cantidad de fama (`rdo_lib_fama`), hace la tirada de botin y deja la bolsa solo si sale algo (`SPC_crearBolsaEscape`). Los demas vuelven a la faccion de su blueprint.
- Tratar de no poner `fta` positivo: el `Cr` base es el techo. Ej.: catacumbas de Brosna (`brosnacatcomb001..010`) 8, 9, 10, 11 y 12 de la entrada al fondo (1/2027).

### Caminos entre ciudades (`RDOcamino`)

Variable de area int `RDOcamino` = 1 en los 58 mapas del camino mas facil entre ciudades: Benzor-Ornal, Benzor-Bria, Bria-M'ror, Benzor-Trommel (Ruta del Este), Trommel-Tobaro, Trommel-Sholo, Sholo-Brosna, Brosna-Karak Kadrim. La usan `rs_patrulla` y `AMB_esRuta` (mercader ambulante; ademas acepta "ruta"/"camino" en el nombre; los mercenarios de `qst_mer_inc` salen donde NO es ruta). Para sumar un mapa al camino basta con ponerle la variable y correr `scripts/caminos.py` (deja la ciudad de cada camino en sus variables `RDOciudad`/`RDOvecina`/`RDOdist`; `PAT_buscarCiudad` las usa en vez de calcular).

## Formato de descriptor (40 caracteres fijos, ver `rs_sgetools.nss` ~L380 y ~L607)

```
"CCC,T,DDD,EEE,????????,resref16          "
 0  3 5 6  10      19    23              39
```
- `CCC` CR **declarado** (con ceros a la izquierda). Es el que usa el generador, no el del blueprint. `rdo.py ade-validar` compara ambos.
- `T`: `M` grupo homogeneo, `S` solitario, `L` lider con sequito (el seguidor se define con variables locales en el blueprint del lider, ver `rs_itf.nss`).
- Tablas **Variado** (`*_getVariado`, para `RS_generarMezclado`): `DDD`,`EEE` = porcentaje de aporte al grupo minimo y maximo (PAG = 100*FAE/faeBuscado); la criatura solo es elegible si su PAG esta en ese rango. Sin orden requerido.
- `ADE_Menores_{BosqueDia,BosqueNoche,QuebradasDia,QuebradasNoche}_getVariado`: animales y alimañas CR 1-2 que suman las `FGE_*` de bosque y quebradas, para que las zonas con fta negativo (CR efectivo 2) no queden vacias. Los SGE que llaman tablas `ADE_*` directo no las usan.
- Tablas no-Variado (`*_get`, `*_getMelee`, `*_getCaster`, para `RS_generarGrupo`/`Solitario`): `DDD`,`EEE` no se leen; **deben ir en orden de CR creciente** (el algoritmo usa cotas y busqueda binaria).
- `????????` reservado. El resref ocupa 16 caracteres + 1 espacio. **Cada descriptor mide exactamente 40**; el parser lee con `i*40`, asi que uno mas corto o largo corre todos los siguientes de esa tabla.
- Lineas con `//` o dentro de `/* ... */` no existen para el motor (varias tablas viejas estan "FUERA DE USO" asi).

## Convenciones de rs_ade.nss

- Una funcion por familia: `string ADE_<Raza>_<Subtipo>_get[Melee|Caster|Variado]()` que concatena `arregloDMDs += "..."` y devuelve el string.
- Nombres de criatura: `in001` (insecto), `am*`/`as*` (animales), `ps*`/`pm*` (bestias), `zep_*` (constructos/elementales), `vr_*` (variantes por CR, parcialmente retiradas el 18/12 en `085c562f`), `rc_*`, `m*` (humanoides por clase+nivel).
- El comentario de cada linea trae la raza/clase y a veces el CR real (`// vermin 3 ...`, `4.67`, `visto mod`). Puede diferir del CR declarado a proposito: el CR efectivo depende de vida y equipo.
- Cualquier tabla nueva: crear la funcion, **mantener el orden por CR**, 40 caracteres por linea, y usarla desde un `sge*.nss` (`#include "RS_ade"`).

## Plantilla de SGE (`sgesaltyrats.nss`)

```c
#include "RS_sgeTools"
#include "RS_ade"
void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    string arregloDMDs = ADE_Animales_Ratas_getVariado();
    RS_generarGrupo( datosSGE, arregloDMDs );
}
```
Los `rs_dmc_*` son la varita de control del DM (cambiar CR, periodo, forzar spawn de un SGE: `rs_dmc_sge_<zona>`).

## Guardias por ciudad (12/2026, sin probar en juego)
`FGE_Guardia_Ciudad(datos, ciudad)` (`rs_fge_inc`): guerreros `ADE_Guardia_Base_get` (CR 1-3: `rdoguard0N` espada, `s` lanza, `b` ballesta) + `ADE_Guardia_Benzor_get` (o `_Mror_get`), con cuerpo a cuerpo y ballesta en cada nivel (`mbenguardNNb*`, `mmrorguardNNx*`); ninguno lanza conjuros. Grupo aparte de clerigos: `ADE_Guardia_{Benzor,Tobaro,Mror}_getCaster` (desde CR 6; `bro`, `bria` y `trom` usan los de Benzor). Ciudades: `benz`, `bro`, `tob`, `bria`, `trom`, `mror`; SGE `sgeguard<ciudad>`. El local de area `RDOciudadGuardia` hace que `RS_marcarCriatura` ejecute `rdo_guardia_ves` (ropa sin propiedades y nombre; el nombre define la ciudad de infamia). La varita DM solo tiene entradas para Benzor y Mror.

### Patrulla en los caminos (`rs_patrulla`, 12/2026, sin probar en juego)
`RS_onPcEntersArea` la llama (10%, a los 15 s) sobre el area. Aparece junto a una criatura hostil del spawn (`rdo_junto_inc`: `RDO_criaturaSpawn`, `RDO_juntoA`, `RDO_pelear` + `rdo_atacar`) y pelea; a los 12 s sigue camino. Sin criatura no hay patrulla. Solo exteriores con la variable de area `RDOcamino` = 1, CR efectivo > 1 y una ciudad a 12 areas o menos yendo por caminos (`PAT_buscarCiudad(..., TRUE)`: solo pasa por areas con `qst_area.camino` = 1, o sea `RDOcamino`, `Cr` 0 o tag `Mror`; lista `PAT_ciudad`). Crea 3-4 guardias (sin clerigos) del CR del area (no el efectivo), uniforme de la ciudad, que caminan a la transicion hacia ella y desaparecen. Los guardias generados (`rdo_guardia_ves`) usan `dw_weaponcheck`, salen con la vida completa (`Boss`=1) y no dan XP, botin ni oro (`SPCsinPremio`); en areas con `Cr` > 0 nadie pide bajar el arma (`guardia_inc`). Una por area a la vez y cada 10 min.

## Problemas conocidos (via `rdo.py ade-validar`, a fecha del indice)

- Descriptores de 36/37/41 caracteres (corren la tabla): `ADE_Elemental_Water/Cyclone`, `ADE_Humanoid_YuanTis_*`, `ADE_Giant_Ogro_getCaster`, `ADE_Undead_EsqueletoH_*`, `ADE_Iglesia_Malar_get`. Existen desde el commit inicial.
- Resrefs de 17 caracteres en `ADE_Humanoid_Trasgo_getMelee` (`mhobgoblinFight07/10/13/16/20`): no pueden existir como blueprint.
- `vr_btfe_*`, `vr_sp_*` siguen activos sin blueprint en `src/`.
- `ADE_Giant_Hill_get` declara CR 15 para cuatro gigantes cuyos blueprints son CR 15-18; `ADE_Elemental_Water` repite los `md_cyclonic*` de `ADE_Elemental_Cyclone`.
Antes de tocar una tabla, correr el validador y comparar contra esta lista.

## Vida promedio con NWNX (12/2026)
`rs_vida_inc.nss` (`RS_vida_ajustarAPromedio`): si `RDO_nwnxCreature()` (NWNX Creature cargado), baja la vida por nivel con `NWNX_Creature_SetMaxHitPointsByLevel` (via `RDO_vidaCambiar`) sin tocar Constitucion/Fortaleza; a los 0.3 s recalcula y, si NWNX no hizo efecto o quedo sobrante, sigue el metodo anterior (CON en la piel + Fortaleza). Variables de criatura: `RSvidaNx`, `RSvidaDan`. Excluir: `Boss`=1.

### Puertas trabadas al volver (`rdo_puerta_inc`)
`RS_onPcEntersArea` destraba la puerta por la que se llego (la que apunta al area anterior), para no quedar encerrado. Solo en areas cuyo OnEnter pasa por `RS_onPcEntersArea` (`def_area_onenter`, `entrada`).

## Criaturas que caminan (`rs_vagar_inc`, 12/2026)
Cada encuentro del RandomSpawn camina junto hacia puntos al azar (tramos de 14 s y descansos de 12 a 30 s, hasta 20 m de donde aparecio) y los humanoides hacen gestos al descansar. `RS_marcarCriatura` numera el encuentro (`RSV_agrupar`, local `RSVg`) y `RS_onHeartbeat` lo mueve (`RSV_pulso`). **Regla del responsable: no se usa en ningun evento de mision** (`RSV_permitida` mira las marcas del area), salvo los bandidos comunes de la carta (`QSTmsjCarta`). Un evento de mision nuevo tiene que quedar cubierto ahi; una criatura con camino propio borra su `RSVg` (como `rs_patrulla`).

## TOO MANY INSTRUCTIONS en el spawn
- El spawn inicial se lanza con `DelayCommand(0.1, ...)` desde `rs_onenter` para que tenga su propio limite (524288, `terraform/servidor-nwn/settings.tml`) y no corte `def_area_onenter`.
- `RS_marcarCriatura` escribe en el log "RS: quedan N instrucciones" (area, sge, criatura, fae) cuando quedan menos de 150000.
- Los SGE con bucle de reintentos deben tener tope de intentos.
