# Indice de `ips` (generado de 95788d7c; regenerar: `python3 -I scripts/rdo.py indice`)

## ips_basic_inc.nss (231 lineas)
_Item Properties System | package: Item Properties System - low level include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: base62_inc, item_inc
- L59 `float IPS_levelToQuality(float level)`
- L68 `float IPS_qualityToLevel(float quality)`
- L76 `float IPS_addQualityToALevel(float level, float quality)`
- L84 `float IPS_levelToCr(float itemLevel)`
- L92 `float IPS_crToLevel(float itemCr)`
- L104 `int IPS_Item_getIsAdept(object item)`
- L111 `int IPS_Item_getIsAmmoPacket(object item)`
- L119 `int IPS_Item_getAmmoPacketStackSize(object packet)`
- L127 `int IPS_Item_getFlags(object item)`
- L134 `int IPS_Item_getLevelx31(object item)`
- L142 `float IPS_Item_getLevel(object item)`
- L149 `float IPS_Item_getCr(object item)`
- L157 `int IPS_Item_levelx31ToGenuineGoldValue(object item, int levelx31)`
- L177 `int IPS_Item_getGenuineGoldValue(object item)`
- L188 `int IPS_Item_getApparentGoldValue(object item, object inspector)`
- L201 `void IPS_Item_adjustGoldValue(object item, object inspector=OBJECT_INVALID)`
- L218 `void IPS_Subject_removePropertyOfAllEquipedItems(object subject, int propertyPrimaryType, int propertySecundaryType)`
consts: IPS_ITEM_VALUE_PER_LEVEL, IPS_ITEM_CR_TO_LEVEL_EXPONENT, IPS_ITEM_LEVEL_TO_CR_EXPONENT, IPS_AMMO_VALUE_DIVISOR, IPS_ITEM_QUALITY_PER_LEVEL, IPS_ITEM_TAG_PREFIX, IPS_ITEM_TAG_PREFIX_WIDTH, IPS_ITEM_TAG_GOLD_VALUE_OFFSET, IPS_ITEM_TAG_GOLD_VALUE_WIDTH, IPS_ITEM_TAG_FLAGS_OFFSET, IPS_ITEM_TAG_FLAGS_WIDTH, IPS_ITEM_TAG_PROPERTIES_OFFSET, IPS_PACKET_NAME_PREFIX, IPS_PACKET_NAME_PREFIX_LENGTH, IPS_ITEM_FLAG_IS_CURSED, IPS_FLEETING_ITEM_RESREF, Tesoro_ITEM_TAG

## ips_examen_inc.nss (225 lineas)
_Examinar items "vírgenes": reemplaza a la lupa (IPS + NWNX Events + NUI) | Autor: Claude para Reinos del Ocaso (12/2026). | Al examinar un item de adepto (IPS) que el jugador aun no conoce, NWNX_ON_EXAMINE_OBJECT_BEFORE (script rdo_ev_exam) cancela la ventana _
incluye: nwnx_events, ips_inc
- L21 `int IPS_examenCosto(object oItem)`
- L28 `string IPS_examenMaldiciones(object oItem, int nNivelMod, int nHabilidad)`
- L48 `void IPS_examenMarcarMaldito(object oItem, string sLista)`
- L60 `string IPS_examenTextoMaldito(string sLista)`
- L66 `int IPS_examenPuedePagar(object oPJ, object oItem)`
- L73 `void IPS_examenVentana(object oPJ, object oItem, string sTxt, int bOcultar, int nCosto)`
- L95 `void IPS_examenAbrir(object oPJ, object oItem)`
- L144 `void IPS_examenEvento()`
- L159 `void IPS_examenOnNui()`
consts: IPS_EXAMEN_VENTANA

