# PRC8: 2DA, TLK y haks (12/2026)

## Numeracion (la de PRC8 gana en clases, dotes, razas y conjuros)
- Dotes propias que chocaban (3646 y 5200-5350, salvo Carga 5322): viejo + 21800 (quedan en 27003-27150).
- Conjuros propios que chocaban (840, 3300-3335, 4072-4091): desde 19596.
- `iprp_feats` de PRC8 571-588 movidas a 20571+ (las filas 571-595 siguen siendo nuestros modificadores de CR).
- Habilidades: orden propio; las tablas de PRC8 se reindexan {0:34,27:36,28:27,30:37,32:28,37:29,7:43}.
- Tabla vieja -> nueva: `Tools/prc8/mapa.json`. Script de mezcla: `Tools/prc8/mezcla.py`.

## Reglas de la mezcla
- `rdo_migrar`: no mapear filas que solo coinciden por `label` (3143/3144 son radiales, no 28/19). La reparacion (`rdo_reparacion` en la base del PJ) quita las regaladas y baja a nivel 1 devolviendo la XP.
- Razas jugables: solo las 7 del juego base (`PlayerRace=1` en las filas 0-6 de racialtypes.2da); las de PRC8 quedan en la tabla pero no se ofrecen al crear.
- Competencias por arma (7901-7955): visibles salvo las exoticas propias (27003+). El modulo calcula el -4 en `competencias_inc` (ademas del de PRC en `prc_inc_wpnrest`): toda dote de competencia nueva va tambien en `Competencias_DotePorArma`.
- Exoticas propias: foco, critico, etc. deben alcanzarse solo con ellas. `mezcla.py` (al final) suma la propia a `OrReqFeat`; sin eso PRC8 pide ademas la exotica general (44) o la suya.
- PRC8 corrio filas de `visualeffects.2da` (751-800 -> 851-900 y otras; `ours` vs `out` por `label`). Scripts propios con numeros literales deben usar la fila nueva; `inc_vfx_const` es de PRC8 y no se toca.
- Celda nuestra si la habiamos cambiado respecto del PRC viejo; si no, la de PRC8.
- Dotes generales nuevas de PRC8: ocultas (`ALLCLASSESCANUSE=0`) salvo las de `activar.json`.
- TLK: parte de `rdo_v1`; se agregan textos de PRC8 traducidos con lo ya traducido o con el `dialog.tlk` EE en espanol; el resto queda en ingles.

## Haks y modulo
- Nuevos: `rdo_2da_prc8` (primero en la lista), `rdo_top_v1g`, `acpv40_rdo`, `cep2_add_sb_rdo` (copias sin scripts), `prc8_misc`, `prc8_textures`; TLK `rdo_prc8`.
- Los haks no llevan scripts: todo script vive en `src/`.
- Variables del modulo: `PRC_BARD_DISALLOW_NEWSPELLBOOK`, `PRC_SORC_DISALLOW_NEWSPELLBOOK`, `PRC_DISABLE_WOL_GAIN`.

## Comprobar compilacion
No compilar todo (unos 9 min): compilar solo lo tocado; si es un include de impacto desconocido, varios de sus usuarios (`rdo.py incluye`); en ultima instancia, esperar la GitHub Action.

## Componentes materiales
- No se piden objetos (switch `PRC_MATERIAL_COMPONENTS` apagado). El costo es en oro, en cada script, con `RDO_CobrarComponentes` (`rdo_coste_inc`).
- Al actualizar PRC, volver a poner el cobro en: clarity, deaward, freemove, mindblk (30), negprot, prspells (10), stoneskn (50), sp_livund (150), sp_undetectali (10), x0_s0_clight (400), magcvest (10 por punto), magcweap, grmagweap y resurrecciones.

## Conjuros propios que se conservan (invocaciones, resurrecciones, Time Stop, Fly, Bigby)
- Usan los chequeos del PRC: `PRCGetCasterLevel`, `PRCGetMetaMagicFeat`, `PRCGetSpellTargetObject/Location`.
- Dotes de invocacion (Augment Summoning, Beckon the Frozen): `rdo_invoc_inc`. Todo script nuevo de invocacion llama `RDO_MejorarCriatura` (CreateObject) o `RDO_ProgramarMejora` (EffectSummonCreature).
- Summon Elemental / Dimensional Reach ya suman via `PRCGetCasterLevel`.

