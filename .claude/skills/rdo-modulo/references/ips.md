# IPS - Item Properties System

Archivos: `ips_*.nss` (10). Indice con todas las firmas: `indice/ips.md`. Autor original: Inquisidor.

## Idea

Permite asociar a un item **propiedades no visibles** que se activan al equiparlo, y restricciones entre items (por ejemplo, que
habilidades o bonos de items distintos no se apilen). Cada item tiene un nivel/calidad/CR propio y un costo calculado; el generador
aleatorio de tesoros (RTG) fabrica items completos a partir de eso.

## Capas (de abajo hacia arriba)

Tasacion en tiendas (12/2026): avance = Tasacion / (CR del objeto + 10), de 0 a 1. Al vender se reconoce del 50% al 100% del valor genuino (`IPS_Item_getApparentGoldValue`, `IPS_Item_getAvanceTasacion`). Al comprar, rebaja de hasta el 40% (`Store_descuentoTasacion` en `store_inc`, se devuelve el oro tras la compra). Los margenes de tienda (200/400) van encima; la rebaja solo vale con MarkUp >= 400 para que no se pueda comprar y revender con ganancia.

| archivo | rol | funciones destacadas |
|---|---|---|
| `ips_basic_inc.nss` | bajo nivel: nivel <-> calidad <-> CR, valor en oro aparente y genuino | `IPS_levelToCr`, `IPS_crToLevel`, `IPS_Item_getLevel/getCr`, `IPS_Item_getGenuineGoldValue` |
| `ips_property_inc.nss` (1441 l, 79 f) | una familia de funciones por propiedad: `IPS_ItemProperty_<Tipo>_buildDescriptor / _apply / _remove` (AttackBonus, DamageBonus, BonusFeat, Keen, CastSpell, OnHitCastSpell, AbilityBonus, BonusSavingThrow...) | `IPS_ItemProperty_build`, `..._getDescriptorAt` |
| `ips_features_inc.nss` | costo y nivel de cada "feature" y su intensidad aleatoria | `IPS_Feature_calculateCost/calculateLevel`, `IPS_Feature_<Tipo>_getCostParams`, `IPS_generateRandomIntensity` |
| `ips_inc.nss` (790 l) | **nucleo**: ciclo de vida del item y eventos | `IPS_Item_create`, `_packetize/_unpacketize`, `_activateChosenProperties`, `_pasivateChosenProperties`, `_inspect`, `_removeCurse`, `IPS_Subject_onEquip/onUnequip/onInspectItem`, `IPS_onItemArrivesStore/DepartsStore`, `IPS_onModuleLoad` |
| `ips_pj_inc.nss` | handlers de PJ | `IPS_Pj_onWorldEnter/onAcquire/onUnacquire/onModuleEnter/onFugueEnter` |
| `ips_rpg_inc.nss` | Random Properties Generator | `IPS_Item_generateRandomProperties` |
| `ips_rtg_inc.nss` | Random Treasure Generator | `IPS_Item_build`, `IPS_Item_generate<Arma|Armadura|Escudo|Anillo|Casco|...>` |
| `ips_ict_inc.nss` | conversor de items estandar a items IPS | `IPS_ICT_copyConverting`, `IPS_ICT_*_onDisturbed` (scripts `ips_ict_dc_ondis`, `ips_ict_oc_ondis`) |

Constantes de `ips_inc.nss`: `IPS_FEAT_IS_VIRGIN = 595`, `IPS_FEAT_IS_KNOWN = 596` (feats que marcan el estado del item), base de ajustes `adjips`,
contenedor temporal `IPS_temporaryContainer`.

## Quien lo usa fuera de IPS

- `mod_onequip`, `mod_onunequip`, `mod_onactivate`, `mod_onmoduleload` incluyen `ips_inc`.
- `mod_onacquire`, `mod_onunacquire`, `mod_onenter`, `mod_onworldenter` incluyen `ips_pj_inc`.
- `rs_inc.nss` y `muerte_goodslost.nss` incluyen `ips_basic_inc` (el CR/nivel de items entra en el RandomSpawn y en la perdida de bienes al morir).
- `ips_property_inc` incluye `spc_itf` y `mod_inc` (maldiciones de items acopladas al SPC; hay un comentario pendiente de moverlas a un script propio).

## Reglas al modificar

