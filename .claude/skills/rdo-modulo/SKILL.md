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

RandomWay (12/2026): las 4 entradas (Ornal, 2 en la cripta del cementerio de Benzor, Rio Benzor) comparten los 8 mapas `rwa_crypt_*` (`rw_pm_defpds`), asi que la suma de `RWInta` (largo, variable del iniciador en el `.git`) no debe pasar de 8: hoy 2 cada una. Solo 5 mapas sirven de final, por eso con las 4 a la vez todavia puede fallar alguna por azar.

Puertas al azar (12/2026, `rdo_puertas`, desde `def_area_onenter`): 1d100 % de puertas cerradas, el resto abiertas; se sortea al cargar el mapa y otra vez cuando se borra el spawn (`RS_Area_clean`) o hay recorrido nuevo de RandomWay. Solo en mapas con CR (variable de area `Cr` > 0) y 3+ puertas sorteables; variable de area `RDOpuertasDado` (N = 1dN, -1 = nunca). No toca pasos (la puerta para volver), plot, con llave ni areas con camino de mision abierto. El estado sorteado queda en cada puerta (`RDOpuertaEstado`: 1 abierta, 2 cerrada, 3 trabada) y `RUTA_cerrar` (autocierres `sc_closedoor`/`sc_autolockdoor`) lo respeta hasta el proximo sorteo; un autocierre nuevo debe usar `RUTA_cerrar`.

Como se conectan: el **SGE** de una zona elige una tabla de `rs_ade` y llama a un generador de `rs_sgetools`; cada criatura queda marcada con su **FAE**;
al morir, el **SPC** reparte XP segun ese FAE, el CR y el nivel del party; **QST** reutiliza el RS (area `QSTsolo`, CR efectivo) y paga XP por su cuenta;
**IPS** aporta nivel/CR de items al RS (`ips_basic_inc`) y las maldiciones se acoplan al SPC.

PRC8 (2DA, TLK, haks y numeracion nueva de dotes/conjuros): `references/prc8.md`. Al comprobar compilacion, compilar solo lo tocado.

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
7. **Ventanas NUI: usar todo el ancho del recuadro** (pedido repetido del responsable). Antes de escribir o tocar una ventana, seguir "Ventanas NUI" en `references/convenciones.md` y repasarlo al terminar.
7. **Mantene este skill al dia**: cada vez que aportes o cambies algo en un sistema (funciones, variables, tablas, scripts nuevos, infraestructura), actualiza en el mismo PR la referencia del sistema (`references/*.md`), esta guia y, si cambian firmas, el indice (`rdo.py indice`). Asi la proxima sesion no tiene que releer el codigo.
8. **NWNX** (servidor `nwnxee/unified`, solo plugin Creature): `src/rdo_nwnx_inc.nss` (`RDO_nwnxCreature()`, `RDO_vidaCambiar`) con respaldo si no carga. **NWNX con FEX-Emu** (qemu crasheaba con `QEMU internal SIGSEGV` al arrancar NWNX; box64 colgaba la prueba): `instalar.sh` descarga FEX estatico (PeronGH/FEX-static) y lo registra en binfmt (prueba con un contenedor amd64 con limite de tiempo; si falla vuelve a qemu); `compose.yml` pone `NWNX_CREATURE_SKIP: "n"`. Interruptor en el modulo: `RDO_NWNX_ACTIVO` (`rdo_nwnx_inc.nss`); apagarlo si NWNX se desactiva en el servidor; ver `references/qst.md` y `rs-sge.md`.

## Baul personal y SQLite (12/2026)

- Baul personal: `kpb_ppis_inc` (+ `_start`, `_disturb`, `_cierre`). Guarda en cada cambio y al cerrar. El formato es una criatura `ppis_individual` en la campana `kpb_bank`: no cambiarlo, hay objetos de jugadores dentro.
- Las bases SQLite guardan el texto en Windows-1252 sin convertir: si se escribe desde fuera del juego, usar esa codificacion (no UTF-8).

Fama del gremio: solo lo ganado desde que cada miembro entra (`fama0`/`infamia0`). Las tablas `grm_*` ya existen en el servidor: toda columna nueva necesita `ALTER TABLE` en `GRM_tablas`.

Cuenta personal del banco: ventana `kpb_cuenta` (`kpb_nui_inc`, la abre el dialogo `kpb_banker` con `kpb_nui_abrir`, clics desde `qst_nui`). Tributo en `kpb_trib_inc`: nada hasta el umbral (personal 50.000, gremio 1.000.000), 3% a 50% entre el umbral y el doble, 50% arriba. `kpb_predep*`/`kpb_depositar` ya no se usan.

## Arma perdida en combate (12/2026)

`mod_onunacquire` (`devolverArmaPerdida`): si un PJ en combate pierde un arma (baseitems `WeaponType`) y queda en el suelo (desarme), a los 0,2 s se copia de vuelta al inventario y se destruye la del suelo. Borra la marca `pj` antes de copiar; `RDOdevArma` calla el aviso "toma un/a" de `cib_frente`; `RDOdevReciente` (3 s) evita bucles con sistemas que tiran items (`Item_tirar`). Tambien vuelve un arma tirada a proposito en combate. Sin probar en el juego.

## Scripts y haks (12/2026)

- **Todo script va en `src/`, ninguno en un hak** (un hak pisa al modulo). No agregar haks de scripts al `module.ifo` (`prc8_scripts`, `prc8_spells`, `prc8_include`, etc.).
- Los de los haks viejos ya estan copiados a `src/`; los que no compilan contra los includes del modulo estan en `Tools/compile_ignore.txt` y usan el `.ncs` original.
- (12/2026) `rdo_robes_fix.hak` (generado, no esta en el repo): copias de las tunicas para los fenotipos de caballo (3, 5), vuelo (13, 14) y estilos (15-21, 30-33) con su supermodelo. Regenerar con `Tools/prc8/crear_robes.py` si se agregan tunicas. Tiene que estar en el server antes de desplegar el modulo.
- Pendiente: `rdo_top_v1e`, `acpv40` y `cep2_add_sb_v1` todavia traen scripts. Seis difieren del modulo y hoy manda el hak: `acp_chkdm`, `acp_s3_diffstyle`, `colors_inc`, `zep_cr_nocheat`, `zep_cr_stop_abrt`, `zep_inc_craft`. Sin revisar: `cep2_core0`, `rdo_visup_1`, `wsf10`.

## Que NO hace este skill

No ejecuta el juego ni compila (eso lo hace el CI). Las calculadoras `fae` y `sobrenivel` replican el codigo NWScript a la fecha del indice: si cambian las constantes,
actualiza `scripts/rdo.py` (constantes `K1`, `K2`, `COEF`, `REF`, `EXP`). La cadena completa del XP final (`SisPremioCombate_darExperienciaAMiembros`) **no esta trazada**:
leela con `rdo.py leer` antes de afirmar cuanta XP da un encuentro.

## Uso por API

`api/agente_rdo.py` expone estas herramientas a un modelo de Claude con tool use y cachea este skill como prompt de sistema (ver `api/README.md`).
9. **Infra** (`terraform/servidor-nwn/`): nginx solo sirve rutas NWSync (`nginx/default.conf`); lo demas se corta (444), se anota en `nginx-logs/bloqueados.log` y fail2ban (instalado por `instalar.sh`) banea la IP en la cadena DOCKER-USER (3 intentos/10 min = baneo permanente; se quita a mano).
10. **Git antes de pushear**: siempre `git fetch` + `git pull` (traer `main` y la rama), actualizar la descripcion del PR abierto con lo que se agrega (`gh api -X PATCH repos/<repo>/pulls/<n> -F body=@archivo`) y mirar si el PR sigue abierto (`gh api repos/<repo>/pulls/<n> --jq '{state,merged}'`) antes de cada push. Si el PR ya se mergeo o cerro y no hay otro abierto, abrir un PR nuevo (nunca push directo a `main`); si hay uno abierto, seguir en ese.
11. **Percepcion de ocultos** (`pct_obj_inc.nss`, `PerceptionSys_playerHandler` desde el latido): para criaturas invisibles/en oscuridad magica/en sigilo hace spot vs hide (mensaje "Notas una imagen") y, si no ve, listen vs move silently ("Escuchas algo"). Distancia maxima 20 m (60 pies; en NWN 1 m = 3 pies), con la relacion exitos/fallas multiplicada por (6/distancia)^2. Cada punto de medida de skill multiplica 1.21 la relacion exitos/fallas (`SkillSys_opositesCheckSuccessesPerFailsEsperance`). Invisibilidad normal y mejorada = bono 40 al hide para quien no ve invisible; oscuridad sin ultravision = solo se oye (sin tirada de spot). Con NWNX Reveal (`rdo_reveal_inc.nss`, `RDO_revelar`, interruptor `RDO_REVEAL_ACTIVO`, env `NWNX_REVEAL_SKIP: "n"`) la criatura en sigilo tambien se muestra de verdad: vista = SEEN, oido = HEARD (con sigilo; desde 12/2026 el HEARD tambien se pide con invisibilidad/oscuridad, a prueba: si el plugin no lo respeta, quitarlo). (12/2026) El listen se tira si se mueve **o** pelea/ataca/lanza conjuros; al oir, el detector ve un destello en ese punto (`NWNX_Player_ShowVisualEffect`, `VFX_COM_HIT_DIVINE`, solo el). La tirada es propia: cada 6 s desde el latido, y cada 3 s para el detector en modo Detectar o con la dote Sentidos agudos (`FEAT_KEEN_SENSE`, sin activar nada) (pasada intermedia `PerceptionSys_revisar(TRUE)`). Solo entre PJ de distinta party (las criaturas no llaman a la rutina).