## Switches en module.ifo
`PRC_POWER_ATTACK=-1` (sin radiales de Power Attack del PRC; queda el del juego base).

## Arreglos de dotes (12/2026)

- `race_skin.nss` de PRC8 ponia -50 en la piel a Provocar y Parar a todos; aca van en 0 (se usan). Al actualizar PRC, volver a anularlo.
- Saber son las filas 43-52 de skills.2da (Lore esta apagada): conjuros epicos, Relic Hunter y Master of Knowledge usan Saber.
- Improved Trip no se ofrece: vale Derribo mejorado (17). Mother Cyst y los conjuros necroticos estan apagados.
- El Asesino es espontaneo (`inc_newspellbook`). Disipar areas usa +11, y Spell Girding mira a quien lanzo el efecto (`inc_dispel`).

- Volar, saltar y trepar usan `RDO_PuedeVolar` (`rdo_aire_inc`). Expeditious Dodge y Xaniqos: bucle de 6 s en `rdo_esquiva`. Durable Form: `rdo_durable` desde mod_onrest.

- Maniobras (`prc_inc_combmove`): d20 + ataque contra `RDO_Sujetar` del defensor; el radial no incluye Trip ni Disarm de PRC8. `feat_charge` quedo sin uso.

- Sin dote PRC Options. Los conjuros epicos se manejan en el colocable `rdo_tomo_epico` (`rdo_tomo` abre `prc_switchesc`).

- Deformidades aberrantes: `RDO_nomDeformidades` (`rdo_nom_inc`), al acercarse, una vez al dia por observador; el disfraz no vencido las tapa.

- Nada sube Lore: usar `RDO_SaberEfecto` / `RDO_SaberBono` (`rdo_saber_inc`), incluido lo que se traiga de PRC8 en el futuro. Tampoco probar contra `SKILL_LORE` (tatuaje magico: 43). Identificar objetos, idiomas del chat, archivista y tiradas usan el mejor Saber (`RDO_SaberMejor` / `RDO_SaberRango` en `rdo_sabmax_inc`); Karsus pide Arcano (43), Geryon e Ipos Planos (52), Naberius cualquiera. Quedan sin tocar `wol_t_*` (armas de legado, apagadas).

- Dive For Cover: modo (`rdo_divecover`, fila de spells.2da nueva). Snowflake Wardance: `rdo_copo_inc` / `rdo_copo` desde OnEquip/OnUnEquip.

- Face-Changer: `rdo_caras` (spells.2da 19391) usa el kit de disfraz y suma Disfrazarse como efecto `RDOCaras`; `RDO_nomQuitarBono` lo quita.
- Nigromancia temible: `rdo_temible`, desde `PRCDoResistSpell` y `SPApplyEffectToObject`. Golpes Ki: `RDO_GolpeKi` en `ft_sanctmartial`.
- Traducciones de dotes: `Tools/prc8/es_dotes.py` (lo ejecuta `mezcla.py`).
- Dotes que la mezcla ocultaba porque PRC8 les cambio el nombre (Lanzador experto, etc.): `Tools/prc8/disp.py`. Al actualizar PRC8, comparar `allclassescanuse` contra la tabla anterior. (30/12) La limpieza final de `mezcla.py` las volvia a apagar: ahora exceptua `_ACTIVAS` de `disp.py`. Su descripcion (16825335) es compartida por las 15: no nombrar una clase.
- Dominio Animal: lo resuelve el configurador `summon.dlg` (ramas con condicion `rdo_sumdom` que ofrecen las criaturas del nivel siguiente; en nivel 9 `rdo_sumdom9` pone cantidad multiple). `nw_s0_summon.nss` no lo mira.
- Traducciones de lo activo TERMINADAS (31 tandas en `es_dotes.py`, se aplican por texto original a todas las filas iguales): dotes de clases habilitadas y conjuros de sus listas. Quedan sin traducir a proposito los conjuros corruptos (desactivados), lo deshabilitado y el resto del TLK. Si se activa algo nuevo, traducirlo en el mismo PR. No probado en juego.
- Baston sin encantar: `craft_staff.uti`, en `tiendadearticulo` y sus copias en areas. Appraise Magic Value: `prc_ft_apmagval`.

## Archmage y velocidad (12/2026)