1. Una propiedad nueva exige las tres funciones `buildDescriptor`, `apply`, `remove` en `ips_property_inc` **y** su costo en `ips_features_inc`; si falta `remove` el item queda con efectos pegados al desequipar.
2. Cambiar `ips_basic_inc` (conversion nivel/CR) mueve el valor de todos los items y el CR que ve el RS: `rdo.py incluye ips_basic_inc`.
3. Los items aleatorios los fabrica `ips_rtg_inc`; el premio de cofres llega via `spc_cofre_inc` -> `rtg_inc` (ver `spc-xp.md`).

## Fusion ataque + dano fisico -> encantamiento (12/2026)

- Si un item tiene bono de **ataque** y bono de **dano fisico** (no elemental) con una diferencia de a lo sumo 1 nivel, se fusionan en un **encantamiento del nivel mayor** (siempre hacia arriba): ataque +5 / dano +4 = +5; ataque +4 / dano +5 = +5; ataque +2 / dano +3 = +3. Solo si el encantamiento admite ese nivel (`IPS_Feature_EnhancementBonus_getCostParams(...).maxLevel`, hoy 5).
- **Generacion** (`ips_rpg_inc.nss`, al final de `IPS_Item_generateRandomProperties`): recuerda nivel/costo de ataque y dano fisico; si cumplen la regla quita ambos descriptores (`IPS_RPG_quitarDescriptor`) y pone el encantamiento. El encantamiento cuesta (factor ataque + factor dano) x nivel^2, asi que la fusion puede costar un poco mas que las dos propiedades; la diferencia se suma a la calidad del item.
- **Retroactivo** (`ips_pj_inc.nss`, `IPS_Pj_fusionarAtaqueDano`): reescribe el tag del item ya generado (descriptores de 5 caracteres desde `IPS_ITEM_TAG_PROPERTIES_OFFSET`). Se llama en `IPS_Pj_onWorldEnter` (inventario y equipados, despues de pasivar las propiedades dinamicas y antes de reactivarlas) y en `IPS_Pj_onAcquire` (pasiva, fusiona y reactiva si esta conocido). Los items de cofres, tiendas o NPC se fusionan cuando un PJ los adquiere o entra al mundo con ellos. El valor en oro del tag no cambia en los items viejos.
- Costos vigentes: ver **Curva de costos**. Calidad -> nivel: `nivel = calidad^(4/3) / 1,4`; valor = nivel x 100; CR del item = nivel^0,8.
- Maximos: ataque, dano, criticos masivos y encantamiento **+5**; caracteristica +5 (no apila: cuenta el mejor); habilidades +10; salvaciones +5.

## Curva de costos (12/2026, definida con el dueño del modulo; sin probar en juego)

Puntos de una propiedad de factor 1 "+N" = `IPS_CURVA_FACTOR` 5,65 x N^`IPS_CURVA_EXPONENTE` 0,718 (+1 ~720 de oro, +2 ~1.390, +3 ~2.060, +4 ~2.710, +5 ~3.360).
"CR 5..17" = los escalones +1..+5 se habilitan por el **CR del encuentro** en 5, 9, 12, 15 y 17 (personaje 3, 7, 10, 13, 15; CR = nivel + 2); un salto del CR del item no los desbloquea.