### Oro tirado por jugadores (12/2026)
La interfaz del juego al tirar oro al suelo o a un contenedor dispara `REMOVE_GOLD_BEFORE` (igual que tiendas, racionador y el descarte de `CIB_onAcquire`: no se puede distinguir por el evento; `INPUT_DROP_ITEM` no se dispara con oro) y crea un objeto `Gold Piece` (`BASE_ITEM_GOLD`). `rdo_ev_oro` + `rdo_oro_inc` anotan los `Gold Piece` cercanos, esperan 0,3 s y reemplazan el nuevo (o la pila que crecio) por una bolsa `CIB_Oro_Estado_POSEIDO` a nombre del que tiro; si no aparece (compra, etc.) no hacen nada. Lineas de log `ORO-TIRADO`. La sonda temporal (`rdo_ev_sonda`, lineas `ORO-SONDA`/`ORO-EV`) ya se quito. **Baúles del banco** (`ppis_invis_store`, personal y de gremio): no admiten oro; `RDO_oroDevolverDelBaul` lo devuelve con un mensaje (desde sus `OnDisturbed` y, de respaldo, desde `RDO_oroResolver`).

**Intercambio entre jugadores:** `rdo_ev_trade` (BARTER_START/END_AFTER) anota el oro de cada PJ al empezar; si el trueque se completa, lo entregado llega al otro en una bolsa POSEIDO del dador (se absorbe al adquirirla y ajusta balanzas) y se retira el oro nativo que hubiera llegado. Lineas de log `ORO-TRUEQUE`. El trueque completado funciona en juego; al cancelar, el oro ofrecido caia al piso y ahora `RDO_tradeRecuperar` se lo devuelve (solo lo que encuentra en el piso y coincide con lo que falta).

### Nombres de jugadores con NWNX Rename (12/2026)
Plugin Rename activo (`NWNX_RENAME_SKIP: "n"`, `ON_MODULE_CHAR_LIST` y `ON_PLAYER_LIST` en true, `OVERWRITE_DISPLAY_NAME` false: `GetName` sigue dando el nombre real). Ojo: el plugin Tweaks quedo apagado (27/12/2026): `HIDE_CLASSES_ON_CHAR_LIST` escribe los nombres reales en la lista previa a entrar y anula `ON_MODULE_CHAR_LIST`; con `HIDE_PLAYERS_ON_CHAR_LIST` = 2 los PJ faltaron tambien en la tabla dentro del juego. El responsable prefiere que se vean las clases y no los nombres. Cada jugador ve a los demas como "Desconocido" en gris hasta ponerles nombre con `/nombre` (cursor -> ventana NUI). `rdo_nom_inc` (nucleo, base de campana `rdo_nombres`: `nom_jugador`, `nom_nombre`, `nom_disfraz`, `nom_vencido`), `rdo_nom_ui` (chat, cursor, NUI; `rdo_nom_tgt` es el OnPlayerTarget del modulo, `qst_nui` despacha la ventana), `rdo_nom_load` (arranque).
- Cada PJ lleva un override global "Desconocido" (al entrar, `RDO_nomEntrar` en `mod_onenter`); se ve a si mismo con su nombre. Por cada par observador/objeto se aplica el nombre que puso (`RDO_nomAplicar`; cache `RDOn_<uuid>` en el observador). Los PJ se identifican por `GetObjectUUID`.
- Disfraz: `RDO_nomDisfrazActivar/Quitar(PJ)` (las llama el "Kit de disfraz": `kit_disfraz.uti`, tag `kit_disfraz`, base item 74 (el de los `dogmas_*`) con ModelPart1 177 = el icono que muestra el toolset como `iit_midmisc_177` (con MISCMEDIUM 29 el mismo modelo 177 sale como un jamon: el numero de modelo depende del base item, no copies solo el nombre del icono) (LARGEBOX 66 es un contenedor: se abre como bolsa y no ejecuta el poder; MISCLARGE 34 con modelo 3 da una escoba), lo vende el trampero (`trampero.utm`); `mod_onactivate` ejecuta `rdo_disfraz`, que alterna ponerse/quitarse el disfraz). Si el objeto tiene disfraz y el observador no lo vencio, ve su apodo (atado al token del disfraz, se borra al terminar) o "Desconocido". Contratirada Spot (observador) vs Disfrazarse (`RDO_NOM_SKILL_DISFRAZ` = `SKILL_DISGUISE`), una vez por disfraz y observador, a 20 m, desde `RDO_nomPercibir` (llamada en `PerceptionSys_playerHandler`); si el observador gana, se guarda el nombre base (no el apodo).
- Polimorfismo y cambio de forma: los demas ven el nombre de la forma (`RDO_nomForma`: local `RDOformaPrc` = nombre de la plantilla que pone `prc_inc_shifting`, persistido en `nom_forma`; si no, tabla por apariencia del `EffectPolymorph`, agregar ahi las filas nuevas de `polymorph.2da`). Quien lo ve al transformarse (`RDOvio_<uuid>`) o tiene Vision Verdadera ve "Nombre (polimorfizado: Forma)" y puede usar /nombre. `rdo_ev_forma` (eventos NWNX `ON_(UN)POLYMORPH_AFTER` y `prc_inc_shifting`) llama a `RDO_nomFormaCambio`; el heartbeat refresca si se gana o pierde Vision Verdadera. Sin probar en el juego.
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
- Avisos del reparto de botin (`cib_frente`): `CIB_avisarEquipo` manda a cada miembro del party el nombre que ESE miembro ve del jugador (`CIB_nombreVisto`, sistema de nombres/"Desconocido"). No usar `FloatingTextStringOnCreature(..., TRUE)` con `GetName` de un jugador: difunde el nombre real. Solo les llega a los del party que están en la misma área que quien toma el objeto (y siempre al nombrado, p. ej. a quien le toca un ítem repartido).

## Examinar items vírgenes (reemplaza a la lupa) (12/2026)

`ips_examen_inc.nss` + `rdo_ev_exam` (suscrito en `rdo_ev_init` a `NWNX_ON_EXAMINE_OBJECT_BEFORE`). Si el item es de adepto IPS y el jugador no lo conoce: se cancela la ventana normal (`NWNX_Events_SkipEvent`), se estudia como la lupa (`IPS_Item_inspect`, DC 75 %) y el resultado se muestra en una ventana NUI sin scroll (`ips_examen`, eventos en `qst_nui`). Botones: **Cerrar** (despues ya no se puede ocultar), **Ocultar lo que sé** (solo si el estudio fue completo) e **Identificar (X oro)** (estudio parcial + tienda que identifica + item en el inventario; mismo precio que la lupa). Con estudio parcial el texto sugiere ir con un mercader. Items ya conocidos o que no son de adepto: ventana normal. La lupa (`IPS_Subject_onInspectItem`) sigue existiendo pero ya no hace falta. No existe evento de cierre de la ventana nativa de examinar; por eso se usa una ventana propia. Si se identifica una maldicion (Confusión, Hostilidad, Sed de sangre: indices 16, 17 y 22) la ventana la explica y el item se renombra `Nombre (Maldito: <tipos>)` (`IPS_examenMarcarMaldito`), porque no hay propiedad visible de maldicion; con estudio parcial solo figuran las maldiciones detectadas.