- `rdo_arcana_inc.nss`: cada High Arcana cuesta un espacio (Fuego arcano 9, Elementos 8, Formas 6, Poder de conjuro 5, Aptitud sortilega 5). Se re-gasta tras descansar/entrar/subir (`rdo_arcana`) y `inc_bat_hechizos` no lo devuelve.
- `rdo_arcana_cst.nss` + `rdo_ev_arcana.nss` (NWNX_ON_INPUT_CAST_SPELL_BEFORE): Fuego arcano y Aptitud sortilega son toggles sin accion que : Fuego arcano queda encendido; Aptitud sortilega gasta un uso y se apaga tras un conjuro; un conjuro por asalto.
- Velocidad de jugadores: `creaturespeed.2da` fila 0 en 2.00/4.00 (juego base); PRC8 trae 1.75/3.50 y la mezcla la corrige. Los NPC toman la suya de su apariencia.
- Velocidad por raza: switch `PRC_PNP_RACIAL_SPEED` en module.ifo (columna Endurance de racialtypes.2da). El tamaño no cambia la velocidad (3.5).
- Traducciones: las filas 10000-19500 de feat.2da son dotes-conjuro (descripcion del conjuro); se traducen junto con los conjuros, no con las dotes de clase (q12.py las excluye).
- Alcance de las traducciones (responsable, 24/12/2026): solo lo activo. Dotes de las clases habilitadas y conjuros de sus listas; lo desactivado y los rituales de legado (no hay objetos de legado en el modulo) quedan en ingles. /tmp/m8/q17.py cuenta los conjuros activos pendientes.
- OJO: q12.py corta cada descripcion a 330 caracteres (p(d,l,330)); traducir desde /tmp/m8/q19.py (texto completo). Revision contra texto completo terminada (367 descripciones, tandas 15-20).

## Personajes guardados y eventos
- Si cambia el numero de fila de una dote o conjuro, los .bic conservan el viejo: `rdo_migrar.nss` (desde `mod_onenter`, una vez por PJ, NWNX) los traduce. Todo renumerado nuevo exige otra tabla y otra marca.
- El OnPlayerTarget del modulo es `rdo_nom_tgt`; con `ONPLAYERTARGET_ACTION` deriva a `prc_onplaytarget` (salto, libro de conjuros).

## Dotes ofrecidas al crear o subir nivel

- `feat.2da ALLCLASSESCANUSE` no alcanza: las `cls_feat_*.2da` de PRC8 ofrecen dotes generales (List 0/1) con ese campo en 0. El final de `Tools/prc8/mezcla.py` las quita si son nuevas y no estan en `activar.json` (quedan las que exige una clase jugable).
- Antes de dar por aplicada una decision sobre dotes, revisar las `cls_feat_*` de las clases base, no solo `feat.2da`.
- Traducciones: en `rdo_v1.tlk` hay entradas desfasadas (texto de otra entrada); `_desfase` las descarta y quedan en ingles.


## Scripts propios que PRC8 piso (12/2026)

Al copiar los scripts de PRC8 se pisaron los propios: `nw_c2_default7` (perdio XP, oro y respawn), `nw_c2_default9/d`, `nw_ch_ac9/acd`, `nw_s0_fear`, `nw_s0_fireshld`, `sp_teleport`, `prc_prereq` (requisitos de 8 clases). Antes de traer scripts externos, comparar `git diff --diff-filter=M` contra la version anterior y no pisar los que incluyan `spc_`, `rs_`, `rdo_`, `deity_core`, etc.

## Clases jugables (decision del responsable, 24/12/2026)

75 en total: las del mod viejo con decision Mezclar/Tomar/Mantener en la planilla, mas Arcane Master Harper (176) y Elemental Savant (71). Fuera: las "Aceptar que se va", Champion of Bane (69), Champion of Corellon (251), Heartwarder (87), Verdant Lord (180) y Plant (164).
Eye of Gruumsh usa la fila 39 y Shou Disciple la 40 (las de PRC8): sus filas viejas (180 y 164) son otras clases en PRC8. Al mezclar, comprobar que ninguna fila jugable propia haya quedado con otra clase encima.

## Sin "Activar" no entra (24/12/2026)

Vale para clases, dotes y conjuros: decision vacia = fuera. El bloque final de `Tools/prc8/mezcla.py` quita los conjuros que el modulo no daba a cada clase (ninguno de "Conjuros nuevos" esta marcado Activar), tambien de `cls_spell_*`/`cls_spcr_*` y dominios, los dominios nuevos, y los restos de invocadores, menu de monta, recetas y teletransporte. El Agente arpista queda sin conjuros. Si se marca algo "Activar", sumar la excepcion en ese bloque.