| propiedad | precio (equivalencia) | CR del encuentro | notas |
|---|---|---|---|
| CA, caracteristica, salvacion universal, encantamiento de espada larga | curva | 5..17 | la CA conserva el factor por ranura/peso; en armaduras `IPS_Feature_pesoArmadura` = 15,73/(11,73 + CA base), tambien en inmunidad fisica: ropa el doble que placas; la inmunidad elemental va invertida como la resistencia a conjuros: armadura (12 + CA base)/16, escudos 0,8 / 1,0 / 1,2 |
| salvacion especifica | 1/3 de la universal en puntos | 5..17 | las tres juntas = universal |
| habilidad +2..+10 | +10 = un +5 | 5..17 (de a +2) | maximo 10 |
| ataque solo, dano solo | se reparten el encantamiento | 5..17 | peso invertido por tamano (base 1,5 / 1,2 / 0,9 / 0,6 y dado de dano) comprimido por `IPS_Feature_comprimirPeso`: la daga cuesta en oro el doble que el mandoble, espada larga sin cambio |
| dano elemental 1d4, 1d6, 1d8, 1d10, 2d6 | dano solo +1..+5 | 5..17 | un tipo por objeto |
| criticos masivos (armas no cortantes) | ataque solo | 5..17 | dados por tamano (`IPS_ItemProperty_MassiveCritical_dados`) |
| poderoso +1..+5 | ataque solo | 5..17 | arco (corto +4), arrojadizas, honda (+3); no ballestas |
| municion ilimitada +1..+5, o 1d6 fuego/frio/relampago | dano solo +1..+5; el 1d6 como +2 | 5..17 (1d6: 9) | nunca sale la basica; una sola por arma; sale en botin y en tiendas |
| afilado, Hendedura mayor | dano +2 de espada larga | 9 | precio fijo |
| efectos al golpear (75%, 1 asalto, CD 14) | encantamiento +2 | 9 | uno por arma; excluye vorpal y regeneracion vampirica |
| vorpal (CD 14, la minima; actua en critico) | encantamiento +5 | 17 | solo cortantes; mismas exclusiones |
| regeneracion vampirica +1..+5 | dano solo | 5..17 | solo cuerpo a cuerpo |
| conjuro al recibir golpe (nivel 5) | encantamiento +2 | 9 | uno por objeto |
| regeneracion +1..+3, secuenciador 1..3 | como un +3, +4, +5 | 12, 15, 17 | |
| fortificacion e inmunidades (9 pasos) | paso 1 = +1, repartidos hasta paso 9 = +5 | 5, 7, 9, 11, 12, 14, 15, 16, 17 | el peso de armadura/escudo limita el maximo; en armaduras la fisica usa `IPS_Feature_pesoArmadura` y la elemental el peso invertido (tambien en escudos); la fortificacion usa el mismo peso que la fisica |
| resistencia a conjuros 10..20 (armadura, escudo) | 10 = +3, 20 = +5, x peso (12 + CA base)/16; escudos 0,8 / 1,0 / 1,2 | 12..17 | no se apila (motor); sale mas en ropas de lanzador (dado 180) que en placas (20); no abaratar (criaturas con aptitudes sortilegas de nivel 1) |
| reduccion de peso 10..80% | 10% = mejora +1, 80% = mejora +2 (5,65 x nivel^0,31) | sin tope | **solo armaduras con CA base 4+ y escudos** |
| maldiciones | cada una descuenta un +3 | - | |

- CR del item del botin (`Random_generateItemCr`): 80% el del encuentro; por lado +-1 4,5%, +-2 2,5%, +-3 1,5%, +-4 1%, +-5 0,5%. El CR del encuentro viaja en la variable de modulo `IPScrEncuentro` (parametro `crEncuentro` de `RTG_determineLoot`); en tiendas se usa el CR del nivel del item.
- Una sola caracteristica (Fue, Des, Con, Int, Sab, Car) por objeto, en el generador (`ips_rpg_inc`) y en la forja (`FORJA_motivoRechazo`).
- Las tres salvaciones especificas con a lo sumo 1 nivel de diferencia se fusionan en la universal del nivel mayor: generador, forja (`FORJA_fusionarSalvaciones`) y retroactivo (`IPS_Pj_fusionar` -> `IPS_Pj_fusionarSalvaciones`). (12/2026) Las tiendas generan las mismas propiedades que el botin; solo las maldiciones quedan fuera (`!isForAStore`), porque `Store_hasItemExpiredOrIsCursed` destruye los items malditos al abrir la tienda.
- La universal se aplica como propiedad real `ItemPropertyBonusSavingThrowVsX(UNIVERSAL)` (`IPS_ItemProperty_BonusSavingThrow_applyUniversal`). Equipada solo suma lo que excede a los otros objetos: lo comun a las tres va como universal y el resto como especificas. Los objetos viejos (tres especificas) se convierten al entrar el PJ.
- La variable `StoreItemsCr` de cada tienda **se usa como nivel del item, no como CR** (CR = nivel^0,8: 10 -> CR 6, 20 -> CR 11). Ornal esta en 10 y Sholo en 20 (12/2026).
- Tiendas de los druidas (`benwood14`, Hogar del Gran Druida; 12/2026, sin probar en juego): `pieles` usa `cueros_onopen`, `Armasadistanciadruidas` `ranged_onopen`, `Armeriadruida` `druarmas_onopen` (solo armas de druida) e `ironwood` `druarmad_onopen` (armaduras medias, escudos y yelmos, con " de madera de hierro" en el nombre). `StoreItemsCr` 10, margenes 400/200 como las demas. Una tienda sin `OnOpenStore`/`OnStoreClosed` no genera objetos del IPS ni habilita su venta.
- Los items ya creados conservan el nivel guardado en la etiqueta; la forja los valora con la curva nueva.

