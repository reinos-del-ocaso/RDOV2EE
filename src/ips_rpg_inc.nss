/******************* Item Properties System - Random Properties Generator ********
package: Item Properties System - Random Properties Generator - include
Autor: Inquisidor
Descripcion: funciones que generan propiedades para items.
*******************************************************************************/
#include "IPS_Features_inc"
#include "IPS_inc"
#include "inc_item_props"


////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////// Item generators //////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////

// (12/2026) Quita de una cadena de descriptores (de ancho fijo IPS_ItemProperty_TOTAL_WIDTH) la primera aparicion alineada de 'descriptor'.
string IPS_RPG_quitarDescriptor( string descriptores, string descriptor );
string IPS_RPG_quitarDescriptor( string descriptores, string descriptor ) {
    int nLargo = GetStringLength( descriptores );
    int i;
    for( i = 0; i + IPS_ItemProperty_TOTAL_WIDTH <= nLargo; i += IPS_ItemProperty_TOTAL_WIDTH ) {
        if( GetSubString( descriptores, i, IPS_ItemProperty_TOTAL_WIDTH ) == descriptor )
            return GetStringLeft( descriptores, i ) + GetStringRight( descriptores, nLargo - i - IPS_ItemProperty_TOTAL_WIDTH );
    }
    return descriptores;
}

// (12/2026) limita el maximo de una propiedad a los escalones habilitados por el CR del encuentro
struct IPS_FeatureCostParams IPS_RPG_tope( struct IPS_FeatureCostParams fcp, int escalones );
struct IPS_FeatureCostParams IPS_RPG_tope( struct IPS_FeatureCostParams fcp, int escalones ) {
    if( fcp.maxLevel > escalones )
        fcp.maxLevel = escalones < 0 ? 0 : escalones;
    return fcp;
}

// (12/2026) quita del dado las propiedades que se excluyen entre si: efectos al golpear, vorpal y regeneracion vampirica
struct WeightedSelector IPS_RPG_quitarAlGolpear( struct WeightedSelector featureDie );
struct WeightedSelector IPS_RPG_quitarAlGolpear( struct WeightedSelector featureDie ) {
    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_ON_HIT_WEAPON_PROPS );
    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_VORPAL );
    return WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_VAMPIRIC_REGENERATION );
}

