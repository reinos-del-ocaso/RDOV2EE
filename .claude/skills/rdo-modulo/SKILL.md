---
name: rdo-modulo
description: Trabajar en el modulo Reinos del Ocaso (RDOV2EE, NWN:EE) sin cargar archivos enteros. Cubre RandomSpawn (rs_*, sge*, tablas rs_ade), Sistema Premio Combate/XP (spc_*), IPS (items) y misiones QST. Usalo al tocar spawns, CR, FAE, XP, items, quests o rs_ade.nss.
---

# Reinos del Ocaso - skill del modulo

Repositorio con ~16.000 archivos en `src/`. Los `.nss` pesan hasta 3.000 lineas; **no los leas enteros**. Este skill trae un indice, referencias por
sistema y una herramienta de solo lectura (`scripts/rdo.py`) para ubicar y leer solo lo necesario.

## Flujo de trabajo (en este orden)

1. **Orientate** con la referencia del sistema (abajo). Responde la mayoria de las preguntas de diseno sin abrir codigo.
2. **Ubica** con el indice: `indice/<sistema>.md` (firmas por archivo) o `rdo.py buscar <simbolo>`.
3. **Lee solo lo que hace falta**: `rdo.py leer <archivo> --funcion <nombre>` o `--desde N --hasta M` (UTF-8, tope 250 lineas).
4. **Mide el alcance** antes de cambiar algo compartido: `rdo.py incluye <archivo>` (quien lo incluye, directo y transitivo).
5. **Verifica** con las calculadoras y el validador (abajo). Si cambias firmas, regenera el indice: `rdo.py indice`.

## Sistemas

| sistema | archivos | referencia | indice |
|---|---|---|---|
| **RS** RandomSpawn: motor, DMC (varita DM), tablas de criaturas | `rs_*.nss` (77), `rs_ade.nss` | `references/rs-sge.md` | `indice/rs.md`, `indice/ade.md` |
| **SGE** scripts generadores de encuentros (uno por zona) | `sge*.nss` (189) | `references/rs-sge.md` | `indice/sge.md` |
| **SPC** premio de combate: XP, loot, cofres | `spc_*.nss`, `experience_inc.nss` | `references/spc-xp.md` | `indice/spc.md` |
| **IPS** propiedades de items, RPG/RTG | `ips_*.nss` (10) | `references/ips.md` | `indice/ips.md` |
| **QST** misiones de NPC | `qst_*.nss` (4) | `references/qst.md` | `indice/qst.md` |
| **Habilidades** (skills, renombres, Sujetar automatica, deshabilitadas, sinergias) | `rdo_const_skill`, `skills_*`, `reglasdelacasa`, `dmfi_execute` | `references/habilidades.md` | - |
| RW (RandomWay), muerte, mercenarios, mod_* | `rw_*`, `muerte*`, `mercenario*`... | - | `indice/rw.md`, `indice/otros.md` |

Como se conectan: el **SGE** de una zona elige una tabla de `rs_ade` y llama a un generador de `rs_sgetools`; cada criatura queda marcada con su **FAE**;
al morir, el **SPC** reparte XP segun ese FAE, el CR y el nivel del party; **QST** reutiliza el RS (area `QSTsolo`, CR efectivo) y paga XP por su cuenta;
**IPS** aporta nivel/CR de items al RS (`ips_basic_inc`) y las maldiciones se acoplan al SPC.

## Comandos (`python3 -I .claude/skills/rdo-modulo/scripts/rdo.py <cmd>`; todos aceptan `--json`)

| comando | para que |
|---|---|
| `sistema rs\|sge\|spc\|ips\|qst\|rw\|otros` | archivos del sistema con su descripcion |
| `buscar <texto> [--sistema S] [--solo-def] [--regex]` | definicion y usos de un simbolo |
| `leer <archivo> --funcion F` / `--desde N --hasta M` | codigo exacto, ya en UTF-8 |
| `incluye <archivo>` | impacto de cambiar un include |
| `ade-validar [--info] [--umbral 2]` | revisa `rs_ade.nss`: 40 caracteres por descriptor, resref <=16, orden de CR, blueprint existente, CR declarado vs blueprint |
| `utc <resref>` | CR real, HD, tag de un blueprint de criatura |
| `fae <crCriatura> <crEncuentro>` | FAE y cuantas criaturas llenan el encuentro; si pasa el filtro minimo (0.16) |
| `sobrenivel <nivelParty> <CR>` | factor de sobrenivel del premio de combate (solo ese factor) |
| `indice` | regenera `indice/` (hacerlo tras cambiar firmas o agregar archivos) |