## CA en armas dobles = CA de escudo (12/2026)

- El juego trata la CA de un arma como desvio. `inc_ca_arma.nss`: con el arma doble equipada quita la propiedad (guarda el valor en el local `RdO_CAEscudo` del item) y aplica un efecto de CA de escudo con tag `RDO_CA_ARMA`; al desequipar repone la propiedad.
- Enganches: `mod_onequip` (despues del IPS), `mod_onunequip` (antes del IPS), `heartbeat_inc` (repone el efecto tras muerte, etc.) y `mod_onenter`.
- El nombre del arma lleva " (CA de escudo)" solo si tiene CA y esta identificada (como las maldiciones): `IPS_Item_marcarCaEscudo` (`ips_inc`), llamada desde `IPS_Item_setAsKnown`, al generar items ya conocidos (tiendas), al adquirir o entrar al mundo y en la forja; el estudio parcial que reconoce la CA tambien marca (`ips_examen_inc`).
- El renombrado del orfebre (`nmr_npcscribe`, dialogo `namer_conv`) conserva " (Maldito: ...)" y " (CA de escudo)" para que no se pueda ocultar al pasar el objeto.
- Solo se quita el efecto propio (por su tag); los de conjuros no se tocan.

## Conjuros extra en anillos (12/2026)

- Indice `IPS_ItemProperty_Index_EXTRA_SLOTS = 26`, feature `IPS_FEATURE_ID_EXTRA_SLOTS = 85` (peso 60 en el dado de anillo, tambien en tiendas; uno por anillo). Parametros: 99-escalon + clase `IP_CONST_CLASS_*`.
- Escalones 1..9: grupos de niveles 1-3, 4-6, 7-9 con 1, 2 o 3 espacios de cada nivel del grupo. Grupos desde CR 12, 15 y 17. Costo: 2 x curva, exponente 0,526 (escalon 1 = doble de +1, 9 = doble de +5, en puntos).
- Se genera como de mago; `IPS_Pj_claseConjuros` (`ips_pj_inc`) pone la clase al adquirir y al entrar: la lanzadora con mas niveles que llegue al grupo (paladin/explorador hasta 4, bardo 6); si ninguna, mago.
- No se apilan: atributo `BE_INTERACT`; por clase y nivel cuenta el anillo que mas da (local `IPSslot<clase>_<nivel>` en el PJ). Grupos distintos se complementan. Sin probar en juego.

## Regeneracion normal (12/2026)

- Propiedad nueva del IPS: indice de descriptor `IPS_ItemProperty_Index_REGENERATION = 23`, feature `IPS_FEATURE_ID_REGENERATION = 12`. Solo en **amuletos, anillos y cinturones**; maximo **+3** (decidido por el dueño del modulo: es lo mas que cabe en la etiqueta del IPS). Es la regeneracion normal del juego (`ItemPropertyRegeneration`), distinta de la vampirica (id 8, solo armas).
- **Costo**: +1, +2, +3 cuestan como un +3, +4, +5 de la curva principal (encuentros de CR 12, 15 y 17).
- **No se apila** entre items equipados: atributo `BE_INTERACT`; `IPS_ItemProperty_Regeneration_apply` guarda el maximo aplicado en el sujeto (`RegenerationMax`) y solo agrega el aumento sobre ese maximo (igual que `AbilityBonus`). `_remove` quita la propiedad del item y borra `RegenerationMax`.
- **Generacion** (`ips_rpg_inc.nss`, `ips_rtg_inc.nss`): cara de peso 20 en los dados de amuleto, anillo y cinturon (tambien en tiendas) y **solo si es la primera propiedad** (`numberOfPropertiesApplied == 0`), como fortificacion y las maldiciones: casi nunca sale.
- **Forja** (`forja_inc.nss`): extraible y encantable como las demas; gema defensiva, nombre "Regeneracion +N", tipo de gema = el del objeto (amuleto, anillo o cinturon); el tope +3 vale tambien ahi.
- Referencia del juego (tablas estandar, no las del servidor): regeneracion tiene multiplicador 2 en `itempropdef.2da` y usa `iprp_meleecost`, asi que en el juego +10 valdria ~400.000 de oro; el IPS no sigue eso.