## Rehacer personajes (`rdo_rehacer_inc`, 12/2026)
- Personaje sin la marca `RDO_REHACER_MARCA` (lleva fecha y hora; cambiarla obliga a rehacer otra vez; base del .bic) que ya jugo = viejo: se queda en el inicio, ventana para rehacerlo; guarda objetos/oro en la campaña `rdo_rehacer` y borra el .bic (NWNX Administration, queda `.deleted0`). Sin el plugin el sistema queda apagado y corre `rdo_migrar`.
- El nuevo con el mismo nombre y cuenta recibe XP (`SetXP` con la de la base), oro y objetos sin equipar.
- Una marca nueva de "ya hecho" por personaje (campaña, por `oPC`) hay que borrarla en `RDO_rehacerGuardar`.
- Dotes marcadoras (lista 2 en `cls_feat_*`): la tabla `cls_bfeat_*` debe dar hueco en ese nivel o `prc_enforce_mark` quita el nivel
  (paso final de `Tools/prc8/mezcla.py`; fallaba en Spellsword y otras 22 clases).
- Los escudos conservan el `ReqFeat` de PRC8: `competencias_inc.nss` presta la competencia en la piel (como con las armaduras) y aplica la penalizacion a quien no la tiene de verdad. No quitar ese prestamo.
- `Tools/prc8/ajustes.py` (lo ejecuta `mezcla.py` al final): textos que quedaban con la numeracion de PRC8 (columnas `hint`, `crafteddescription`, `gamestring`, `short`, `baseitemstatref`; se agregan al final del TLK para no mover los demas),
  Circulo magico (conjuros 103-106, deshabilitados) sin nivel en `spells.2da` y `cls_spell_*`, dominios Mal/Bien con Animar muertos/Rezo, sin consejos de carga de PRC8, y la lanza (fila 58) sin `WeaponWield` 4 para usarla con escudo.
  Ademas `GetWeaponSize` de `prc_inc_fork.nss` la tenia anotada como arma de dos manos (4) y `prc_inc_wpnrest` sacaba el escudo; devuelve 3. PRC tiene tamanos de arma escritos en el script: cambiar el 2da no alcanza.

- Cancelar conjuro (`prc_remo_spell`): cursor con radio de bola de fuego (`rdo_nom_tgt` → `rdo_cancel_tgt`, include `rdo_cancel_inc`). Criatura: lista lo que le lancé, con TODO primero; suelo: mis áreas. Cancelar un efecto que viene de un área mía (telaraña) también termina el área. En combate no pregunta: borra mis áreas y sólo lo hostil (`HostileSetting`) sobre mí y aliados. `prc_remo_spell` y `prc_remo_spl_cv` son de PRC8 modificados: conservar al actualizar.
- **Virote ardiente** (`sp_burnbol`): efecto propio anterior a PRC8, proyectil 853 (`VFX_IMP_RED_MISSLE`) e impacto 854 (`VFX_IMP_MAGRED`); eran 753/754 antes de renumerar. Conservar al actualizar PRC8.
- **Imagen multiple** (`sp_mirror` + `rdo_img_inc` + `rdo_img_atk`, NWNX Damage): las imagenes son efectos con etiqueta `RDOimagen<N>` (N = lanzamiento; solo cuentan las del ultimo); para saber si las hay usar `RDO_imgContar`, no variables locales (12/2026: el script de ataque miraba variables viejas y nunca desviaba). Sin NWNX (juego local) los ataques con arma no se desvian. Las ignoran: True Seeing, y los ataques cuerpo a cuerpo (arma o toque) de quien tenga dote de blindsense/blindsight (`RDO_imgSentidoCiego`: 485, 486, 488, 3741, 3742, 4023, 4605, 4606); un toque a distancia debe pasar `bDistancia` a `RDO_imgAbsorbe`.
- **True Seeing** (12/2026): `prc_onmodload` activa `PRC_PNP_TRUESEEING` (ver invisibilidad + ultravision + dote Blind Fight contra la ocultacion, que el motor no deja anular; el bono de +15 a Spot se quito de `nw_s0_truesee` y `psi_pow_truesee`); `RDO_imgVeVerdad` reconoce los conjuros 186, 14186 y 16404 ademas del efecto del motor (objetos, criaturas, Scout 20).

