# Indice de `ips` (generado de bbd39cc4; regenerar: `python3 -I scripts/rdo.py indice`)

## ips_basic_inc.nss (236 lineas)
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
- L189 `float IPS_Item_getAvanceTasacion(object item, object sujeto)`
- L194 `int IPS_Item_getApparentGoldValue(object item, object inspector)`
- L206 `void IPS_Item_adjustGoldValue(object item, object inspector=OBJECT_INVALID)`
- L223 `void IPS_Subject_removePropertyOfAllEquipedItems(object subject, int propertyPrimaryType, int propertySecundaryType)`
consts: IPS_ITEM_VALUE_PER_LEVEL, IPS_ITEM_CR_TO_LEVEL_EXPONENT, IPS_ITEM_LEVEL_TO_CR_EXPONENT, IPS_AMMO_VALUE_DIVISOR, IPS_ITEM_QUALITY_PER_LEVEL, IPS_ITEM_TAG_PREFIX, IPS_ITEM_TAG_PREFIX_WIDTH, IPS_ITEM_TAG_GOLD_VALUE_OFFSET, IPS_ITEM_TAG_GOLD_VALUE_WIDTH, IPS_ITEM_TAG_FLAGS_OFFSET, IPS_ITEM_TAG_FLAGS_WIDTH, IPS_ITEM_TAG_PROPERTIES_OFFSET, IPS_PACKET_NAME_PREFIX, IPS_PACKET_NAME_PREFIX_LENGTH, IPS_ITEM_FLAG_IS_CURSED, IPS_FLEETING_ITEM_RESREF, Tesoro_ITEM_TAG

## ips_examen_inc.nss (226 lineas)
_Examinar items "vírgenes": reemplaza a la lupa (IPS + NWNX Events + NUI) | Autor: Claude para Reinos del Ocaso (12/2026). | Al examinar un item de adepto (IPS) que el jugador aun no conoce, NWNX_ON_EXAMINE_OBJECT_BEFORE (script rdo_ev_exam) cancela la ventana _
incluye: nw_inc_nui, nwnx_events, ips_inc
- L21 `int IPS_examenCosto(object oItem)`
- L28 `string IPS_examenMaldiciones(object oItem, int nNivelMod, int nHabilidad)`
- L48 `void IPS_examenMarcarMaldito(object oItem, string sLista)`
- L60 `string IPS_examenTextoMaldito(string sLista)`
- L66 `int IPS_examenPuedePagar(object oPJ, object oItem)`
- L73 `void IPS_examenVentana(object oPJ, object oItem, string sTxt, int bOcultar, int nCosto)`
- L95 `void IPS_examenAbrir(object oPJ, object oItem)`
- L148 `void IPS_examenEvento()`
- L163 `void IPS_examenOnNui()`
consts: IPS_EXAMEN_VENTANA

