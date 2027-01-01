/************************ Forja de objetos magicos (IPS + NUI) ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
La forja es la chispa de las tiendas de articulos para magos de Benzor, Brosna y Tobaro (tag ForjaObjetosMagicos): un placeable usable con
inventario. Al poner UN objeto del IPS ya conocido, se abre una ventana NUI grande con dos listas con scroll:
 - EXTRAER: cada propiedad del tag con un boton de tirada (muestra la CD) y otro de pagar.
 - ENCANTAR: las gemas del inventario del jugador compatibles con el objeto; las que no se pueden aplicar salen con el motivo.
Moverlo, quitarlo o poner otro cierra la ventana. Las reglas estan en SKILL.md (seccion Forja de objetos magicos).

Valor de la forja: se calcula de las propiedades del tag (las maldiciones SUMAN, no restan). El objeto resultante conserva los valores normales.
Solo se manejan las propiedades del tag; las "onCreation" (dotes, reduccion de peso) no estan en el tag y no se extraen.
*********************************************************************************/

#include "ips_inc"
#include "ips_features_inc"
#include "nw_inc_nui"
#include "rdo_arma_nom_inc"

const string FORJA_TAG = "ForjaObjetosMagicos";
const string FORJA_VENTANA = "forja_ventana";
const string FORJA_CONFIRMA = "forja_confirma"; // (12/2026) aviso antes de quitar una maldicion
const string FORJA_GEMA_PREFIJO = "FGEM";
// (12/2026) lo que se paga es el precio al que un NPC nos venderia el objeto: valor x recargo de la tienda de articulos para magos (MarkUp 200% en tiendadearticulo.utm).
// La dificultad de la tirada sigue saliendo del valor de la forja, sin recargo.
const int FORJA_RECARGO_TIENDA = 4; // (12/2026) pagar cuesta 4 veces el valor de la forja
int FORJA_precio( int nValor );
int FORJA_precio( int nValor ) { return nValor * FORJA_RECARGO_TIENDA; }
const int FORJA_NIVEL31_MAX = 3843; // limite de la etiqueta del IPS: el nivel (x31) ocupa 2 caracteres B62 -> nivel 124 = 12.400 de oro
const int FORJA_MAX_FILAS = 12;

////////////////////////////////////////////////////////////////////////////////
// Estado de un objeto
////////////////////////////////////////////////////////////////////////////////

// Descriptores del tag de oItem (5 caracteres cada uno).
string FORJA_descriptoresTag( object oItem );
string FORJA_descriptoresTag( object oItem ) {
    return GetSubString( GetTag( oItem ), IPS_ITEM_TAG_PROPERTIES_OFFSET, 200 );
}

// Propiedades "virtuales": las que el IPS pone directo en el objeto al crearlo (onCreation) y que no estan en el tag: clava superior (con su
// clava) y reduccion de peso. Se leen de las propiedades reales del objeto y se muestran como descriptores.
string FORJA_virtuales( object oItem );
string FORJA_virtuales( object oItem ) {
    string sSal = "";
    if( Item_hasProperty( oItem, ITEM_PROPERTY_BONUS_FEAT, 260 ) )
        sSal += IPS_ItemProperty_BonusFeat_buildDescriptor( IP_CONST_FEAT_CLEAVE ) + IPS_ItemProperty_BonusFeat_buildDescriptor( 260 );
    itemproperty ip = GetFirstItemProperty( oItem );
    while( GetIsItemPropertyValid( ip ) ) {
        if( GetItemPropertyType( ip ) == ITEM_PROPERTY_BASE_ITEM_WEIGHT_REDUCTION ) {
            sSal += IPS_ItemProperty_WeightReduction_buildDescriptor( GetItemPropertyCostTableValue( ip ) );
            break;
        }
        ip = GetNextItemProperty( oItem );
    }
    return sSal;
}

// Todas las propiedades de oItem: las del tag y las virtuales.
string FORJA_descriptores( object oItem );
string FORJA_descriptores( object oItem ) {
    return FORJA_descriptoresTag( oItem ) + FORJA_virtuales( oItem );
}

int FORJA_cuenta( string sDescs );
int FORJA_cuenta( string sDescs ) {
    return GetStringLength( sDescs ) / IPS_ItemProperty_TOTAL_WIDTH;
}

string FORJA_en( string sDescs, int nPos );
string FORJA_en( string sDescs, int nPos ) {
    return GetSubString( sDescs, nPos * IPS_ItemProperty_TOTAL_WIDTH, IPS_ItemProperty_TOTAL_WIDTH );
}

int FORJA_indice( string sD );
int FORJA_indice( string sD ) {
    return B62_toInt( GetSubString( sD, 0, 1 ) );
}

int FORJA_esMaldicion( string sD );
int FORJA_esMaldicion( string sD ) {
    int n = FORJA_indice( sD );
    return n == IPS_ItemProperty_Index_CONFUSION || n == IPS_ItemProperty_Index_HOSTILITY || n == IPS_ItemProperty_Index_BLOODLUST;
}

// TRUE si es una propiedad virtual (no esta en el tag).
int FORJA_esVirtual( string sD );
int FORJA_esVirtual( string sD ) {
    int n = FORJA_indice( sD );
    return n == IPS_ItemProperty_Index_BONUS_FEAT || n == IPS_ItemProperty_Index_WEIGHT_REDUCTION;
}

// TRUE si es el descriptor acompanante de otro (el "reset" del secuenciador o la clava de la clava superior), que no se muestra ni se extrae por separado.
int FORJA_esAcompanante( string sD );
int FORJA_esAcompanante( string sD ) {
    if( FORJA_indice( sD ) == IPS_ItemProperty_Index_CAST_SPELL )
        return B62_toInt( GetSubString( sD, 2, 2 ) ) == 524;
    if( FORJA_indice( sD ) == IPS_ItemProperty_Index_BONUS_FEAT )
        return B62_toInt( GetSubString( sD, 2, 2 ) ) != 260;
    return FALSE;
}

// TRUE si la propiedad va acompanada de otro descriptor (secuenciador y clava superior).
int FORJA_tieneAcompanante( string sD );
int FORJA_tieneAcompanante( string sD ) {
    return FORJA_indice( sD ) == IPS_ItemProperty_Index_CAST_SPELL || FORJA_indice( sD ) == IPS_ItemProperty_Index_BONUS_FEAT;
}

// TRUE si el descriptor se puede extraer (se ignoran los desconocidos y los acompanantes).
int FORJA_esExtraible( string sD );
int FORJA_esExtraible( string sD ) {
    if( FORJA_esAcompanante( sD ) )
        return FALSE;
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:
        case IPS_ItemProperty_Index_DAMAGE_BONUS:
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD:
        case IPS_ItemProperty_Index_KEEN:
        case IPS_ItemProperty_Index_CAST_SPELL:
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
        case IPS_ItemProperty_Index_ABILITY_BONUS:
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:
        case IPS_ItemProperty_Index_AC_BONUS:
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:
        case IPS_ItemProperty_Index_SKILL_BONUS:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:
        case IPS_ItemProperty_Index_FORTIFICATION:
        case IPS_ItemProperty_Index_CONFUSION:
        case IPS_ItemProperty_Index_HOSTILITY:
        case IPS_ItemProperty_Index_BLOODLUST:
        case IPS_ItemProperty_Index_UNLIMITED_AMMO:
        case IPS_ItemProperty_Index_VAMPIRIC_REGENERATION:
        case IPS_ItemProperty_Index_REGENERATION:
        case IPS_ItemProperty_Index_INTELLIGENT_WEAPON:
        case IPS_ItemProperty_Index_DANCING_WEAPON:
        case IPS_ItemProperty_Index_BONUS_FEAT:
        case IPS_ItemProperty_Index_WEIGHT_REDUCTION:
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:
        case IPS_ItemProperty_Index_EXTRA_SLOTS:
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:
            return TRUE;
    }
    return FALSE;
}

// Indice del armor.2da de una armadura (su CA base). -1 si no es armadura.
int FORJA_indiceArmadura( object oItem );
int FORJA_indiceArmadura( object oItem ) {
    if( GetBaseItemType( oItem ) != BASE_ITEM_ARMOR )
        return -1;
    // la CA base sale del torso de la armadura: fila de parts_chest.2da y su columna ACBONUS
    int nFila = GetItemAppearance( oItem, ITEM_APPR_TYPE_ARMOR_MODEL, ITEM_APPR_ARMOR_MODEL_TORSO );
    return FloatToInt( StringToFloat( Get2DAString( "parts_chest", "ACBONUS", nFila ) ) );
}

// Intensidad ("nivel") de una propiedad: el numero que se paga con factor*nivel^exponente.
int FORJA_intensidad( string sD );
int FORJA_intensidad( string sD ) {
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD:
        case IPS_ItemProperty_Index_AC_BONUS:
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:
        case IPS_ItemProperty_Index_VAMPIRIC_REGENERATION:
        case IPS_ItemProperty_Index_REGENERATION:
        case IPS_ItemProperty_Index_INTELLIGENT_WEAPON:
        case IPS_ItemProperty_Index_FORTIFICATION:
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:
        case IPS_ItemProperty_Index_EXTRA_SLOTS:
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:
            return 99 - StringToInt( GetSubString( sD, 2, 2 ) );
        case IPS_ItemProperty_Index_UNLIMITED_AMMO: { // (12/2026) +N -> N; 1d6 elemental -> 2; sin bono -> 1
            int nAmmo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            return nAmmo >= 11 ? nAmmo - 10 : nAmmo >= 2 ? 2 : 1;
        }
        case IPS_ItemProperty_Index_DAMAGE_BONUS: {
            int nTipo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            int nCant = B62_toInt( GetSubString( sD, 4, 1 ) );
            if( nTipo <= IP_CONST_DAMAGETYPE_PHYSICAL )
                return nCant;
            return nCant - DAMAGE_BONUS_1d4 + 1; // 1->1d4, 2->1d6, 3->1d8, 4->1d10, 5->2d6
        }
        case IPS_ItemProperty_Index_ABILITY_BONUS:
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:
        case IPS_ItemProperty_Index_SKILL_BONUS:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:
            return 99 - StringToInt( GetSubString( sD, 3, 2 ) );
        case IPS_ItemProperty_Index_CAST_SPELL: {
            int nConj = B62_toInt( GetSubString( sD, 2, 2 ) );
            return ( nConj >= 521 && nConj <= 523 ) ? nConj - 520 : 0;
        }
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:
            return B62_toInt( GetSubString( sD, 4, 1 ) );
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
            return B62_toInt( GetSubString( sD, 3, 1 ) ) + 1;
        case IPS_ItemProperty_Index_WEIGHT_REDUCTION:
            return 6 - ( 9 - StringToInt( GetSubString( sD, 2, 1 ) ) ); // nivel 1..5 = 10..80%
    }
    return 1;
}

// Clave que identifica "la misma propiedad" (un objeto solo puede tener una de cada).
string FORJA_clave( string sD );
string FORJA_clave( string sD ) {
    string sIdx = GetSubString( sD, 0, 1 );
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_DAMAGE_BONUS:
            return sIdx + GetSubString( sD, 2, 2 );
        case IPS_ItemProperty_Index_ABILITY_BONUS:
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:
            return sIdx + GetSubString( sD, 2, 1 );
        case IPS_ItemProperty_Index_SKILL_BONUS:
            return sIdx + GetSubString( sD, 2, 1 );
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:
            return sIdx + GetSubString( sD, 2, 2 );
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
            return sIdx + GetSubString( sD, 2, 1 );
    }
    return sIdx;
}