- (12/2026) `phs_inc_constant`: las filas de los conjuros PHS cambiaron con PRC8 (Antilife Shell..Shocking Grasp 4072-4083; Proteccion contra energia 19616 y sus variantes 19617 acido, 19618 frio, 19619 electricidad, 19620 fuego, 19621 sonico). Las constantes seguian en 1505-1527 y `phs_s_protenergy` no reconocia la variante elegida. Si PRC vuelve a mover filas, comparar las constantes `PHS_SPELL_*` con las etiquetas `PHS_*` de spells.2da del hak `rdo_2da_prc8`.
- (12/2026) Conjuros PHS integrados con PRC: `PHS_SpellHookCheck` (`phs_inc_spllhook`) llama a `X2PreSpellCastCode` (prespell de PRC, contraconjuro, `rdo_spellhook`); `PHS_GetCasterLevel` (`phs_inc_saves`) usa `PRCGetCasterLevel`; `PHS_SpellResistanceCheck` (`phs_inc_resist`) usa `PRCDoResistSpell` con nivel + `SPGetPenetr`; los `phs_s_*` usan `PRCGetMetaMagicFeat`. `phs_s_shockgrasp` renombro su `GetArmorType` (choca con `inc_utility`). Al compilar a mano usar `--max-include-depth=32`, como el CI (`Tools/ci/compilar.sh`): sin eso varios scripts de PRC dan INCLUDE TOO MANY LEVELS.
- (12/2026) `rdo_2da_prc8` (copia de trabajo en `E:\NeverwinterNights\rdo-trabajo\hak\foco`, de ahi se copia al hak): dote Volar (27133) con TOOLSCATEGORIES 4, ReqAction 1, CRValue 0, TARGETSELF 0 como Trepar (en 6 no salia en el radial); Trepar (3112) con Constant `FEAT_CLIMB` y su conjuro 2749 con FeatID 3112 e icono `ife_climb` (estaba copiado de Saltar). Para editar un 2da del hak: extraer, cambiar solo las celdas y reescribir la lista de recursos del ERF.
- (12/2026) `prc_stormlord`: Arma de choque (+1d6 electrico) y Arma del trueno (on-hit unique power -> `ft_shockweap` desde `prc_onhitcast`) reescritas en `StormL_armas`: propiedades temporales con tag `STShock`/`STThund` que se quitan y se vuelven a poner en cada evaluacion (las dos manos, lanza corta). El original agregaba el dano a un objeto sin asignar al equipar y dejaba marcas que impedian volver a ponerlo.
- (12/2026) `ft_shockweap` (critico del trueno: no es el critico real del motor, pero `StormL_critPorMil` calcula la chance de critico DADO QUE pego: recorre los ataques de la ronda de esa mano a -5 contra `GetAC` del objetivo, pesa cada uno por las tiradas que pegan y cuenta amenaza + confirmacion (el responsable eligio CON confirmacion, como el critico real); ataque con `NWNX_Creature_GetAttackBonus`, respaldo BAB + Fuerza; el responsable no quiere engancharlo al ataque con NWNX Damage ni usar Criticos masivos): corre una sola vez por golpe, via `x2_s3_onhitcast` (se saco la segunda llamada de `prc_onhitcast`). La inmunidad a criticos solo evita el critico, no el dano de Darkfire. Texto "¡Crítico del trueno!". `prc_onhitcast` y `ft_shockweap` usan LF, no CRLF.

## armor.2da (12/2026)
- La tabla efectiva venia de `rdo_top_v1g` (2do hak): armadura completa (fila 8) con 45 % de fallo arcano. El `rdo2da.hak` viejo (pre PRC8) la tenia en 35 %, que es lo que quiere el responsable.
- Se agrego `armor.2da` a `rdo_2da_prc8` (1er hak, gana): copia de la de `rdo_top_v1g` con la fila 8 en 35 %. Respaldo: `rdo-trabajo/hak/foco/rdo_2da_prc8_antes_armadura.hak`.
- BASEITEMSTATREF de las filas 2-8 apunta a lineas nuevas del tlk propio (`rdo_prc8.tlk`, indices 93368-93374, strref 16777216+i): los textos del dialog.tlk base mostraban destreza/penalizador/fallo del juego base, no los de RDO. La fila 0 y 1 coinciden y siguen en 5411/5432.
- OJO: la base mas nueva del tlk es `rdo-trabajo/tlk/rdo_prc8.tlk` (y del hak `rdo-trabajo/hak/`), NO `NWN/tlk` ni `NWN/hak` (vivos, mas viejos). Antes de editar un tlk/hak comparar los tres. La version con armaduras esta en `rdo-trabajo/hak/foco/` (tlk y hak); el responsable la copia a `NWN`.