## ips_features_inc.nss (689 lineas)
_Item Properties System | package: Item Properties System - features include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: random_inc
- L113 `string Get2DAStringAdapted(string s2DA, string sColumn, int nRow)`
- L125 `float IPS_Feature_calculateCost(int level, float factor, float exponent = 2.0)`
- L132 `float IPS_Feature_calculateLevel(float featurePoints, float factor, float exponent)`
- L149 `float IPS_Curva_puntos(float nivel)`
- L155 `int IPS_Curva_escalones(float cr)`
- L167 `int IPS_Curva_escalonesDeNueve(float cr)`
- L187 `struct IPS_FeatureCostParams IPS_Curva_params(float peso, int maxLevel)`
- L206 `struct IPS_FeatureIntensityAndCost IPS_generateRandomIntensity(float remainingFeaturePoints, struct IPS_FeatureCostParams fcp, float probabilityDistributionModifier=0.25)`
- L235 `float IPS_Feature_pesoAtaque(int baseItemType)`
- L250 `float IPS_Feature_pesoDano(int baseItemType)`
- L286 `float IPS_Feature_comprimirPeso(float peso, float daga, float mandoble, float espadaLarga)`
- L293 `float IPS_Feature_getAttackModifier(int baseItemType)`
- L299 `float IPS_Feature_getDamageModifier(int baseItemType)`
- L310 `struct IPS_FeatureCostParams IPS_Feature_AbilityBonus_getCostParams(int baseItemType)`
- L315 `struct IPS_FeatureCostParams IPS_Feature_BonusSavingThrow_getCostParams(int baseItemType, int saveBaseType)`
- L324 `float IPS_Feature_pesoArmadura(int armor2daIndex)`
- L329 `struct IPS_FeatureCostParams IPS_Feature_DamageImmunityFisical_getCostParams(int baseItemType, int armor2daIndex)`
- L354 `struct IPS_FeatureCostParams IPS_Feature_DamageImmunityElemental_getCostParams(int baseItemType, int armor2daIndex)`
- L372 `struct IPS_FeatureCostParams IPS_Feature_SkillBonus_getCostParams(int baseItemType)`
- L380 `struct IPS_FeatureCostParams IPS_Feature_ACBonus_getCostParams(int baseItemType, int armor2daIndex)`
- L415 `struct IPS_FeatureCostParams IPS_Feature_Fortification_getCostParams(int baseItemType, int armor2daIndex)`
- L427 `struct IPS_FeatureCostParams IPS_Feature_WeightReduction_getCostParams(int baseItemType, int armor2daIndex)`
- L441 `struct IPS_FeatureCostParams IPS_Feature_AttackBonus_getCostParams(int baseItemType)`
- L451 `struct IPS_FeatureCostParams IPS_Feature_FisicalDamageBonus_getCostParams(int baseItemType)`
- L468 `struct IPS_FeatureCostParams IPS_Feature_ElementalDamageBonus_getCostParams(int baseItemType)`
- L474 `struct IPS_FeatureCostParams IPS_Feature_EnhancementBonus_getCostParams(int baseItemType)`
- L484 `struct IPS_FeatureCostParams IPS_Feature_MaxRangeStrengthMod_getCostParams(int baseItemType)`
- L502 `struct IPS_FeatureCostParams IPS_Feature_MassiveCritical_getCostParams(int baseItemType)`
- L513 `struct IPS_FeatureCostParams IPS_Feature_SpellResistance_getCostParams(int baseItemType, int armor2daIndex)`
- L532 `float IPS_Feature_Vorpal_getCost(int baseItemType)`
- L539 `struct IPS_FeatureCostParams IPS_Feature_SpellSequencer_getCostParams(int baseItemType, int armor2daIndex)`
- L562 `struct IPS_FeatureCostParams IPS_Feature_VampiricRegeneration_getCostParams(int baseItemType)`
- L571 `struct IPS_FeatureCostParams IPS_Feature_Regeneration_getCostParams(int baseItemType)`
- L584 `struct IPS_FeatureCostParams IPS_Feature_IntelligentWeapon_getCostParams(int baseItemType)`
- L596 `struct IPS_FeatureCostParams IPS_Feature_DancingWeapon_getCostParams(int baseItemType)`
- L609 `struct IPS_FeatureCostParams IPS_Feature_ExtraSlots_getCostParams(int baseItemType)`
- L620 `struct IPS_FeatureCostParams IPS_Feature_UnlimitedAmmo_getCostParams(int baseItemType)`
- L633 `struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitArmorCastSpell_getCostParams(int baseItemType, float remainingFeaturePoints)`
- L646 `struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitWeaponProps_generateRandom(int baseItemType, float remainingFeaturePoints)`
- L663 `float IPS_Feature_Keen_getCost(int baseItemType)`
- L671 `float IPS_Feature_Feat_getCost(int baseItemType, int featId)`
- L180 struct `IPS_FeatureCostParams`
- L200 struct `IPS_FeatureIntensityAndCost`
- L625 struct `IPS_SpecialPropertyParamsAndCost`
consts: IPS_FEATURE_ID_AC_BONUS, IPS_FEATURE_ID_ATTACK_BONUS, IPS_FEATURE_ID_DAMAGE_BONUS_PHYSICAL, IPS_FEATURE_ID_DAMAGE_BONUS_ELEMENTAL, IPS_FEATURE_ID_ENHANCEMENT_BONUS, IPS_FEATURE_ID_MAX_RANGE_STRENGHT_MOD, IPS_FEATURE_ID_KEEN, IPS_FEATURE_ID_WEIGHT_REDUCTION, IPS_FEATURE_ID_VAMPIRIC_REGENERATION, IPS_FEATURE_ID_UNLIMITED_AMMO, IPS_FEATURE_ID_ON_HIT_ARMOR_CAST_SPELL, IPS_FEATURE_ID_ON_HIT_WEAPON_PROPS, IPS_FEATURE_ID_MASSIVE_CRITICAL, IPS_FEATURE_ID_VORPAL, IPS_FEATURE_ID_SPELL_RESISTANCE, IPS_FEATURE_ID_INTELLIGENT_WEAPON, IPS_FEATURE_ID_DANCING_WEAPON, IPS_FEATURE_ID_EXTRA_SLOTS, IPS_FEATURE_ID_REGENERATION, IPS_FEATURE_ID_ABILITY_BEGIN, IPS_FEATURE_ID_ABILITY_BONUS_STR, IPS_FEATURE_ID_ABILITY_BONUS_DEX, IPS_FEATURE_ID_ABILITY_BONUS_CON, IPS_FEATURE_ID_ABILITY_BONUS_INT, IPS_FEATURE_ID_ABILITY_BONUS_WIS, IPS_FEATURE_ID_ABILITY_BONUS_CHA, IPS_FEATURE_ID_ABILITY_END, IPS_FEATURE_ID_BONUS_SAVES_BEGIN, IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL, IPS_FEATURE_ID_BONUS_SAVES_FORTITUDE, IPS_FEATURE_ID_BONUS_SAVES_WILL, IPS_FEATURE_ID_BONUS_SAVES_REFLEX, IPS_FEATURE_ID_BONUS_SAVES_END, IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_FISICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_BLUDGEONING, IPS_FEATURE_ID_DAMAGE_INMUNITY_PIERCING, IPS_FEATURE_ID_DAMAGE_INMUNITY_SLASHING, IPS_FEATURE_ID_DAMAGE_INMUNITY_SUBDUAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_PHYSICAL, IPS_FEATURE_ID_DAMAGE_INMUNITY_END_FISICAL ...

