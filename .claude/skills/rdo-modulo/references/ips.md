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