## Reglas de oro

1. **Codificacion**: los `.nss` son Windows-1252 + CRLF. No los edites con herramientas UTF-8 ni los conviertas; ver `references/convenciones.md`. Leer: `rdo.py leer`.
2. Los `.ncs` de `src/` son compilados: no se editan. El CI (`modulo.yml`) compila todo en cada PR.
3. En `rs_ade.nss` cada descriptor mide **40 caracteres exactos** y las tablas no-Variado van **ordenadas por CR**; el CR que importa es el **declarado**, no el del blueprint.
4. La curva de poder del SGE (`SisPremioCombate_poderRelativoSujeto`) la usan RS, RandomWay, subrazas y perdida de items: no la cambies para ajustar solo la XP (para eso esta `SPC_*`).
5. Cambios a variables de area (`Cr`, factor de transito) deben deshacerse en todos los caminos (ver QST).
6. Los cambios se marcan `// (12/2026) razon`. Rama por tema y PR a `main`.
7. **Mantene este skill al dia**: cada vez que aportes o cambies algo en un sistema (funciones, variables, tablas, scripts nuevos, infraestructura), actualiza en el mismo PR la referencia del sistema (`references/*.md`), esta guia y, si cambian firmas, el indice (`rdo.py indice`). Asi la proxima sesion no tiene que releer el codigo.
8. **NWNX** (servidor `nwnxee/unified`, solo plugin Creature): `src/rdo_nwnx_inc.nss` (`RDO_nwnxCreature()`, `RDO_vidaCambiar`) con respaldo si no carga. **NWNX con FEX-Emu** (qemu crasheaba con `QEMU internal SIGSEGV` al arrancar NWNX; box64 colgaba la prueba): `instalar.sh` descarga FEX estatico (PeronGH/FEX-static) y lo registra en binfmt (prueba con un contenedor amd64 con limite de tiempo; si falla vuelve a qemu); `compose.yml` pone `NWNX_CREATURE_SKIP: "n"`. Interruptor en el modulo: `RDO_NWNX_ACTIVO` (`rdo_nwnx_inc.nss`); apagarlo si NWNX se desactiva en el servidor; ver `references/qst.md` y `rs-sge.md`.

## Que NO hace este skill

No ejecuta el juego ni compila (eso lo hace el CI). Las calculadoras `fae` y `sobrenivel` replican el codigo NWScript a la fecha del indice: si cambian las constantes,
actualiza `scripts/rdo.py` (constantes `K1`, `K2`, `COEF`, `REF`, `EXP`). La cadena completa del XP final (`SisPremioCombate_darExperienciaAMiembros`) **no esta trazada**:
leela con `rdo.py leer` antes de afirmar cuanta XP da un encuentro.

## Uso por API

`api/agente_rdo.py` expone estas herramientas a un modelo de Claude con tool use y cachea este skill como prompt de sistema (ver `api/README.md`).
9. **Infra** (`terraform/servidor-nwn/`): nginx solo sirve rutas NWSync (`nginx/default.conf`); lo demas se corta (444), se anota en `nginx-logs/bloqueados.log` y fail2ban (instalado por `instalar.sh`) banea la IP en la cadena DOCKER-USER (3 intentos/10 min = baneo permanente; se quita a mano).
10. **Git antes de pushear**: siempre `git fetch` + `git pull` (traer `main` y la rama) y mirar si el PR sigue abierto (`gh api repos/<repo>/pulls/<n> --jq '{state,merged}'`) antes de cada push. Si el PR ya se mergeo o cerro y no hay otro abierto, abrir un PR nuevo (nunca push directo a `main`); si hay uno abierto, seguir en ese.
11. **Percepcion de ocultos** (`pct_obj_inc.nss`, `PerceptionSys_playerHandler` desde el latido): para criaturas invisibles/en oscuridad magica/en sigilo hace spot vs hide (mensaje "Notas una imagen") y, si no ve, listen vs move silently ("Escuchas algo"). Distancia maxima 20 m (60 pies; en NWN 1 m = 3 pies), con la relacion exitos/fallas multiplicada por (6/distancia)^2. Cada punto de medida de skill multiplica 1.21 la relacion exitos/fallas (`SkillSys_opositesCheckSuccessesPerFailsEsperance`). Invisibilidad normal y mejorada = bono 40 al hide para quien no ve invisible; oscuridad sin ultravision = solo se oye (sin tirada de spot). Con NWNX Reveal (`rdo_reveal_inc.nss`, `RDO_revelar`, interruptor `RDO_REVEAL_ACTIVO`, env `NWNX_REVEAL_SKIP: "n"`) la criatura en sigilo tambien se muestra de verdad: vista = SEEN, oido = HEARD (con sigilo; desde 12/2026 el HEARD tambien se pide con invisibilidad/oscuridad, a prueba: si el plugin no lo respeta, quitarlo).