## ips_ict_dc_ondis.nss (6 lineas)
incluye: ips_ict_inc
- L3 `void main()`

## ips_ict_inc.nss (300 lineas)
_IPSystem - Item Convertion Tools | package: Item Properties System - standard to IPS conversor | Autor: Inquisidor | Descripcion: herramientas para convertir un item con propiedades standard, a uno con el_
incluye: ips_rpg_inc
- L31 `float IPS_ICT_calculateCost(int level, struct IPS_FeatureCostParams fcp)`
- L42 `void IPS_ICT_copyConverting_step2(object originalItem, object temporayItem, object destinationContainer, string descriptors, float propertiesQuality)`
- L66 `void IPS_ICT_copyConverting(object originalItem, object destinationContainer, object temporaryContainer)`
- L219 `void IPS_ICT_OriginalContainer_onDisturbed()`
- L289 `void IPS_ICT_DestinationContainer_onDisturbed()`
consts: IPS_ICT_ORIGINAL_CONTAINER_TAG_PREFIX, IPS_ICT_DESTINATION_CONTAINER_TAG_PREFIX, IPS_ICT_TEMPORARY_CONTAINER_TAG, IPS_ICT_CONTAINER_TAG_INDEX_WIDTH, IPS_ICT_destinationContainer_VN, IPS_ICT_originalContainer_VN, IPS_ICT_temporaryContainer_VN, IPS_ICT_original_VN, IPS_ICT_convertedCopy_VN

## ips_ict_oc_ondis.nss (6 lineas)
incluye: ips_ict_inc
- L3 `void main()`