## ips_features_inc.nss (614 lineas)
_Item Properties System | package: Item Properties System - features include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: random_inc
- L106 `string Get2DAStringAdapted(string s2DA, string sColumn, int nRow)`
- L118 `float IPS_Feature_calculateCost(int level, float factor, float exponent = 2.0)`
- L125 `float IPS_Feature_calculateLevel(float featurePoints, float factor, float exponent)`
- L140 `struct IPS_FeatureIntensityAndCost IPS_generateRandomIntensity(float remainingFeaturePoints, struct IPS_FeatureCostParams fcp, float probabilityDistributionModifier=0.25)`
- L168 `float IPS_Feature_getDamageModifier(int baseItemType)`
- L211 `struct IPS_FeatureCostParams IPS_Feature_AbilityBonus_getCostParams(int baseItemType)`
- L220 `struct IPS_FeatureCostParams IPS_Feature_BonusSavingThrow_getCostParams(int baseItemType, int saveBaseType)`
- L234 `struct IPS_FeatureCostParams IPS_Feature_DamageImmunityFisical_getCostParams(int baseItemType, int armor2daIndex)`
- L257 `struct IPS_FeatureCostParams IPS_Feature_DamageImmunityElemental_getCostParams(int baseItemType, int armor2daIndex)`
- L272 `struct IPS_FeatureCostParams IPS_Feature_SkillBonus_getCostParams(int baseItemType)`
- L281 `struct IPS_FeatureCostParams IPS_Feature_ACBonus_getCostParams(int baseItemType, int armor2daIndex)`
- L315 `struct IPS_FeatureCostParams IPS_Feature_Fortification_getCostParams(int baseItemType, int armor2daIndex)`
- L327 `struct IPS_FeatureCostParams IPS_Feature_WeightReduction_getCostParams(int baseItemType, int armor2daIndex)`
- L349 `struct IPS_FeatureCostParams IPS_Feature_AttackBonus_getCostParams(int baseItemType)`
- L373 `struct IPS_FeatureCostParams IPS_Feature_FisicalDamageBonus_getCostParams(int baseItemType)`
- L390 `struct IPS_FeatureCostParams IPS_Feature_ElementalDamageBonus_getCostParams(int baseItemType)`
- L407 `struct IPS_FeatureCostParams IPS_Feature_EnhancementBonus_getCostParams(int baseItemType)`
- L419 `struct IPS_FeatureCostParams IPS_Feature_MaxRangeStrengthMod_getCostParams(int baseItemType)`
- L434 `struct IPS_FeatureCostParams IPS_Feature_SpellSequencer_getCostParams(int baseItemType, int armor2daIndex)`
- L461 `struct IPS_FeatureCostParams IPS_Feature_VampiricRegeneration_getCostParams(int baseItemType)`
- L473 `struct IPS_FeatureCostParams IPS_Feature_UnlimitedAmmo_getCostParams(int baseItemType)`
- L489 `struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitArmorCastSpell_getCostParams(int baseItemType, float remainingFeaturePoints)`
- L539 `struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitWeaponProps_generateRandom(int baseItemType, float remainingFeaturePoints)`
- L585 `float IPS_Feature_Keen_getCost(int baseItemType)`
- L597 `float IPS_Feature_Feat_getCost(int baseItemType, int featId)`
- L134 struct `IPS_FeatureIntensityAndCost`
- L203 struct `IPS_FeatureCostParams`
- L481 struct `IPS_SpecialPropertyParamsAndCost`
consts: IPS_FEATURE_ID_AC_BONUS, IPS_FEATURE_ID_ATTACK_BONUS, IPS_FEATURE_ID_DAMAGE_BONUS_PHYSICAL, IPS_FEATURE_ID_DAMAGE_BONUS_ELEMENTAL, IPS_FEATURE_ID_ENHANCEMENT_BONUS, IPS_FEATURE_ID_MAX_RANGE_STRENGHT_MOD, IPS_FEATURE_ID_KEEN, IPS_FEATURE_ID_WEIGHT_REDUCTION, IPS_FEATURE_ID_VAMPIRIC_REGENERATION, IPS_FEATURE_ID_UNLIMITED_AMMO, IPS_FEATURE_ID_ON_HIT_ARMOR_CAST_SPELL, IPS_FEATURE_ID_ON_HIT_WEAPON_PROPS, IPS_FEATURE_ID_ABILITY_BEGIN, IPS_FEATURE_ID_ABILITY_BONUS_STR, IPS_FEATURE_ID_ABILITY_BONUS_DEX, IPS_FEATURE_ID_ABILITY_BONUS_CON, IPS_FEATURE_ID_ABILITY_BONUS_INT, IPS_FEATURE_ID_ABILITY_BONUS_WIS, IPS_FEATURE_ID_ABILITY_BONUS_CHA, IPS_FEATURE_ID_ABILITY_END, IPS_FEATURE_ID_BONUS_SAVES_BEGIN, IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL, IPS_FEATURE_ID_BONUS_SAVES_FORTITUDE, IPS_FEATURE_ID_BONUS_SAVES_WILL, IPS_FEATURE_ID_BONUS_SAVES_REFLEX, IPS_FEATURE_ID_BONUS_SAVES_END, IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_FISICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_BLUDGEONING, IPS_FEATURE_ID_DAMAGE_INMUNITY_PIERCING, IPS_FEATURE_ID_DAMAGE_INMUNITY_SLASHING, IPS_FEATURE_ID_DAMAGE_INMUNITY_SUBDUAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_PHYSICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_END_FISICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_ELEMENTAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_MAGICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_ACID, IPS_FEATURE_ID_DAMAGE_INMUNITY_COLD, IPS_FEATURE_ID_DAMAGE_INMUNITY_DIVINE, IPS_FEATURE_ID_DAMAGE_INMUNITY_ELECTRICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_FIRE ...