////////////////////////////////////////////////////////////////////////////////
// Costos
////////////////////////////////////////////////////////////////////////////////

float FORJA_c( int nNivel, struct IPS_FeatureCostParams fcp );
float FORJA_c( int nNivel, struct IPS_FeatureCostParams fcp ) {
    if( nNivel <= 0 )
        return 0.0;
    return IPS_Feature_calculateCost( nNivel, fcp.factor, fcp.exponent );
}

// Nivel maximo admitido por la propiedad en este tipo de objeto (0 = no se puede usar en el).
int FORJA_nivelMaximo( string sD, int nBase, int nArm );
int FORJA_nivelMaximo( string sD, int nBase, int nArm ) {
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:               return IPS_Feature_AttackBonus_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_DAMAGE_BONUS: {
            int nTipo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            if( nTipo <= IP_CONST_DAMAGETYPE_PHYSICAL )
                return IPS_Feature_FisicalDamageBonus_getCostParams( nBase ).maxLevel;
            return IPS_Feature_ElementalDamageBonus_getCostParams( nBase ).maxLevel;
        }
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD:     return IPS_Feature_MaxRangeStrengthMod_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_KEEN:                       return IPS_Feature_Keen_getCost( nBase ) < 1000.0 ? 1 : 0;
        case IPS_ItemProperty_Index_CAST_SPELL:                 return IPS_Feature_SpellSequencer_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:          return 40;
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
            if( B62_toInt( GetSubString( sD, 2, 1 ) ) == IP_CONST_ONHIT_VORPAL )
                return IPS_Feature_Vorpal_getCost( nBase ) < 1000.0 ? 8 : 0;
            return 8;
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:           return IPS_Feature_MassiveCritical_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_EXTRA_SLOTS:                return IPS_Feature_ExtraSlots_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:           return IPS_Feature_SpellResistance_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_ABILITY_BONUS:              return IPS_Feature_AbilityBonus_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:         return IPS_Feature_BonusSavingThrow_getCostParams( nBase, 9 - StringToInt( GetSubString( sD, 2, 1 ) ) ).maxLevel;
        case IPS_ItemProperty_Index_AC_BONUS:                   return IPS_Feature_ACBonus_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:          return IPS_Feature_EnhancementBonus_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_SKILL_BONUS:                return IPS_Feature_SkillBonus_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:    return IPS_Feature_DamageImmunityFisical_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:  return IPS_Feature_DamageImmunityElemental_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_FORTIFICATION:              return IPS_Feature_Fortification_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_UNLIMITED_AMMO:             return IPS_Feature_UnlimitedAmmo_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_VAMPIRIC_REGENERATION:      return IPS_Feature_VampiricRegeneration_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_REGENERATION:                  return IPS_Feature_Regeneration_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_INTELLIGENT_WEAPON:         return IPS_Feature_IntelligentWeapon_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_DANCING_WEAPON:             return IPS_Feature_DancingWeapon_getCostParams( nBase ).maxLevel;
        case IPS_ItemProperty_Index_BONUS_FEAT:                 return IPS_Feature_Feat_getCost( nBase, 260 ) < 1000.0 ? 1 : 0;
        case IPS_ItemProperty_Index_WEIGHT_REDUCTION:           return IPS_Feature_WeightReduction_getCostParams( nBase, nArm ).maxLevel;
        case IPS_ItemProperty_Index_CONFUSION:
        case IPS_ItemProperty_Index_HOSTILITY:
        case IPS_ItemProperty_Index_BLOODLUST:                  return 1;
    }
    return 0;
}