## ips_inc.nss (804 lineas)
_Item Properties System | package: Item Properties System - include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: store_basic, ips_property_inc, inc_ca_arma
- L60 `int IPS_Subject_getInspectSkill(object subject, int isAlreadyIdentified)`
- L93 `int IPS_Item_getIsVirgin(object item)`
- L101 `int IPS_Item_setIsVirgin(object item, int flag)`
- L116 `int IPS_Item_getIsKnown(object item)`
- L128 `int IPS_Item_setIsKnown(object item, int flag)`
- L147 `void IPS_Item_packetize(object item)`
- L157 `void IPS_Item_unpacketize(object item)`
- L167 `void IPS_Item_activateChosenProperties(object item, object subject, int filterValue, int filterMask=-1)`
- L190 `int IPS_Item_pasivateChosenProperties(object item, object subject, int filterValue, int filterMask=-1)`
- L215 `void IPS_Item_removeCurse(object item, object subject)`
- L242 `void IPS_Item_addOnCreationProperties(object item, string propertiesArray)`
- L254 `void IPS_Item_marcarCaEscudo(object item)`
- L267 `object IPS_Item_create(object destinationContainer, string baseItemTemplate, float baseItemQuality, struct Properties properties, int isForAStore=FALSE, int stackS)`
- L298 `struct Store_PermisoVenta IPS_onItemArrivesStore(object item, object cliente, int isEquiped)`
- L316 `int IPS_onItemDepartsStore(object item, object cliente, int isEquiped)`
- L331 `void IPS_Item_disableProperties(object item, object equiper)`
- L345 `void IPS_Item_enableProperties(object item, object equiper)`
- L378 `void IPS_Item_setAsKnown(object item, object equiper)`
- L410 `void IPS_Item_setAsUnknown(object item, object equiper=OBJECT_INVALID)`
- L431 `void IPS_Item_setAsUnknownIfNotPossessed()`
- L446 `struct IPS_ItemInspectionReport IPS_Item_inspect(object item, int levelModifier, int subjectInspectSkill)`
- L465 `void IPS_Item_debug(object item, object dm)`
- L519 `void IPS_Subject_refreshEquipedItemsInteractProperties(object subject, object unequipedItem)`
- L545 `void IPS_Subject_onEquip(object subject, object item)`
- L591 `void IPS_Subject_onUnequip(object subject, object item)`
- L649 `void IPS_Subject_onInspectItem(object subject, object item)`
- L742 `void IPS_Subject_refreshWeight(object subject)`
- L759 `void IPS_Subject_onOpenStore(object subject)`
- L788 `void IPS_Subject_onCloseStore(object subject)`
- L800 `void IPS_onModuleLoad()`
- L41 struct `IPS_ItemInspectionReport`
- L227 struct `Properties`
consts: IPS_FEAT_IS_VIRGIN, IPS_FEAT_IS_KNOWN, IPS_TEMPORARY_CONTAINER_TAG, IPS_ADJUSTMENTS_DATABASE, IPS_Subject_isInAStore_VN, IPS_Subject_storeRef_VN, IPS_Subject_ultimoItemInspeccionado_VN, IPS_Store_doesIdentifyItems_PN, IPS_temporaryContainer_PN, IPS_Item_isDisabled_VN, IPS_Item_lastEquipedSlotId_VN, IPS_Subject_isRemoveCurseInEffect_VN, IPS_Subject_isAutoReequipDisabled_VN

## ips_pj_inc.nss (281 lineas)
_Item Properties System - Pj handlers | package: Item Properties System - include | Autor: Inquisidor | Descripcion: handlers de para PJs_
incluye: ips_inc, ips_features_inc, cib_frente
- L15 `int IPS_Pj_fusionarAtaqueDano(object item, int bSoloProbar = FALSE)`
- L62 `int IPS_Pj_fusionarSalvaciones(object item, int bSoloProbar = FALSE)`
- L93 `int IPS_Pj_fusionar(object item, int bSoloProbar = FALSE)`
- L103 `int IPS_Pj_claseConjuros(object item, object pj, int bSoloProbar=FALSE)`
- L125 `void IPS_Pj_onWorldEnter(object pj)`
- L179 `void IPS_Pj_onAcquire(object acquirer, object item, object giver)`
- L224 `void IPS_Pj_onUnacquire(object subject, object item)`
- L242 `void IPS_Pj_onModuleEnter(object subject)`
- L264 `void IPS_Pj_onFugueEnter()`