- (12/2026) Vision Verdadera: `rdo_vision_inc` (`RDO_veVerdad` para saber quien la tiene; `RDO_visionVerdadera(effect)` para toda fuente en modo de mesa: suma ultravision y Blind Fight y la marca). Usar esas dos en cualquier fuente o consumidor nuevo. Touchsight, Flash of Insight, Fiendish Clarity, Sensory Focus, Scout 20 y NPC siguen con `EffectTrueSeeing` del motor. Ninguna fuente en modo de mesa da bono a Spot. Con ella la percepcion (`pct_obj_inc`) nota a PJ etereos o con santuario (sin tirada, destello azul solo para quien ve).
- (12/2026) Discipulo del Dragon (`prc_dradis`, `DragonSense`): sin Vision Verdadera; Blindsight 10 pies (486) en nivel 5 y 60 pies (488) en 10, como efecto `RDOdradisBS`.
- (12/2026) Fear (spells 54 y sus 11 filas de clases): marca de apuntado en cono (`cone`, 10, flags 19), como el script; cambiado en el hak rdo_2da_prc8 (spells.2da).

## Nube aniquiladora (Cloudkill)
- `rdo_ck_inc.nss` + `nw_s0_cloudkill{,a,b,c}.nss`.
- Daño de CON: un efecto de 1 punto por cada punto, sin ID de conjuro (`SetEffectSpellId(e, -1)`), tag `RDOck_con`, para que se acumule; tope 30; se recupera 1 por día de juego. El motor no baja la CON de 3: si la nube la deja en 3 o menos, mata. No afecta a inmunes a veneno, no muertos ni constructos (solo se ocultan en la niebla); los inmunes a muerte no mueren de golpe.
- Cada 6 s el heartbeat borra la AoE y la recrea 10 pies más lejos del lanzador (misma `RDOck_id`). El daño lo hace solo el OnEnter de la nube nueva; una vez por asalto y por nube (dos nubes distintas suman).
- El viejo `cloudk.nss` ya no se usa.

## Heal / Mass Heal / Harm (reglas de mesa)
- `rdo_heal_inc.nss`, `nw_s0_heal`, `nw_s0_masheal`, `nw_s0_harm`. 10 pg por nivel de lanzador; tope 150 (Mass Heal 250).
- Heal y Mass Heal quitan bajas de característica, ceguera, sordera, enfermedad, veneno, confusión, aturdimiento (no niveles negativos). Restauración (las tres) usa el mismo filtro de conjuros beneficiosos. Respeta las bajas de característica de conjuros con `HostileSetting` 0 en spells.2da (Agrandar, etc.). Contra no muertos: como Harm (Voluntad mitad, no baja de 1 pg).
- `nw_s0_healharm` (Greater/Mass Harm) es del PRC, sin tocar.
- (12/2026) **Mantener la carga** en toque: `nw_s0_harm`, `nw_s0_heal`, `sp_less_shivtch`, `sp_shiver_tch`, `sp_tomb_light`, `sp_panacea`, `x2_s0_cureother` usan `DoSpell()` + `PRC_SPELL_HOLD` / `PRC_SPELL_EVENT` (`prc_sp_func`): con el modo activo, lanzar sobre uno mismo guarda la carga y un toque fallado no la gasta. Todo conjuro de toque nuevo debe seguir ese patron (ver `sp_shock_grasp`). Los de area (Mass Heal) no llevan carga. Si el toque lo absorbe una imagen multiple, la carga se gasta igual (lo hace `RDO_imgAbsorbe`; no repetirlo en el conjuro).
- (12/2026) **Spellsword Channel Spell** (`rdo_canal_inc`): boton NUI "Conjuro en el arma" (ruteado en `qst_nui`) activa/apaga sin gastar accion; la dote (`prc_chan_feat`) hace lo mismo. Activo, el proximo conjuro ofensivo (HostileSetting 1) o de disipar/breach/disyuncion va al arma sin apuntarle (`prc_spell_chanel`); los demas salen normal. Usos/dia nivel/2+1 (`rdoChanUsados`, se borra al descansar en `prc_spellswd`). Descarga en `x2_s3_onhitcast` con id y nivel guardados y `AttackHasHit` (sin segundo toque; `RDO_toque*` lo respetan).
- Decision del responsable (27/12/2026): activar canalizar es sin accion (en mesa es accion de movimiento). Las dotes 4688-4696 ya tienen `ReqAction` 0 y `USESPERDAY` 3..11 en feat.2da; el TLK 16849420 describe el funcionamiento nuevo.
- (12/2026) **Objetos creados y el control de ilegales**: `Mod_esItemHabilitadoEquipar` (`mod_inc`, lo usan `mod_onacquire` y `mod_onequip`) tira al suelo lo que tiene propiedades, no es del IPS, vale mas de 3.000 y no es de un tipo permitido. Los tipos que solo crea PRC8 (vara 199, baston 201, cetro 249, vial 250, hierba 253) estan permitidos: antes el baston de Craft Staff salia ilegal al cambiarle la apariencia, porque `CopyItemAndModify` crea una copia que vuelve a pasar por onAcquire. Si PRC suma otro tipo base de creacion, agregarlo ahi. Sin probar en el juego.
- (12/2026) **Radial y tablas de clase**: el cliente solo lista en el radial las dotes activas que figuran en el `cls_feat_*` de una clase del PJ con OnMenu 1, aunque la dote la de un script o la piel. Para una dote que otorga un script: fila con lista 3 y nivel 99. Ponerla arriba: el cargador descarta una fila del final por cada dote de la tabla sin nombre en feat.2da.