## Guardias: multa por arma desenvainada (12/2026)

- `dw_weaponcheck` (heartbeat de los guardias) ya no avisa 3 veces: llama a `GRD_heartbeat` de `guardia_inc.nss`. Un solo guardia por jugador toma el caso, se acerca y abre la ventana NUI `grd_ventana` (eventos en `GRD_onNui`, despachados desde `qst_nui`).
- Multa = 100 x (ofensas del ultimo mes en esa ciudad + 1). CD de las tiradas (Persuadir/Enganar/Intimidar) = 5 + 2 x ofensas del mes. Fallo <5: sigue la multa; 5 a 9 (o segundo fallo): ultimo aviso; >=10: atacan.
- Ofensas en la campaign DB `rdo_guardia`, tabla `guardia_ofensa(clave, ciudad, tipo 0=ofensa 1=perdon, ts)`; por jugador y ciudad (nombre del area antes de " - "). Se anota al resolver el caso. **Poda solo al consultar** (`GRD_contar`), nunca al anotar ni al arrancar.
- Fama >=5: boton "Pedir perdon" (tirada de Lore local del guardia vs Disfraz del jugador), 3 perdones/mes por ciudad; fama >=10: los guardias no molestan. Gracia de 60 s tras resolver en paz.
- **Huida** (arma desenvainada, modo 0): sin plazo de 15 s. El guardia corre hasta estar a `GRD_LLEGADA_DIST` (7 m) y solo entonces abre la ventana (`GRD_llegada` recalcula multa/CD/ofensas con `GRD_recalcular`). Si el jugador huye, `GRD_huida` anota **una ofensa mas cada 5 s** (`GRD_HUIDA_SEG`) y el guardia sigue corriendo; al tramo 6 (30 s, `GRD_HUIDA_MAX`) `GRD_atacar` (que anota la ultima). Con 0 ofensas previas: 0 s = multa 100/CD 5; 5 s = 200/7; 15 s = 400/11; 30 s = ataque (6 ofensas anotadas). Si el guardia ya no puede seguirlo (otra area, muerto) el caso termina con lo acumulado; si guarda el arma, "Gracias." sin mas. Al abrirse la ventana (`GRD_llegada`) el guardia se **transporta a 1,5 m delante del jugador** si estaba a mas de 3 m. El heartbeat no reinicia un caso por arma en marcha (`GRDhuidaHasta`). Si el jugador esta quieto (AFK, se movio menos de 1,5 m entre tramos) y el guardia no llega, no cuenta como huida: se abre la ventana igual (`GRDforzar`), y si no decide en 60 s va a la carcel; lo peor que le pasa a un AFK con el arma fuera es la carcel. **Guardia trabado** (no cambió de posición entre chequeos y no llegó): no es huida; se marca para ese jugador (`GRD_marcarTrabado`, lista `GRDtrab*` en el PJ, se borra al terminar su caso) y `GRD_guardiaCercano` manda al guardia más cercano a él (`GRD_relevar`); si no hay ninguno, se abre la ventana sin ofensa. Jugador quieto: tampoco es huida. Desde el latido, otro guardia solo releva si está 1 m o más cerca. Un guardia que busca a otro jugador (`GRDpersigue`) no se toma. El de puesto (no camina) a 7 m o menos abre sin moverse.
- **Demora en decidir**: con la ventana abierta mas de `GRD_DECIDIR_SEG` (60 s) sin elegir, `GRD_decisionTarde` cierra la ventana, el guardia dice "Se acabo mi paciencia", se anota la ofensa (modo 0) y va a la carcel (`grd_carcel`, o `grd_carcinf` en infamia; en la oferta del cuerpo equivale a quedarselo).
- Sin dinero: carcel de 3 min (`grd_carcel` -> `Muerte_encarcelarPorMulta`, local `RDOcondenaMin` leido en `Muerte_onPjEntersJailsArea`), sin quitar XP transitoria. Resistirse/cerrar la ventana (2a vez): todos los guardias del area son enemigos temporales 120 s.

## Infamia (12/2026)

- `infamia_inc.nss` (sin dependencias; lo incluyen `qst_inc`, `muerte_inc`, `muerte_goodslost`, `guardia_inc`): puntos en la campaign DB `rdo_guardia`, tabla `infamia(clave, puntos)` (cache en el PJ: `INFpts`). Niveles con la misma tabla que la fama (2 desde 1.000, 3 desde 3.000...). `INF_get/INF_sumar/INF_restar/INF_bajarNivel/INF_nivel`.
- Matar a otro jugador (`ExecDeathActions`) suma 1000-1500 y, en `Muerte_perdidaDeBienes`, tambien el oro de la bolsa que suelta el cuerpo. Si la victima ya es "buscada" (infamia nivel >= 3) no suma nada (marca `INFok` en la victima). Ganar fama (`QST_sumarFama`) resta infamia punto por punto.
- (12/2026) **Accidentes**: toda muerte que da infamia pasa por `INF_sumarMuerte` (espera 1,5 s). Si hubo un conjuro hostil de area del PJ en los ultimos 30 s (`INF_anotarConjuro`, desde `rdo_spellhook`) y junto a la victima hay enemigos que el mato o hirio, cuenta el 20 %. Pendiente para el futuro sistema de criminalidad: a esa interaccion no ponerle pena directa.
- Infamia por ciudad (`benz`, `bro`, `tob`; `INF_ciudadDeGuardia`): filas `clave|#ciudad` (la fila vieja sin sufijo vale para las tres hasta que cambie). General: `INF_sumar` (matar jugadores, las tres). Una ciudad: `INF_sumarCiudad`. `INF_get(pc)` sin ciudad = la mayor. La condena baja la de la ciudad de la cárcel.
- Atacar a un guardia (`grd_agresion`) anota un incidente en la ciudad del área al empezar la pelea (no por golpe; la ventana de 2 min se renueva con cada golpe). Matarlo da además infamia en su ciudad.
- (12/2026) Matar a cualquier NPC pacífico (`GRD_esCivil`: mercaderes, civiles, clérigos) también da infamia en la ciudad del área. Los mercaderes ya no son plot (decisión del responsable); el clérigo los revive (`rdo_clerigo`). Los clérigos fijos de los templos tampoco son inmortales ni plot (12/2026): si curaban a un enemigo de la facción, los guardias les pegaban sin fin y nunca se activaba el sistema. No marcar NPC de ciudad como inmortales; deben tener `x2_def_ondeath`. `RDO_calmar` borra el rencor de los pacíficos del área contra el clérigo visitante y contra cada revivido; el visitante no tiene IA de combate.
- Morir a manos de un guardia (`viajarALaCarcel`) ya no quita XP transitoria.
- Cárceles por ciudad (`Muerte_fijarCarcel` / `Muerte_celda`, según el nombre del guardia): Puño Silencioso y Tyr → prisión de Brosna (`bromercpuno001`); Torm → mazmorra de Tobaro (`tobarotemplocarc`); el resto → Benzor (waypoints `Carcel1-4`). Brosna y Tobaro usan coordenadas fijas y arrancan la condena desde `entrada.nss`.
- Guardias (`guardia_inc`, ventana `grd_ventana` con `GRDmodo`: 0 arma, 1 infamia, 2 cuerpo). Modo 1: con infamia >= 3 el guardia tira d20 + Saber local contra 20 - nivel (cada guardia tira como mucho una vez cada 5 minutos) y se acerca; opciones: entregarse (`grd_carcinf`: carcel de tantos minutos como el nivel; al salir baja un nivel, `Muerte_encarcelarPorInfamia` + campana `PVP/INFcarcel` en `Muerte_esperarEncarcelado`), o Persuadir/Enganar/Intimidar con CD 15 + nivel. Fallo no critico = ultima oportunidad de entregarse; fallo critico (10+), resistirse o cerrar dos veces = atacan y la pena es el doble (`INFdoble` 15 min; si lo matan los guardias `viajarALaCarcel` aplica 2 x nivel). No se anotan ofensas de multa en este modo.
- Modo 2: un jugador que carga el cuerpo (item `Cuerpo...`) de un buscado que esta en el fugue, a menos de 5 m de un guardia, recibe la oferta de entregarlo: el dueño revive en la carcel (resurreccion total) con el doble de la pena. Nadie cobra. Tambien se puede entregar si el dueño esta desconectado: el item guarda su clave (`INFclave`, puesta en `Muerte_asociarCadaverConPj`; en cuerpos viejos se busca por nombre en la tabla de infamia) y la pena queda en la tabla `infamia_pena` de `rdo_guardia`; `fugue.nss` la aplica 5 s despues de que entre al fugue (`Muerte_aplicarEntregaPendiente`) y revive en la carcel. Solo se rechaza si el dueño conectado ya no esta en el fugue o ya no es buscado.
- Cuerpo cargado y revivir (`muerte_dstrcuerp`, `MPdesde` en `fugue`): un jugador conectado que carga el cuerpo impide revivir solo los primeros 5 minutos desde la muerte; despues se puede revivir aunque lo tengan. Quien muere con cuerpos cargados los suelta (`soltarCuerposCargados`) y en el fugue no se puede tener cuerpos (`Muerte_destruirCuerposCargados`).
- La condena de carcel propia (`RDOcondenaMin`) no lleva el tope de 8 minutos de la condena clasica (tope de seguridad 240).
- Quitado el contador antiguo de carcel por PvP (+12/+6 minutos en `PVP/Carcel` y marca `PVP/Assasin` al matar jugadores): lo reemplaza la infamia. Siguen vivos el robo (`mod_onacquire`, +3) y quienes leen la marca `Assasin` (puertas del gremio, `mod_onunacquire`).