## ips_property_inc.nss (1752 lineas)
_Item Properties System | package: Item Properties System - item properties include | Autor: Inquisidor | Descripcion: sistema manejador de propiedades de items._
incluye: ips_basic_inc, confuse_itf, mod_inc, spc_itf
- L184 `string IPS_ItemProperty_build(int propertyIndex, int attributes, string parameters)`
- L201 `string IPS_ItemProperty_getDescriptorAt(int propertyIndex, object item)`
- L248 `string IPS_ItemProperty_AttackBonus_buildDescriptor(int bonus)`
- L251 `void IPS_ItemProperty_AttackBonus_apply(object item, object subject, string parameters)`
- L255 `void IPS_ItemProperty_AttackBonus_remove(object item, object subject, string parameters)`
- L261 `string IPS_ItemProperty_DamageBonus_buildDescriptor(int damageType, int damageQuantity)`
- L277 `void IPS_ItemProperty_DamageBonus_apply(object item, object subject, string parameters)`
- L286 `void IPS_ItemProperty_DamageBonus_remove(object item, object subject, string parameters)`
- L297 `string IPS_ItemProperty_BonusFeat_buildDescriptor(int featId)`
- L300 `void IPS_ItemProperty_BonusFeat_apply(object item, object subject, string parameters)`
- L305 `void IPS_ItemProperty_BonusFeat_remove(object item, object subject, string parameters)`
- L313 `string IPS_ItemProperty_MaxRangeStrengthMod_buildDescriptor(int modifier)`
- L316 `void IPS_ItemProperty_MaxRangeStrengthMod_apply(object item, object subject, string parameters)`
- L320 `void IPS_ItemProperty_MaxRangeStrengthMod_remove(object item, object subject, string parameters)`
- L326 `string IPS_ItemProperty_Keen_buildDescriptor()`
- L329 `void IPS_ItemProperty_Keen_apply(object item, object subject, string parameters)`
- L342 `void IPS_ItemProperty_Keen_remove(object item, object subject, string parameters)`
- L357 `string IPS_ItemProperty_CastSpell_buildDescriptor(int spellId, int numUsesId)`
- L360 `void IPS_ItemProperty_CastSpell_apply(object item, object subject, string parameters)`
- L366 `void IPS_ItemProperty_CastSpell_remove(object item, object subject, string parameters)`
- L375 `string IPS_ItemProperty_OnHitCastSpell_buildDescriptor(int spellId, int level)`
- L378 `void IPS_ItemProperty_OnHitCastSpell_apply(object item, object subject, string parameters)`
- L383 `void IPS_ItemProperty_OnHitCastSpell_remove(object item, object subject, string parameters)`
- L393 `string IPS_ItemProperty_OnHitProps_buildDescriptor(int propertyId, int saveDC, int specialParam)`
- L396 `void IPS_ItemProperty_OnHitProps_apply(object item, object subject, string parameters)`
- L402 `void IPS_ItemProperty_OnHitProps_remove(object item, object subject, string parameters)`
- L409 `string IPS_ItemProperty_AbilityBonus_buildDescriptor(int abilityId, int bonus)`
- L412 `void IPS_ItemProperty_AbilityBonus_apply(object item, object subject, string parameters)`
- L428 `void IPS_ItemProperty_AbilityBonus_remove(object item, object subject, string parameters)`
- L438 `string IPS_ItemProperty_BonusSavingThrow_buildDescriptor(int saveBaseType, int bonus)`
- L441 `void IPS_ItemProperty_BonusSavingThrow_applySpecific(object item, object subject, int saveBaseType, int bonus)`
- L456 `void IPS_ItemProperty_BonusSavingThrow_applyUniversal(object item, object subject, int bonus)`
- L481 `void IPS_ItemProperty_BonusSavingThrow_apply(object item, object subject, string parameters)`
- L489 `void IPS_ItemProperty_BonusSavingThrow_removeSpecific(object item, object subject, int saveBaseType)`
- L495 `void IPS_ItemProperty_BonusSavingThrow_remove(object item, object subject, string parameters)`
- L510 `string IPS_ItemProperty_ACBonus_buildDescriptor(int bonus)`
- L513 `void IPS_ItemProperty_ACBonus_apply(object item, object subject, string parameters)`
- L517 `void IPS_ItemProperty_ACBonus_remove(object item, object subject, string parameters)`
- L523 `string IPS_ItemProperty_EnhancementBonus_buildDescriptor(int bonus)`
- L526 `void IPS_ItemProperty_EnhancementBonus_apply(object item, object subject, string parameters)`
- L530 `void IPS_ItemProperty_EnhancementBonus_remove(object item, object subject, string parameters)`
- L537 `string IPS_ItemProperty_VampiricRegeneration_buildDescriptor(int amount)`
- L540 `void IPS_ItemProperty_VampiricRegeneration_apply(object item, object subject, string parameters)`
- L544 `void IPS_ItemProperty_VampiricRegeneration_remove(object item, object subject, string parameters)`
- L551 `string IPS_ItemProperty_Regeneration_buildDescriptor(int amount)`
- L554 `void IPS_ItemProperty_Regeneration_apply(object item, object subject, string parameters)`
- L567 `void IPS_ItemProperty_Regeneration_remove(object item, object subject, string parameters)`
- L577 `void IPS_ItemProperty_DancingWeapon_apply(object item)`
- L582 `void IPS_ItemProperty_DancingWeapon_remove(object item)`
- L595 `void IPS_ItemProperty_IntelligentWeapon_apply(object item, object subject, string parameters)`
- L602 `int IPS_ArmaInteligente_famaRequerida(int nivel)`
- L608 `string IPS_ItemProperty_IntelligentWeapon_buildDescriptor(int nivel)`
- L612 `string IPS_ItemProperty_DancingWeapon_buildDescriptor()`
- L620 `string IPS_ItemProperty_ExtraSlots_buildDescriptor(int paso, int nClase)`
- L625 `int IPS_ExtraSlots_maximoDeClase(int nClase)`
- L634 `int IPS_ExtraSlots_claseDe(object oPJ, int paso)`
- L659 `string IPS_ExtraSlots_nombre(string parameters)`
- L676 `void IPS_ItemProperty_ExtraSlots_apply(object item, object subject, string parameters)`
- L695 `void IPS_ItemProperty_ExtraSlots_remove(object item, object subject, string parameters)`
- L712 `string IPS_ItemProperty_MassiveCritical_buildDescriptor(int nivel)`
- L716 `int IPS_ItemProperty_MassiveCritical_dados(int baseItemType, int nivel)`
- L745 `void IPS_ItemProperty_MassiveCritical_apply(object item, object subject, string parameters)`
- L749 `void IPS_ItemProperty_MassiveCritical_remove(object item, object subject, string parameters)`
- L756 `string IPS_ItemProperty_SpellResistance_buildDescriptor(int nivel)`
- L759 `void IPS_ItemProperty_SpellResistance_apply(object item, object subject, string parameters)`
- L763 `void IPS_ItemProperty_SpellResistance_remove(object item, object subject, string parameters)`
- L770 `string IPS_ItemProperty_UnlimitedAmmo_buildDescriptor(int ammoDamageId)`
- L779 `void IPS_ItemProperty_UnlimitedAmmo_apply(object item, object subject, string parameters)`
- L783 `void IPS_ItemProperty_UnlimitedAmmo_remove(object item, object subject, string parameters)`
- L789 `string IPS_ItemProperty_SkillBonus_buildDescriptor(int skillId, int bonus)`
- L792 `void IPS_ItemProperty_SkillBonus_apply(object item, object subject, string parameters)`
- L808 `void IPS_ItemProperty_SkillBonus_remove(object item, object subject, string parameters)`
- L819 `string IPS_ItemProperty_WeightReduction_buildDescriptor(int reductionIdx)`
- L824 `string IPS_ItemProperty_WeightReduction_buildPorNivel(int nivel)`
- L827 `void IPS_ItemProperty_WeightReduction_apply(object item, object subject, string parameters)`
- L831 `void IPS_ItemProperty_WeightReduction_remove(object item, object subject, string parameters)`
- L839 `string IPS_ItemProperty_DamageImmunityFisical_buildDescriptor(int damageType, int percentageIdx)`
- L842 `void IPS_ItemProperty_DamageImmunityFisical_apply(object item, object subject, string parameters)`
- L860 `void IPS_ItemProperty_DamageImmunityFisical_remove(object item, object subject, string parameters)`
- L873 `string IPS_ItemProperty_DamageImmunityElemental_buildDescriptor(int damageType, int percentageIdx)`
- L876 `void IPS_ItemProperty_DamageImmunityElemental_apply(object item, object subject, string parameters)`
- L893 `void IPS_ItemProperty_DamageImmunityElemental_remove(object item, object subject, string parameters)`
- L907 `string IPS_ItemProperty_Fortification_buildDescriptor(int percentageIdx)`
- L910 `void IPS_ItemProperty_Fortification_routine(int percentage, int isOn)`
- L925 `void IPS_ItemProperty_Fortification_apply(object item, object subject, string parameters)`
- L940 `void IPS_ItemProperty_Fortification_remove(object item, object subject, string parameters)`
- L944 `string IPS_ItemProperty_Fortification_inspect(object item, string parameters, int baseIdentifyDC, int subjectInspectSkill)`
- L961 `string IPS_ItemProperty_ConfusionCurse_buildDescriptor()`
- L964 `void IPS_ItemProperty_ConfusionCurse_routine(object item, int previousDamage, int wasUnderEffect)`
- L1013 `void IPS_ItemProperty_ConfusionCurse_startRuotine(object item, object subject)`
- L1107 `string IPS_ItemProperty_HostilityCurse_buildDescriptor()`
- L1111 `void IPS_ItemProperty_HostilityCurse_perform(object item, int willDc)`
- L1136 `void IPS_ItemProperty_HostilityCurse_routine(object item, int willDc)`
- L1192 `void IPS_ItemProperty_HostilityCurse_startRuotine(object item, object subject)`
- L1291 `string IPS_ItemProperty_BloodlustCurse_buildDescriptor()`
- L1297 `int IPS_ItemProperty_BloodlustCurse_limiteMinutos(object item, object subject)`
- L1305 `void IPS_ItemProperty_BloodlustCurse_routine(object item)`
- L1349 `void IPS_ItemProperty_BloodlustCurse_startRuotine(object item, object subject)`
- L1433 `int IPS_ItemProperty_getAttributes(string propertyDescriptor)`
- L1437 `void IPS_ItemProperty_apply(string itemProperty, object item, object subject)`
- L1537 `void IPS_ItemProperty_remove(string itemProperty, object item, object subject)`
- L1634 `string IPS_ItemProperty_inspect(string itemProperty, object item, int levelModifier, int inspectSkill)`
- L1735 `void IPS_ItemProperty_removeCurse(string itemProperty, object item, object subject)`
consts: IPS_Item_hasBeenTriedToRemove_VN, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_AWARE, IPS_ItemProperty_Attribute_IS_INTERACT, IPS_ItemProperty_Attribute_IS_IRREMOVABLE, IPS_ItemProperty_Attribute_BE_STATIC, IPS_ItemProperty_Attribute_BE_DYNAMIC, IPS_ItemProperty_Attribute_BE_AWARE, IPS_ItemProperty_Attribute_BE_INTERACT, IPS_ItemProperty_Attribute_BE_IRREMOVABLE, IPS_ItemProperty_INDEX_OFFSET, IPS_ItemProperty_INDEX_WIDTH, IPS_ItemProperty_ATTRIBUTES_OFFSET, IPS_ItemProperty_ATTRIBUTES_WIDTH, IPS_ItemProperty_PARAMETERS_OFFSET, IPS_ItemProperty_PARAMETERS_WIDTH, IPS_ItemProperty_TOTAL_WIDTH, IPS_ItemProperty_MAX_NUMBER_OF_PROPERTIES, IPS_ItemProperty_Index_ATTACK_BONUS, IPS_ItemProperty_Index_DAMAGE_BONUS, IPS_ItemProperty_Index_BONUS_FEAT, IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD, IPS_ItemProperty_Index_KEEN, IPS_ItemProperty_Index_CAST_SPELL, IPS_ItemProperty_Index_ABILITY_BONUS, IPS_ItemProperty_Index_BONUS_SAVING_THROW, IPS_ItemProperty_Index_AC_BONUS, IPS_ItemProperty_Index_ENHANCEMENT_BONUS, IPS_ItemProperty_Index_SKILL_BONUS, IPS_ItemProperty_Index_WEIGHT_REDUCTION, IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL, IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL, IPS_ItemProperty_Index_FORTIFICATION, IPS_ItemProperty_Index_CONFUSION, IPS_ItemProperty_Index_HOSTILITY, IPS_ItemProperty_Index_UNLIMITED_AMMO, IPS_ItemProperty_Index_VAMPIRIC_REGENERATION, IPS_ItemProperty_Index_ON_HIT_CAST_SPELL, IPS_ItemProperty_Index_ON_HIT_PROPS, IPS_ItemProperty_Index_BLOODLUST ...