## Dominio de las formas del archimago (12/2026, sin probar en juego)

- El interruptor es la variable `archmage_mastery_shaping` del lanzador; protege a toda criatura que no le sea hostil.
- Se comprueba en `PRCDoResistSpell` y, desde 12/2026, tambien en `spellsIsTarget` (`prcsp_reputation`) para los tipos STANDARDHOSTILE y SELECTIVEHOSTILE: asi cubre los conjuros de area sin resistencia a conjuros (grasa, enredar, tentaculos, terremoto...).
- Un conjuro de area nuevo que no use ninguna de las dos debe llamar a `CheckMasteryOfShapes(lanzador, objetivo)`; ya lo hacen los disipar de area, disyuncion, niebla solida, oscuridad total, purga de invisibilidad y las lluvias.

## Habilidades de clase segun 3.5 (12/2026, hak preparado, sin subir)

- `Tools/prc8/habilidades.py` tiene la lista de cambios (14 tablas `cls_skill_*` y 6 puntos por nivel al explorador). Lo usa `ajustes.py` al armar el hak y tambien corrige un hak ya hecho: `python3 -I habilidades.py entrada.hak salida.hak`. Sanar de clase es regla de la casa.
- Los personajes que ya tenian esas clases se rehacen con `rdo_rehacer_inc` (segundo corte): sin interruptor. Activado el 28/12/2026: la fecha quedo fija en `RDO_HABIL_CORTE` y no se vuelve a tocar. Lo pide a quien existia antes de esa fecha (`rdo_alta`, en la base del .bic), tiene una de las clases y no tiene la marca `RDO_HABIL_MARCA`. Con el hak viejo no pide nada: subir el hak nuevo en el mismo reinicio. Si cambia la lista de clases, actualizar `RDO_habilAfectado`.
- Despues de cambiar el hak o el tlk, regenerar el manual (`Tools/manual/generar.py`, ver su cabecera: `--2da` hak, PRC8 y juego base, en ese orden) y commitear `docs/`.
- (28/12/2026) Orc Warlord pide Cabalgar 5 (no Provocar), como dice su texto: `cls_pres_orcwar` en `rdo_2da_prc8` y en `Tools/prc8/mezcla.py`.

## Convocar criatura I-IX (12/2026)

- Textos en `Tools/prc8/convocar.py` (dicen lo que hace `nw_s0_summon`): se agregan al final de `rdo_prc8.tlk` y `spells.2da` (filas 174-182 y 3189-3200) apunta a ellos. Si se vuelve a armar el hak con `mezcla.py`, volver a correr `convocar.py`.
- Pendiente: las variantes de elemento de VII-IX (filas 3189-3200) usan `nw_s0_summon`, que no reconoce esos IDs.