## Gremios de jugadores (12/2026)

- `grm_inc` (include) + `grm_load` (lo llama `QST_onModuleLoad`; crea el "Registrador de gremios" junto a los bancos de Benzor, Brosna y Tobaro con el blueprint `banker`), `grm_enter` (mod_onenter), `grm_conv` (dialogo del NPC), `grm_cmd` (`/guild`), `grm_tgt` (cursor, via `rdo_nom_tgt`). Ventanas `grm_*` despachadas en `qst_nui`.
- Base de campaña `rdo_gremio`: `grm`, `grm_miembro` (rango 1 = lider, fama/infamia cacheadas, balanza), `grm_rango` (hasta 5, bits `GRM_P_*`), `grm_objeto` (cofre, con `SqlBindObject`).
- El Registrador habla con el dialogo `grm_registro.dlg` (`grm_dlg_*`), que abre la ventana de fundar o la cuenta.
- En el cofre, devolver un objeto es copiar y destruir (`CIB_devolverAlGremio`), nunca `ActionGiveItem`; la base se escribe en el mismo evento.
- Nombres de integrantes: siempre `GRM_nombre(uuid, observador)` (el de /nombre) y `GRM_avisarDe`; nunca `GetName` de otro. Permiso `GRM_P_VENTANA` (32) para abrir /guild.
- Banco (oro) SOLO desde el Registrador (`GRM_cerca`). Objetos: "Cofre del gremio" junto al cofre personal (`ppis_start_store`) de cada banco (`grm_cofre_inc`: un contenedor por gremio a la vez, la base es espejo del contenido). Balanza CIB: guardar la baja y retirar la sube, contra el tope (`CIB_retirarDelGremio` en `cib_frente`, marca `GRMen`); el oro del banco del gremio igual. `/guild` administra miembros, rangos y tratamiento. Fundar cuesta `GRM_COSTO` (50.000). Lider inactivo `GRM_DIAS_LIDER` (30) dias: se reclama en el NPC. El permiso de ejercito existe pero no se usa todavia. `grm_miembro` acumula `oro_dep`/`oro_ret` (oro neto que entro a la cuenta / retirado) y `obj_dep`/`obj_ret` (valor en po de lo guardado y sacado de la boveda); se muestran en `/guild` y empiezan en 0. El tributo al depositar se confirma con el boton "Confirmar depósito" (`grm_conf`).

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

## Recuperacion de usos diarios de dotes (12/2026)
`inc_bat_dotes.nss` (sin probar en juego), hermano de `inc_bat_hechizos` pero con **un fondo por dote** que se llena en 36 min. `BatDotesRegistrar` (mod_onenter y descanso) recorre las dotes del personaje y anota en variables locales las que tienen usos diarios (maximo de `NWNX_Creature_GetFeatTotalUses`; sin NWNX sondea incrementando); ignora las de mas de 200 usos (infinitas) y **no devuelve usos ni avisa si el maximo guardado pasa de 50** (`BAT_DT_MAXIMO_DEVUELVE`), familiar, companero animal, sombra y conjuros epicos (`BatDtExcluida`). Ticks desde `heartbeat_inc`; reinicio en `mod_onrest`. Tirada: d20 + modificador mas alto contra 10 x (1 + recuperados/maximo); al fallar esa dote pierde un punto de fondo. Mensajes iguales para todas las clases. Henchmen sin tirada ni desgaste. **Maximos reales**: en muchas dotes PRC `feat.2da` trae un tope alto (10, 33, 50) y `FeatUsePerDay` pone los usos verdaderos, asi que NWNX devolvia un maximo inflado y los usos se acumulaban. `rdo_usos` (4 s despues de descansar o meditar) repite `FeatSpecialUsePerDay` y `BatDotesFijarMaximos` anota lo que queda como maximo (campana `RDO_USOS`); `BatDtAnotar` lo respeta al entrar, una dote sin maximo anotado toma lo que tenga (`BatDotesTomarBlancos`; se guarda maximo + 1, 0 = en blanco) y `BatDotesTopar` quita el excedente sobre lo anotado.