struct Properties IPS_Item_generateRandomProperties( float desiredQuality, struct WeightedSelector featureDie, int baseItemType, int armor2daIndex=-1, float crGate=99.0 );
struct Properties IPS_Item_generateRandomProperties( float desiredQuality, struct WeightedSelector featureDie, int baseItemType, int armor2daIndex=-1, float crGate=99.0 ) {
    int nEsc = IPS_Curva_escalones( crGate );
    int nEsc9 = IPS_Curva_escalonesDeNueve( crGate );
    int bCr9 = crGate + 0.01 >= 9.0;
    struct Properties properties;
//    SendMessageToPC( GetFirstPC(), "desiredQuality="+FloatToString(desiredQuality)+", baseItemType="+IntToString(baseItemType) );
    float remainingFeaturePoints = desiredQuality;
    float curseQualityBonus = 0.0;
    int numberOfPropertiesApplied = 0;
    // (12/2026) para fusionar ataque + dano fisico en encantamiento: nivel y costo de cada uno, y el tipo de dano
    int nAtaqueNivel = 0;
    int nDanoNivel = 0;
    int nDanoTipo = 0;
    float fAtaqueCosto = 0.0;
    float fDanoCosto = 0.0;
    // (12/2026) para fusionar las tres salvaciones especificas en la universal (tipos 1..3)
    int nFortaleza = 0;
    int nVoluntad = 0;
    int nReflejos = 0;
    float fSalvacionesCosto = 0.0;
//    int borrame = 0;
    while( remainingFeaturePoints > 0.0 && featureDie.totalWeight > 0 && numberOfPropertiesApplied < IPS_ItemProperty_MAX_NUMBER_OF_PROPERTIES ) {
        int entry = WeightedDie_throw( featureDie );
//        SendMessageToPC( GetFirstPC(), "entry="+IntToString(entry) ); //+", featureDie="+featureDie.array );

        // le agrega la abilidad correspondiente
        if( IPS_FEATURE_ID_ABILITY_BEGIN <= entry && entry <= IPS_FEATURE_ID_ABILITY_END ) {
            struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_AbilityBonus_getCostParams( baseItemType ), nEsc ) );
            if( stlc.intensity > 0 ) {
                remainingFeaturePoints -= stlc.cost;
                properties.onEquipDescriptors += IPS_ItemProperty_AbilityBonus_buildDescriptor( entry - IPS_FEATURE_ID_ABILITY_BEGIN, stlc.intensity );
                // (12/2026) una sola caracteristica por objeto
                int nCara;
                for( nCara = IPS_FEATURE_ID_ABILITY_BEGIN; nCara <= IPS_FEATURE_ID_ABILITY_END; nCara++ )
                    featureDie = WeightedDie_removeFace( featureDie, nCara );
            }

        }
        // le agrega la salvacion correspondiente
        else if( IPS_FEATURE_ID_BONUS_SAVES_BEGIN <= entry && entry <= IPS_FEATURE_ID_BONUS_SAVES_END ) {
            struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_BonusSavingThrow_getCostParams( baseItemType, entry - IPS_FEATURE_ID_BONUS_SAVES_BEGIN ), nEsc ) );
            if( stlc.intensity > 0 ) {
                remainingFeaturePoints -= stlc.cost;
                properties.onEquipDescriptors += IPS_ItemProperty_BonusSavingThrow_buildDescriptor( entry - IPS_FEATURE_ID_BONUS_SAVES_BEGIN, stlc.intensity );
                if( entry != IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL ) {
                    fSalvacionesCosto += stlc.cost;
                    if( entry == IPS_FEATURE_ID_BONUS_SAVES_FORTITUDE ) nFortaleza = stlc.intensity;
                    else if( entry == IPS_FEATURE_ID_BONUS_SAVES_WILL ) nVoluntad = stlc.intensity;
                    else nReflejos = stlc.intensity;
                }
                if( entry == IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL )
                    featureDie = WeightedDie_removeFace( WeightedDie_removeFace( WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_BONUS_SAVES_FORTITUDE ), IPS_FEATURE_ID_BONUS_SAVES_WILL ), IPS_FEATURE_ID_BONUS_SAVES_REFLEX );  // excluyente con las salvaciones simples: BONUS_SAVES_FORTITUDE, BONUS_SAVES_REFLEX, y BONUS_SAVES_WILL
                else
                    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL ); // excluyente con BONUS_SAVES_UNIVERSAL
            }
        }
        // le agrega inmunidad porcentual al daño fisico correspondiente
        else if( IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_FISICAL <= entry && entry <= IPS_FEATURE_ID_DAMAGE_INMUNITY_END_FISICAL ) {
            struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_DamageImmunityFisical_getCostParams( baseItemType, armor2daIndex ), nEsc9 ) );
            if( stlc.intensity > 0 ) {
                remainingFeaturePoints -= stlc.cost;
                properties.onEquipDescriptors += IPS_ItemProperty_DamageImmunityFisical_buildDescriptor( entry - IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_FISICAL, stlc.intensity );
            }

        }
        // le agrega inmunidad porcentual a el daño elemental correspondiente
        else if( IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_ELEMENTAL <= entry && entry <= IPS_FEATURE_ID_DAMAGE_INMUNITY_END_ELEMENTAL ) {
            struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_DamageImmunityElemental_getCostParams( baseItemType, armor2daIndex ), nEsc9 ) );
            if( stlc.intensity > 0 ) {
                remainingFeaturePoints -= stlc.cost;
                properties.onEquipDescriptors += IPS_ItemProperty_DamageImmunityElemental_buildDescriptor( entry - IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_ELEMENTAL, stlc.intensity );
            }

        }
        // le agrega el skill parry
        else if( entry == IPS_FEATURE_ID_SKILL_PARRY ) {
            if( numberOfPropertiesApplied == 0 ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_SkillBonus_getCostParams( baseItemType ), 2*nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_SkillBonus_buildDescriptor( entry - IPS_FEATURE_ID_SKILL_BEGIN, stlc.intensity );
                }
            }
        }
        // le agrega el skill correspondiente
        else if( IPS_FEATURE_ID_SKILL_BEGIN <= entry && entry <= IPS_FEATURE_ID_SKILL_END ) {
            struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_SkillBonus_getCostParams( baseItemType ), 2*nEsc ) );
            if( stlc.intensity > 0 ) {
                remainingFeaturePoints -= stlc.cost;
                properties.onEquipDescriptors += IPS_ItemProperty_SkillBonus_buildDescriptor( entry - IPS_FEATURE_ID_SKILL_BEGIN, stlc.intensity );
            }
        } else switch( entry ) {

            case IPS_FEATURE_ID_AC_BONUS: { // le agrega defleccion
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_ACBonus_getCostParams( baseItemType, armor2daIndex ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_ACBonus_buildDescriptor( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_ATTACK_BONUS: { // agrega precicion (attack bonus)
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_AttackBonus_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_AttackBonus_buildDescriptor( stlc.intensity );
                    nAtaqueNivel = stlc.intensity;
                    fAtaqueCosto = stlc.cost;
                    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_ENHANCEMENT_BONUS ); // esta propiedad excluye a enhancement bonus
                }
            } break;

            case IPS_FEATURE_ID_DAMAGE_BONUS_PHYSICAL: { // agregan daño fisico (damage bonus: BLUDGEONING, PIERCING, o SLASHING ).
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_FisicalDamageBonus_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    int damageType; //El tipo de daño elegido es el mismo que agrega el hechizo "enchant weapon", cosa de que al aplicarse el hechizo sobre un ítem con esta propiedad, no se sumen los bonos.
                    switch( StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) ) ) {
                        case 1:     damageType = IP_CONST_DAMAGETYPE_PIERCING;      break;
                        case 2:     damageType = IP_CONST_DAMAGETYPE_BLUDGEONING;   break;
                        case 3:     damageType = IP_CONST_DAMAGETYPE_SLASHING;      break;
                        case 4:     damageType = IP_CONST_DAMAGETYPE_SLASHING;      break;
                        case 5:     damageType = IP_CONST_DAMAGETYPE_PIERCING;      break;
                        default:    WriteTimestampedLogEntry("IPS_Item_generateRandomProperties: Error, unreachable in case 02, baseItemType="+IntToString(baseItemType) ); break;
                    }
                    properties.onEquipDescriptors += IPS_ItemProperty_DamageBonus_buildDescriptor( damageType, stlc.intensity );
                    nDanoNivel = stlc.intensity;
                    nDanoTipo = damageType;
                    fDanoCosto = stlc.cost;
                    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_ENHANCEMENT_BONUS );  // esta propiedad excluye a enhancement bonus
                }
            } break;

            case IPS_FEATURE_ID_DAMAGE_BONUS_ELEMENTAL: { // agrega daño elemental ( damage bonus: ACID, ELECTRICAL, COLD, o FIRE ).
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_ElementalDamageBonus_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    int elemDamageType;
                    switch( Random(4) ) {
                        case 0: elemDamageType = IP_CONST_DAMAGETYPE_ACID;      break;
                        case 1: elemDamageType = IP_CONST_DAMAGETYPE_COLD;      break;
                        case 2: elemDamageType = IP_CONST_DAMAGETYPE_ELECTRICAL;break;
                        case 3: elemDamageType = IP_CONST_DAMAGETYPE_FIRE;      break;
                    }
                    properties.onEquipDescriptors += IPS_ItemProperty_DamageBonus_buildDescriptor( elemDamageType, stlc.intensity + DAMAGE_BONUS_1d4 - 1 ); // (12/2026) 1->1d4, 2->1d6, 3->1d8, 4->1d10, 5->2d6
                }
            } break;

            case IPS_FEATURE_ID_ENHANCEMENT_BONUS: { // encanta el arma (enhancement bonus)
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_EnhancementBonus_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_EnhancementBonus_buildDescriptor( stlc.intensity );
                    featureDie = WeightedDie_removeFace( WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_ATTACK_BONUS ), IPS_FEATURE_ID_DAMAGE_BONUS_PHYSICAL ); // esta propiedad excluye a attack bonus y fisical damage bonus
                }
            } break;

            case IPS_FEATURE_ID_MAX_RANGE_STRENGHT_MOD: { // aumenta el limitador de daño por modificador de fuerza (mighty)
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_MaxRangeStrengthMod_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_MaxRangeStrengthMod_buildDescriptor( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_VAMPIRIC_REGENERATION: { // da regeneracion vampirica
                if( numberOfPropertiesApplied <= 1 ) { // solo agregar si hasta el momento se aplicó a lo sumo una propiead
                    struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_VampiricRegeneration_getCostParams( baseItemType ), nEsc ) );
                    if( stlc.intensity > 0 ) {
                        remainingFeaturePoints -= stlc.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_VampiricRegeneration_buildDescriptor( stlc.intensity );
                        featureDie = IPS_RPG_quitarAlGolpear( featureDie );
                    }
                }
            } break;

            case IPS_FEATURE_ID_REGENERATION: { // (12/2026) regeneracion normal (amuletos, anillos, cinturones): solo si es la primera propiedad
                if( numberOfPropertiesApplied == 0 ) {
                    struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_Regeneration_getCostParams( baseItemType ), nEsc - 2 ) );
                    if( stlc.intensity > 0 ) {
                        remainingFeaturePoints -= stlc.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_Regeneration_buildDescriptor( stlc.intensity );
                    }
                }
            } break;

            case IPS_FEATURE_ID_INTELLIGENT_WEAPON: { // (12/2026) como la regeneracion: solo si es la primera propiedad
                if( numberOfPropertiesApplied == 0 ) {
                    struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_IntelligentWeapon_getCostParams( baseItemType ), nEsc - 2 ) );
                    if( stlc.intensity > 0 ) {
                        remainingFeaturePoints -= stlc.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_IntelligentWeapon_buildDescriptor( stlc.intensity );
                    }
                }
            } break;

            case IPS_FEATURE_ID_DANCING_WEAPON: { // (12/2026) solo si es la primera propiedad
                if( numberOfPropertiesApplied == 0 ) {
                    struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_DancingWeapon_getCostParams( baseItemType ), nEsc - 2 ) );
                    if( stlc.intensity > 0 ) {
                        remainingFeaturePoints -= stlc.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_DancingWeapon_buildDescriptor();
                    }
                }
            } break;

            case IPS_FEATURE_ID_EXTRA_SLOTS: { // (12/2026) conjuros extra (anillos): grupos desde CR 12, 15 y 17; la clase se ajusta al adquirirlo
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_ExtraSlots_getCostParams( baseItemType ), 3*(nEsc - 2) ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_ExtraSlots_buildDescriptor( stlc.intensity, IP_CONST_CLASS_WIZARD );
                    featureDie = WeightedDie_removeFace( featureDie, IPS_FEATURE_ID_EXTRA_SLOTS ); // una sola vez por anillo
                }
            } break;

            case IPS_FEATURE_ID_UNLIMITED_AMMO: { // da municiones ilimitadas: +1..+5, o 1d6 elemental (vale como +2)
                struct IPS_FeatureCostParams fcpAmmo = IPS_RPG_tope( IPS_Feature_UnlimitedAmmo_getCostParams( baseItemType ), nEsc );
                if( bCr9 && Random(4) == 0 ) {
                    float cost = IPS_Feature_calculateCost( 2, fcpAmmo.factor, fcpAmmo.exponent );
                    if( fcpAmmo.maxLevel >= 2 && remainingFeaturePoints >= cost ) {
                        remainingFeaturePoints -= cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_UnlimitedAmmo_buildDescriptor( 6 + Random(3) );
                        break;
                    }
                }
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, fcpAmmo );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_UnlimitedAmmo_buildDescriptor( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_MASSIVE_CRITICAL: { // (12/2026) criticos masivos
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_MassiveCritical_getCostParams( baseItemType ), nEsc ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_MassiveCritical_buildDescriptor( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_SPELL_RESISTANCE: { // (12/2026) resistencia a conjuros: 10 desde CR 12 hasta 20 desde CR 17
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_SpellResistance_getCostParams( baseItemType, armor2daIndex ), FloatToInt( crGate + 0.01 ) - 11 ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_SpellResistance_buildDescriptor( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_VORPAL: { // (12/2026) vorpal: armas cortantes, desde CR 17
                float cost = IPS_Feature_Vorpal_getCost( baseItemType );
                if( crGate + 0.01 >= 17.0 && remainingFeaturePoints >= cost ) {
                    remainingFeaturePoints -= cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_OnHitProps_buildDescriptor( IP_CONST_ONHIT_VORPAL, IP_CONST_ONHIT_SAVEDC_14, 0 );
                    featureDie = IPS_RPG_quitarAlGolpear( featureDie );
                }
            } break;

            case IPS_FEATURE_ID_KEEN: { // afila el arma. Solo válido para armas de hoja.
                float cost = IPS_Feature_Keen_getCost( baseItemType );
                if( bCr9 && remainingFeaturePoints >= cost ) {
                    remainingFeaturePoints -= cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_Keen_buildDescriptor();
                }
            } break;

            case IPS_FEATURE_ID_WEIGHT_REDUCTION: { // le reduce el peso
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_Feature_WeightReduction_getCostParams( baseItemType, armor2daIndex ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onCreationDescriptors += IPS_ItemProperty_WeightReduction_buildPorNivel( stlc.intensity );
                }
            } break;

            case IPS_FEATURE_ID_CAST_SPELL_CONTINGENCY: { // le agrega contingencia de spells (spell sequencer)
                struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_SpellSequencer_getCostParams( baseItemType, armor2daIndex ), nEsc - 2 ) );
                if( stlc.intensity > 0 ) {
                    remainingFeaturePoints -= stlc.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_CastSpell_buildDescriptor( 520+stlc.intensity, IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE); // capacity: 521 -> 1 spell, 522 -> 2 spells, 523 -> 3 spells
                    properties.onEquipDescriptors += IPS_ItemProperty_CastSpell_buildDescriptor( 524, IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE); // 524 spells reset
                }
            } break;

            case IPS_FEATURE_ID_ARMOR_FORTIFICATION: { // le agrega fortificacion (inmunidad a criticos): 1->10%, 2->20%, ..., 9->90%
                if( numberOfPropertiesApplied ==0  ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                    struct IPS_FeatureIntensityAndCost stlc = IPS_generateRandomIntensity( remainingFeaturePoints, IPS_RPG_tope( IPS_Feature_Fortification_getCostParams( baseItemType, armor2daIndex ), nEsc9 ) );
                    if( stlc.intensity > 0 ) {
                        remainingFeaturePoints -= stlc.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_Fortification_buildDescriptor( stlc.intensity );
                    }
                }
            } break;

            case IPS_FEATURE_ID_CONFUSION_ON_DAMAGE: { // agrega la maldicion confusion al recibir daño
                if( numberOfPropertiesApplied == 0 ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                    desiredQuality += IPS_Feature_ConfusionCurse_QUALITY_BONUS;
                    remainingFeaturePoints += IPS_Feature_ConfusionCurse_QUALITY_BONUS;
                    curseQualityBonus += IPS_Feature_ConfusionCurse_QUALITY_BONUS;
                    properties.onEquipDescriptors += IPS_ItemProperty_ConfusionCurse_buildDescriptor();
                    properties.flags |= IPS_ITEM_FLAG_IS_CURSED;
                }
            } break;

            case IPS_FEATURE_ID_HOSTILITY_BY_PARTNERS: { // agrega la maldicion hostilidad por parte de los compañeros de equipo
                if( numberOfPropertiesApplied == 0 ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                    desiredQuality += IPS_Feature_HostilityCurse_QUALITY_BONUS;
                    remainingFeaturePoints += IPS_Feature_HostilityCurse_QUALITY_BONUS;
                    curseQualityBonus += IPS_Feature_HostilityCurse_QUALITY_BONUS;
                    properties.onEquipDescriptors += IPS_ItemProperty_HostilityCurse_buildDescriptor();
                    properties.flags |= IPS_ITEM_FLAG_IS_CURSED;
                }
            } break;

            case IPS_FEATURE_ID_BLOODLUST: { // (12/2026) agrega la maldicion sed de sangre
                if( numberOfPropertiesApplied == 0 ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                    desiredQuality += IPS_Feature_BloodlustCurse_QUALITY_BONUS;
                    remainingFeaturePoints += IPS_Feature_BloodlustCurse_QUALITY_BONUS;
                    curseQualityBonus += IPS_Feature_BloodlustCurse_QUALITY_BONUS;
                    properties.onEquipDescriptors += IPS_ItemProperty_BloodlustCurse_buildDescriptor();
                    properties.flags |= IPS_ITEM_FLAG_IS_CURSED;
                }
            } break;

            case IPS_FEATURE_ID_BONUS_FEAT_GREATER_CLEAVE: { // agrega clava superior
                if( numberOfPropertiesApplied == 0 ) { // solo agregar si hasta el momento no se aplicó ninguna propiead
                    float cost = IPS_Feature_Feat_getCost( baseItemType, 260  ); //IP_CONST_FEAT_GREATER_CLEAVE
                    if( bCr9 && remainingFeaturePoints >= cost ) {
                        remainingFeaturePoints -= cost;
                        properties.onCreationDescriptors += IPS_ItemProperty_BonusFeat_buildDescriptor( IP_CONST_FEAT_CLEAVE );
                        properties.onCreationDescriptors += IPS_ItemProperty_BonusFeat_buildDescriptor( 260 ); // 260 = IP_CONST_FEAT_GREATER_CLEAVE
                    }
                }
            } break;

            case IPS_FEATURE_ID_ON_HIT_ARMOR_CAST_SPELL: { // le agrega el "on hit cast spell" correspondiente
                if( numberOfPropertiesApplied <= 1 ) { // solo agregar si hasta el momento se aplicó a lo sumo una propiead
                    struct IPS_SpecialPropertyParamsAndCost sppac = IPS_Feature_OnHitArmorCastSpell_getCostParams( baseItemType, remainingFeaturePoints );
                    if( bCr9 && sppac.intensity > 0 ) {
                        remainingFeaturePoints -= sppac.cost;
                        properties.onEquipDescriptors += IPS_ItemProperty_OnHitCastSpell_buildDescriptor( sppac.subtype, sppac.intensity );
                    }
                }
            } break;

            case IPS_FEATURE_ID_ON_HIT_WEAPON_PROPS: { // le agrega el "on hit properties" correspondiente
                struct IPS_SpecialPropertyParamsAndCost sppac = IPS_Feature_OnHitWeaponProps_generateRandom( baseItemType, remainingFeaturePoints );
                if( bCr9 && sppac.intensity > 0 ) {
                    remainingFeaturePoints -= sppac.cost;
                    properties.onEquipDescriptors += IPS_ItemProperty_OnHitProps_buildDescriptor( sppac.subtype, sppac.intensity-1, sppac.specialParam );
                    featureDie = IPS_RPG_quitarAlGolpear( featureDie );
                }
            } break;

            default:
                WriteTimestampedLogEntry( "IPS_Item_generateRandomProperties: error, invalid die face:"+IntToString( entry ) );

        }
        featureDie = WeightedDie_removeFace( featureDie, entry );
        numberOfPropertiesApplied = ( GetStringLength(properties.onEquipDescriptors)+GetStringLength(properties.onCreationDescriptors) )/IPS_ItemProperty_TOTAL_WIDTH;
//        if( numberOfPropertiesApplied == borrame )
//            SendMessageToPC( GetFirstPC(), "IPS_Item_generateRandomProperties: itemType="+IntToString(baseItemType)+", entry="+IntToString(entry)+", descriptors="+properties.onEquipDescriptors );
//        borrame = numberOfPropertiesApplied;
    }
    // (12/2026) si salieron ataque y dano fisico con una diferencia de a lo sumo 1 nivel, se fusionan en un encantamiento del nivel mayor (siempre hacia arriba).
    // El encantamiento cuesta (factor ataque + factor dano) * nivel^2: la fusion puede costar algo mas que las dos propiedades; el costo extra suma a la calidad del item.
    if( nAtaqueNivel > 0 && nDanoNivel > 0 && abs( nAtaqueNivel - nDanoNivel ) <= 1 ) {
        int nEnc = nAtaqueNivel > nDanoNivel ? nAtaqueNivel : nDanoNivel;
        struct IPS_FeatureCostParams fcpEnc = IPS_Feature_EnhancementBonus_getCostParams( baseItemType );
        if( fcpEnc.maxLevel >= nEnc ) {
            properties.onEquipDescriptors = IPS_RPG_quitarDescriptor( properties.onEquipDescriptors, IPS_ItemProperty_AttackBonus_buildDescriptor( nAtaqueNivel ) );
            properties.onEquipDescriptors = IPS_RPG_quitarDescriptor( properties.onEquipDescriptors, IPS_ItemProperty_DamageBonus_buildDescriptor( nDanoTipo, nDanoNivel ) );
            properties.onEquipDescriptors += IPS_ItemProperty_EnhancementBonus_buildDescriptor( nEnc );
            remainingFeaturePoints += fAtaqueCosto + fDanoCosto - IPS_Feature_calculateCost( nEnc, fcpEnc.factor, fcpEnc.exponent );
        }
    }
    // (12/2026) las tres salvaciones especificas con a lo sumo 1 nivel de diferencia se fusionan en la universal del nivel mayor
    if( nFortaleza > 0 && nVoluntad > 0 && nReflejos > 0 ) {
        int nMax = nFortaleza > nVoluntad ? nFortaleza : nVoluntad;
        int nMin = nFortaleza < nVoluntad ? nFortaleza : nVoluntad;
        if( nReflejos > nMax ) nMax = nReflejos;
        if( nReflejos < nMin ) nMin = nReflejos;
        if( nMax - nMin <= 1 ) {
            struct IPS_FeatureCostParams fcpUni = IPS_Feature_BonusSavingThrow_getCostParams( baseItemType, IP_CONST_SAVEVS_UNIVERSAL );
            properties.onEquipDescriptors = IPS_RPG_quitarDescriptor( properties.onEquipDescriptors, IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEBASETYPE_FORTITUDE, nFortaleza ) );
            properties.onEquipDescriptors = IPS_RPG_quitarDescriptor( properties.onEquipDescriptors, IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEBASETYPE_WILL, nVoluntad ) );
            properties.onEquipDescriptors = IPS_RPG_quitarDescriptor( properties.onEquipDescriptors, IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEBASETYPE_REFLEX, nReflejos ) );
            properties.onEquipDescriptors += IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEVS_UNIVERSAL, nMax );
            remainingFeaturePoints += fSalvacionesCosto - IPS_Feature_calculateCost( nMax, fcpUni.factor, fcpUni.exponent );
        }
    }
    properties.quality = desiredQuality - remainingFeaturePoints - curseQualityBonus;
    return properties;
}