### Municion ilimitada y control de ilegales (28/12/2026, sin probar en el juego)
El motor crea la municion de las armas con "municion ilimitada" desde los blueprints de `iprp_ammocost.2da` (columnas Arrow, Bolt, Bullet). No son del IPS: las +4 y +5 (99 unidades valen 6.732 y 12.078) se tiraban como ilegales y el resto se desequipaba con "debe ser convertido".
- `Item_esMunicionInfinita( item, pj )` (`item_inc`): blueprint de esa tabla + arma del tipo empunada con la propiedad. `mod_onacquire` y `mod_onequip` la dejan pasar y la marcan (`Item_marcarMunicionInfinita`, local `MUNinf`, no se vende ni se suelta); `InvRed_cantidad` no la cuenta.
- `mod_onunequip`: al guardar el arma se borra la que haya quedado (`Item_borrarMunicionInfinita`).
- Si se agregan filas a `iprp_ammocost.2da`, sumar los blueprints en `Item_esMunicionDelMotor`.
- (28/12/2026) **Dotes en objetos**: el IPS usa dos dotes falsas como marca (`IPS_FEAT_IS_VIRGIN` 595, `IPS_FEAT_IS_KNOWN` 596). y otras para ajustar el precio (571 a 594 y 597, `CR_MODIFIER_*`). Al listar propiedades hay que ocultar solo 571..597, no todas las `ITEM_PROPERTY_BONUS_FEAT` (la subasta las ocultaba todas). La forja nombra la dote con `iprp_feats.2da`.
- (28/12/2026) **Afilado** no pone la propiedad Keen: pone la dote Critico mejorado del arma (`Item_GetWeaponImprovedCriticalBonusFeat`). Un arma cortante sin caso ahi sale afilada sin efecto: faltaban kama, latigo y falchion. No suma con la dote propia del PJ.

## Arma inteligente y arma danzante (12/2026, danzante sin efecto; sin probar en juego)