## Forja de objetos magicos (12/2026)
**Implementada** (12/2026, sin probar en juego): logica y ventana en `forja_inc.nss`; scripts del placeable `forja_dist` (OnInvDisturbed) y `forja_cierra` (OnClosed); los eventos NUI los despacha `qst_nui` (`FORJA_onNui`). Solo trabaja objetos del IPS **conocidos** y un objeto a la vez; las propiedades "onCreation" (clava superior con su clava, reduccion de peso) no estan en el tag: la forja las lee de las propiedades reales del objeto como descriptores "virtuales" (`FORJA_virtuales`) y las quita/agrega con `IPS_ItemProperty_BonusFeat_*` / `WeightReduction_*` (la clava superior cuenta 1 punto de calidad; la reduccion de peso tiene su propio costo). La fortificacion si esta en el tag. Valor de la forja = calidad base (nivel del tag menos costos, 0 si el tag esta topado en nivel 124) + costos decodificados de los descriptores (`FORJA_costoDescriptor`, las maldiciones suman). El nivel del objeto se reescribe en el tag con las maldiciones restando. El indice de armadura (CA base) sale de `parts_chest.2da`: `GetItemAppearance(item, ITEM_APPR_TYPE_ARMOR_MODEL, ITEM_APPR_ARMOR_MODEL_TORSO)` da la fila y la columna `ACBONUS` la CA base (`FORJA_indiceArmadura`; a verificar en juego). Fallos del encantamiento: igual que la extraccion (supuesto: 1-5 nada y la gema se conserva, 6-9 se pierde la gema, 10 o mas se pierden gema y objeto). **Diseño y colocacion:** en las tiendas de articulos para magos de Benzor (`area135`), Brosna (`bromage`) y Tobaro (`tobaromage001`) la chispa `plc_magicred` (la mas baja, Z 0.95) paso a ser **usable, con inventario, no estatica, plot**, con nombre "Forja de objetos magicos" y tag `ForjaObjetosMagicos`. Esas areas no tienen calderos; los calderos del modulo estan en otras zonas. Se editan los `.git` con `gff_rw.py` (reescribe el orden interno, contenido identico).
- **Extraccion (NUI al poner el objeto):** por propiedad, boton de tirada (muestra la CD) y boton de pagar. CD = 10 + valor de la forja / 620 x % de la propiedad, contra Fabricar armas (armas) o Fabricar armaduras (todo lo demas). El % es lo que pierde el objeto al quitar la propiedad. Pagar = valor del objeto x 4, exito seguro. En el valor de la forja las maldiciones **suman** (el objeto real conserva sus valores normales).
- **Resultado:** exito → objeto regenerado sin la propiedad + objeto extraido (efecto de ayuda). Fallo por 1-5: solo informacion. Por 6-9: se pierde esa propiedad. Por 10 o mas: desaparece el objeto (efecto de perdicion). Maldiciones tambien extraibles.
- **Objeto extraido:** nombre = propiedad + tipo de objeto (arma diminuta/pequeña/mediana/grande, **cuerpo a cuerpo** `W<tamaño>_` o **a distancia** `D<tamaño>_` (arcos, ballestas, honda y arrojadizas), sin mezclarse entre si; doble; guantes; armaduras de cuerpo: los cuatro grupos del generador del IPS, tunica/ropa CA 0, ligera 1-3, media 4-5, pesada 6-8; el resto por ranura). Solo vale para ese tipo. Unica excepcion: el bono de CA entre escudos y armas dobles, en ambos sentidos.
- **Regeneracion:** propiedad IPS nueva (solo amuleto, anillo y cinturon, max +3, no apila), tambien extraible y encantable; ver `references/ips.md` (seccion Regeneracion normal).
- **Dano elemental unico:** el generador del IPS saca a lo sumo un dano elemental por objeto; la forja lo replica (`FORJA_motivoRechazo`): un objeto con dano de un tipo elemental rechaza gemas de otro tipo elemental (el mismo tipo solo se mejora). El dano fisico no cuenta.
- **Precio de pago:** el boton Pagar (y el reembolso si falla la gema) cobra `FORJA_precio` = valor de la forja x `FORJA_RECARGO_TIENDA` (**4**, igual que el MarkUp **400** de las tiendas que generan objetos del IPS, es decir las de OnOpen `ammo|armorer|cueros|magos|music|ranged|sastre|weapons_onopen`, en `.utm` y en los `.git`; una tienda IPS nueva va con 400 y con MarkDown **200**, o sea paga al jugador el 200% del valor); la CD de la tirada usa el valor sin recargo. El valor de las gemas para el CIB no lleva recargo. Ninguna tienda (IPS o comun) puede tener MarkUp menor a **200**: las del IPS compran al 200% y vender por debajo permite revender con ganancia.
- **Limite de la etiqueta:** el nivel del IPS se guarda en 2 caracteres B62 (x31, `FORJA_NIVEL31_MAX` = 3843 = nivel 124 = 12.400 de oro); si el objeto resultante lo superara, el valor se recortaria. `FORJA_motivoLimite` rechaza el encantamiento (en la ventana sale el motivo "El objeto no puede aguantar tanto poder" y al intentar no se tira ni se cobra). Las propiedades no se pierden al ocultar/desocultar porque `IPS_Item_activate/pasivateChosenProperties` leen solo los descriptores de la etiqueta; lo que se recorta es el valor. Si algun dia se quiere mas, hay que redisenar el formato de la etiqueta (`IPS_ITEM_TAG_PROPERTIES_OFFSET` = 8).
- **Valor de las gemas (balanza de intercambio):** al extraer, la gema guarda en el local `FORJAvalor` el valor en oro de la propiedad (valor de la forja del objeto con ella menos sin ella) y lo dice en su descripcion. `cib_valueadapter` (`CIB_getItemApparentGoldValue` y `CIB_getItemGenuineGoldValue`) devuelve ese valor para esos items, porque el costo del blueprint es 1 y el CIB usaba `GetGoldPieceValue`. Gemas creadas antes de este cambio no tienen `FORJAvalor` y siguen valiendo 1.
- **Ventana:** 920x640; columna de nombre de gema de 330 px, boton Pagar de 190 px (el costo se leia cortado), columna de estado/CD de 220 px (los nombres largos como "Salvacion de fortaleza +2 (anillo)" se cortaban); cada cabecera va en dos lineas (tirada / pago) para que no se corte, y si el objeto no tiene nada extraible lo dice.
- **Textos de la ventana:** el boton se llama "Intentar" (no "Tirar"); las cabeceras dicen la habilidad (Fabricar armas o armaduras segun el tipo) y los rangos del PJ, y el mensaje del intento muestra d20 + rangos contra la CD. El cobro con "Pagar" no comprueba GetGold despues de `TakeGoldFromCreature` (puede mostrar el valor anterior, igual que en `guardia_inc`).
- **Extraccion sin gema:** si la gema no se puede crear (plantilla ausente), el objeto conserva la propiedad y, si se habia pagado, se devuelve el oro; la gema se crea ANTES de reescribir el objeto.
- **Posicion del placeable:** la forja esta en el borde de la olla del caldero, 1 m hacia la puerta (+Y, Y=20,96) respecto del centro del tileset (medido por el dueño del modulo: 1 m, no 1,5; con 1,5 m y 2 m quedaba sobre la piedra o suelta), para que el PJ llegue a tocarla; las otras chispas no se movieron. Si aun no llega, subir `Y` en los tres `.git` (`area135`, `bromage`, `tobaromage001`).
- **Sesion de la forja (un jugador a la vez):** el que deja el objeto es el dueño (`FORJAdueno` en la forja). Si con la ventana abierta otro jugador agrega algo, todo vuelve a su dueño de cada uno y se avisa que solo se trabaja un objeto a la vez; si alguien se lleva el objeto, se le quita y vuelve al dueño; si el dueño se aleja mas de 6 m (vigilante `FORJA_vigilar` cada segundo) se cierra la ventana y el objeto vuelve a su mochila. Los envios usan `FORJA_enviar` (copia y destruye, al instante). **Respaldo en SQLite** (base de campaña `rdo_forja`, tabla `forja_pendiente(clave, objeto)`, clave `CDKey|Nombre` como QST): el objeto se guarda con `ObjectToJson` al abrir la ventana y tras cada accion, y se borra cuando vuelve a la mochila o se destruye. Si el dueño se desconecta, `rdo_ev_salir` (evento NWNX `NWNX_ON_CLIENT_DISCONNECT_BEFORE`, suscrito en `rdo_ev_init`) respalda el objeto y rompe el de la forja; si el servidor se cae, la fila queda. Cada vez que el objeto vuelve a la mochila (`FORJA_exportarYBorrar`) se llama `ExportSingleCharacter` y el respaldo se borra 3 s despues, para que una caida justo despues no pierda el objeto. Al entrar al mundo `mod_onenter` ejecuta `forja_entra` (6 s) y `FORJA_recuperar` lo recrea en la mochila con `JsonToObject`.
- **Encantamiento (NUI al poner el objeto):** muestra los extraidos del tipo correcto del inventario; los no aplicables salen con el motivo (salvacion universal vs especificas, encantamiento vs ataque/daño fisico, propiedad repetida igual o menor, tipo que no corresponde, objeto lleno de 11). Mover el objeto o añadir otro cierra la ventana. Las condiciones de "primera propiedad" del generador no son restricciones del objeto final.
- **Costo de encantar:** agregar una propiedad cuesta en oro el **valor de la forja del objeto RESULTANTE** (ya con la propiedad añadida, maldiciones sumando), entero y no la diferencia, x 4. La tirada es CD = 10 + valor del objeto resultante / 620 (tope 12.400 = CD 30).
- **Curva de costos y propiedades nuevas** (criticos masivos, vorpal, resistencia a conjuros, municion elemental), exclusiones y CR minimos: ver `references/ips.md`, seccion Curva de costos.
- **Gemas (objetos extraidos):** 5 plantillas (resref de 16 caracteres como maximo, por eso `fgema_`) `fgema_ofensiva|defensiva|habilidad|magica|maldita` (rubi, zafiro, esmeralda, amatista, onice), BaseItem 77 (gema), pila 1, sin propiedades; ModelPart1 = numero de `iit_gem_NNN`: ofensiva 12 (rubi), defensiva 9 (zafiro), habilidad 13 (esmeralda), magica 4 (amatista), maldita 7 (alexandrita, la mas oscura); **numeros de memoria, no confirmados** (no hay lista en internet; revisar los iconos en el toolset). La forja pone nombre, tag y descripcion al crearlas. La NUI es grande, con scroll.
- **Combinacion:** descartada.

## Nombres en copias y cuerpos (12/2026)
- NWNX Rename solo cubre PJs. La copia al desloguear (`salida_crearCopiaPJ`) y el cadáver (`Muerte_asociarCadaverConPj`) usan `RDO_nomMarcar` + `RDO_nomCopiaNueva` (`rdo_nom_inc`): nombre por observador con `NWNX_Player_SetCreatureNameOverride` (plugin Player, `NWNX_PLAYER_SKIP: "n"` en compose; sin él se ven como "Desconocido"). `GetName` no cambia con el plugin.
- El item cuerpo se renombra según quien lo lleva (`RDO_nomCuerpoItem`, en `Muerte_onAcquire`). Al entrar y al poner un nombre se reaplica todo (`RDO_nomCopiasPara`). El disfraz es el que tenía al crearse la copia o al morir.