### Oro tirado por jugadores (12/2026)
La interfaz del juego al tirar oro al suelo o a un contenedor dispara `REMOVE_GOLD_BEFORE` (igual que tiendas, racionador y el descarte de `CIB_onAcquire`: no se puede distinguir por el evento; `INPUT_DROP_ITEM` no se dispara con oro) y crea un objeto `Gold Piece` (`BASE_ITEM_GOLD`). `rdo_ev_oro` + `rdo_oro_inc` anotan los `Gold Piece` cercanos, esperan 0,3 s y reemplazan el nuevo (o la pila que crecio) por una bolsa `CIB_Oro_Estado_POSEIDO` a nombre del que tiro; si no aparece (compra, etc.) no hacen nada. Lineas de log `ORO-TIRADO`. La sonda temporal (`rdo_ev_sonda`, lineas `ORO-SONDA`/`ORO-EV`) ya se quito.

### Nombres de jugadores con NWNX Rename (12/2026)
Plugin Rename activo (`NWNX_RENAME_SKIP: "n"`, `ON_MODULE_CHAR_LIST` y `ON_PLAYER_LIST` en true, `OVERWRITE_DISPLAY_NAME` false: `GetName` sigue dando el nombre real). Cada jugador ve a los demas como "Desconocido" en gris hasta ponerles nombre con `/nombre` (cursor -> ventana NUI). `rdo_nom_inc` (nucleo, base de campana `rdo_nombres`: `nom_jugador`, `nom_nombre`, `nom_disfraz`, `nom_vencido`), `rdo_nom_ui` (chat, cursor, NUI; `rdo_nom_tgt` es el OnPlayerTarget del modulo, `qst_nui` despacha la ventana), `rdo_nom_load` (arranque).
- Cada PJ lleva un override global "Desconocido" (al entrar, `RDO_nomEntrar` en `mod_onenter`); se ve a si mismo con su nombre. Por cada par observador/objeto se aplica el nombre que puso (`RDO_nomAplicar`; cache `RDOn_<uuid>` en el observador). Los PJ se identifican por `GetObjectUUID`.
- Disfraz: `RDO_nomDisfrazActivar/Quitar(PJ)` (las llama el "Kit de disfraz": `kit_disfraz.uti`, tag `kit_disfraz`, base item 74 (el de los `dogmas_*`) con ModelPart1 177 = el icono que muestra el toolset como `iit_midmisc_177` (con MISCMEDIUM 29 el mismo modelo 177 sale como un jamon: el numero de modelo depende del base item, no copies solo el nombre del icono) (LARGEBOX 66 es un contenedor: se abre como bolsa y no ejecuta el poder; MISCLARGE 34 con modelo 3 da una escoba), lo vende el trampero (`trampero.utm`); `mod_onactivate` ejecuta `rdo_disfraz`, que alterna ponerse/quitarse el disfraz). Si el objeto tiene disfraz y el observador no lo vencio, ve su apodo (atado al token del disfraz, se borra al terminar) o "Desconocido". Contratirada Spot (observador) vs Disfrazarse (`RDO_NOM_SKILL_DISFRAZ` = `SKILL_DISGUISE`), una vez por disfraz y observador, a 20 m, desde `RDO_nomPercibir` (llamada en `PerceptionSys_playerHandler`); si el observador gana, se guarda el nombre base (no el apodo).
- Aviso de `/nombre`: una vez por hora real como maximo por jugador, al ver a un Desconocido a 20 m.
- Limpieza: 90 dias sin conectarse borra sus nombres; un disfraz dura 30 dias. Interruptor `RDO_RENAME_ACTIVO` (poner en FALSE si se apaga el plugin).
- Limitacion: el plugin reemplaza el nombre del personaje en la lista de jugadores, no la oculta; la lista muestra "Desconocido (cuenta)". Sin probar en el juego.