## ips_ict_dc_ondis.nss (6 lineas)
incluye: ips_ict_inc
- L3 `void main()`

## ips_ict_inc.nss (295 lineas)
_IPSystem - Item Convertion Tools | package: Item Properties System - standard to IPS conversor | Autor: Inquisidor | Descripcion: herramientas para convertir un item con propiedades standard, a uno con el_
incluye: ips_rpg_inc
- L31 `float IPS_ICT_calculateCost(int level, struct IPS_FeatureCostParams fcp)`
- L42 `void IPS_ICT_copyConverting_step2(object originalItem, object temporayItem, object destinationContainer, string descriptors, float propertiesQuality)`
- L66 `void IPS_ICT_copyConverting(object originalItem, object destinationContainer, object temporaryContainer)`
- L214 `void IPS_ICT_OriginalContainer_onDisturbed()`
- L284 `void IPS_ICT_DestinationContainer_onDisturbed()`
consts: IPS_ICT_ORIGINAL_CONTAINER_TAG_PREFIX, IPS_ICT_DESTINATION_CONTAINER_TAG_PREFIX, IPS_ICT_TEMPORARY_CONTAINER_TAG, IPS_ICT_CONTAINER_TAG_INDEX_WIDTH, IPS_ICT_destinationContainer_VN, IPS_ICT_originalContainer_VN, IPS_ICT_temporaryContainer_VN, IPS_ICT_original_VN, IPS_ICT_convertedCopy_VN

## ips_ict_oc_ondis.nss (6 lineas)
incluye: ips_ict_inc
- L3 `void main()`

## ips_inc.nss (790 lineas)
_Item Properties System | package: Item Properties System - include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: store_basic, ips_property_inc
- L59 `int IPS_Subject_getInspectSkill(object subject, int isAlreadyIdentified)`
- L92 `int IPS_Item_getIsVirgin(object item)`
- L100 `int IPS_Item_setIsVirgin(object item, int flag)`
- L115 `int IPS_Item_getIsKnown(object item)`
- L127 `int IPS_Item_setIsKnown(object item, int flag)`
- L146 `void IPS_Item_packetize(object item)`
- L156 `void IPS_Item_unpacketize(object item)`
- L166 `void IPS_Item_activateChosenProperties(object item, object subject, int filterValue, int filterMask=-1)`
- L189 `int IPS_Item_pasivateChosenProperties(object item, object subject, int filterValue, int filterMask=-1)`
- L214 `void IPS_Item_removeCurse(object item, object subject)`
- L241 `void IPS_Item_addOnCreationProperties(object item, string propertiesArray)`
- L255 `object IPS_Item_create(object destinationContainer, string baseItemTemplate, float baseItemQuality, struct Properties properties, int isForAStore=FALSE, int stackS)`
- L285 `struct Store_PermisoVenta IPS_onItemArrivesStore(object item, object cliente, int isEquiped)`
- L303 `int IPS_onItemDepartsStore(object item, object cliente, int isEquiped)`
- L318 `void IPS_Item_disableProperties(object item, object equiper)`
- L332 `void IPS_Item_enableProperties(object item, object equiper)`
- L365 `void IPS_Item_setAsKnown(object item, object equiper)`
- L396 `void IPS_Item_setAsUnknown(object item, object equiper=OBJECT_INVALID)`
- L417 `void IPS_Item_setAsUnknownIfNotPossessed()`
- L432 `struct IPS_ItemInspectionReport IPS_Item_inspect(object item, int levelModifier, int subjectInspectSkill)`
- L451 `void IPS_Item_debug(object item, object dm)`
- L505 `void IPS_Subject_refreshEquipedItemsInteractProperties(object subject, object unequipedItem)`
- L531 `void IPS_Subject_onEquip(object subject, object item)`
- L577 `void IPS_Subject_onUnequip(object subject, object item)`
- L635 `void IPS_Subject_onInspectItem(object subject, object item)`
- L728 `void IPS_Subject_refreshWeight(object subject)`
- L745 `void IPS_Subject_onOpenStore(object subject)`
- L774 `void IPS_Subject_onCloseStore(object subject)`
- L786 `void IPS_onModuleLoad()`
- L40 struct `IPS_ItemInspectionReport`
- L226 struct `Properties`
consts: IPS_FEAT_IS_VIRGIN, IPS_FEAT_IS_KNOWN, IPS_TEMPORARY_CONTAINER_TAG, IPS_ADJUSTMENTS_DATABASE, IPS_Subject_isInAStore_VN, IPS_Subject_storeRef_VN, IPS_Subject_ultimoItemInspeccionado_VN, IPS_Store_doesIdentifyItems_PN, IPS_temporaryContainer_PN, IPS_Item_isDisabled_VN, IPS_Item_lastEquipedSlotId_VN, IPS_Subject_isRemoveCurseInEffect_VN, IPS_Subject_isAutoReequipDisabled_VN