## PRC8 en el modulo (12/2026)

- `src/` trae los scripts de PRC8. `Tools/compile_ignore.txt` esta vacia: **todo tiene que compilar**; no agregues excepciones.
- Numeracion de clases, dotes, razas y conjuros: manda PRC8. Habilidades y objetos base: la nuestra.
- Nuestros y no se pisan al actualizar PRC: Time Stop, Fly, invocaciones, teleports con runas (`rdo_tp_inc`), manos de Bigby,
  muerte y resurrecciones, y lo anotado en la hoja de decisiones. `x2_inc_spellhook` es el de PRC8 mas magia muerta y clerigos.
- El compilador no acepta `0.5F` (usar `0.5f`). El CI compila todo archivo que mencione `void main(`, aunque este comentado.
- Los haks y TLK de PRC8 todavia NO estan actualizados: hasta entonces no probar en el servidor.
- Antes de cada push: `git fetch` y `git pull`, y mantener este skill y la descripcion del PR al dia.

## Manual del jugador (GitHub Pages, 12/2026)

- **Regla: al agregar, activar o modificar clases, conjuros, dotes, dominios o sus textos, hay que regenerar el manual en el mismo PR.**
- `docs/` es **generado**: no lo edites a mano. Lo arma `Tools/manual/generar.py` (clases, dotes, conjuros, dominios; HTML estatico).
- Regenerar cuando cambien los 2da o el TLK: `python3 -I Tools/manual/generar.py --2da <2da del hak> --2da <2da de PRC8> --2da <2da del juego base> --tlk rdo_prc8.tlk --dialog <dialog.tlk en español>`. El orden de los `--2da` es la prioridad; sin los del juego base quedan vacios ataque y salvaciones.
- Se publica con GitHub Pages (rama `main`, carpeta `/docs`); no pasa por el servidor del juego ni genera version del modulo.
- `conjuros.html` filtra y ordena por clase y nivel (`data-niv="clase:nivel"` en cada conjuro; logica en `buscar.js`, que escribe el generador).
- Las dotes que solo repiten lo mismo (por arma, escuela, habilidad...) salen como una sola entrada con sus opciones (`opciones` en `generar.py`: familia de 3+ con descripciones 80 % iguales); las que hacen cosas distintas quedan separadas. Es solo del manual: en el juego no cambian.
- `dotes.html` filtra por clase, tipo (`toolscategories`), como se obtiene (`data-cl="clase:a|e"`, `data-g`) y epicas (`data-ep`).

## Archimago: Maestria del contraconjuro (12/2026, sin probar en juego)

- Dote 27151 (`feat.2da`, `cls_feat_arch.2da`; la agrega el final de `Tools/prc8/mezcla.py`). Cuesta un espacio de nivel 7 (`rdo_arcana_inc`).
- `rdo_ev_contra` (`NWNX_ON_CAST_SPELL_AFTER`, suscrito en `rdo_ev_init`): el evento con `COUNTERING_SPELL` marca al mago y el de `SPELL_COUNTERED` devuelve el conjuro (hostil al que lo lanzo, si no al mago). Lineas de log `CONTRA`.
- Sale con `NWNX_Creature_DoItemCastSpell`: sin accion (no corta el modo contraconjuro) ni espacios, con conjuro, objetivo y nivel puestos por el motor. No usar `ExecuteScript` del script de impacto (pierde nivel y objetivo en los que no usan los wrappers de PRC).
- `prc_prespell` deja pasar ese lanzamiento (local `RDOcontraLibre`): sin eso el chequeo anti-abuso de contraconjuro del spellhook lo frena.
- Necesita el hak y el TLK nuevos en el servidor.

## Volar y Montar (12/2026, sin probar en juego)

- Volar (27133) esta en `cls_feat_*` de las 12 clases base con lista 3, nivel 99 y OnMenu 1: no se otorga por nivel, pero sin esa fila el radial no la muestra (27/12/2026: faltaba y por eso no aparecia). La da `Fly_otorgarDote` (`fly_inc`) al tener alas (`Fly_revisarAlas`, script `rdo_alas`, al entrar, subir de nivel, descansar y desplegar alas; ignora polimorfismo y Shifter; sin heartbeat) o al lanzar/recibir `sp_fly`, o conocer/memorizar el conjuro (`Fly_tieneConjuro`; tambien al perder un pergamino, por si lo copio al libro). Sin NWNX la dote se presta con `EffectBonusFeat` (efecto `RDOvolar`).
- Usar Volar no gasta accion: `rdo_ev_volar` (`NWNX_ON_USE_FEAT_BEFORE`) cancela el uso y corre `feat_fly` con locales `RDOvolar*`; la animacion es el unico costo.
- Montar (27134): nivel 1 en todas las clases base (final de `mezcla.py`). `rdo_migrar` la agrega a los PJ viejos y les quita Volar una vez si no tienen alas ni el conjuro Volar (conocido o memorizado).

## Imagen multiple (12/2026, sin probar en juego)

- Las imagenes NO son criaturas (pedido del responsable): cada una es un efecto visual (piedra ioun) con etiqueta `RDOimagen` sobre el lanzador (`rdo_img_inc`: `RDO_imgCrear/Contar/Borrar/Absorbe`). Se avisa cuantas quedan. Disipar, descansar o expirar las quita.
- Ataques: `rdo_img_atk` (NWNX Damage, `NWNX_DAMAGE_SKIP=n` en `compose.yml`) y `GetAttackRoll` de PRC (`RDO_imgAbsorbe`); los toques directos usan `RDO_toqueCuerpo` / `RDO_toqueDistancia`. Vision verdadera las ignora. Conjuros sin tirada de ataque no se desvian.

## Tamaño y velocidad (12/2026, sin probar en juego)