### Conocimiento del terreno (mapas, 12/2026)
`PCT_conocimientoDelTerreno` (`pct_area_inc`, dentro de `PerceptionSys_onPjEnterArea`, sin tocar el mensaje de "percepcion de explorador"): al entrar a cualquier area, como mucho cada 10 min reales por jugador (variable local `PCTmapaProx`, hora real de SQLite), tira d20 + mejor rango entre Saber local, geografia y naturaleza (esta solo en areas exteriores) contra 5 + CR efectivo del area (CR 0 incluido). Si sale, se guarda en la tabla `mapa_conocido(clave, area)` de la base de campana `rdo_mapas` (clave = CD key publica + "|" + nombre del PJ, como `QST_clave`) y desde entonces `ExploreAreaForPlayer` se llama en silencio 2 s despues de cada entrada. No hay herramienta para olvidar mapas (se borra a mano con sqlite3). Sin probar en el juego.

### Dormir en la ciudad (12/2026)
`RDO_dormirInterrumpido` (`mod_onrest`): al intentar descansar (y estar lo bastante cansado) en un area de CR 0, el NPC mas cercano con linea de vision a menos de 30 m que pueda dar una mision (`QST_esNpcDador`: no enemigo, con dialogo, no asociado ni mercenario; aunque ya tenga una mision en curso; ademas no en combate) camina hasta el PJ y le dice que no es lugar para dormir; el descanso no empieza. Sin enfriamiento ni excepciones: cada intento se interrumpe otra vez (las posadas tienen cuartos, donde se rompe la linea de vision). Se evalua solo en el evento de descanso (ningun NPC vigila). Sin probar en el juego.

### Racionador de oro eliminado (12/2026)
Ya no se entrega (`mod_onenter`) ni se activa (`mod_onactivate`); se borraron `CIB_Oro_onActivate`, el dialogo `cib_oro_conversa` y sus scripts (`cib_oro_conv*`, `cib_oro_sum*`). Se perdieron sus dos usos secundarios (ver el % de balanza sobre uno mismo y el valor aparente de un item). Al entrar (`mod_onenter`) se destruye el que ya tengan los PJ sin migrar nada: la lista de mercenarios preferidos (`MSmp`) que `mercenario_inc` guardaba en el item ahora vive en el propio PJ (`persistentVariablesHolder = pj`) y solo importa para reconexiones, porque los mercenarios desaparecen al reiniciar. El blueprint `cib_oro_racionad.uti` se conserva solo por si aparece alguno suelto en el mundo.

### Tope de la balanza de intercambio (CIB, 12/2026)
`CIB_getDesbalanceMaximo(balance)` (`cib_registro`) = `max(CIB_TOPE_PISO = 3000, balance.adquirido)`; antes era `100*nivel^2`. `adquirido` es un contador de por vida (campo `_ga` en la base `CIBdb`, solo crece, tope 20M) del oro y valor de botin que el PJ obtuvo FUERA de un trueque (`CIB_registrarAdquiridoFueraDeTrueque(nombreReal, monto)`). Cuenta: bolsas de oro libres y repartidas (`CIB_Oro_adquirir`), oro de cofres (`spc_cofre_inc`) y de misiones (`qst_inc`, 3 pagos), items de botin LIBRES o RESERVADOS asignados a el (`CIB_adquirirItem`, no los comprados en tienda) y las ventas a comerciantes (`CIB_onUnaquire` con la marca de PJ `CIB_enTienda_VN` que ponen `Store_actualizarPrecioItemsArrivoCliente/PartidaCliente`; se cuenta `CIB_VENTA_PORCENTAJE` = 50 % del valor). Un item recibido por trueque lleva `CIB_deTrueque_VN` y al venderlo NO sube el tope (si no, se lavarian los trueques vendiendo). `CIB_getBalancePorcentual` y `CIB_examinarPosibilidadAdquirir` reciben ahora el balance, no el nivel. Sin probar en el juego.

### Oro pasivo de los comerciantes (12/2026)
`Store_ingresoPasivo` (`store_inc`, llamada desde `Store_actualizarPrecioItemsArrivoCliente`, o sea cada vez que un PJ abre una tienda adepta a Store; OBJECT_SELF es la tienda): desde la ultima apertura gana `Store_ORO_PASIVO_MAXIMO` (10.000) por dia real, hasta ese tope; con mas oro (porque le compraron cosas) no gana. La hora de la ultima apertura se guarda en la base de campana `StoreGoldT` con la misma clave que `StoreGold` (`Store_getGoldDatabaseId`); la primera vez que se abre cuenta como un dia entero (llega al tope). Solo avanza el tiempo ya pagado para no perder fracciones. Las tiendas con oro ilimitado (-1) no se tocan. Todas las tiendas del modulo (`.utm`) cierran con `store_def_onclos`, que guarda el oro (`Store_actualizePersistence`) en la base `database/` (volumen del servidor), asi que el oro y la hora sobreviven a los reinicios; lo que se pierde en un reinicio son los items generados, no el oro. `Store_initialize` se ejecuta en cada apertura porque nadie pone `Store_wasOpenedBefore_VN`.