## ips_pj_inc.nss (212 lineas)
_Item Properties System - Pj handlers | package: Item Properties System - include | Autor: Inquisidor | Descripcion: handlers de para PJs_
incluye: ips_inc, ips_features_inc, cib_frente
- L15 `int IPS_Pj_fusionarAtaqueDano(object item, int bSoloProbar = FALSE)`
- L62 `void IPS_Pj_onWorldEnter(object pj)`
- L112 `void IPS_Pj_onAcquire(object acquirer, object item, object giver)`
- L155 `void IPS_Pj_onUnacquire(object subject, object item)`
- L173 `void IPS_Pj_onModuleEnter(object subject)`
- L195 `void IPS_Pj_onFugueEnter()`

## ips_property_inc.nss (1441 lineas)
_Item Properties System | package: Item Properties System - item properties include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: ips_basic_inc, confuse_itf, mod_inc, spc_itf
- L184 `string IPS_ItemProperty_build(int propertyIndex, int attributes, string parameters)`
- L201 `string IPS_ItemProperty_getDescriptorAt(int propertyIndex, object item)`
- L242 `string IPS_ItemProperty_AttackBonus_buildDescriptor(int bonus)`
- L245 `void IPS_ItemProperty_AttackBonus_apply(object item, object subject, string parameters)`
- L249 `void IPS_ItemProperty_AttackBonus_remove(object item, object subject, string parameters)`
- L255 `string IPS_ItemProperty_DamageBonus_buildDescriptor(int damageType, int damageQuantity)`
- L271 `void IPS_ItemProperty_DamageBonus_apply(object item, object subject, string parameters)`
- L280 `void IPS_ItemProperty_DamageBonus_remove(object item, object subject, string parameters)`
- L291 `string IPS_ItemProperty_BonusFeat_buildDescriptor(int featId)`
- L294 `void IPS_ItemProperty_BonusFeat_apply(object item, object subject, string parameters)`
- L299 `void IPS_ItemProperty_BonusFeat_remove(object item, object subject, string parameters)`
- L307 `string IPS_ItemProperty_MaxRangeStrengthMod_buildDescriptor(int modifier)`
- L310 `void IPS_ItemProperty_MaxRangeStrengthMod_apply(object item, object subject, string parameters)`
- L314 `void IPS_ItemProperty_MaxRangeStrengthMod_remove(object item, object subject, string parameters)`
- L320 `string IPS_ItemProperty_Keen_buildDescriptor()`
- L323 `void IPS_ItemProperty_Keen_apply(object item, object subject, string parameters)`
- L336 `void IPS_ItemProperty_Keen_remove(object item, object subject, string parameters)`
- L351 `string IPS_ItemProperty_CastSpell_buildDescriptor(int spellId, int numUsesId)`
- L354 `void IPS_ItemProperty_CastSpell_apply(object item, object subject, string parameters)`
- L360 `void IPS_ItemProperty_CastSpell_remove(object item, object subject, string parameters)`
- L369 `string IPS_ItemProperty_OnHitCastSpell_buildDescriptor(int spellId, int level)`
- L372 `void IPS_ItemProperty_OnHitCastSpell_apply(object item, object subject, string parameters)`
- L377 `void IPS_ItemProperty_OnHitCastSpell_remove(object item, object subject, string parameters)`
- L387 `string IPS_ItemProperty_OnHitProps_buildDescriptor(int propertyId, int saveDC, int specialParam)`
- L390 `void IPS_ItemProperty_OnHitProps_apply(object item, object subject, string parameters)`
- L396 `void IPS_ItemProperty_OnHitProps_remove(object item, object subject, string parameters)`
- L403 `string IPS_ItemProperty_AbilityBonus_buildDescriptor(int abilityId, int bonus)`
- L406 `void IPS_ItemProperty_AbilityBonus_apply(object item, object subject, string parameters)`
- L422 `void IPS_ItemProperty_AbilityBonus_remove(object item, object subject, string parameters)`
- L432 `string IPS_ItemProperty_BonusSavingThrow_buildDescriptor(int saveBaseType, int bonus)`
- L435 `void IPS_ItemProperty_BonusSavingThrow_applySpecific(object item, object subject, int saveBaseType, int bonus)`
- L448 `void IPS_ItemProperty_BonusSavingThrow_apply(object item, object subject, string parameters)`
- L459 `void IPS_ItemProperty_BonusSavingThrow_removeSpecific(object item, object subject, int saveBaseType)`
- L465 `void IPS_ItemProperty_BonusSavingThrow_remove(object item, object subject, string parameters)`
- L478 `string IPS_ItemProperty_ACBonus_buildDescriptor(int bonus)`
- L481 `void IPS_ItemProperty_ACBonus_apply(object item, object subject, string parameters)`
- L485 `void IPS_ItemProperty_ACBonus_remove(object item, object subject, string parameters)`
- L491 `string IPS_ItemProperty_EnhancementBonus_buildDescriptor(int bonus)`
- L494 `void IPS_ItemProperty_EnhancementBonus_apply(object item, object subject, string parameters)`
- L498 `void IPS_ItemProperty_EnhancementBonus_remove(object item, object subject, string parameters)`
- L505 `string IPS_ItemProperty_VampiricRegeneration_buildDescriptor(int amount)`
- L508 `void IPS_ItemProperty_VampiricRegeneration_apply(object item, object subject, string parameters)`
- L512 `void IPS_ItemProperty_VampiricRegeneration_remove(object item, object subject, string parameters)`
- L519 `string IPS_ItemProperty_UnlimitedAmmo_buildDescriptor(int ammoDamageId)`
- L527 `void IPS_ItemProperty_UnlimitedAmmo_apply(object item, object subject, string parameters)`
- L531 `void IPS_ItemProperty_UnlimitedAmmo_remove(object item, object subject, string parameters)`
- L537 `string IPS_ItemProperty_SkillBonus_buildDescriptor(int skillId, int bonus)`
- L540 `void IPS_ItemProperty_SkillBonus_apply(object item, object subject, string parameters)`
- L556 `void IPS_ItemProperty_SkillBonus_remove(object item, object subject, string parameters)`
- L567 `string IPS_ItemProperty_WeightReduction_buildDescriptor(int reductionIdx)`
- L570 `void IPS_ItemProperty_WeightReduction_apply(object item, object subject, string parameters)`
- L574 `void IPS_ItemProperty_WeightReduction_remove(object item, object subject, string parameters)`
- L582 `string IPS_ItemProperty_DamageImmunityFisical_buildDescriptor(int damageType, int percentageIdx)`
- L585 `void IPS_ItemProperty_DamageImmunityFisical_apply(object item, object subject, string parameters)`
- L603 `void IPS_ItemProperty_DamageImmunityFisical_remove(object item, object subject, string parameters)`
- L616 `string IPS_ItemProperty_DamageImmunityElemental_buildDescriptor(int damageType, int percentageIdx)`
- L619 `void IPS_ItemProperty_DamageImmunityElemental_apply(object item, object subject, string parameters)`
- L636 `void IPS_ItemProperty_DamageImmunityElemental_remove(object item, object subject, string parameters)`
- L650 `string IPS_ItemProperty_Fortification_buildDescriptor(int percentageIdx)`
- L653 `void IPS_ItemProperty_Fortification_routine(int percentage, int isOn)`
- L668 `void IPS_ItemProperty_Fortification_apply(object item, object subject, string parameters)`
- L683 `void IPS_ItemProperty_Fortification_remove(object item, object subject, string parameters)`
- L687 `string IPS_ItemProperty_Fortification_inspect(object item, string parameters, int baseIdentifyDC, int subjectInspectSkill)`
- L704 `string IPS_ItemProperty_ConfusionCurse_buildDescriptor()`
- L707 `void IPS_ItemProperty_ConfusionCurse_routine(object item, int previousDamage, int wasUnderEffect)`
- L756 `void IPS_ItemProperty_ConfusionCurse_startRuotine(object item, object subject)`
- L850 `string IPS_ItemProperty_HostilityCurse_buildDescriptor()`
- L854 `void IPS_ItemProperty_HostilityCurse_perform(object item, int willDc)`
- L879 `void IPS_ItemProperty_HostilityCurse_routine(object item, int willDc)`
- L935 `void IPS_ItemProperty_HostilityCurse_startRuotine(object item, object subject)`
- L1034 `string IPS_ItemProperty_BloodlustCurse_buildDescriptor()`
- L1040 `int IPS_ItemProperty_BloodlustCurse_limiteMinutos(object item, object subject)`
- L1048 `void IPS_ItemProperty_BloodlustCurse_routine(object item)`
- L1092 `void IPS_ItemProperty_BloodlustCurse_startRuotine(object item, object subject)`
- L1176 `int IPS_ItemProperty_getAttributes(string propertyDescriptor)`
- L1180 `void IPS_ItemProperty_apply(string itemProperty, object item, object subject)`
- L1262 `void IPS_ItemProperty_remove(string itemProperty, object item, object subject)`
- L1341 `string IPS_ItemProperty_inspect(string itemProperty, object item, int levelModifier, int inspectSkill)`
- L1424 `void IPS_ItemProperty_removeCurse(string itemProperty, object item, object subject)`
consts: IPS_Item_hasBeenTriedToRemove_VN, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_AWARE, IPS_ItemProperty_Attribute_IS_INTERACT, IPS_ItemProperty_Attribute_IS_IRREMOVABLE, IPS_ItemProperty_Attribute_BE_STATIC, IPS_ItemProperty_Attribute_BE_DYNAMIC, IPS_ItemProperty_Attribute_BE_AWARE, IPS_ItemProperty_Attribute_BE_INTERACT, IPS_ItemProperty_Attribute_BE_IRREMOVABLE, IPS_ItemProperty_INDEX_OFFSET, IPS_ItemProperty_INDEX_WIDTH, IPS_ItemProperty_ATTRIBUTES_OFFSET, IPS_ItemProperty_ATTRIBUTES_WIDTH, IPS_ItemProperty_PARAMETERS_OFFSET, IPS_ItemProperty_PARAMETERS_WIDTH, IPS_ItemProperty_TOTAL_WIDTH, IPS_ItemProperty_MAX_NUMBER_OF_PROPERTIES, IPS_ItemProperty_Index_ATTACK_BONUS, IPS_ItemProperty_Index_DAMAGE_BONUS, IPS_ItemProperty_Index_BONUS_FEAT, IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD, IPS_ItemProperty_Index_KEEN, IPS_ItemProperty_Index_CAST_SPELL, IPS_ItemProperty_Index_ABILITY_BONUS, IPS_ItemProperty_Index_BONUS_SAVING_THROW, IPS_ItemProperty_Index_AC_BONUS, IPS_ItemProperty_Index_ENHANCEMENT_BONUS, IPS_ItemProperty_Index_SKILL_BONUS, IPS_ItemProperty_Index_WEIGHT_REDUCTION, IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL, IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL, IPS_ItemProperty_Index_FORTIFICATION, IPS_ItemProperty_Index_CONFUSION, IPS_ItemProperty_Index_HOSTILITY, IPS_ItemProperty_Index_UNLIMITED_AMMO, IPS_ItemProperty_Index_VAMPIRIC_REGENERATION, IPS_ItemProperty_Index_ON_HIT_CAST_SPELL, IPS_ItemProperty_Index_ON_HIT_PROPS, IPS_ItemProperty_Index_BLOODLUST ...