## ips_rpg_inc.nss (438 lineas)
_Item Properties System - Random Properties Generator | package: Item Properties System - Random Properties Generator - include | Autor: Inquisidor | Descripcion: funciones que generan propiedades para items._
incluye: ips_features_inc, ips_inc, inc_item_props
- L17 `string IPS_RPG_quitarDescriptor(string descriptores, string descriptor)`
- L29 `struct IPS_FeatureCostParams IPS_RPG_tope(struct IPS_FeatureCostParams fcp, int escalones)`
- L37 `struct WeightedSelector IPS_RPG_quitarAlGolpear(struct WeightedSelector featureDie)`
- L44 `struct Properties IPS_Item_generateRandomProperties(float desiredQuality, struct WeightedSelector featureDie, int baseItemType, int armor2daIndex=-1, float crGate=99.0)`

## ips_rtg_inc.nss (482 lineas)
_Item Properties System - Random Treasure Generator | package: Item Properties System - Random Treasure Generator - include | Autor: Inquisidor | Descripcion: funciones que generan items con propiedades al azar._
incluye: ips_rpg_inc
- L11 `object IPS_Item_build(object container, string baseItemTemplate, int baseItemType, float baseItemGoldValue, int packSize, float desiredLevel, struct WeightedSelec)`
- L40 `string IPS_RTG_takeTemplate(string descriptor, int offset=1, int width=16)`
- L76 `object IPS_Item_generateMeleeWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L125 `object IPS_Item_generateRangedWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L164 `object IPS_Item_generateThrowingWeapon(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L181 `object IPS_Item_generateArrowsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L188 `object IPS_Item_generateBoltsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L195 `object IPS_Item_generateBulletsPack(object container, float desiredLevel, int isForAStore=FALSE)`
- L228 `object IPS_Item_generateArmor(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
- L257 `object IPS_Item_generateSmallShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L272 `object IPS_Item_generateLargeShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L287 `object IPS_Item_generateTowerShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L302 `object IPS_Item_generateShield(object container, float desiredLevel, int isForAStore=FALSE)`
- L313 `object IPS_Item_generateNecklace(object container, float desiredLevel, int isForAStore=FALSE)`
- L329 `object IPS_Item_generateRing(object container, float desiredLevel, int isForAStore=FALSE)`
- L348 `object IPS_Item_generateHelmet(object container, float desiredLevel, int isForAStore=FALSE)`
- L373 `object IPS_Item_generateBracer(object container, float desiredLevel, int isForAStore=FALSE)`
- L391 `object IPS_Item_generateCloack(object container, float desiredLevel, int isForAStore=FALSE)`
- L414 `object IPS_Item_generateBelt(object container, float desiredLevel, int isForAStore=FALSE)`
- L431 `object IPS_Item_generateBoots(object container, float desiredLevel, int isForAStore=FALSE)`
- L462 `object IPS_Item_generateMusicInstrument(object container, float desiredLevel, string baseItemsDescriptorsArray, int isForAStore=FALSE)`
consts: IPS_AMMO_PACK_SIZE, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_1, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_2, ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_3, MeleeWeaponDescriptor_TEMPLATE_OFFSET, MeleeWeaponDescriptor_TEMPLATE_WIDTH, MeleeWeaponDescriptor_GOLD_VALUE_OFFSET, MeleeWeaponDescriptor_GOLD_VALUE_WIDTH, MeleeWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, MeleeWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, MeleeWeaponDescriptor_TOTAL_WIDTH, IPS_ARMA_INTELIGENTE_EN_BOTIN, ALL_RANGED_WEAPONS_DESCRIPTORS_ARRAY, RangedWeaponDescriptor_TEMPLATE_OFFSET, RangedWeaponDescriptor_TEMPLATE_WIDTH, RangedWeaponDescriptor_GOLD_VALUE_OFFSET, RangedWeaponDescriptor_GOLD_VALUE_WIDTH, RangedWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, RangedWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, RangedWeaponDescriptor_TOTAL_WIDTH, ALL_THROWING_WEAPONS_DESCRIPTORS_ARRAY, ThrowingWeaponDescriptor_TEMPLATE_OFFSET, ThrowingWeaponDescriptor_TEMPLATE_WIDTH, ThrowingWeaponDescriptor_GOLD_VALUE_OFFSET, ThrowingWeaponDescriptor_GOLD_VALUE_WIDTH, ThrowingWeaponDescriptor_BASE_ITEM_TYPE_OFFSET, ThrowingWeaponDescriptor_BASE_ITEM_TYPE_WIDTH, ThrowingWeaponDescriptor_TOTAL_WIDTH, ROBE_ARMOR_DESCRIPTORS_ARRAY, LIGHT_ARMOR_DESCRIPTORS_ARRAY, MEDIUM_ARMOR_DESCRIPTORS_ARRAY, HEAVY_ARMOR_DESCRIPTORS_ARRAY, ArmorDescriptor_TEMPLATE_OFFSET, ArmorDescriptor_TEMPLATE_WIDTH, ArmorDescriptor_GOLD_VALUE_OFFSET, ArmorDescriptor_GOLD_VALUE_WIDTH, ArmorDescriptor_DEFENSE_OFFSET, ArmorDescriptor_DEFENSE_WIDTH, ArmorDescriptor_TOTAL_WIDTH, ALL_MUSIC_INSTRUMENTS_DESCRIPTORS_ARRAY_1 ...