## Radio de voz e idiomas (NWNX Chat) (12/2026)

`rdo_chat_inc.nss` (+ `rdo_idioma_inc`, `rdo_chat`, `rdo_chat_load`). Necesita `NWNX_CHAT_SKIP: "n"` en `compose.yml` (aplicar Terraform); `RDO_nwnxChat()` lo detecta.
- **Radio**: hablar 40 m, susurro 1 m, grito toda el area (`RCH_DIST_*`, fijados en `RCH_cargaModulo`, que ejecuta `mod_onmoduleload` via `rdo_chat_load`). Mas alla del limite se tira d20 + Escuchar contra CD 5 + metros de exceso (hablar) o 10 + 5 x metros (susurro), una vez por minuto por hablante/oyente/canal (tabla en memoria `rch_cache`); si pasa, `rdo_chat` (script de chat del plugin, corre una vez por mensaje con OBJECT_SELF = hablante) entrega el mensaje con `NWNX_Chat_SendMessage`. Los DM oyen todo en su area. Solo se usa el limite global del plugin (el limite por oyente tiene un bug que arrastra la distancia al siguiente oyente).
- **Idiomas**: `/elfico`, `/enano`... `/comun` en el chat (`RCH_comando` en `mod_onplayerchat`, el comando no se muestra). Con idioma activo (`RDOidioma` en el PJ, se borra al entrar) el mensaje sale en jerga (`RCH_aplicar`) y quien lo entiende y lo oye recibe `X dice en <idioma>: texto`. Ya no existe la voz `dmfi_voice` ni el `/dm [texto]` para jugadores: el item `hlslang_N` solo avisa el comando. Conoce el idioma quien tiene el item, `babelfish`, el idioma racial o de clase o el don del monje (`RCH_conoce`).
- Sin el plugin Chat no hay radio ni tiradas; la traduccion se reparte al hablar (`RCH_aplicar`).
- Mercenarios: `persistentVariablesHolder` ahora es el propio PJ; `mod_onenter` destruye el racionador de oro sin migrar `MSmp` (solo sirve entre reconexiones, los mercenarios no sobreviven a un reinicio).
- Avisos del reparto de botin (`cib_frente`): `CIB_avisarEquipo` manda a cada miembro del party el nombre que ESE miembro ve del jugador (`CIB_nombreVisto`, sistema de nombres/"Desconocido"). No usar `FloatingTextStringOnCreature(..., TRUE)` con `GetName` de un jugador: difunde el nombre real.

## Examinar items vírgenes (reemplaza a la lupa) (12/2026)

`ips_examen_inc.nss` + `rdo_ev_exam` (suscrito en `rdo_ev_init` a `NWNX_ON_EXAMINE_OBJECT_BEFORE`). Si el item es de adepto IPS y el jugador no lo conoce: se cancela la ventana normal (`NWNX_Events_SkipEvent`), se estudia como la lupa (`IPS_Item_inspect`, DC 75 %) y el resultado se muestra en una ventana NUI sin scroll (`ips_examen`, eventos en `qst_nui`). Botones: **Cerrar** (despues ya no se puede ocultar), **Ocultar lo que sé** (solo si el estudio fue completo) e **Identificar (X oro)** (estudio parcial + tienda que identifica + item en el inventario; mismo precio que la lupa). Con estudio parcial el texto sugiere ir con un mercader. Items ya conocidos o que no son de adepto: ventana normal. La lupa (`IPS_Subject_onInspectItem`) sigue existiendo pero ya no hace falta. No existe evento de cierre de la ventana nativa de examinar; por eso se usa una ventana propia. Si se identifica una maldicion (Confusión, Hostilidad, Sed de sangre: indices 16, 17 y 22) la ventana la explica y el item se renombra `Nombre (Maldito: <tipos>)` (`IPS_examenMarcarMaldito`), porque no hay propiedad visible de maldicion; con estudio parcial solo figuran las maldiciones detectadas.

## Guardias: multa por arma desenvainada (12/2026)