- Todo pasa por `RDO_tamAjustar` (`rdo_tam_inc`): lee los efectos (`PRC_SIZE_INCREASE`/`PRC_SIZE_DECREASE`/`RDO_TAM_SUBE`), pone el tamaño real (NWNX SetSize), la escala visual y el daño del arma. Lo disparan los eventos NWNX de efecto aplicado/quitado (`rdo_tam_ev`) y la entrada (`rdo_tam_ent`). Para un conjuro nuevo de tamaño alcanza con etiquetar su efecto.
- Velocidad (`prc_speed`, switch `PRC_PNP_RACIAL_SPEED`): raza y armadura son un multiplicador sobre 4.00 (correr). Razas de 20 pies (enano, gnomo, mediano) 0.875 = 3.50; media x0.925 (3.70), pesada x0.875 (3.50); gnomo y mediano suman ambos (media 3.24, pesada 3.06); enanos no se frenan con armadura. Con NWNX se aplica con `SetMovementRateFactorModifier` (sin efecto); sin NWNX, con el efecto. Montado no corre. El tamaño NO cambia la velocidad.
- El dado del arma no cambia solo: `RDO_tamArma` suma/resta la diferencia (efecto `RDO_TAM_ARMA`) y se recalcula al equipar/quitar (`mod_onequip`, `mod_onunequip`) y al disipar.
- Con tamaño real el motor aplica ataque y CA, por eso `EffectSizeChange` ya no los suma si hay NWNX.
- Psionicos y maniobras (Expansion, Compression, Giant's Stance) no se usan.

## Personajes rehechos y UUID (12/2026)

- Borrar y recrear un PJ cambia su `GetObjectUUID`. Todo dato persistente por UUID (gremio `grm_miembro`/`grm_objeto`, apodos `nom_nombre`) tiene que mudarse en `GRM_vincularRehecho` (`grm_inc`, lo llama `grm_enter`). Si agregas otra tabla por UUID, sumala ahi.

## Forja y dotes de fabricacion (12/2026)

- (12/2026) Un fallo sin perdidas (por 1-5) sube en 1 la CD de ese objeto para extraer y encantar: local `FORJAdif` en el objeto (`FORJA_resistirse`).
- Quitar una maldicion (`FORJA_extraer`) pide confirmacion (ventana `forja_confirma`) y rompe el objeto el 50% de las veces, antes de cobrar o tirar.
- Dotes de fabricacion que se ofrecen: solo Brew Potion, Scribe Scroll, Craft Wand y Craft Staff (las demas las quita `Tools/prc8/mezcla.py`; requiere hak `rdo_2da_prc8` nuevo).

## NPC que se acercan y vuelven (12/2026)

- Antes de mover un NPC de su puesto (dormir, llamado o reclamo de mision) usar `QST_guardarCasa`; para devolverlo, `QST_programarVuelta` (`qst_inc`). El puesto no se pisa hasta que llegue de vuelta.
- El manual omite lo que nadie elige: marcas de progresion del PRC (masterfeats 122/125) y dotes-conjuro (filas 10000-19499); ver `MARCAS` en `generar.py`.

## Guardias que buscan clerigo (12/2026, sin probar en el juego)

- `rdo_clerigo.nss`: desde `x2_def_ondeath` guarda el cuerpo del NPC caido en un area con guardias; un pedido por area (estados en locals del area, pasos de 3 s solo mientras dura). El guardia va a la transicion, desaparece 3 min y vuelve con el clerigo (`RDO_crearClerigo`: blueprint y nombre por ciudad), que revive a todos. Si en 10 minutos no hay guardia disponible, el clerigo aparece solo junto a los caidos.
- La ciudad del guardia sale del tag (`RDO_ciudadGuardia`) o del local `RDOciudad`: un guardia fijo nuevo con otro prefijo de tag hay que sumarlo ahi.
- Los revividos quedan con `RDOrevivido` y no vuelven a dar XP ni materiales (`nw_c2_default7`).
- No usar el conjuro Resurreccion del modulo (apunta a jugadores): gesto falso + `EffectResurrection`, curacion y efectos. El clerigo temporal es plot y sin premio. En interiores sin guardias (tiendas) el clerigo aparece a los 10 minutos.

## Casa de subastas (12/2026, sin probar en el juego)

`sub_inc.nss` (logica) + `sub_nui_inc.nss` (ventanas "sub_*", las despacha `qst_nui`), `sub_load` (lo ejecuta `mod_onmoduleload`: crea un "Tablon de subastas" junto a cada vendedor de trampas, por tag de NPC, sin tocar las areas) y `sub_usar` (OnUsed). Base de campaña `rdo_subasta`: `sub` (publicaciones, objeto en `obj`) y `sub_ent` (entregas).
- Mercado unico. Lo del vendedor (oro, objeto vencido o retirado) se cobra solo en la ciudad donde publico, con el impuesto de esa ciudad descontado al cobrar; lo del comprador, en cualquier tablon.
- Impuesto `SUB_COMISION` (5 %); `SUB_fijarComision(ciudad, %)` queda para quien gobierne la ciudad (sistema de guerras, pendiente).
- Ventanas NUI: todo elemento usa el ancho completo del recuadro (un elemento sin ancho queda en una columna angosta; `SUB_abrirVentana` le pone `fAncho - 30`), y las columnas de una lista deben dejar lugar a la barra de desplazamiento.
- La ventana de publicar ofrece 30 dias solo en compra directa (`SUB_opcionesDias`, con watch sobre "tipo").
- Solo se listan y publican objetos del IPS (tag `IPS0`) gemas de la forja (`FORJAvalor`), pociones, pergaminos, varitas y bastones magicos (sin las `dmfi*`) de la mochila (`SUB_esDelMercado`). Los del IPS tienen `StolenFlag` a proposito (`IPS_Item_create`): la subasta no debe mirar esa marca.
- Balanza CIB como un trueque: comprador +valor IPS -precio; vendedor -valor al vender y +neto al cobrar. No sube el tope. Se rechaza publicar, comprar o pujar si alguna balanza no lo admite, y comprar lo publicado por la misma cuenta.
- Duracion 1, 3 o 7 dias; los vencimientos se resuelven cuando alguien abre un tablon. Con pujas no se puede retirar.
- Posicion del tablon: `SUB_crearTablon(tag, ciudad, distancia al este del vendedor, giro)`; Brosna 1.4 y -90 (paralelo a los puestos), Benzor y Tobaro usan un punto fijo (`fX`,`fY`; `fGiro` = orientacion), elegido por el responsable y estimado desde capturas. El frente del placeable es facing+180.
- Las sondas `rata001` (tags `RS_sonda`, `QST_sonda`, `SUB_sonda`) son de faccion hostil: toda sonda nueva va tambien en la salvaguarda de `x2_def_spawn`, que la borra si sobrevive (si no, queda una rata hostil en la ciudad).
- Dueño = CD key + nombre (sobrevive a rehacer el personaje).

## Cargas sin accion (12/2026, sin probar en el juego)

`rdo_ev_carga` (`NWNX_ON_USE_FEAT_BEFORE`, como Volar): Carga (2823), Carga con embestida (3413), carga y golpe de escudo (3256/3257) y las cargas del radial 2898 no se "lanzan": el personaje corre al objetivo (hasta 40 m, con linea de vision, una por asalto) y al llegar se corre `DoCharge`/`DoShieldCharge` con `RDOcargaLlego` (distancia recorrida, sin moverse ni esperar); si interrumpe la carrera cae derribado 6 s. Luego sigue atacando. Sin NWNX queda el camino viejo (rango medio). Derribo, desarme, etc. siguen gastando la accion.

Maniobras sin accion (tambien `rdo_ev_carga`): derribar, desarmar, embestir, golpe de escudo (una por asalto, local `RDOmaniobra`; si esta lejos camina y resuelve al llegar) y arrollar (la velocidad lleva tag `RDOarrollar`; `_RDOVigilarArrollar` derriba si el jugador abandona la carrera). La presa gasta accion a proposito. `SUBFEAT_ID` de los radiales sin verificar en juego (log `MANIOBRA radial`).

Limites de subastas: 10 publicaciones por jugador (CD key); 1, 3 o 7 dias, y 30 solo en compra directa.

Publicar: la ventana `sub_inv` muestra solo lo del IPS y las gemas; un objeto sin marca CIB (estado 0) cuenta como propio. Log `SUBASTA inventario`.

## Limites de inventario (`invred_inc.nss`, 12/2026, sin probar en el juego)

No hay contadores guardados: `InvRed_contar` recorre mochila (con contenedores) y ranuras 0..13 cada vez que se adquiere o equipa algo, y cuenta cada objeto una vez. Los contadores anteriores (sumar/restar en cada evento, con reglas distintas) contaban doble. Grupo de cada tipo base en `InvRed_grupo`, maximos `InvRed_MAXIMO_*`, cuanto suma cada objeto en `InvRed_cantidad` (municion y arrojadizas: solo magicas, por unidades; pociones: por unidades; resto: 1). Lo que se manda tirar lleva `InvRed_tirado` unos segundos para no contarlo.

Balanza (12/2026): la ventana de un objeto ajeno muestra "X% -> Y%" y apaga Comprar/Pujar si pasaria del 100% (`SUB_previaCompra`, se recalcula al escribir la puja); `SUB_balanza` avisa el porcentaje al PJ conectado.

## Ubicacion persistente del PJ (12/2026, sin probar en juego)

- `rdo_lugar_inc.nss`: tabla `lugar` de la base de campana `rdo_lugar` (clave CD key + nombre; area por resref y tag). `RDO_lugarPulso` (heartbeat del PJ) guarda cada 30 s si se movio y cada 6 s en el ultimo minuto antes de un reinicio; `mod_onleave` guarda al salir; `Entradas_volver` (gatein) lo devuelve. Un lugar no valido nunca pisa al anterior. La base vieja `Lugares` se sigue escribiendo al salir y se usa de respaldo.
- No buscar areas con `GetObjectByTag`: hay criaturas y puertas con el tag de un area; usar `RDO_lugarArea`. Las variables del PJ viajan en el `.bic`: una `location` u `object` guardada ahi no sirve despues de un reinicio.

## Terreno y rastreo (12/2026, sin probar en juego)

- `rdo_terreno_inc.nss`: terreno de las 869 areas (`RDO_terreno(area)`) y su dificultad (`RDO_terrenoCd`). Area nueva: agregarla a una lista o ponerle la variable de texto `RDOterreno`.
- `rdo_huella_inc.nss`: cada PJ deja un punto por pulso (240, tabla `huella` en la base en memoria del modulo). Buscar huellas (dote 27152, script `rdo_huellas`, o `/huellas`) muestra el rastro de otros jugadores solo a quien lo busca (NWNX Visibility) y una ventana (`HUE_ventana`) con los grupos de criaturas del area y los rastros de jugadores, con boton Seguir (`HUE_onNui` en `qst_nui`; `HUE_caminar`).
- Rastros de jugadores: nunca el propio; solo de quien no esta en el area, esta a `HUE_LEJOS` (90 m) o mas o va en sigilo; se muestra uno (`HUE_RASTROS`), el mas fresco que la tirada encuentre dentro de `HUE_RADIO`.
- Lluvia (`HUE_lluvia`, con `CLIllDesde`/`CLIllHasta` de `rdo_clima_inc`): bosque/pradera/colinas +4 antes, -4 lloviendo y 4 horas despues; costa/desierto +5, +3, -2; montana/ruinas/ciudad +2, +3, -4; pantano y bajo techo sin cambio; nieve suma +3 aparte.
- La dote esta en el hak y el tlk (`Tools/prc8/huellas.py`); sin ese hak funciona solo `/huellas`.
- `rdo_clima_inc.nss`: clima unico para todo el modulo (lluvia 3 % por hora del juego, 2d4 horas; 30 % tormenta). Tormenta: -4 a Avistar/Escuchar/Buscar y a ataques a distancia, y rayos en puntos al azar del mapa menos en ciudad (`CLI_tormenta`, `CLI_caenRayos`; los del conjuro van aparte en `sp_ctrlweather`). Lo cambian los conjuros de controlar el clima y el DM con `/clima`. Solo se actualizan las areas con jugadores: `CLI_alDia(area)` al entrar (`def_area_onenter`) y en el pulso del PJ. No usar `SetWeather` por area: se pisa en el proximo cambio.
- `rdo_prueba_inc.nss`: modo de prueba. Un DM habilita su clave de CD con `/prueba`; despues, con su personaje, `/prueba` lo prende o apaga (`PRB_activo(pc)`). Lo usan huellas y clima; usarlo en sistemas nuevos.
- `/plot` (con el modo encendido) pone o saca el flag plot al PJ (local `PRBplot`); se apaga al salir del modo y al volver a entrar.
- Compilacion local: **solo lo tocado**, nunca todo el modulo (eso es del CI). Si se cambia un include compartido, compilar algun script que de verdad lo incluya (un `.ok` de uno que no lo usa no prueba nada).
- `rdo_rehpide_inc.nss`: con el modo de prueba encendido, `/rehacer` abre la lista; se elige un PJ conectado y se le pide rehacerse; si acepta, usa `RDO_rehacerGuardar` (motivo 2, respaldo con prefijo `ped`). Eventos en `qst_nui`.
- `/quest <tipo> [sub]` (con el modo encendido) escribe `qst_debug` y `qst_debug_forzar`; `/quest` a secas, apagar `/prueba` o volver a entrar lo borran (`PRB_questApagar`).
- Habilitar una clave sin DM, en el servidor: `docker exec nwn-actualizador sh -c "sqlite3 /nwn/home/database/rdo_prueba.sqlite3 \"CREATE TABLE IF NOT EXISTS habilitados(cdkey TEXT PRIMARY KEY); INSERT OR IGNORE INTO habilitados VALUES('CLAVE');\" && chmod 666 /nwn/home/database/rdo_prueba.sqlite3"`. Quitar: `DELETE FROM habilitados WHERE cdkey='CLAVE'`.
- Tormenta de venganza (`nw_s0_stormveng` + heartbeat del area `nw_s0_stormvenc`): version propia por fases con concentracion, recuperada de `Land.mod` y pasada a funciones de PRC. **Al actualizar PRC no pisarla.**
- `/prueba` muestra tambien por que se le pide o no rehacerse al personaje (`RDO_habilDiagnostico`, que ademas va al log al entrar).

## IA de criaturas (12/2026, en prueba)
- Enemigos: IA de Jasperre (`j_ai_*`, `nw_c2_default*`; se llega por `x2_def_*`); mercenarios: `nw_ch_ac*`. Primer paso de un rearmado por etapas.
- `AI_INTELLIGENCE` sale de la Inteligencia de la criatura (`nw_c2_default9`). El miedo propio de Jasperre sigue apagado (`AI_FLAG_FLEEING_FEARLESS`).
- Diseño pendiente y relevamiento de conjuros de casters: `indice/ia.md`.
- Armas: `rdo_armas` (spawn, `nw_c2_default9`) guarda la local `RDOarma` (1 cuerpo a cuerpo, 2 distancia); `j_inc_generic_ai` la usa (inmovilizado y sin nadie a mano: dispara) y `rdo_trabado` lo hace reaccionar.
- Moral: `rdo_moral` (lo llama `nw_c2_default7`): contador, no tirada por baja; las bajas pesan entre la misma raza (grupos vecinos incluidos) y la del lider sobre todos; reglas en su cabecera. El que escapa muere por script (corre su OnDeath, sin botin: local `RDOescapo`).
- Principio del responsable: la IA nueva tiene que ser mas eficiente que la actual: pocos chequeos, bien espaciados y en el evento correcto (nada de latidos).
- Beholder grande (apariencia 401/402, DG 8+; 1/2027, sin probar en juego): `rdo_ia_beholder` (lo pone `rdo_ia_perfil`, que le saca `x2_ai_behold`). Para la IA es cuerpo a cuerpo sin aptitudes; los diez rayos de 3.5 son efectos por script (tag `RDOrayo`), 3 por lado; vuela hasta 12 m solo si desde alli puede tirar MAS rayos (a igualdad de rayos manda el valor; ese asalto no muerde). El ojo se decide una vez por asalto y es un estado (`RDOojo`): `BEH_revisar` cada 2 s anula a quien este en el cono segun `GetFacing` y suelta al que sale; con el ojo abierto muerde hacia donde apunta (el grupo puede girarlo). Sin nueva decision en 12 s se cierra. Las aptitudes de la ficha quedan para shifters.
- **Anular magia sin quitarla (reutilizable, p. ej. magia muerta, que hoy no lo hace):** `rdo_amagia_inc` (los resref admiten 16 caracteres), `RDO_antimagia(o, fDura)`; se renueva mientras dure y al dejar de llamarla vuelven efectos y objetos. Nuestros invocados usan dominio de cutscene (marca `RDOinvocado`, de `RDO_MejorarCriatura`): no se les saca el dominio, se esfuman (paralizados e invisibles) y vuelven; con RC se tira contra 13. Ojo: `nw_s0_dismissal` de PRC no los reconoce como invocados (el anterior a PRC, commit `896173e0~1`, echaba ademas elementales y ajenos con amo); pendiente.
- Decision del ojo (`BEH_base`/`BEH_antimagia`, criterio del responsable): un lanzador pesa mucho (vida, conjuros por asalto, objetos y potenciadores); al que pega en melee se le mide el danio que deja de hacer por asalto (`BEH_evita`) por lo que falta matar a los demas, y con otros blancos conviene defenderse de el mas que matarlo. Si queda uno solo (`BEH_remataMordiendo`), abre el ojo solo si es lanzador y la mordida (segun su CA sin magia) lo mata en 4 asaltos o menos, o si los rayos no le hacen nada; a un blindado, a rayos.
- Ojo central / antimagia: `ExecuteScript("rdo_cono", blanco)` (dura 2,6 s; se renueva) y `rdo_cono_fin`; apaga, no quita: cada efecto (con su enlace completo) queda en `CONO_esperar` y vuelve al salir con creador, conjuro, nivel de lanzador, tag y la duracion que le quede (el tiempo corre igual; `RDOconoGen`, que sube `fugue`, los descarta; si se desconecta mientras esta anulado se pierden). Saca efectos con conjuro o de control (no los de reglas del modulo ni la piel PRC), apaga objetos IPS (`IPS_Item_disableProperties`), fallo 100% con tag `RDOcono`. `rdo_cono_inc` (`RDO_bajoCono`) corta en `x2_inc_spellhook`, `spellsIsTarget`, `PRCDoResistSpell` y `MyResistSpell`. `IPS_Pj_onWorldEnter` y `fugue` reponen con `enableProperties` (borrar la marca `IPSid` sola pierde las propiedades fijas).
