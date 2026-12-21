# IPS - Item Properties System

Archivos: `ips_*.nss` (10). Indice con todas las firmas: `indice/ips.md`. Autor original: Inquisidor.

## Idea

Permite asociar a un item **propiedades no visibles** que se activan al equiparlo, y restricciones entre items (por ejemplo, que
habilidades o bonos de items distintos no se apilen). Cada item tiene un nivel/calidad/CR propio y un costo calculado; el generador
aleatorio de tesoros (RTG) fabrica items completos a partir de eso.

## Capas (de abajo hacia arriba)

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
- Referencia de costos de un arma (espada larga): encantamiento = 2,2 x nivel^2 puntos de calidad; ataque = 1,2 x nivel^2; dano fisico = 1,0 x nivel^2; dano elemental = 1,2 x nivel^2 (intensidad 2 = 1d4, 3 = 1d6, 4 = 1d8, 5 = 1d10); afilado = 0,75 x amenaza x (mult-1). Calidad -> nivel: `nivel = calidad^(4/3) / 1,4`; valor = nivel x 100; CR = nivel^0,8.
- **Ataque maximo por tamano de arma** (`IPS_Feature_AttackBonus_getCostParams`, `WeaponSize` del `baseitems.2da`, que no esta en el repo): tamano 1 = +7 (factor 0,6), 2 = +6 (0,9), 3 = +5 (1,2), 4 = **+5** (1,5; antes +4, cambiado 12/2026), armas dobles = +7 (1,0), guantes = +5 (0,6). Dano fisico y encantamiento llegan a +5; el bono de caracteristica a +5 (no apila entre items: cuenta el mejor); habilidades +10; salvaciones +5.

## Regeneracion normal (12/2026)

- Propiedad nueva del IPS: indice de descriptor `IPS_ItemProperty_Index_REGENERATION = 23`, feature `IPS_FEATURE_ID_REGENERATION = 12`. Solo en **amuletos, anillos y cinturones**; maximo **+5** (tope absoluto). Es la regeneracion normal del juego (`ItemPropertyRegeneration`), distinta de la vampirica (id 8, solo armas).
- **Costo** (`IPS_Feature_Regeneration_getCostParams`): factor 3,4375, exponente 2. Sale de la equivalencia pedida: regeneracion +4 = encantamiento +5 de una espada larga (2,2 x 25 = 55 puntos). Solo la propiedad, en oro: +1 ~ 370, +2 ~ 2.350, +3 ~ 6.940, +4 ~ 14.940, +5 ~ 27.090. La etiqueta del IPS solo expresa hasta nivel 124 (12.400 de oro), asi que el generador no llega a +4 ni +5 con esos precios; solo la forja podria juntarlos (la etiqueta queda recortada a 124).
- **No se apila** entre items equipados: atributo `BE_INTERACT`; `IPS_ItemProperty_Regeneration_apply` guarda el maximo aplicado en el sujeto (`RegenerationMax`) y solo agrega el aumento sobre ese maximo (igual que `AbilityBonus`). `_remove` quita la propiedad del item y borra `RegenerationMax`.
- **Generacion** (`ips_rpg_inc.nss`, `ips_rtg_inc.nss`): cara de peso 20 en los dados de amuleto, anillo y cinturon (no en tiendas) y **solo si es la primera propiedad** (`numberOfPropertiesApplied == 0`), como fortificacion y las maldiciones: casi nunca sale.
- **Forja** (`forja_inc.nss`): extraible y encantable como las demas; gema defensiva, nombre "Regeneracion +N", tipo de gema = el del objeto (amuleto, anillo o cinturon).
- Referencia del juego (tablas estandar, no las del servidor): regeneracion tiene multiplicador 2 en `itempropdef.2da` y usa `iprp_meleecost`, asi que en el juego +10 valdria ~400.000 de oro; el IPS no sigue eso.