- `dw_weaponcheck` (heartbeat de los guardias) ya no avisa 3 veces: llama a `GRD_heartbeat` de `guardia_inc.nss`. Un solo guardia por jugador toma el caso, se acerca y abre la ventana NUI `grd_ventana` (eventos en `GRD_onNui`, despachados desde `qst_nui`).
- Multa = 100 x (ofensas del ultimo mes en esa ciudad + 1). CD de las tiradas (Persuadir/Enganar/Intimidar) = 5 + 2 x ofensas del mes. Fallo <5: sigue la multa; 5 a 9 (o segundo fallo): ultimo aviso; >=10: atacan.
- Ofensas en la campaign DB `rdo_guardia`, tabla `guardia_ofensa(clave, ciudad, tipo 0=ofensa 1=perdon, ts)`; por jugador y ciudad (nombre del area antes de " - "). Se anota al resolver el caso. **Poda solo al consultar** (`GRD_contar`), nunca al anotar ni al arrancar.
- Fama >=5: boton "Pedir perdon" (tirada de Lore local del guardia vs Disfraz del jugador), 3 perdones/mes por ciudad; fama >=10: los guardias no molestan. Gracia de 60 s tras resolver en paz.
- **Huida** (arma desenvainada, modo 0): sin plazo de 15 s. El guardia corre hasta estar a `GRD_LLEGADA_DIST` (7 m) y solo entonces abre la ventana (`GRD_llegada` recalcula multa/CD/ofensas con `GRD_recalcular`). Si el jugador huye, `GRD_huida` anota **una ofensa mas cada 5 s** (`GRD_HUIDA_SEG`) y el guardia sigue corriendo; al tramo 6 (30 s, `GRD_HUIDA_MAX`) `GRD_atacar` (que anota la ultima). Con 0 ofensas previas: 0 s = multa 100/CD 5; 5 s = 200/7; 15 s = 400/11; 30 s = ataque (6 ofensas anotadas). Si el guardia ya no puede seguirlo (otra area, muerto) el caso termina con lo acumulado; si guarda el arma, "Gracias." sin mas. Al abrirse la ventana (`GRD_llegada`) el guardia se **transporta a 1,5 m delante del jugador** si estaba a mas de 3 m. El heartbeat no reinicia un caso por arma en marcha (`GRDhuidaHasta`). Si el jugador esta quieto (AFK, se movio menos de 1,5 m entre tramos) y el guardia no llega, no cuenta como huida: se abre la ventana igual (`GRDforzar`), y si no decide en 60 s va a la carcel; lo peor que le pasa a un AFK con el arma fuera es la carcel.
- **Demora en decidir**: con la ventana abierta mas de `GRD_DECIDIR_SEG` (60 s) sin elegir, `GRD_decisionTarde` cierra la ventana, el guardia dice "Se acabo mi paciencia", se anota la ofensa (modo 0) y va a la carcel (`grd_carcel`, o `grd_carcinf` en infamia; en la oferta del cuerpo equivale a quedarselo).
- Sin dinero: carcel de 3 min (`grd_carcel` -> `Muerte_encarcelarPorMulta`, local `RDOcondenaMin` leido en `Muerte_onPjEntersJailsArea`), sin quitar XP transitoria. Resistirse/cerrar la ventana (2a vez): todos los guardias del area son enemigos temporales 120 s.

## Infamia (12/2026)