// Costo en puntos de calidad (feature points) de un descriptor. Las maldiciones dan su bonus en POSITIVO (la forja las cuenta sumando).
float FORJA_costoDescriptor( string sD, int nBase, int nArm );
float FORJA_costoDescriptor( string sD, int nBase, int nArm ) {
    int nN = FORJA_intensidad( sD );
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:               return FORJA_c( nN, IPS_Feature_AttackBonus_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_DAMAGE_BONUS: {
            int nTipo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            if( nTipo <= IP_CONST_DAMAGETYPE_PHYSICAL )
                return FORJA_c( nN, IPS_Feature_FisicalDamageBonus_getCostParams( nBase ) );
            return FORJA_c( nN, IPS_Feature_ElementalDamageBonus_getCostParams( nBase ) );
        }
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD:     return FORJA_c( nN, IPS_Feature_MaxRangeStrengthMod_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_KEEN:                       return IPS_Feature_Keen_getCost( nBase );
        case IPS_ItemProperty_Index_CAST_SPELL:                 return FORJA_c( nN, IPS_Feature_SpellSequencer_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:          return IPS_Curva_puntos( 2.0 );
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
            if( B62_toInt( GetSubString( sD, 2, 1 ) ) == IP_CONST_ONHIT_VORPAL )
                return IPS_Curva_puntos( 5.0 );
            return IPS_Curva_puntos( 2.0 );
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:           return FORJA_c( nN, IPS_Feature_MassiveCritical_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_EXTRA_SLOTS:                return FORJA_c( nN, IPS_Feature_ExtraSlots_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:           return FORJA_c( nN, IPS_Feature_SpellResistance_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_ABILITY_BONUS:              return FORJA_c( nN, IPS_Feature_AbilityBonus_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:         return FORJA_c( nN, IPS_Feature_BonusSavingThrow_getCostParams( nBase, 9 - StringToInt( GetSubString( sD, 2, 1 ) ) ) );
        case IPS_ItemProperty_Index_AC_BONUS:                   return FORJA_c( nN, IPS_Feature_ACBonus_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:          return FORJA_c( nN, IPS_Feature_EnhancementBonus_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_SKILL_BONUS:                return FORJA_c( nN, IPS_Feature_SkillBonus_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:    return FORJA_c( nN, IPS_Feature_DamageImmunityFisical_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:  return FORJA_c( nN, IPS_Feature_DamageImmunityElemental_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_FORTIFICATION:              return FORJA_c( nN, IPS_Feature_Fortification_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_UNLIMITED_AMMO:             return FORJA_c( nN, IPS_Feature_UnlimitedAmmo_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_VAMPIRIC_REGENERATION:      return FORJA_c( nN, IPS_Feature_VampiricRegeneration_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_REGENERATION:                  return FORJA_c( nN, IPS_Feature_Regeneration_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_INTELLIGENT_WEAPON:         return FORJA_c( nN, IPS_Feature_IntelligentWeapon_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_DANCING_WEAPON:             return FORJA_c( 1, IPS_Feature_DancingWeapon_getCostParams( nBase ) );
        case IPS_ItemProperty_Index_BONUS_FEAT:
            return B62_toInt( GetSubString( sD, 2, 2 ) ) == 260 ? IPS_Feature_Feat_getCost( nBase, 260 ) : 0.0; // la clava comun va incluida en el costo de la superior
        case IPS_ItemProperty_Index_WEIGHT_REDUCTION:           return FORJA_c( nN, IPS_Feature_WeightReduction_getCostParams( nBase, nArm ) );
        case IPS_ItemProperty_Index_CONFUSION:                  return IPS_Feature_ConfusionCurse_QUALITY_BONUS;
        case IPS_ItemProperty_Index_HOSTILITY:                  return IPS_Feature_HostilityCurse_QUALITY_BONUS;
        case IPS_ItemProperty_Index_BLOODLUST:                  return IPS_Feature_BloodlustCurse_QUALITY_BONUS;
    }
    return 0.0;
}

// Suma de los costos de una lista de descriptores. Con bMaldicionSuma las maldiciones suman (valor de la forja); si no, restan (como en la generacion).
float FORJA_suma( string sDescs, int nBase, int nArm, int bMaldicionSuma );
float FORJA_suma( string sDescs, int nBase, int nArm, int bMaldicionSuma ) {
    float fTotal = 0.0;
    int n = FORJA_cuenta( sDescs );
    int i;
    for( i = 0; i < n; i++ ) {
        string sD = FORJA_en( sDescs, i );
        float fC = FORJA_costoDescriptor( sD, nBase, nArm );
        fTotal += ( FORJA_esMaldicion( sD ) && !bMaldicionSuma ) ? -fC : fC;
    }
    return fTotal;
}

// Calidad base del objeto (la del objeto sin propiedades): sale del nivel guardado en el tag menos lo que cuestan las propiedades (con las maldiciones restando).
// Si el nivel del tag esta topado (124), da 0.
float FORJA_calidadBase( object oItem, int nBase, int nArm );
float FORJA_calidadBase( object oItem, int nBase, int nArm ) {
    float fTag = IPS_levelToQuality( IPS_Item_getLevel( oItem ) );
    float fBase = fTag - FORJA_suma( FORJA_descriptores( oItem ), nBase, nArm, FALSE );
    return fBase < 0.0 ? 0.0 : fBase;
}

// Valor de la forja (oro) de un objeto con la lista de descriptores sDescs. Las maldiciones suman.
int FORJA_valor( string sDescs, float fCalidadBase, int nBase, int nArm );
int FORJA_valor( string sDescs, float fCalidadBase, int nBase, int nArm ) {
    float fCalidad = fCalidadBase + FORJA_suma( sDescs, nBase, nArm, TRUE );
    return FloatToInt( IPS_ITEM_VALUE_PER_LEVEL * IPS_qualityToLevel( fCalidad ) );
}

// Quita de sDescs el descriptor en la posicion nPos (y su acompanante si es un secuenciador).
string FORJA_quitarPos( string sDescs, int nPos );
string FORJA_quitarPos( string sDescs, int nPos ) {
    string sSal = "";
    string sD = FORJA_en( sDescs, nPos );
    int bSecuenciador = FORJA_tieneAcompanante( sD );
    int n = FORJA_cuenta( sDescs );
    int i;
    for( i = 0; i < n; i++ ) {
        string sE = FORJA_en( sDescs, i );
        if( i == nPos )
            continue;
        if( bSecuenciador && FORJA_esAcompanante( sE ) && FORJA_indice( sE ) == FORJA_indice( sD ) )
            continue;
        sSal += sE;
    }
    return sSal;
}

// Quita de sDescs todo descriptor con la misma clave que sD. Lo usa el encantamiento al mejorar una propiedad existente.
string FORJA_quitarClave( string sDescs, string sD );
string FORJA_quitarClave( string sDescs, string sD ) {
    string sClave = FORJA_clave( sD );
    string sSal = "";
    int bSecuenciador = FORJA_tieneAcompanante( sD );
    int n = FORJA_cuenta( sDescs );
    int i;
    for( i = 0; i < n; i++ ) {
        string sE = FORJA_en( sDescs, i );
        if( FORJA_clave( sE ) == sClave )
            continue;
        if( bSecuenciador && FORJA_esAcompanante( sE ) && FORJA_indice( sE ) == FORJA_indice( sD ) )
            continue;
        sSal += sE;
    }
    return sSal;
}

// Posicion del descriptor con la misma clave que sD en sDescs, o -1.
int FORJA_buscarClave( string sDescs, string sD );
int FORJA_buscarClave( string sDescs, string sD ) {
    string sClave = FORJA_clave( sD );
    int n = FORJA_cuenta( sDescs );
    int i;
    for( i = 0; i < n; i++ ) {
        string sE = FORJA_en( sDescs, i );
        if( !FORJA_esAcompanante( sE ) && FORJA_clave( sE ) == sClave )
            return i;
    }
    return -1;
}

// Si hay ataque y dano fisico con una diferencia de a lo sumo 1 nivel, los fusiona en un encantamiento del nivel mayor (como el generador).
string FORJA_fusionar( string sDescs, int nBase );
string FORJA_fusionar( string sDescs, int nBase ) {
    int n = FORJA_cuenta( sDescs );
    int iAtk = -1;
    int iDmg = -1;
    int nAtk = 0;
    int nDmg = 0;
    int i;
    for( i = 0; i < n; i++ ) {
        string sD = FORJA_en( sDescs, i );
        if( FORJA_indice( sD ) == IPS_ItemProperty_Index_ATTACK_BONUS ) {
            iAtk = i;
            nAtk = FORJA_intensidad( sD );
        } else if( FORJA_indice( sD ) == IPS_ItemProperty_Index_DAMAGE_BONUS && 99 - StringToInt( GetSubString( sD, 2, 2 ) ) <= IP_CONST_DAMAGETYPE_PHYSICAL ) {
            iDmg = i;
            nDmg = FORJA_intensidad( sD );
        }
    }
    if( iAtk < 0 || iDmg < 0 || abs( nAtk - nDmg ) > 1 )
        return sDescs;
    int nEnc = nAtk > nDmg ? nAtk : nDmg;
    if( nEnc < 1 || IPS_Feature_EnhancementBonus_getCostParams( nBase ).maxLevel < nEnc )
        return sDescs;
    string sSal = "";
    for( i = 0; i < n; i++ )
        if( i != iAtk && i != iDmg )
            sSal += FORJA_en( sDescs, i );
    return sSal + IPS_ItemProperty_EnhancementBonus_buildDescriptor( nEnc );
}

////////////////////////////////////////////////////////////////////////////////
// Tipos de objeto y nombres
////////////////////////////////////////////////////////////////////////////////

// Codigo de 3 caracteres del tipo de objeto, o "" si la forja no lo admite.
string FORJA_tipoObjeto( object oItem );
string FORJA_tipoObjeto( object oItem ) {
    int nB = GetBaseItemType( oItem );
    switch( nB ) {
        case BASE_ITEM_GLOVES:          return "GUA";
        case BASE_ITEM_TWOBLADEDSWORD:
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_DOUBLEAXE:       return "DOB";
        case BASE_ITEM_SMALLSHIELD:     return "ES1";
        case BASE_ITEM_LARGESHIELD:     return "ES2";
        case BASE_ITEM_TOWERSHIELD:     return "ES3";
        case BASE_ITEM_HELMET:          return "CAS";
        case BASE_ITEM_AMULET:          return "AMU";
        case BASE_ITEM_RING:            return "ANI";
        case BASE_ITEM_CLOAK:           return "CAP";
        case BASE_ITEM_BELT:            return "CIN";
        case BASE_ITEM_BOOTS:           return "BOT";
        case BASE_ITEM_BRACER:          return "BRA";
        case BASE_ITEM_ARMOR: {
            // los cuatro grupos que define el generador del IPS (ROBE / LIGHT / MEDIUM / HEAVY_ARMOR_DESCRIPTORS_ARRAY): CA base 0, 1-3, 4-5, 6-8
            int nCA = FORJA_indiceArmadura( oItem );
            if( nCA <= 0 ) return "AR0";
            if( nCA <= 3 ) return "AR1";
            if( nCA <= 5 ) return "AR2";
            return "AR3";
        }
    }
    if( Item_getIsAmmo( oItem ) )
        return "";
    if( StringToInt( Get2DAString( "baseitems", "WeaponType", nB ) ) > 0 )
        // (12/2026) las armas a distancia (W = cuerpo a cuerpo, D = distancia) no comparten gemas con las de cuerpo a cuerpo
        return ( GetWeaponRanged( oItem ) ? "D" : "W" ) + IntToString( StringToInt( Get2DAString( "baseitems", "WeaponSize", nB ) ) ) + "_";
    return "";
}

string FORJA_nombreTipo( string sTipo );
string FORJA_nombreTipo( string sTipo ) {
    if( sTipo == "GUA" ) return "guantes";
    if( sTipo == "DOB" ) return "arma doble";
    if( sTipo == "ES1" ) return "escudo pequeño";
    if( sTipo == "ES2" ) return "escudo grande";
    if( sTipo == "ES3" ) return "escudo torre";
    if( sTipo == "CAS" ) return "casco";
    if( sTipo == "AMU" ) return "amuleto";
    if( sTipo == "ANI" ) return "anillo";
    if( sTipo == "CAP" ) return "capa";
    if( sTipo == "CIN" ) return "cinturón";
    if( sTipo == "BOT" ) return "botas";
    if( sTipo == "BRA" ) return "brazales";
    if( sTipo == "AR0" ) return "tunica o ropa (CA base 0)";
    if( sTipo == "AR1" ) return "armadura ligera (CA base 1 a 3)";
    if( sTipo == "AR2" ) return "armadura media (CA base 4 a 5)";
    if( sTipo == "AR3" ) return "armadura pesada (CA base 6 a 8)";
    if( GetStringLeft( sTipo, 1 ) == "W" || GetStringLeft( sTipo, 1 ) == "D" ) {
        string sClase = GetStringLeft( sTipo, 1 ) == "D" ? " a distancia" : " cuerpo a cuerpo";
        switch( StringToInt( GetSubString( sTipo, 1, 1 ) ) ) {
            case 1: return "arma diminuta" + sClase;
            case 2: return "arma pequeña" + sClase;
            case 3: return "arma mediana" + sClase;
            case 4: return "arma grande" + sClase;
        }
        return "arma" + sClase;
    }
    return "objeto";
}

// TRUE si es un arma (se tira Fabricar armas); si no, Fabricar armaduras.
int FORJA_esArma( string sTipo );
int FORJA_esArma( string sTipo ) {
    return GetStringLeft( sTipo, 1 ) == "W" || GetStringLeft( sTipo, 1 ) == "D" || sTipo == "DOB" || sTipo == "GUA";
}

int FORJA_esEscudo( string sTipo );
int FORJA_esEscudo( string sTipo ) {
    return GetStringLeft( sTipo, 2 ) == "ES";
}

// TRUE si la gema de tipo sGema puede ir en un objeto de tipo sObj. Unica excepcion: el bono de CA entre escudos y armas dobles.
int FORJA_tipoCompatible( string sGema, string sObj, string sD );
int FORJA_tipoCompatible( string sGema, string sObj, string sD ) {
    if( sGema == sObj )
        return TRUE;
    if( FORJA_indice( sD ) == IPS_ItemProperty_Index_AC_BONUS )
        return ( FORJA_esEscudo( sGema ) && sObj == "DOB" ) || ( sGema == "DOB" && FORJA_esEscudo( sObj ) );
    return FALSE;
}

string FORJA_nombreDano( int nTipo );
string FORJA_nombreDano( int nTipo ) {
    switch( nTipo ) {
        case IP_CONST_DAMAGETYPE_BLUDGEONING:   return "contundente";
        case IP_CONST_DAMAGETYPE_PIERCING:      return "perforante";
        case IP_CONST_DAMAGETYPE_SLASHING:      return "cortante";
        case IP_CONST_DAMAGETYPE_ACID:          return "ácido";
        case IP_CONST_DAMAGETYPE_COLD:          return "frío";
        case IP_CONST_DAMAGETYPE_ELECTRICAL:    return "eléctrico";
        case IP_CONST_DAMAGETYPE_FIRE:          return "fuego";
        case IP_CONST_DAMAGETYPE_SONIC:         return "sónico";
        case IP_CONST_DAMAGETYPE_MAGICAL:       return "mágico";
        case IP_CONST_DAMAGETYPE_NEGATIVE:      return "negativo";
        case IP_CONST_DAMAGETYPE_POSITIVE:      return "positivo";
        case IP_CONST_DAMAGETYPE_DIVINE:        return "divino";
    }
    return "físico";
}

// Nombre legible de una propiedad con su intensidad ("Ataque +5").
string FORJA_nombreDescriptor( string sD );
string FORJA_nombreDescriptor( string sD ) {
    int nN = FORJA_intensidad( sD );
    string sN = IntToString( nN );
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:       return "Ataque +" + sN;
        case IPS_ItemProperty_Index_DAMAGE_BONUS: {
            int nTipo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            if( nTipo <= IP_CONST_DAMAGETYPE_PHYSICAL )
                return "Daño " + FORJA_nombreDano( nTipo ) + " +" + sN;
            string sDado = nN == 1 ? "1d4" : nN == 2 ? "1d6" : nN == 3 ? "1d8" : nN == 4 ? "1d10" : "2d6";
            return "Daño de " + FORJA_nombreDano( nTipo ) + " " + sDado;
        }
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD: return "Fuerza máxima en el daño +" + sN;
        case IPS_ItemProperty_Index_KEEN:               return "Afilado";
        case IPS_ItemProperty_Index_CAST_SPELL:         return "Secuenciador de conjuros (" + sN + ")";
        case IPS_ItemProperty_Index_ON_HIT_CAST_SPELL:  return "Al golpear: conjuro nivel " + sN;
        case IPS_ItemProperty_Index_ON_HIT_PROPS:
            if( B62_toInt( GetSubString( sD, 2, 1 ) ) == IP_CONST_ONHIT_VORPAL )
                return "Vorpal";
            return "Al golpear: efecto especial CD " + IntToString( 12 + 2*nN );
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:   return "Críticos masivos (nivel " + sN + ")";
        case IPS_ItemProperty_Index_EXTRA_SLOTS:        return IPS_ExtraSlots_nombre( GetSubString( sD, IPS_ItemProperty_PARAMETERS_OFFSET, IPS_ItemProperty_PARAMETERS_WIDTH ) );
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:   return "Resistencia a conjuros " + IntToString( 8 + 2*nN );
        case IPS_ItemProperty_Index_ABILITY_BONUS: {
            string sAb = "Característica";
            switch( 9 - StringToInt( GetSubString( sD, 2, 1 ) ) ) {
                case 0: sAb = "Fuerza"; break;
                case 1: sAb = "Destreza"; break;
                case 2: sAb = "Constitución"; break;
                case 3: sAb = "Inteligencia"; break;
                case 4: sAb = "Sabiduría"; break;
                case 5: sAb = "Carisma"; break;
            }
            return sAb + " +" + sN;
        }
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW: {
            string sSv = "Salvación universal";
            switch( 9 - StringToInt( GetSubString( sD, 2, 1 ) ) ) {
                case IP_CONST_SAVEBASETYPE_FORTITUDE: sSv = "Salvación de fortaleza"; break;
                case IP_CONST_SAVEBASETYPE_REFLEX:    sSv = "Salvación de reflejos"; break;
                case IP_CONST_SAVEBASETYPE_WILL:      sSv = "Salvación de voluntad"; break;
            }
            return sSv + " +" + sN;
        }
        case IPS_ItemProperty_Index_AC_BONUS:           return "CA +" + sN;
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:  return "Encantamiento +" + sN;
        case IPS_ItemProperty_Index_SKILL_BONUS: {
            int nSk = B62_toInt( GetSubString( sD, 2, 1 ) );
            string sNom = GetStringByStrRef( StringToInt( Get2DAString( "skills", "Name", nSk ) ) );
            if( sNom == "" )
                sNom = "Habilidad " + IntToString( nSk );
            return sNom + " +" + sN;
        }
        case IPS_ItemProperty_Index_VAMPIRIC_REGENERATION: return "Regeneración vampírica +" + sN;
        case IPS_ItemProperty_Index_REGENERATION: return "Regeneración +" + sN;
        case IPS_ItemProperty_Index_INTELLIGENT_WEAPON: return "Arma inteligente (nivel " + sN + ", fama " + IntToString( IPS_ArmaInteligente_famaRequerida( nN ) ) + ")";
        case IPS_ItemProperty_Index_DANCING_WEAPON:     return "Arma danzante";
        case IPS_ItemProperty_Index_UNLIMITED_AMMO: {
            int nAmmo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            if( nAmmo >= 11 )
                return "Munición inagotable +" + sN;
            if( nAmmo == IP_CONST_UNLIMITEDAMMO_1D6FIRE )  return "Munición inagotable (1d6 de fuego)";
            if( nAmmo == IP_CONST_UNLIMITEDAMMO_1D6COLD )  return "Munición inagotable (1d6 de frío)";
            if( nAmmo == IP_CONST_UNLIMITEDAMMO_1D6LIGHT ) return "Munición inagotable (1d6 de relámpago)";
            return "Munición inagotable";
        }
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL: return "Inmunidad a daño físico (nivel " + sN + ")";
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL: return "Inmunidad a daño elemental (nivel " + sN + ")";
        case IPS_ItemProperty_Index_FORTIFICATION:      return "Fortificación " + IntToString( nN * 10 ) + "%";
        case IPS_ItemProperty_Index_BONUS_FEAT: { // (12/2026) antes decia "Clava superior" con cualquier dote
            string sDote = GetStringByStrRef( StringToInt( Get2DAString( "iprp_feats", "Name", B62_toInt( GetSubString( sD, 2, 2 ) ) ) ) );
            return "Dote adicional: " + ( sDote == "" ? "desconocida" : sDote );
        }
        case IPS_ItemProperty_Index_WEIGHT_REDUCTION:   return "Reducción de peso " + IntToString( nN == 1 ? 10 : ( nN - 1 ) * 20 ) + "%";
        case IPS_ItemProperty_Index_CONFUSION:          return "Maldición: confusión";
        case IPS_ItemProperty_Index_HOSTILITY:          return "Maldición: hostilidad";
        case IPS_ItemProperty_Index_BLOODLUST:          return "Maldición: sed de sangre";
    }
    return "Propiedad";
}

// Plantilla de gema segun la familia de la propiedad.
string FORJA_plantillaGema( string sD );
string FORJA_plantillaGema( string sD ) {
    switch( FORJA_indice( sD ) ) {
        case IPS_ItemProperty_Index_ATTACK_BONUS:
        case IPS_ItemProperty_Index_DAMAGE_BONUS:
        case IPS_ItemProperty_Index_ENHANCEMENT_BONUS:
        case IPS_ItemProperty_Index_KEEN:
        case IPS_ItemProperty_Index_MAX_RANGE_STRENGHT_MOD:
        case IPS_ItemProperty_Index_UNLIMITED_AMMO:
        case IPS_ItemProperty_Index_BONUS_FEAT:
        case IPS_ItemProperty_Index_MASSIVE_CRITICAL:
            return "fgema_ofensiva";
        case IPS_ItemProperty_Index_AC_BONUS:
        case IPS_ItemProperty_Index_BONUS_SAVING_THROW:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_FISICAL:
        case IPS_ItemProperty_Index_DAMAGE_IMMUNITY_ELEMENTAL:
        case IPS_ItemProperty_Index_FORTIFICATION:
        case IPS_ItemProperty_Index_REGENERATION:
        case IPS_ItemProperty_Index_SPELL_RESISTANCE:
            return "fgema_defensiva";
        case IPS_ItemProperty_Index_ABILITY_BONUS:
        case IPS_ItemProperty_Index_SKILL_BONUS:
            return "fgema_habilidad";
        case IPS_ItemProperty_Index_CONFUSION:
        case IPS_ItemProperty_Index_HOSTILITY:
        case IPS_ItemProperty_Index_BLOODLUST:
            return "fgema_maldita";
    }
    return "fgema_magica";
}

////////////////////////////////////////////////////////////////////////////////
// Gemas
////////////////////////////////////////////////////////////////////////////////

int FORJA_esGema( object oItem );
int FORJA_esGema( object oItem ) {
    return GetStringLeft( GetTag( oItem ), GetStringLength( FORJA_GEMA_PREFIJO ) ) == FORJA_GEMA_PREFIJO;
}

string FORJA_gemaTipo( object oGema );
string FORJA_gemaTipo( object oGema ) {
    return GetSubString( GetTag( oGema ), 4, 3 );
}

string FORJA_gemaDescriptor( object oGema );
string FORJA_gemaDescriptor( object oGema ) {
    return GetSubString( GetTag( oGema ), 7, 5 );
}

// Crea en oDestino la gema de la propiedad sD extraida de un objeto de tipo sTipo.
// nValor = lo que vale la propiedad en oro (valor de la forja del objeto con ella menos sin ella); el CIB lo usa en la balanza de intercambio (cib_valueadapter)
object FORJA_crearGema( object oDestino, string sTipo, string sD, int nValor );
object FORJA_crearGema( object oDestino, string sTipo, string sD, int nValor ) {
    string sNombre = FORJA_nombreDescriptor( sD ) + " (" + FORJA_nombreTipo( sTipo ) + ")";
    object oGema = CreateItemOnObject( FORJA_plantillaGema( sD ), oDestino, 1, FORJA_GEMA_PREFIJO + sTipo + sD );
    if( !GetIsObjectValid( oGema ) )
        return OBJECT_INVALID;
    SetName( oGema, "Gema: " + sNombre );
    SetDescription( oGema, "Propiedad extraída con la forja de objetos mágicos: " + sNombre + ".\n\nSolo sirve para un objeto del mismo tipo (" + FORJA_nombreTipo( sTipo ) + "). Se aplica en la forja mágica de las tiendas de artículos para magos.\n\nValor: " + IntToString( nValor ) + " de oro.", TRUE );
    SetLocalInt( oGema, "FORJAvalor", nValor );
    SetIdentified( oGema, TRUE );
    return oGema;
}

////////////////////////////////////////////////////////////////////////////////
// Reglas de aplicacion
////////////////////////////////////////////////////////////////////////////////

// Motivo por el que la propiedad sG no se puede aplicar a un objeto con los descriptores sDescs. "" si se puede.
string FORJA_motivoRechazo( string sDescs, string sG, int nBase, int nArm );
string FORJA_motivoRechazo( string sDescs, string sG, int nBase, int nArm ) {
    int nIdx = FORJA_indice( sG );
    int nNivel = FORJA_intensidad( sG );
    if( FORJA_nivelMaximo( sG, nBase, nArm ) < 1 || FORJA_nivelMaximo( sG, nBase, nArm ) < nNivel )
        return "No se puede usar en este objeto.";
    int nPos = FORJA_buscarClave( sDescs, sG );
    if( nPos >= 0 ) {
        string sIgual = FORJA_en( sDescs, nPos );
        if( FORJA_intensidad( sIgual ) >= nNivel )
            return "Menor o igual que la que ya tiene el objeto.";
    }
    int n = FORJA_cuenta( sDescs );
    int i;
    int bTieneEnc = FALSE;
    int bTieneAtkDmg = FALSE;
    int bTieneUniversal = FALSE;
    int bTieneEspecifica = FALSE;
    int bOtraCaracteristica = FALSE; // (12/2026) una sola caracteristica por objeto
    int bTieneElemental = FALSE; // (12/2026) como el generador del IPS, a lo sumo un tipo de daño elemental por objeto
    int bOtroAlGolpear = FALSE; // (12/2026) efectos al golpear, vorpal y regeneracion vampirica se excluyen entre si
    int bOtroConjuroGolpe = FALSE; // (12/2026) un solo conjuro al recibir un golpe
    for( i = 0; i < n; i++ ) {
        string sD = FORJA_en( sDescs, i );
        int nE = FORJA_indice( sD );
        if( ( nE == IPS_ItemProperty_Index_ON_HIT_PROPS || nE == IPS_ItemProperty_Index_VAMPIRIC_REGENERATION ) && FORJA_clave( sD ) != FORJA_clave( sG ) )
            bOtroAlGolpear = TRUE;
        if( nE == IPS_ItemProperty_Index_ON_HIT_CAST_SPELL && FORJA_clave( sD ) != FORJA_clave( sG ) )
            bOtroConjuroGolpe = TRUE;
        if( nE == IPS_ItemProperty_Index_ABILITY_BONUS && FORJA_clave( sD ) != FORJA_clave( sG ) )
            bOtraCaracteristica = TRUE;
        if( nE == IPS_ItemProperty_Index_ENHANCEMENT_BONUS )
            bTieneEnc = TRUE;
        if( nE == IPS_ItemProperty_Index_ATTACK_BONUS )
            bTieneAtkDmg = TRUE;
        if( nE == IPS_ItemProperty_Index_DAMAGE_BONUS && 99 - StringToInt( GetSubString( sD, 2, 2 ) ) <= IP_CONST_DAMAGETYPE_PHYSICAL )
            bTieneAtkDmg = TRUE;
        if( nE == IPS_ItemProperty_Index_DAMAGE_BONUS && 99 - StringToInt( GetSubString( sD, 2, 2 ) ) > IP_CONST_DAMAGETYPE_PHYSICAL && FORJA_clave( sD ) != FORJA_clave( sG ) )
            bTieneElemental = TRUE;
        if( nE == IPS_ItemProperty_Index_BONUS_SAVING_THROW ) {
            if( 9 - StringToInt( GetSubString( sD, 2, 1 ) ) == IP_CONST_SAVEVS_UNIVERSAL )
                bTieneUniversal = TRUE;
            else
                bTieneEspecifica = TRUE;
        }
    }
    int bEsFisico = nIdx == IPS_ItemProperty_Index_DAMAGE_BONUS && 99 - StringToInt( GetSubString( sG, 2, 2 ) ) <= IP_CONST_DAMAGETYPE_PHYSICAL;
    if( nIdx == IPS_ItemProperty_Index_DAMAGE_BONUS && !bEsFisico && bTieneElemental )
        return "Las energías elementales chocan entre sí: el objeto solo puede albergar un elemento.";
    if( ( nIdx == IPS_ItemProperty_Index_ON_HIT_PROPS || nIdx == IPS_ItemProperty_Index_VAMPIRIC_REGENERATION ) && bOtroAlGolpear )
        return "Conflicto de magias: el arma solo admite un poder que despierte al golpear.";
    if( nIdx == IPS_ItemProperty_Index_ON_HIT_CAST_SPELL && bOtroConjuroGolpe )
        return "Conflicto de magias: el objeto solo admite un conjuro que responda a los golpes.";
    if( nIdx == IPS_ItemProperty_Index_ENHANCEMENT_BONUS && bTieneAtkDmg )
        return "Conflicto de propiedades: el objeto ya tiene ataque o daño físico, que excluyen al encantamiento.";
    if( ( nIdx == IPS_ItemProperty_Index_ATTACK_BONUS || bEsFisico ) && bTieneEnc )
        return "Conflicto de propiedades: el objeto ya tiene un encantamiento, que excluye al ataque y al daño físico.";
    if( nIdx == IPS_ItemProperty_Index_BONUS_SAVING_THROW ) {
        int bUniv = 9 - StringToInt( GetSubString( sG, 2, 1 ) ) == IP_CONST_SAVEVS_UNIVERSAL;
        if( bUniv && bTieneEspecifica )
            return "Conflicto de propiedades: el objeto ya tiene salvaciones individuales, que excluyen a la universal.";
        if( !bUniv && bTieneUniversal )
            return "Conflicto de propiedades: el objeto ya tiene salvación universal, que excluye a las individuales.";
    }
    if( nIdx == IPS_ItemProperty_Index_ABILITY_BONUS && bOtraCaracteristica )
        return "Conflicto de magias: el objeto solo puede potenciar una característica.";
    int nNuevas = FORJA_tieneAcompanante( sG ) ? 2 : 1;
    if( nPos < 0 && n + nNuevas > IPS_ItemProperty_MAX_NUMBER_OF_PROPERTIES )
        return "El objeto está lleno (" + IntToString( IPS_ItemProperty_MAX_NUMBER_OF_PROPERTIES ) + " propiedades).";
    return "";
}

// Lista de descriptores resultante de aplicar sG a sDescs (reemplaza la de la misma clave, agrega el acompanante del secuenciador y fusiona ataque + dano).
// (12/2026) Las tres salvaciones especificas con a lo sumo 1 nivel de diferencia pasan a ser la universal del nivel mayor.
string FORJA_fusionarSalvaciones( string sDescs );
string FORJA_fusionarSalvaciones( string sDescs ) {
    int n = FORJA_cuenta( sDescs );
    string sResto = "";
    int nTipos = 0; // bits: 2 fortaleza, 4 voluntad, 8 reflejos
    int nMax = 0;
    int nMin = 99;
    int i;
    for( i = 0; i < n; i++ ) {
        string sD = FORJA_en( sDescs, i );
        int nSalvacion = 9 - StringToInt( GetSubString( sD, 2, 1 ) );
        if( FORJA_indice( sD ) == IPS_ItemProperty_Index_BONUS_SAVING_THROW && nSalvacion != IP_CONST_SAVEVS_UNIVERSAL ) {
            int nNivel = FORJA_intensidad( sD );
            nTipos |= 1 << nSalvacion;
            if( nNivel > nMax ) nMax = nNivel;
            if( nNivel < nMin ) nMin = nNivel;
        } else
            sResto += sD;
    }
    if( nTipos != 14 || nMax - nMin > 1 )
        return sDescs;
    return sResto + IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEVS_UNIVERSAL, nMax );
}

string FORJA_aplicar( string sDescs, string sG, int nBase );
string FORJA_aplicar( string sDescs, string sG, int nBase ) {
    string sSal = FORJA_quitarClave( sDescs, sG ) + sG;
    if( FORJA_indice( sG ) == IPS_ItemProperty_Index_CAST_SPELL )
        sSal += IPS_ItemProperty_CastSpell_buildDescriptor( 524, IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE );
    else if( FORJA_indice( sG ) == IPS_ItemProperty_Index_BONUS_FEAT )
        sSal = FORJA_quitarClave( sDescs, sG ) + IPS_ItemProperty_BonusFeat_buildDescriptor( IP_CONST_FEAT_CLEAVE ) + sG;
    return FORJA_fusionar( FORJA_fusionarSalvaciones( sSal ), nBase );
}

// (12/2026) El nivel del objeto se guarda en la etiqueta del IPS con un tope (FORJA_NIVEL31_MAX): si el objeto resultante lo supera, se recortaria el valor
// (precio, CR y balanza de intercambio quedarian por debajo del real). Devuelve el motivo de rechazo, o "" si cabe.
string FORJA_motivoLimite( string sDescs, string sG, float fBase, int nBase, int nArm );
string FORJA_motivoLimite( string sDescs, string sG, float fBase, int nBase, int nArm ) {
    float fCalidad = fBase + FORJA_suma( FORJA_aplicar( sDescs, sG, nBase ), nBase, nArm, FALSE );
    if( FloatToInt( 31.0 * IPS_qualityToLevel( fCalidad ) ) <= FORJA_NIVEL31_MAX )
        return "";
    return "El objeto no puede aguantar tanto poder.";
}

// Reescribe el tag de oItem con los descriptores sNuevos (nivel recalculado con calidad base fBase y las maldiciones restando) y reactiva sus propiedades.
void FORJA_reescribir( object oItem, string sNuevos, float fBase, int nBase, int nArm );
void FORJA_reescribir( object oItem, string sNuevos, float fBase, int nBase, int nArm ) {
    IPS_Item_pasivateChosenProperties( oItem, OBJECT_INVALID, 0, 0 );
    // las propiedades virtuales (dotes y reduccion de peso) son propiedades reales del objeto: se quitan y agregan las que cambian
    string sViejas = FORJA_virtuales( oItem );
    int nV;
    for( nV = 0; nV < FORJA_cuenta( sViejas ); nV++ ) {
        string sV = FORJA_en( sViejas, nV );
        if( FindSubString( sNuevos, sV ) >= 0 )
            continue;
        string sPar = GetSubString( sV, IPS_ItemProperty_PARAMETERS_OFFSET, IPS_ItemProperty_PARAMETERS_WIDTH );
        if( FORJA_indice( sV ) == IPS_ItemProperty_Index_BONUS_FEAT )
            IPS_ItemProperty_BonusFeat_remove( oItem, OBJECT_INVALID, sPar );
        else
            IPS_ItemProperty_WeightReduction_remove( oItem, OBJECT_INVALID, sPar );
    }
    string sSoloTag = "";
    for( nV = 0; nV < FORJA_cuenta( sNuevos ); nV++ ) {
        string sV = FORJA_en( sNuevos, nV );
        if( !FORJA_esVirtual( sV ) ) {
            sSoloTag += sV;
            continue;
        }
        if( FindSubString( sViejas, sV ) >= 0 )
            continue;
        string sPar = GetSubString( sV, IPS_ItemProperty_PARAMETERS_OFFSET, IPS_ItemProperty_PARAMETERS_WIDTH );
        if( FORJA_indice( sV ) == IPS_ItemProperty_Index_BONUS_FEAT )
            IPS_ItemProperty_BonusFeat_apply( oItem, OBJECT_INVALID, sPar );
        else
            IPS_ItemProperty_WeightReduction_apply( oItem, OBJECT_INVALID, sPar );
    }
    float fCalidad = fBase + FORJA_suma( sNuevos, nBase, nArm, FALSE );
    int nNivel31 = FloatToInt( 31.0 * IPS_qualityToLevel( fCalidad ) );
    if( nNivel31 > FORJA_NIVEL31_MAX )
        nNivel31 = FORJA_NIVEL31_MAX;
    if( nNivel31 < 0 )
        nNivel31 = 0;
    int nFlags = IPS_Item_getFlags( oItem ) & ~IPS_ITEM_FLAG_IS_CURSED;
    int bMaldito = FALSE;
    int n = FORJA_cuenta( sNuevos );
    int i;
    for( i = 0; i < n; i++ )
        if( FORJA_esMaldicion( FORJA_en( sNuevos, i ) ) )
            bMaldito = TRUE;
    if( bMaldito )
        nFlags |= IPS_ITEM_FLAG_IS_CURSED;
    else {
        // sin maldiciones: se quita la marca del nombre que dejo el estudio
        string sNombre = GetName( oItem );
        int nPos = FindSubString( sNombre, " (Maldito:" );
        if( nPos >= 0 )
            SetName( oItem, GetStringLeft( sNombre, nPos ) );
    }
    SetTag( oItem, IPS_ITEM_TAG_PREFIX + B62_build2( nNivel31 ) + B62_build2( nFlags ) + sSoloTag );
    IPS_Item_marcarCaEscudo( oItem ); // (12/2026) arma doble que gana o pierde CA
    IPS_Item_activateChosenProperties( oItem, OBJECT_INVALID, 0, 0 );
}

////////////////////////////////////////////////////////////////////////////////
// Tiradas
////////////////////////////////////////////////////////////////////////////////

// Techo de un float (NWScript no trae ceil).
int FORJA_techo( float fValor );
int FORJA_techo( float fValor ) {
    int nEntero = FloatToInt( fValor );
    return IntToFloat( nEntero ) < fValor ? nEntero + 1 : nEntero;
}

// (12/2026) CD de la tirada de extraccion: valor de la forja / 620 * peso de la propiedad (fraccion del valor que pierde el objeto) + 10.
int FORJA_cdExtraccion( int nValor, int nValorSin );
int FORJA_cdExtraccion( int nValor, int nValorSin ) {
    float fPeso = nValor > 0 ? IntToFloat( nValor - nValorSin ) / IntToFloat( nValor ) : 0.0;
    return FORJA_techo( IntToFloat( nValor ) / 620.0 * fPeso + 10.0 );
}

// (12/2026) CD de la tirada de encantamiento: 10 + valor de la forja del objeto RESULTANTE / 620 (el tope de 12.400 da CD 30).
int FORJA_cdEncantamiento( int nValorResultante );
int FORJA_cdEncantamiento( int nValorResultante ) {
    return FORJA_techo( IntToFloat( nValorResultante ) / 620.0 + 10.0 );
}

// (12/2026) cada fallo sin perdidas deja al objeto mas dificil: +1 a la CD de extraer y de encantar (queda guardado en el objeto).
const string FORJA_VAR_DIFICULTAD = "FORJAdif";
int FORJA_dificultad( object oItem );
int FORJA_dificultad( object oItem ) { return GetLocalInt( oItem, FORJA_VAR_DIFICULTAD ); }
void FORJA_resistirse( object oPJ, object oItem );
void FORJA_resistirse( object oPJ, object oItem ) {
    int nDif = FORJA_dificultad( oItem ) + 1;
    SetLocalInt( oItem, FORJA_VAR_DIFICULTAD, nDif );
    SendMessageToPC( oPJ, "El objeto se resiste cada vez más: su CD en la forja sube 1 (total +" + IntToString( nDif ) + ")." );
}

string FORJA_nombreHabilidad( string sTipo );
string FORJA_nombreHabilidad( string sTipo ) {
    return FORJA_esArma( sTipo ) ? "Fabricar armas" : "Fabricar armaduras";
}

int FORJA_rangos( object oPJ, string sTipo );
int FORJA_rangos( object oPJ, string sTipo ) {
    return GetSkillRank( FORJA_esArma( sTipo ) ? SKILL_CRAFT_WEAPON : SKILL_CRAFT_ARMOR, oPJ );
}

// Resultado de una tirada: 0 = exito; 1 = falla por 1-5 (solo informacion); 2 = falla por 6-9 (se pierde la propiedad / la gema); 3 = falla por 10 o mas (se destruye el objeto).
// Avisa del resultado al jugador.
int FORJA_tirar( object oPJ, string sTipo, int nCD );
int FORJA_tirar( object oPJ, string sTipo, int nCD ) {
    int nDado = d20();
    int nRangos = FORJA_rangos( oPJ, sTipo );
    int nTotal = nDado + nRangos;
    SendMessageToPC( oPJ, "Intento con " + FORJA_nombreHabilidad( sTipo ) + ": dado d20 = " + IntToString( nDado ) + ", más tus " + IntToString( nRangos ) + " rangos = " + IntToString( nTotal ) + ". Necesitabas CD " + IntToString( nCD ) + ( nTotal >= nCD ? ": lo logras." : ": no llegas." ) );
    if( nTotal >= nCD )
        return 0;
    int nFalla = nCD - nTotal;
    if( nFalla <= 5 )
        return 1;
    if( nFalla <= 9 )
        return 2;
    return 3;
}

////////////////////////////////////////////////////////////////////////////////
// Operaciones
////////////////////////////////////////////////////////////////////////////////

// Objeto que hay en la forja (el primero de su inventario), o OBJECT_INVALID.
object FORJA_objetoDeLaForja( object oForja );
object FORJA_objetoDeLaForja( object oForja ) {
    object oItem = GetFirstItemInInventory( oForja );
    while( GetIsObjectValid( oItem ) && GetLocalInt( oItem, "FORJAdestruido" ) )
        oItem = GetNextItemInInventory( oForja );
    return oItem;
}

// Marca y destruye un objeto o gema (DestroyObject actua al terminar el script, y la ventana se vuelve a armar antes).
void FORJA_destruir( object oObjeto );
void FORJA_destruir( object oObjeto ) {
    SetLocalInt( oObjeto, "FORJAdestruido", TRUE );
    DestroyObject( oObjeto );
}

void FORJA_efecto( object oObjetivo, int nEfecto );
void FORJA_efecto( object oObjetivo, int nEfecto ) {
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( nEfecto ), oObjetivo );
}

// Datos del objeto de la forja usados por las operaciones.
struct FORJA_Datos {
    object oItem;
    string sTipo;
    string sDescs;
    int nBase;
    int nArm;
    float fBase;
    int nValor;
};

struct FORJA_Datos FORJA_leer( object oItem );
struct FORJA_Datos FORJA_leer( object oItem ) {
    struct FORJA_Datos d;
    d.oItem = oItem;
    d.sTipo = FORJA_tipoObjeto( oItem );
    d.sDescs = FORJA_descriptores( oItem );
    d.nBase = GetBaseItemType( oItem );
    d.nArm = FORJA_indiceArmadura( oItem );
    d.fBase = FORJA_calidadBase( oItem, d.nBase, d.nArm );
    d.nValor = FORJA_valor( d.sDescs, d.fBase, d.nBase, d.nArm );
    return d;
}

// Extrae la propiedad en la posicion nPos del objeto de la forja. bPagar: paga el valor entero en oro (exito seguro); si no, tirada.
// Devuelve TRUE si cambio el objeto o la ventana debe actualizarse.
int FORJA_extraer( object oPJ, object oItem, int nPos, int bPagar );
int FORJA_extraer( object oPJ, object oItem, int nPos, int bPagar ) {
    struct FORJA_Datos d = FORJA_leer( oItem );
    if( nPos < 0 || nPos >= FORJA_cuenta( d.sDescs ) ) {
        SendMessageToPC( oPJ, "Esa propiedad ya no está." );
        return TRUE;
    }
    string sD = FORJA_en( d.sDescs, nPos );
    string sSin = FORJA_quitarPos( d.sDescs, nPos );
    int nValorSin = FORJA_valor( sSin, d.fBase, d.nBase, d.nArm );
    int nResultado = 0;
    if( bPagar ) {
        if( GetGold( oPJ ) < FORJA_precio( d.nValor ) ) {
            SendMessageToPC( oPJ, "No tienes suficiente oro: la extracción pagada cuesta " + IntToString( FORJA_precio( d.nValor ) ) + "." );
            return FALSE;
        }
    }
    // (12/2026) quitar una maldicion rompe el objeto la mitad de las veces, se pague o se tire
    if( FORJA_esMaldicion( sD ) && d2() == 1 ) {
        SendMessageToPC( oPJ, "La maldición se resiste y destroza el objeto." );
        FORJA_efecto( oPJ, VFX_IMP_DOOM );
        FORJA_destruir( oItem );
        return TRUE;
    }
    if( bPagar ) {
        // sin segunda comprobacion: el oro ya se verifico arriba y GetGold puede seguir mostrando el valor anterior justo despues de cobrar (como en guardia_inc)
        AssignCommand( oPJ, TakeGoldFromCreature( FORJA_precio( d.nValor ), oPJ, TRUE ) );
    } else
        nResultado = FORJA_tirar( oPJ, d.sTipo, FORJA_cdExtraccion( d.nValor, nValorSin ) + FORJA_dificultad( oItem ) );
    if( nResultado == 1 ) {
        SendMessageToPC( oPJ, "No lo logras, pero no pasa nada: puedes volver a intentarlo." );
        FORJA_resistirse( oPJ, oItem );
        return TRUE; // la ventana muestra la CD nueva
    }
    if( nResultado == 3 ) {
        SendMessageToPC( oPJ, "¡La forja estalla en chispas! El objeto se ha destruido." );
        FORJA_efecto( oPJ, VFX_IMP_DOOM );
        FORJA_destruir( oItem );
        return TRUE;
    }
    if( nResultado == 2 ) {
        FORJA_reescribir( oItem, sSin, d.fBase, d.nBase, d.nArm );
        if( FORJA_indice( sD ) == IPS_ItemProperty_Index_INTELLIGENT_WEAPON )
            ArmaIntel_olvidar( oItem );
        SendMessageToPC( oPJ, "Fallas: la propiedad se pierde (" + FORJA_nombreDescriptor( sD ) + ") y el objeto sigue sin ella." );
        FORJA_efecto( oPJ, VFX_IMP_DOOM );
        return TRUE;
    }
    // primero la gema: si no se puede crear, el objeto conserva la propiedad (y se devuelve el oro si se pago)
    object oGema = FORJA_crearGema( oPJ, d.sTipo, sD, d.nValor - nValorSin );
    if( !GetIsObjectValid( oGema ) ) {
        if( bPagar )
            GiveGoldToCreature( oPJ, FORJA_precio( d.nValor ) );
        SendMessageToPC( oPJ, "No se pudo crear la gema (falta la plantilla). El objeto conserva la propiedad" + ( bPagar ? " y se te devolvió el oro" : "" ) + ". Avisa a un DM." );
        return FALSE;
    }
    FORJA_reescribir( oItem, sSin, d.fBase, d.nBase, d.nArm );
    if( FORJA_indice( sD ) == IPS_ItemProperty_Index_INTELLIGENT_WEAPON ) { // (12/2026) el alma se va con la gema
        ArmaIntel_mudar( oItem, oGema, FALSE );
        ArmaIntel_olvidar( oItem );
    }
    SendMessageToPC( oPJ, "Extraes la propiedad: " + GetName( oGema ) + "." );
    FORJA_efecto( oPJ, VFX_IMP_HOLY_AID );
    return TRUE;
}

// Aplica la gema oGema al objeto de la forja. bPagar: paga el valor de la forja del objeto resultante; si no, tirada contra el valor del objeto resultante.
int FORJA_encantar( object oPJ, object oItem, object oGema, int bPagar );
int FORJA_encantar( object oPJ, object oItem, object oGema, int bPagar ) {
    if( !GetIsObjectValid( oGema ) || !FORJA_esGema( oGema ) || GetItemPossessor( oGema ) != oPJ ) {
        SendMessageToPC( oPJ, "Esa gema ya no está en tu inventario." );
        return TRUE;
    }
    struct FORJA_Datos d = FORJA_leer( oItem );
    string sG = FORJA_gemaDescriptor( oGema );
    if( !FORJA_tipoCompatible( FORJA_gemaTipo( oGema ), d.sTipo, sG ) ) {
        SendMessageToPC( oPJ, "Esa gema es para otro tipo de objeto." );
        return FALSE;
    }
    string sMotivo = FORJA_motivoRechazo( d.sDescs, sG, d.nBase, d.nArm );
    if( sMotivo == "" )
        sMotivo = FORJA_motivoLimite( d.sDescs, sG, d.fBase, d.nBase, d.nArm );
    if( sMotivo != "" ) {
        SendMessageToPC( oPJ, sMotivo );
        return FALSE;
    }
    string sNuevo = FORJA_aplicar( d.sDescs, sG, d.nBase );
    int nValorResultante = FORJA_valor( sNuevo, d.fBase, d.nBase, d.nArm );
    int nResultado = 0;
    if( bPagar ) {
        if( GetGold( oPJ ) < FORJA_precio( nValorResultante ) ) {
            SendMessageToPC( oPJ, "No tienes suficiente oro: pagar el encantamiento cuesta " + IntToString( FORJA_precio( nValorResultante ) ) + "." );
            return FALSE;
        }
        // sin segunda comprobacion (ver FORJA_extraer): GetGold puede seguir mostrando el valor anterior justo despues de cobrar
        AssignCommand( oPJ, TakeGoldFromCreature( FORJA_precio( nValorResultante ), oPJ, TRUE ) );
    } else {
        nResultado = FORJA_tirar( oPJ, d.sTipo, FORJA_cdEncantamiento( nValorResultante ) + FORJA_dificultad( oItem ) );
    }
    if( nResultado == 1 ) {
        SendMessageToPC( oPJ, "No lo logras, pero no pasa nada: la gema se conserva y puedes volver a intentarlo." );
        FORJA_resistirse( oPJ, oItem );
        return TRUE; // la ventana muestra la CD nueva
    }
    if( nResultado >= 2 ) {
        string sNombre = GetName( oGema );
        FORJA_destruir( oGema );
        if( nResultado == 3 ) {
            SendMessageToPC( oPJ, "¡La forja estalla en chispas! La gema y el objeto se han destruido." );
            FORJA_efecto( oPJ, VFX_IMP_DOOM );
            FORJA_destruir( oItem );
        } else {
            SendMessageToPC( oPJ, "Fallas: la gema se pierde (" + sNombre + ") y el objeto queda como estaba." );
            FORJA_efecto( oPJ, VFX_IMP_DOOM );
        }
        return TRUE;
    }
    FORJA_reescribir( oItem, sNuevo, d.fBase, d.nBase, d.nArm );
    if( FORJA_indice( sG ) == IPS_ItemProperty_Index_INTELLIGENT_WEAPON )
        ArmaIntel_mudar( oGema, oItem, TRUE );
    FORJA_destruir( oGema );
    SendMessageToPC( oPJ, "Encantas el objeto: " + FORJA_nombreDescriptor( sG ) + "." );
    FORJA_efecto( oPJ, VFX_IMP_HOLY_AID );
    return TRUE;
}

////////////////////////////////////////////////////////////////////////////////
// Ventana NUI
////////////////////////////////////////////////////////////////////////////////

void FORJA_cerrarVentana( object oPJ );
void FORJA_cerrarVentana( object oPJ ) {
    int nConf = NuiFindWindow( oPJ, FORJA_CONFIRMA );
    if( nConf != 0 )
        NuiDestroy( oPJ, nConf );
    int nTok = NuiFindWindow( oPJ, FORJA_VENTANA );
    if( nTok != 0 )
        NuiDestroy( oPJ, nTok );
}

// (12/2026) sesion de la forja: el jugador que deja el objeto es su dueño (local FORJAdueno en la forja) hasta que se cierre la ventana o el inventario.
// Cualquier cambio del contenido por otro jugador, o que el dueño se aleje, cierra la sesion y cada objeto vuelve a su dueño original.

// (12/2026) respaldo en SQLite del objeto que esta en la forja: si el servidor se cae o el jugador se desconecta, se le devuelve al volver a entrar.
const string FORJA_DB = "rdo_forja";

string FORJA_claveBd( object oPJ ) {
    return GetPCPublicCDKey( oPJ ) + "|" + GetName( oPJ ); // misma clave que QST_clave
}

void FORJA_bdCrear() {
    SqlStep( SqlPrepareQueryCampaign( FORJA_DB, "CREATE TABLE IF NOT EXISTS forja_pendiente(clave TEXT PRIMARY KEY, objeto TEXT NOT NULL);" ) );
}

void FORJA_bdGuardar( object oPJ, object oItem ) {
    FORJA_bdCrear();
    sqlquery q = SqlPrepareQueryCampaign( FORJA_DB, "INSERT OR REPLACE INTO forja_pendiente(clave, objeto) VALUES(@c, @o);" );
    SqlBindString( q, "@c", FORJA_claveBd( oPJ ) );
    SqlBindString( q, "@o", JsonDump( ObjectToJson( oItem, TRUE ) ) );
    SqlStep( q );
}

void FORJA_bdBorrar( object oPJ ) {
    FORJA_bdCrear();
    sqlquery q = SqlPrepareQueryCampaign( FORJA_DB, "DELETE FROM forja_pendiente WHERE clave = @c;" );
    SqlBindString( q, "@c", FORJA_claveBd( oPJ ) );
    SqlStep( q );
}

void FORJA_bdBorrarClave( string sClave ) {
    FORJA_bdCrear();
    sqlquery q = SqlPrepareQueryCampaign( FORJA_DB, "DELETE FROM forja_pendiente WHERE clave = @c;" );
    SqlBindString( q, "@c", sClave );
    SqlStep( q );
}

// el objeto ya esta en la mochila: se exporta el personaje para que el archivo lo tenga y recien despues se borra el respaldo
// (si el servidor se cae justo despues, el objeto no se pierde)
void FORJA_exportarYBorrar( object oPJ ) {
    if( !GetIsObjectValid( oPJ ) )
        return;
    ExportSingleCharacter( oPJ );
    DelayCommand( 3.0, FORJA_bdBorrarClave( FORJA_claveBd( oPJ ) ) );
}

// al entrar al mundo: si quedo un objeto respaldado (desconexion o caida del servidor) vuelve a la mochila
void FORJA_recuperar( object oPJ ) {
    if( !GetIsObjectValid( oPJ ) )
        return;
    FORJA_bdCrear();
    sqlquery q = SqlPrepareQueryCampaign( FORJA_DB, "SELECT objeto FROM forja_pendiente WHERE clave = @c;" );
    SqlBindString( q, "@c", FORJA_claveBd( oPJ ) );
    if( !SqlStep( q ) )
        return;
    object oItem = JsonToObject( JsonParse( SqlGetString( q, 0 ) ), GetLocation( oPJ ), oPJ, TRUE );
    if( GetIsObjectValid( oItem ) ) {
        FORJA_exportarYBorrar( oPJ );
        SendMessageToPC( oPJ, "Tu objeto de la forja ha vuelto a tu mochila: " + GetName( oItem ) + "." );
    }
}

// desconexion: se respalda el objeto tal como esta y se rompe el que esta en la forja (vuelve al reentrar)
void FORJA_salir( object oPJ, object oForja ) {
    if( GetLocalObject( oForja, "FORJAdueno" ) != oPJ )
        return;
    DeleteLocalObject( oForja, "FORJAdueno" );
    FORJA_cerrarVentana( oPJ );
    object oItem = FORJA_objetoDeLaForja( oForja );
    if( GetIsObjectValid( oItem ) )
        FORJA_bdGuardar( oPJ, oItem );
    object oResto = GetFirstItemInInventory( oForja );
    while( GetIsObjectValid( oResto ) ) {
        SetLocalInt( oResto, "FORJAdestruido", 1 );
        DestroyObject( oResto );
        oResto = GetNextItemInInventory( oForja );
    }
}

// manda el objeto al inventario del destino al instante (copia y destruye, sin caminar como ActionTakeItem)
void FORJA_enviar( object oItem, object oDestino ) {
    if( !GetIsObjectValid( oItem ) || !GetIsObjectValid( oDestino ) || GetLocalInt( oItem, "FORJAdestruido" ) )
        return;
    object oCopia = CopyItem( oItem, oDestino, TRUE );
    if( GetIsObjectValid( oCopia ) ) {
        SetLocalInt( oItem, "FORJAdestruido", 1 );
        DestroyObject( oItem );
    }
}

// oPJ/oItem/nTipo describen la perturbacion (OBJECT_INVALID y -1 si la causa es que el dueño se alejo)
void FORJA_cancelarSesion( object oForja, object oPJ, object oItem, int nTipo ) {
    object oDueno = GetLocalObject( oForja, "FORJAdueno" );
    DeleteLocalObject( oForja, "FORJAdueno" );
    if( !GetIsObjectValid( oDueno ) )
        return;
    FORJA_cerrarVentana( oDueno );
    int bAjeno = GetIsObjectValid( oPJ ) && oPJ != oDueno;
    int bAgrego = bAjeno && nTipo == INVENTORY_DISTURB_TYPE_ADDED;
    if( bAjeno && nTipo == INVENTORY_DISTURB_TYPE_REMOVED && GetIsObjectValid( oItem ) ) {
        FORJA_enviar( oItem, oDueno ); // lo que se robo vuelve a su dueño
        SendMessageToPC( oPJ, "Ese objeto era de otro jugador: se le ha devuelto." );
    }
    object oResto = GetFirstItemInInventory( oForja );
    while( GetIsObjectValid( oResto ) ) {
        if( bAgrego && oResto == oItem )
            FORJA_enviar( oResto, oPJ );
        else
            FORJA_enviar( oResto, oDueno );
        oResto = GetNextItemInInventory( oForja );
    }
    FORJA_exportarYBorrar( oDueno ); // el objeto ya esta en su mochila
    if( bAjeno )
        SendMessageToPC( oPJ, "La forja la está usando otro jugador: solo se trabaja un objeto a la vez." );
    if( bAjeno || GetIsObjectValid( oPJ ) )
        SendMessageToPC( oDueno, "Se tocó el contenido de la forja: se ha cerrado y tus objetos han vuelto a tu mochila. Solo se trabaja un objeto a la vez." );
    else
        SendMessageToPC( oDueno, "Te alejaste de la forja: se ha cerrado y tu objeto ha vuelto a tu mochila." );
}

// cada segundo comprueba que el dueño siga cerca; nGen evita vigilantes duplicados
void FORJA_vigilar( object oForja, object oPJ, int nGen ) {
    if( GetLocalObject( oForja, "FORJAdueno" ) != oPJ || GetLocalInt( oForja, "FORJAvig" ) != nGen )
        return;
    float fD = GetDistanceBetween( oPJ, oForja );
    if( !GetIsObjectValid( oPJ ) || fD < 0.0 || fD > 6.0 ) {
        FORJA_cancelarSesion( oForja, OBJECT_INVALID, OBJECT_INVALID, -1 );
        return;
    }
    DelayCommand( 1.0, FORJA_vigilar( oForja, oPJ, nGen ) );
}

string FORJA_miles( int nValor );
string FORJA_miles( int nValor ) {
    string s = IntToString( nValor );
    string sSal = "";
    while( GetStringLength( s ) > 3 ) {
        sSal = "." + GetStringRight( s, 3 ) + sSal;
        s = GetStringLeft( s, GetStringLength( s ) - 3 );
    }
    return s + sSal;
}

// (Re)crea la ventana con las listas actualizadas. oForja guarda al objeto; oPJ es quien la usa.
void FORJA_abrirVentana( object oPJ, object oForja );
void FORJA_abrirVentana( object oPJ, object oForja ) {
    FORJA_cerrarVentana( oPJ );
    object oItem = FORJA_objetoDeLaForja( oForja );
    if( !GetIsObjectValid( oItem ) ) {
        FORJA_bdBorrar( oPJ ); // el objeto ya no existe (se destruyo)
        return;
    }
    FORJA_bdGuardar( oPJ, oItem ); // respaldo actualizado tras cada accion
    struct FORJA_Datos d = FORJA_leer( oItem );
    SetLocalObject( oPJ, "FORJAitem", oItem );
    SetLocalObject( oPJ, "FORJAforja", oForja );
    int nGen = GetLocalInt( oForja, "FORJAvig" ) + 1;
    SetLocalInt( oForja, "FORJAvig", nGen );
    DelayCommand( 1.0, FORJA_vigilar( oForja, oPJ, nGen ) );

    // filas de extraccion
    json jXNom = JsonArray();
    json jXCd = JsonArray();
    json jXPag = JsonArray();
    json jXPos = JsonArray();
    int nFilas = 0;
    int n = FORJA_cuenta( d.sDescs );
    int i;
    for( i = 0; i < n; i++ ) {
        string sD = FORJA_en( d.sDescs, i );
        if( !FORJA_esExtraible( sD ) )
            continue;
        int nValorSin = FORJA_valor( FORJA_quitarPos( d.sDescs, i ), d.fBase, d.nBase, d.nArm );
        jXNom = JsonArrayInsert( jXNom, JsonString( FORJA_nombreDescriptor( sD ) ) );
        jXCd = JsonArrayInsert( jXCd, JsonString( "CD " + IntToString( FORJA_cdExtraccion( d.nValor, nValorSin ) + FORJA_dificultad( d.oItem ) ) ) );
        jXPag = JsonArrayInsert( jXPag, JsonString( "Pagar " + FORJA_miles( FORJA_precio( d.nValor ) ) ) );
        jXPos = JsonArrayInsert( jXPos, JsonInt( i ) );
        nFilas++;
    }
    SetLocalJson( oPJ, "FORJAxpos", jXPos );

    // filas de encantamiento: gemas del inventario del jugador del tipo que corresponde
    json jENom = JsonArray();
    json jEEst = JsonArray();
    json jEPag = JsonArray();
    json jEOk = JsonArray();
    json jEGem = JsonArray();
    int nGemas = 0;
    object oG = GetFirstItemInInventory( oPJ );
    while( GetIsObjectValid( oG ) && nGemas < 40 ) {
        if( FORJA_esGema( oG ) && !GetLocalInt( oG, "FORJAdestruido" ) && FORJA_tipoCompatible( FORJA_gemaTipo( oG ), d.sTipo, FORJA_gemaDescriptor( oG ) ) ) {
            string sG = FORJA_gemaDescriptor( oG );
            string sMotivo = FORJA_motivoRechazo( d.sDescs, sG, d.nBase, d.nArm );
            if( sMotivo == "" )
                sMotivo = FORJA_motivoLimite( d.sDescs, sG, d.fBase, d.nBase, d.nArm );
            jENom = JsonArrayInsert( jENom, JsonString( GetName( oG ) ) );
            if( sMotivo == "" ) {
                int nValorRes = FORJA_valor( FORJA_aplicar( d.sDescs, sG, d.nBase ), d.fBase, d.nBase, d.nArm );
                jEEst = JsonArrayInsert( jEEst, JsonString( "CD " + IntToString( FORJA_cdEncantamiento( nValorRes ) + FORJA_dificultad( d.oItem ) ) ) );
                jEPag = JsonArrayInsert( jEPag, JsonString( "Pagar " + FORJA_miles( FORJA_precio( nValorRes ) ) ) );
                jEOk = JsonArrayInsert( jEOk, JsonBool( TRUE ) );
            } else {
                jEEst = JsonArrayInsert( jEEst, JsonString( sMotivo ) );
                jEPag = JsonArrayInsert( jEPag, JsonString( "-" ) );
                jEOk = JsonArrayInsert( jEOk, JsonBool( FALSE ) );
            }
            jEGem = JsonArrayInsert( jEGem, JsonString( ObjectToString( oG ) ) );
            nGemas++;
        }
        oG = GetNextItemInInventory( oPJ );
    }
    SetLocalJson( oPJ, "FORJAgemas", jEGem );

    // lista de extraccion: nombre | CD | Intentar | Pagar
    json jXPlantilla = JsonArray();
    jXPlantilla = JsonArrayInsert( jXPlantilla, NuiListTemplateCell( NuiLabel( NuiBind( "x_nom" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 280.0, TRUE ) );
    jXPlantilla = JsonArrayInsert( jXPlantilla, NuiListTemplateCell( NuiLabel( NuiBind( "x_cd" ), JsonInt( NUI_HALIGN_CENTER ), JsonInt( NUI_VALIGN_MIDDLE ) ), 70.0, FALSE ) );
    jXPlantilla = JsonArrayInsert( jXPlantilla, NuiListTemplateCell( NuiId( NuiButton( JsonString( "Intentar" ) ), "x_tirar" ), 70.0, FALSE ) );
    jXPlantilla = JsonArrayInsert( jXPlantilla, NuiListTemplateCell( NuiId( NuiButton( NuiBind( "x_pag" ) ), "x_pagar" ), 190.0, FALSE ) );
    // lista de encantamiento: gema | CD o motivo | Intentar | Pagar
    json jEPlantilla = JsonArray();
    jEPlantilla = JsonArrayInsert( jEPlantilla, NuiListTemplateCell( NuiLabel( NuiBind( "e_nom" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 330.0, FALSE ) );
    jEPlantilla = JsonArrayInsert( jEPlantilla, NuiListTemplateCell( NuiLabel( NuiBind( "e_est" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 220.0, TRUE ) );
    jEPlantilla = JsonArrayInsert( jEPlantilla, NuiListTemplateCell( NuiEnabled( NuiId( NuiButton( JsonString( "Intentar" ) ), "e_tirar" ), NuiBind( "e_ok" ) ), 70.0, FALSE ) );
    jEPlantilla = JsonArrayInsert( jEPlantilla, NuiListTemplateCell( NuiEnabled( NuiId( NuiButton( NuiBind( "e_pag" ) ), "e_pagar" ), NuiBind( "e_ok" ) ), 190.0, FALSE ) );

    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( NuiBind( "f_titulo" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 28.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( "Extraer propiedades. Intentar: tiras d20 + tus " + IntToString( FORJA_rangos( oPJ, d.sTipo ) ) + " rangos de " + FORJA_nombreHabilidad( d.sTipo ) + " contra la CD de la fila." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( nFilas > 0 ? "Pagar: sin tirada, cuesta lo que pediria un mercader por el objeto." : "Este objeto no tiene propiedades que se puedan extraer." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiList( jXPlantilla, NuiBind( "x_n" ), 34.0, TRUE, NUI_SCROLLBARS_Y ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( "Encantar con gemas de tu inventario. Intentar: d20 + tus rangos de " + FORJA_nombreHabilidad( d.sTipo ) + " contra la CD de la fila." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( "Pagar: sin tirada, cuesta lo que pediria un mercader por el objeto resultante." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiList( jEPlantilla, NuiBind( "e_n" ), 34.0, TRUE, NUI_SCROLLBARS_Y ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Forja de objetos mágicos" ), NuiRect( -1.0, -1.0, 920.0, 640.0 ),
        JSON_TRUE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    int nTok = NuiCreate( oPJ, jVentana, FORJA_VENTANA );
    NuiSetBind( oPJ, nTok, "f_titulo", JsonString( GetName( oItem ) + " - valor de la forja: " + FORJA_miles( d.nValor ) + " oro (" + FORJA_nombreTipo( d.sTipo ) + ")" ) );
    NuiSetBind( oPJ, nTok, "x_n", JsonInt( nFilas ) );
    NuiSetBind( oPJ, nTok, "x_nom", jXNom );
    NuiSetBind( oPJ, nTok, "x_cd", jXCd );
    NuiSetBind( oPJ, nTok, "x_pag", jXPag );
    NuiSetBind( oPJ, nTok, "e_n", JsonInt( nGemas ) );
    NuiSetBind( oPJ, nTok, "e_nom", jENom );
    NuiSetBind( oPJ, nTok, "e_est", jEEst );
    NuiSetBind( oPJ, nTok, "e_pag", jEPag );
    NuiSetBind( oPJ, nTok, "e_ok", jEOk );
}

// (12/2026) Pide confirmacion antes de quitar la maldicion en la posicion nPos.
void FORJA_confirmarMaldicion( object oPJ, object oItem, int nPos, int bPagar );
void FORJA_confirmarMaldicion( object oPJ, object oItem, int nPos, int bPagar ) {
    FORJA_cerrarVentana( oPJ );
    string sDescs = FORJA_descriptores( oItem );
    SetLocalInt( oPJ, "FORJAmpos", nPos );
    SetLocalInt( oPJ, "FORJAmpag", bPagar );
    SetLocalString( oPJ, "FORJAmdesc", FORJA_en( sDescs, nPos ) );
    json jBot = JsonArray();
    jBot = JsonArrayInsert( jBot, NuiWidth( NuiId( NuiButton( JsonString( "Sí, arriesgarme" ) ), "m_si" ), 220.0 ) );
    jBot = JsonArrayInsert( jBot, NuiWidth( NuiId( NuiButton( JsonString( "No, dejarlo así" ) ), "m_no" ), 220.0 ) );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiWidth( NuiText( JsonString( "Quitar una maldición tiene un 50% de probabilidad de destruir " + GetName( oItem ) +
        " para siempre.\n\n¿Quieres continuar?" ), FALSE, NUI_SCROLLBARS_NONE ), 450.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 40.0 ) );
    NuiCreate( oPJ, NuiWindow( NuiCol( jCol ), JsonString( "Quitar maldición" ), NuiRect( -1.0, -1.0, 480.0, 230.0 ),
        JSON_FALSE, JSON_FALSE, JSON_FALSE, JSON_FALSE, JSON_TRUE ), FORJA_CONFIRMA );
}

// Evento NUI de la ventana (lo despacha qst_nui).
void FORJA_onNui();
void FORJA_onNui() {
    object oPJ = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    string sVentana = NuiGetWindowId( oPJ, nTok );
    if( ( sVentana != FORJA_VENTANA && sVentana != FORJA_CONFIRMA ) || NuiGetEventType() != "click" )
        return;
    string sElem = NuiGetEventElement();
    int nFila = NuiGetEventArrayIndex();
    object oItem = GetLocalObject( oPJ, "FORJAitem" );
    object oForja = GetLocalObject( oPJ, "FORJAforja" );
    if( !GetIsObjectValid( oItem ) || !GetIsObjectValid( oForja ) || FORJA_objetoDeLaForja( oForja ) != oItem ) {
        NuiDestroy( oPJ, nTok );
        return;
    }
    if( GetDistanceBetween( oPJ, oForja ) > 6.0 ) {
        NuiDestroy( oPJ, nTok );
        SendMessageToPC( oPJ, "Estás demasiado lejos de la forja." );
        return;
    }
    int bCambio = FALSE;
    if( sElem == "x_tirar" || sElem == "x_pagar" ) {
        json jPos = GetLocalJson( oPJ, "FORJAxpos" );
        if( nFila >= 0 && nFila < JsonGetLength( jPos ) ) {
            int nPos = JsonGetInt( JsonArrayGet( jPos, nFila ) );
            if( FORJA_esMaldicion( FORJA_en( FORJA_descriptores( oItem ), nPos ) ) ) {
                FORJA_confirmarMaldicion( oPJ, oItem, nPos, sElem == "x_pagar" );
                return;
            }
            bCambio = FORJA_extraer( oPJ, oItem, nPos, sElem == "x_pagar" );
        }
    } else if( sElem == "m_si" || sElem == "m_no" ) {
        int nPos = GetLocalInt( oPJ, "FORJAmpos" );
        NuiDestroy( oPJ, nTok );
        // solo si la propiedad sigue siendo la que se confirmo
        if( sElem == "m_si" && FORJA_en( FORJA_descriptores( oItem ), nPos ) == GetLocalString( oPJ, "FORJAmdesc" ) )
            FORJA_extraer( oPJ, oItem, nPos, GetLocalInt( oPJ, "FORJAmpag" ) );
        DeleteLocalString( oPJ, "FORJAmdesc" );
        bCambio = TRUE; // vuelve a la ventana de la forja
    } else if( sElem == "e_tirar" || sElem == "e_pagar" ) {
        json jGem = GetLocalJson( oPJ, "FORJAgemas" );
        if( nFila >= 0 && nFila < JsonGetLength( jGem ) )
            bCambio = FORJA_encantar( oPJ, oItem, StringToObject( JsonGetString( JsonArrayGet( jGem, nFila ) ) ), sElem == "e_pagar" );
    }
    if( bCambio )
        FORJA_abrirVentana( oPJ, oForja ); // si el objeto ya no existe, la ventana no se vuelve a abrir
}

////////////////////////////////////////////////////////////////////////////////
// Eventos del placeable (OnInvDisturbed / OnClosed)
////////////////////////////////////////////////////////////////////////////////

// Devuelve oItem a oPJ con un aviso.
void FORJA_devolver( object oForja, object oPJ, object oItem, string sMotivo );
void FORJA_devolver( object oForja, object oPJ, object oItem, string sMotivo ) {
    SendMessageToPC( oPJ, sMotivo );
    AssignCommand( oPJ, ActionTakeItem( oItem, oForja ) );
}

// OnInvDisturbed de la forja. OBJECT_SELF = la forja.
void FORJA_onDisturbed();
void FORJA_onDisturbed() {
    object oForja = OBJECT_SELF;
    object oPJ = GetLastDisturbed();
    object oItem = GetInventoryDisturbItem();
    int nTipo = GetInventoryDisturbType();
    if( !GetIsPC( oPJ ) )
        return;
    if( GetIsObjectValid( GetLocalObject( oForja, "FORJAdueno" ) ) ) {
        FORJA_cancelarSesion( oForja, oPJ, oItem, nTipo ); // otro jugador (o el dueño) toco el contenido con la ventana abierta
        return;
    }
    FORJA_cerrarVentana( oPJ ); // cualquier movimiento cierra la ventana
    if( nTipo != INVENTORY_DISTURB_TYPE_ADDED )
        return;
    string sMotivo = "";
    object oPrimero = GetFirstItemInInventory( oForja );
    if( FORJA_esGema( oItem ) )
        sMotivo = "Las gemas no se ponen en la forja: déjalas en tu mochila y usa la ventana.";
    else if( !IPS_Item_getIsAdept( oItem ) || FORJA_tipoObjeto( oItem ) == "" )
        sMotivo = "La forja solo trabaja armas y piezas de equipo con propiedades mágicas de este mundo.";
    else if( !IPS_Item_getIsKnown( oItem ) )
        sMotivo = "Primero estudia el objeto (examínalo) para conocer sus propiedades.";
    else if( oPrimero != oItem || GetIsObjectValid( GetNextItemInInventory( oForja ) ) )
        sMotivo = "La forja solo trabaja un objeto a la vez.";
    if( sMotivo != "" ) {
        FORJA_devolver( oForja, oPJ, oItem, sMotivo );
        return;
    }
    SetLocalObject( oForja, "FORJAdueno", oPJ );
    DelayCommand( 0.3, FORJA_abrirVentana( oPJ, oForja ) );
}

// OnClosed de la forja: cierra la ventana y devuelve el objeto a quien cerro el inventario.
void FORJA_onClosed();
void FORJA_onClosed() {
    object oForja = OBJECT_SELF;
    object oPJ = GetLastClosedBy();
    if( GetIsPC( oPJ ) ) {
        object oDueno = GetLocalObject( oForja, "FORJAdueno" );
        if( GetIsObjectValid( oDueno ) && oDueno != oPJ )
            return; // otro jugador cerro el inventario: la sesion del dueño sigue
        FORJA_cerrarVentana( oPJ );
        DeleteLocalObject( oForja, "FORJAdueno" );
        object oItem = GetFirstItemInInventory( oForja );
        while( GetIsObjectValid( oItem ) ) {
            FORJA_enviar( oItem, oPJ );
            oItem = GetNextItemInInventory( oForja );
        }
        FORJA_exportarYBorrar( oPJ );
    }
}