## ips_rpg_inc.nss (314 lineas)
_Item Properties System - Random Properties Generator | package: Item Properties System - Random Properties Generator - include | Autor: Inquisidor | Descripcion: funciones que generan propiedades para items._
incluye: ips_features_inc, ips_inc, inc_item_props
- L17 `string IPS_RPG_quitarDescriptor(string descriptores, string descriptor)`
- L28 `struct Properties IPS_Item_generateRandomProperties(float desiredQuality, struct WeightedSelector featureDie, int baseItemType, int armor2daIndex=-1)`

## ips_rtg_inc.nss (455 lineas)
_Item Properties System - Random Treasure Generator | package: Item Properties System - Random Treasure Generator - include | Autor: Inquisidor | Descripcion: funciones que generan items con propiedades al azar._
incluye: ips_rpg_inc
- L11 `object IPS_Item_build(object container, string baseItemTemplate, int baseItemType, float baseItemGoldValue, int packSize, float desiredLevel, struct WeightedSelec)`
- L36 `string IPS_RTG_takeTemplate(string descriptor, int offset=1, int width=16)`
- L69 `object IPS_Item_generateMeleeWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L110 `object IPS_Item_generateRangedWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L145 `object IPS_Item_generateThrowingWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L162 `object IPS_Item_generateArrowsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L169 `object IPS_Item_generateBoltsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L176 `object IPS_Item_generateBulletsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L209 `object IPS_Item_generateArmor(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L237 `object IPS_Item_generateSmallShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L251 `object IPS_Item_generateLargeShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L265 `object IPS_Item_generateTowerShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L279 `object IPS_Item_generateShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L290 `object IPS_Item_generateNecklace(object container, float desiredLevel, int isForAStore=FALSE)`
- L305 `object IPS_Item_generateRing(object container, float desiredLevel, int isForAStore=FALSE)`
- L322 `object IPS_Item_generateHelmet(object container, float desiredLevel, int isForAStore=FALSE)`
- L347 `object IPS_Item_generateBracer(object container, float desiredLevel, int isForAStore=FALSE)`
- L365 `object IPS_Item_generateCloack(object container, float desiredLevel, int isForAStore=FALSE)`
- L388 `object IPS_Item_generateBelt(object container, float desiredLevel, int isForAStore=FALSE)`
- L404 `object IPS_Item_generateBoots(object container, float desiredLevel, int isForAStore=FALSE)`
- L435 `object IPS_Item_generateMusicInstrument(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
consts: IPS_AMMO_PACK_SIZE, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_1, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_2, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_3, MeleeWeaponDescriptor_TEMPLATE_OFFSET, MeleeWeaponDescriptor_TEMPLATE_WIDTH, MeleeWeaponDescriptor_GOLD_VALUE_OFFSET, MeleeWeaponDescriptor_GOLD_VALUE_WIDTH, MeleeWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, MeleeWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, MeleeWeaponDescriptor_TOTAL_WIDTH, ALL_RANGED_WEAPONS_DESCRIPTORS_ARRAY, RangedWeaponDescriptor_TEMPLATE_OFFSET, RangedWeaponDescriptor_TEMPLATE_WIDTH, RangedWeaponDescriptor_GOLD_VALUE_OFFSET, RangedWeaponDescriptor_GOLD_VALUE_WIDTH, RangedWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, RangedWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, RangedWeaponDescriptor_TOTAL_WIDTH, ALL_THROWING_WEAPONS_DESCRIPTORS_ARRAY, ThrowingWeaponDescriptor_TEMPLATE_OFFSET, ThrowingWeaponDescriptor_TEMPLATE_WIDTH, ThrowingWeaponDescriptor_GOLD_VALUE_OFFSET, ThrowingWeaponDescriptor_GOLD_VALUE_WIDTH, ThrowingWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, ThrowingWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, ThrowingWeaponDescriptor_TOTAL_WIDTH, ROBE_ARMOR_DESCRIPTORS_ARRAY, LIGHT_ARMOR_DESCRIPTORS_ARRAY, MEDIUM_ARMOR_DESCRIPTORS_ARRAY, HEAVY_ARMOR_DESCRIPTORS_ARRAY, ArmorDescriptor_TEMPLATE_OFFSET, ArmorDescriptor_TEMPLATE_WIDTH, ArmorDescriptor_GOLD_VALUE_OFFSET, ArmorDescriptor_GOLD_VALUE_WIDTH, ArmorDescriptor_DEFENSE_OFFSET, ArmorDescriptor_DEFENSE_WIDTH, ArmorDescriptor_TOTAL_WIDTH, ALL_MUSIC_INSTRUMENTS_DESCRIPTORS_ARRAY_1, MusicInstrumentDescriptor_TEMPLATE_OFFSET ...