- `infamia_inc.nss` (sin dependencias; lo incluyen `qst_inc`, `muerte_inc`, `muerte_goodslost`, `guardia_inc`): puntos en la campaign DB `rdo_guardia`, tabla `infamia(clave, puntos)` (cache en el PJ: `INFpts`). Niveles con la misma tabla que la fama (2 desde 1.000, 3 desde 3.000...). `INF_get/INF_sumar/INF_restar/INF_bajarNivel/INF_nivel`.
- Matar a otro jugador (`ExecDeathActions`) suma 1000-1500 y, en `Muerte_perdidaDeBienes`, tambien el oro de la bolsa que suelta el cuerpo. Si la victima ya es "buscada" (infamia nivel >= 3) no suma nada (marca `INFok` en la victima). Ganar fama (`QST_sumarFama`) resta infamia punto por punto.
- Guardias (`guardia_inc`, ventana `grd_ventana` con `GRDmodo`: 0 arma, 1 infamia, 2 cuerpo). Modo 1: con infamia >= 3 el guardia tira d20 + Saber local contra 20 - nivel (cada guardia tira como mucho una vez cada 5 minutos) y se acerca; opciones: entregarse (`grd_carcinf`: carcel de tantos minutos como el nivel; al salir baja un nivel, `Muerte_encarcelarPorInfamia` + campana `PVP/INFcarcel` en `Muerte_esperarEncarcelado`), o Persuadir/Enganar/Intimidar con CD 15 + nivel. Fallo no critico = ultima oportunidad de entregarse; fallo critico (10+), resistirse o cerrar dos veces = atacan y la pena es el doble (`INFdoble` 15 min; si lo matan los guardias `viajarALaCarcel` aplica 2 x nivel). No se anotan ofensas de multa en este modo.
- Modo 2: un jugador que carga el cuerpo (item `Cuerpo...`) de un buscado que esta en el fugue, a menos de 5 m de un guardia, recibe la oferta de entregarlo: el dueño revive en la carcel (resurreccion total) con el doble de la pena. Nadie cobra. Tambien se puede entregar si el dueño esta desconectado: el item guarda su clave (`INFclave`, puesta en `Muerte_asociarCadaverConPj`; en cuerpos viejos se busca por nombre en la tabla de infamia) y la pena queda en la tabla `infamia_pena` de `rdo_guardia`; `fugue.nss` la aplica 5 s despues de que entre al fugue (`Muerte_aplicarEntregaPendiente`) y revive en la carcel. Solo se rechaza si el dueño conectado ya no esta en el fugue o ya no es buscado.
- Cuerpo cargado y revivir (`muerte_dstrcuerp`, `MPdesde` en `fugue`): un jugador conectado que carga el cuerpo impide revivir solo los primeros 5 minutos desde la muerte; despues se puede revivir aunque lo tengan. Quien muere con cuerpos cargados los suelta (`soltarCuerposCargados`) y en el fugue no se puede tener cuerpos (`Muerte_destruirCuerposCargados`).
- La condena de carcel propia (`RDOcondenaMin`) no lleva el tope de 8 minutos de la condena clasica (tope de seguridad 240).
- Quitado el contador antiguo de carcel por PvP (+12/+6 minutos en `PVP/Carcel` y marca `PVP/Assasin` al matar jugadores): lo reemplaza la infamia. Siguen vivos el robo (`mod_onacquire`, +3) y quienes leen la marca `Assasin` (puertas del gremio, `mod_onunacquire`).

## Orfebres (comerciante de nombres) y edicion de areas (12/2026)

- El "orfebre" es el comerciante que renombra items: criatura `namingmerchant_9` (tag `NamingMerchant`) + cofre `chestofnames` (tag `ChestofNames`, los scripts `nmr_*`/`namer_*` buscan el cofre mas cercano por tag). Las areas `orfebre001` (Benzor), `orfebre002` (Brosna), `orfebre003` (Tobaro) y `kkorfebre` (Karak Kadrim) comparten tileset; solo Benzor los tenia: se copiaron a las demas rotando posicion y orientacion segun el giro de cada area (Brosna -90 grados, Karak Kadrim 180, Tobaro igual).
- Para editar `.git`/`.are` desde Python: `scripts/gff_rw.py` (parse/write de GFF, ver su cabecera).
- Guardias, arma desenvainada (12/2026, ajuste): como antes, cada guardia avisa por su cuenta en sus latidos (~6 s): "Por favor, baje su arma." / "Dije que bajara su arma." / "¡NO LO REPETIRÉ!" (y camina hacia el jugador); contadores en el guardia (`LastOffender`, `OffenseCount`, `GRDavisoTs`, vigencia 20 s). Solo despues del "no lo repetire" actua UN guardia por jugador (`GRDcasoHasta`, reserva de 5 s: si en 5 s no abre la ventana, otro guardia puede tomarlo en su siguiente latido): el primero que llega al 4o latido abre la ventana; los demas esperan. Si guardas el arma, el guardia dice "Gracias.". Sin gracia antes de la ventana: la gracia de 60 s (nadie lo molesta) empieza al resolver un caso con la ventana. Con la ventana abierta (`GRDabierta`) ningun guardia interviene.
- Idiomas: quien habla en un idioma tambien recibe la traduccion ("Dices en <Idioma>: texto", en `RCH_repartir`), como los oyentes que lo conocen.
- Guardias: `Item_GetIsMeleeWeapon` no incluye guadana ni tridente; `GRD_armaDesenvainada` los agrega aparte. Al pagar la multa no se vuelve a leer `GetGold` tras `TakeGoldFromCreature` (puede mostrar el valor anterior).
- Guardias y NPC que interrumpen el descanso van corriendo: `QST_correrHacia` (qst_inc) quita deteccion/sigilo y usa `ActionForceMoveToObject`. Al resolver en paz un caso de arma, `GRD_resolverEnPaz` desequipa el arma. Texto de ultima advertencia: "paga o me vere obligado a cobrarlo por la fuerza".
- Las tiendas colocadas en un area (`.git`, `StoreList`) tienen su PROPIO inventario copiado: agregar un item al blueprint `.utm` no lo pone en las tiendas ya colocadas. Hay que agregarlo tambien en cada `.git` (struct de item completo, posiciones `Repos_PosX/Posy` libres de 2 en 2). El Kit de disfraz esta en los 7 trampero (`area072`, `benzormercad`, `benzorplainhunte`, `briaaventurero`, `bromerca`, `ornalalmacen`, `tobdistnorthgate`).
- Oro de comerciantes: `Store_abrir(oStore, oPC)` (store_inc) reemplaza a `OpenStore` en los dialogos de los comerciantes (`s_open*`, `v_sastre`, `s_herbopen`, `openstore001/2`, `tiendadm_open`): antes de mostrar la tienda lee el oro persistente (la primera vez), aplica el oro pasivo y lo guarda. Hacerlo solo en OnOpen mostraba el valor viejo (el oro que se cambia en OnOpen no refresca la ventana ya mostrada). Un dialogo nuevo de comerciante debe usar `Store_abrir`.
- Disfraz y misiones: el trato de los NPC de mision (nombre o "aventurero/a") sale de `QST_formaDeLlamar`: tirada de fama + Saber local del NPC contra 10, y con el Kit de disfraz puesto la dificultad suma Disfrazarse (ver `references/qst.md`, "Como te llaman los NPC de mision").