- Descriptores 27 (`INTELLIGENT_WEAPON`, niveles 1-3) y 28 (`DANCING_WEAPON`); feature 16 para la inteligente. La inteligente agrega la propiedad visible `ItemPropertyCustom(200, nivel)` (hak: `Tools/prc8/arma_intel.py`, filas 200 de itempropdef/itemprops + `iprp_rdoarma.2da`); la danzante: ver abajo.
- Inteligente: solo armas; 1,5 veces en oro un encantamiento +3/+4/+5 (~3.090 / ~4.070 / ~5.040), CR 12/15/17, solo como primera propiedad. Sale en botin y tiendas (`IPS_ARMA_INTELIGENTE_EN_BOTIN` en `ips_rtg_inc`; caras en cuerpo a cuerpo y distancia).
- En vez del Ego: fama minima 3 / 5 / 10 (`IPS_ArmaInteligente_famaRequerida`). Sin tirada: si el nivel de fama no llega, `rdo_arma_intel` (desde `mod_onequip`) la desequipa y el arma responde con una linea.
- Poderes (`rdo_arma_pod_inc`, latido del PJ, en combate salvo la mejora; recarga 30 min reales por poder, del portador): nivel 2 = invisibilidad con vida <= 30%; tambien desde nivel 2 = Ver invisibilidad (criatura invisible ajena al grupo a 20 m, en combate o no, 1 min/nivel), Clariaudiencia/clarividencia (+10 Escuchar/Avistar, 1 min/nivel) si hay alguien ajeno al grupo en sigilo y sin ver a 20 m,, Remover paralisis y Remover miedo (30 min cada uno, primero en prioridad, en combate o no; no toca la paralisis de cinematica) y desarmar la trampa mas cercana a 8 m (no las del grupo); nivel 3 = invisibilidad mayor, piel petrea (<= 50%), curar en masa (<= 20%, grupo a 10 m), celeridad (rival con VD, o nivel si es PJ, mayor que el nivel del portador) y +4 a Fue/Des/Con (la de la caracteristica mas alta; recarga compartida), que se tira al entrar a un area con `Cr` > 0 (local `RDOarmaArea`), no en combate. Desde el nivel 1: cancion de bardo (`ArmaIntel_cancion`, como bardo de nivel fama+1, en combate contra un rival con VD >= nivel del portador + 2; 10 asaltos, grupo a 10 m, 30 min; etiqueta `RDO_ARMAC_<portador>` para quitarsela a todos al guardar el arma); luz (30 min, bajo tierra o de noche al aire libre, fuera de combate, no si el portador va en sigilo o invisible); Curar heridas leves (1d8 + nivel hasta +5, 30 min) con el portador agonizando (PG de 0 a -9); y comenta (solo al portador, 30 min) si alguien del grupo a 20 m tiene el alineamiento opuesto bueno/malvado, avisa (cada uno cada 30 min) de no muertos o ajenos enemigos en el area y de los eventos de tablon activos (locals `TABid/TABfrase/TABcentro<k>` del modulo), y en la mision del nino perdido hace de Detectar el mal. Conjuros ofensivos sin implementar.
- Danzante (descriptor 28, feature 17): solo cuerpo a cuerpo, vale un encantamiento +4 (~2.710), solo como primera propiedad. `apply` agrega la fila 25 de itempropdef (texto por el hak) y el poder unico del arma; `mod_onactivate` -> `rdo_danza` crea la criatura `rdo_danzante` (apariencia 298, todo en 10, plot, solo competencias, dominacion de escena, BAB del portador, copia del arma) y `rdo_danza_paso` la mueve cada 2 s; termina a los 60 s o si el dueno muere, cambia de area, se va o ya no tiene el arma. El original queda en el inventario y `mod_onequip` no deja empunarlo mientras baila. Sin espera entre usos (decision del responsable). La IA enemiga la elige en ultimo lugar (`rdo_danza_inc` `RDO_esDanzante`; `IA_enemigo`/`IA_blanco` en `rdo_ia_inc` y `AI_SinDanzante` en `j_inc_generic_ai`).
- Guia de mision (desde nivel 1, sin recarga, fuera de combate): `ArmaIntel_guia` dice al portador por donde seguir, una vez por area (local `RDOarmaGuia` = area>destino), con el mismo grafo (`qst_vec`) y rumbos (`QST_paso`) que el diario. Destino (`ArmaIntel_destino`): mision de NPC (`QSTarea`; cumplida no guia de vuelta a cobrar, pedido del responsable) o, si no hay, el primer anuncio de tablon aceptado (`TABcentro<k>`). El mapa del tesoro ya guia solo; perro perdido y mercenario no anotan destino en el diario.
- Presentacion: la **primera vez que se empuna** y el arma acepta (no al adquirirla), `rdo_arma_intel` lanza `rdo_arma_habla`, que abre `rdo_arma.dlg` (tokens 61700/61701): su nombre, quien es y sus poderes segun el nivel. Una vez por arma y personaje (local `RDOarmaConoce`); espera si hay combate o conversacion. Si la rechaza no dice su nombre (usa el del item). Nombre e historia en `rdo_arma_nom_inc` (local `RDOarmaNombre` = indice+1). Todo lo que diga va por `ArmaIntel_decir` / `ArmaIntel_dirigida`, que llaman al portador por su primer nombre. Si cambian los poderes, actualizar el texto de `rdo_arma_habla`.
- El alma viaja con la propiedad en la forja (`ArmaIntel_mudar`/`_olvidar`, llamadas desde `FORJA_extraer`/`FORJA_encantar`): arma -> gema al extraer, gema -> arma al encantar (marca `RDOarmaCuerpo`; al empunarla se queja del cambio de cuerpo, `ArmaIntel_queja`). Si la propiedad se pierde por fallo, se olvida.
- Al guardar el arma se quitan todos sus efectos (tags `RDO_ARMA_*`): `rdo_arma_guarda` desde `mod_onunequip`, y el latido de respaldo (`rdo_arma_q_inc`). Efectos nuevos del arma: usar ese prefijo (`ArmaIntel_usar` ya lo pone).
- El latido solo revisa a quien tiene la local `RDOarmaIntel` (la pone `rdo_arma_intel` al equipar; se borra sola cuando ya no lleva el arma).
- Nivel de lanzador = nivel de fama del portador (minimo 1) (`ArmaIntel_nivelLanzador`): duracion en asaltos = nivel (la mejora de caracteristica y la luz: una hora del juego por nivel, 3 min reales la hora); piel petrea absorbe 10/nivel (tope 150); curar 10/nivel (tope 250).
- Un solo poder por asalto: `ArmaIntel_heartbeatPJ` sale (`return`) despues de usar uno. Orden (manda el umbral mas bajo): curar, invisibilidad, piel petrea, deteccion/trampas, celeridad, cancion (la mejora va aparte, al entrar al area).
- Cada cosa que hace el arma tiene al menos 3 frases (`ArmaIntel_frase`); mantenerlo al agregar poderes.