## Forja de objetos magicos (12/2026)
Diseño acordado (aun sin script; falta el blueprint del dueño). **Colocacion:** en las tiendas de articulos para magos de Benzor (`area135`), Brosna (`bromage`) y Tobaro (`tobaromage001`) la chispa `plc_magicred` (la mas baja, Z 0.95) paso a ser **usable, con inventario, no estatica, plot**, con nombre "Forja de objetos magicos" y tag `ForjaObjetosMagicos`. Esas areas no tienen calderos; los calderos del modulo estan en otras zonas. Se editan los `.git` con `gff_rw.py` (reescribe el orden interno, contenido identico).
- **Extraccion (NUI al poner el objeto):** por propiedad, boton de tirada (muestra la CD) y boton de pagar. CD = valor de la forja en miles x % de la propiedad + 10, contra Fabricar armas (armas) o Fabricar armaduras (todo lo demas). El % es lo que pierde el objeto al quitar la propiedad. Pagar = valor entero del objeto, exito seguro. En el valor de la forja las maldiciones **suman** (el objeto real conserva sus valores normales).
- **Resultado:** exito → objeto regenerado sin la propiedad + objeto extraido (efecto de ayuda). Fallo por 1-5: solo informacion. Por 6-9: se pierde esa propiedad. Por 10 o mas: desaparece el objeto (efecto de perdicion). Maldiciones tambien extraibles.
- **Objeto extraido:** nombre = propiedad + tipo de objeto (arma diminuta/pequeña/mediana/grande/doble/guantes; armadura por ranura). Solo vale para ese tipo. Unica excepcion: el bono de CA entre escudos y armas dobles, en ambos sentidos.
- **Encantamiento (NUI al poner el objeto):** muestra los extraidos del tipo correcto del inventario; los no aplicables salen con el motivo (salvacion universal vs especificas, encantamiento vs ataque/daño fisico, propiedad repetida igual o menor, tipo que no corresponde, objeto lleno de 11). Mover el objeto o añadir otro cierra la ventana. Las condiciones de "primera propiedad" del generador no son restricciones del objeto final.
- **Costo de encantar:** agregar una propiedad cuesta en oro el **valor de la forja del objeto RESULTANTE** (ya con la propiedad añadida, maldiciones sumando), entero y no la diferencia, igual que pagar una extraccion.
- **Gemas (objetos extraidos):** 5 plantillas `forja_gema_ofensiva|defensiva|habilidad|magica|maldita` (rubi, zafiro, esmeralda, amatista, onice), BaseItem 77 (gema), pila 1, sin propiedades; ModelPart1 = numero de `iit_gem_NNN`: ofensiva 12 (rubi), defensiva 9 (zafiro), habilidad 13 (esmeralda), magica 4 (amatista), maldita 7 (alexandrita, la mas oscura); **numeros de memoria, no confirmados** (no hay lista en internet; revisar los iconos en el toolset). La forja pone nombre, tag y descripcion al crearlas. La NUI es grande, con scroll.
- **Combinacion:** descartada.
