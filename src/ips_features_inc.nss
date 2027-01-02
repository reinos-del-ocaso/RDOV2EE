/******************* Item Properties System ************************************
package: Item Properties System - features include
Autor: Inquisidor
Descripcion: sistema manejador de propiedades de items.
Este permite asociar a un item propiedades no visibles que se activan al equiparse.
Ademas soporta el agregado de restricciones inter items, como por ejemplo el no
apilamiento de habilidades y skills dados por items distintos.
*******************************************************************************/
#include "Random_inc"


/******************* FEATURES  TABLE *******************************/

const int IPS_FEATURE_ID_AC_BONUS                       = 0;
const int IPS_FEATURE_ID_ATTACK_BONUS                   = 1;
const int IPS_FEATURE_ID_DAMAGE_BONUS_PHYSICAL          = 2;
const int IPS_FEATURE_ID_DAMAGE_BONUS_ELEMENTAL         = 3;
const int IPS_FEATURE_ID_ENHANCEMENT_BONUS              = 4;
const int IPS_FEATURE_ID_MAX_RANGE_STRENGHT_MOD         = 5;
const int IPS_FEATURE_ID_KEEN                           = 6;
const int IPS_FEATURE_ID_WEIGHT_REDUCTION               = 7;
const int IPS_FEATURE_ID_VAMPIRIC_REGENERATION          = 8;
const int IPS_FEATURE_ID_UNLIMITED_AMMO                 = 9;
const int IPS_FEATURE_ID_ON_HIT_ARMOR_CAST_SPELL        = 10;
const int IPS_FEATURE_ID_ON_HIT_WEAPON_PROPS            = 11;
const int IPS_FEATURE_ID_MASSIVE_CRITICAL              = 13; // (12/2026)
const int IPS_FEATURE_ID_VORPAL                        = 14; // (12/2026)
const int IPS_FEATURE_ID_SPELL_RESISTANCE              = 15; // (12/2026)
const int IPS_FEATURE_ID_INTELLIGENT_WEAPON             = 16; // (12/2026)
const int IPS_FEATURE_ID_DANCING_WEAPON                 = 17; // (12/2026)
const int IPS_FEATURE_ID_EXTRA_SLOTS                    = 85; // (12/2026) conjuros extra, solo anillos
const int IPS_FEATURE_ID_REGENERATION                   = 12; // (12/2026) regeneracion normal, solo amuletos, anillos y cinturones

const int IPS_FEATURE_ID_ABILITY_BEGIN                  = 20; // begin
const int IPS_FEATURE_ID_ABILITY_BONUS_STR              = 20;
const int IPS_FEATURE_ID_ABILITY_BONUS_DEX              = 21;
const int IPS_FEATURE_ID_ABILITY_BONUS_CON              = 22;
const int IPS_FEATURE_ID_ABILITY_BONUS_INT              = 23;
const int IPS_FEATURE_ID_ABILITY_BONUS_WIS              = 24;
const int IPS_FEATURE_ID_ABILITY_BONUS_CHA              = 25;
const int IPS_FEATURE_ID_ABILITY_END                    = 25; // end


const int IPS_FEATURE_ID_BONUS_SAVES_BEGIN              = 26; // begin
const int IPS_FEATURE_ID_BONUS_SAVES_UNIVERSAL          = 26;
const int IPS_FEATURE_ID_BONUS_SAVES_FORTITUDE          = 27;
const int IPS_FEATURE_ID_BONUS_SAVES_WILL               = 28;
const int IPS_FEATURE_ID_BONUS_SAVES_REFLEX             = 29;
const int IPS_FEATURE_ID_BONUS_SAVES_END                = 29; // end

const int IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_FISICAL  = 30; // begin
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_BLUDGEONING    = 30;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_PIERCING       = 31;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_SLASHING       = 32;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_SUBDUAL        = 33;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_PHYSICAL       = 34;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_END_FISICAL    = 34; // end

const int IPS_FEATURE_ID_DAMAGE_INMUNITY_BEGIN_ELEMENTAL= 35; // begin
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_MAGICAL        = 35;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_ACID           = 36;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_COLD           = 37;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_DIVINE         = 38;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_ELECTRICAL     = 39;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_FIRE           = 40;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_NEGATIVE       = 41;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_POSITIVE       = 42;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_SONIC          = 43;
const int IPS_FEATURE_ID_DAMAGE_INMUNITY_END_ELEMENTAL  = 43; // end

const int IPS_FEATURE_ID_SKILL_BEGIN                    = 50; // begin
const int IPS_FEATURE_ID_SKILL_ANIMAL_EMPATHY           = 50;
const int IPS_FEATURE_ID_SKILL_CONCENTRATION            = 51;
const int IPS_FEATURE_ID_SKILL_DISABLE_TRAP             = 52;
const int IPS_FEATURE_ID_SKILL_DISCIPLINE               = 53;
const int IPS_FEATURE_ID_SKILL_HEAL                     = 54;
const int IPS_FEATURE_ID_SKILL_HIDE                     = 55;
const int IPS_FEATURE_ID_SKILL_LISTEN                   = 56;
const int IPS_FEATURE_ID_SKILL_LORE                     = 57;
const int IPS_FEATURE_ID_SKILL_MOVE_SILENTLY            = 58;
const int IPS_FEATURE_ID_SKILL_OPEN_LOCK                = 59;
const int IPS_FEATURE_ID_SKILL_PARRY                    = 60;
const int IPS_FEATURE_ID_SKILL_PERFORM                  = 61;
const int IPS_FEATURE_ID_SKILL_PERSUADE                 = 62;
const int IPS_FEATURE_ID_SKILL_PICK_POCKET              = 63;
const int IPS_FEATURE_ID_SKILL_SEARCH                   = 64;
const int IPS_FEATURE_ID_SKILL_SET_TRAP                 = 65;
const int IPS_FEATURE_ID_SKILL_SPELLCRAFT               = 66;
const int IPS_FEATURE_ID_SKILL_SPOT                     = 67;
const int IPS_FEATURE_ID_SKILL_TAUNT                    = 68;
const int IPS_FEATURE_ID_SKILL_USE_MAGIC_DEVICE         = 69;
const int IPS_FEATURE_ID_SKILL_APPRAISE                 = 70;
const int IPS_FEATURE_ID_SKILL_TUMBLE                   = 71;
const int IPS_FEATURE_ID_SKILL_CRAFT_TRAP               = 72;
const int IPS_FEATURE_ID_SKILL_BLUFF                    = 73;
const int IPS_FEATURE_ID_SKILL_INTIMIDATE               = 74;
const int IPS_FEATURE_ID_SKILL_CRAFT_ARMOR              = 75;
const int IPS_FEATURE_ID_SKILL_CRAFT_WEAPON             = 76;
const int IPS_FEATURE_ID_SKILL_END                      = 76; // end

const int IPS_FEATURE_ID_CAST_SPELL_CONTINGENCY         = 80;
const int IPS_FEATURE_ID_ARMOR_FORTIFICATION            = 81;
const int IPS_FEATURE_ID_CONFUSION_ON_DAMAGE            = 82;
const int IPS_FEATURE_ID_HOSTILITY_BY_PARTNERS          = 83;
const int IPS_FEATURE_ID_BLOODLUST                     = 84; // (12/2026) maldicion sed de sangre

const int IPS_FEATURE_ID_BONUS_FEAT_GREATER_CLEAVE      = 90;



// Get2DAString adapter
string Get2DAStringAdapted(string s2DA, string sColumn, int nRow);
string Get2DAStringAdapted(string s2DA, string sColumn, int nRow) {
    return Get2DAString( s2DA, sColumn, nRow);
}

////////////////////////////////////////////////////////////////////////////////
//// RELACION ENTRE CALIDAD Y LOS PARAMETROS QUALITATIVOS DE UNA PROPIEDAD /////
////////////////////////////////////////////////////////////////////////////////

// calcula el costo de un feature cuyos parametros qualitativos son 'level', 'factor' y 'exponent'.
// 'level' es el nivel de apilamiento o intensidad; 'factor' y 'exponent' son dos coeficientes.
// Esta funcion es inversa a IPS_Feature_calculateLevel() si los parametros 'factor' y 'exponent' se mantienen constantes.
float IPS_Feature_calculateCost( int level, float factor, float exponent = 2.0 );
float IPS_Feature_calculateCost( int level, float factor, float exponent = 2.0 ) {
    return factor*pow( IntToFloat(level), exponent );
}

// calcula el nivel de apilamiento (o intensidad) que se llega pagando los 'featurePoints' dados, para un feature graduable cuyos parametros de valor son 'factor' y 'exponent'.
// Esta funcion es inversa a IPS_Feature_calculateCost() si los parametros 'factor' y 'exponent' se mantienen constantes.
float IPS_Feature_calculateLevel( float featurePoints, float factor, float exponent );
float IPS_Feature_calculateLevel( float featurePoints, float factor, float exponent ) {
    return pow( featurePoints/factor, 1.0/exponent );
}


////////////////////////////////////////////////////////////////////////////////
// (12/2026) CURVA DE COSTOS
// Una propiedad de factor 1 (CA, caracteristica, salvacion universal, encantamiento de espada larga) cuesta
// IPS_CURVA_FACTOR * nivel^IPS_CURVA_EXPONENTE puntos: +1..+5 caben en objetos de CR 5, 9, 12, 15 y 17
// (nivel de personaje 3, 7, 10, 13 y 15 contra encuentros de CR = nivel + 2). +1 ~720 de oro, +5 ~3.350.
////////////////////////////////////////////////////////////////////////////////
const float IPS_CURVA_FACTOR = 5.65;
const float IPS_CURVA_EXPONENTE = 0.718;
const float IPS_CURVA_DIVISOR_ARMA = 1.9; // factor de ataque + factor de dano de una espada larga: ataque solo + dano solo = encantamiento

// puntos de calidad de un "+nivel" de la curva principal
float IPS_Curva_puntos( float nivel );
float IPS_Curva_puntos( float nivel ) {
    return IPS_CURVA_FACTOR * pow( nivel, IPS_CURVA_EXPONENTE );
}

// Cuantos de los cinco escalones (+1..+5) estan habilitados en un encuentro de CR 'cr': 5, 9, 12, 15 y 17.
int IPS_Curva_escalones( float cr );
int IPS_Curva_escalones( float cr ) {
    cr += 0.01;
    if( cr >= 17.0 ) return 5;
    if( cr >= 15.0 ) return 4;
    if( cr >= 12.0 ) return 3;
    if( cr >= 9.0 ) return 2;
    if( cr >= 5.0 ) return 1;
    return 0;
}

// Cuantos de los nueve escalones de fortificacion e inmunidades estan habilitados: CR 5, 7, 9, 11, 12, 14, 15, 16 y 17.
int IPS_Curva_escalonesDeNueve( float cr );
int IPS_Curva_escalonesDeNueve( float cr ) {
    int n = FloatToInt( cr + 0.01 );
    if( n >= 17 ) return 9;
    if( n >= 14 ) return n - 8;  // 14->6, 15->7, 16->8
    if( n >= 12 ) return 5;
    if( n >= 11 ) return 4;
    if( n >= 9 ) return 3;
    if( n >= 7 ) return 2;
    if( n >= 5 ) return 1;
    return 0;
}

// Parametros de una propiedad de la curva principal multiplicada por 'peso'.
struct IPS_FeatureCostParams {
    float factor;
    float exponent;
    int maxLevel;
};

struct IPS_FeatureCostParams IPS_Curva_params( float peso, int maxLevel );
struct IPS_FeatureCostParams IPS_Curva_params( float peso, int maxLevel ) {
    struct IPS_FeatureCostParams fcp;
    fcp.factor = IPS_CURVA_FACTOR * peso;
    fcp.exponent = IPS_CURVA_EXPONENTE;
    fcp.maxLevel = maxLevel;
    return fcp;
}


////////////////////////////////////////////////////////////////////////////////
////////////////// Generador de intensidad al azar /////////////////////////////
////////////////////////////////////////////////////////////////////////////////

struct IPS_FeatureIntensityAndCost {
    int intensity;
    float cost;
};
// Esta funcion genera al azar un nivel de intensidad 'N' en el rango de 1 a 'fcp.maxLevel' conciderando los feature points disponibles, y calcula el costo (en feature points) correspondiente.
struct IPS_FeatureIntensityAndCost IPS_generateRandomIntensity( float remainingFeaturePoints, struct IPS_FeatureCostParams fcp, float probabilityDistributionModifier=0.25 );
struct IPS_FeatureIntensityAndCost IPS_generateRandomIntensity( float remainingFeaturePoints, struct IPS_FeatureCostParams fcp, float probabilityDistributionModifier=0.25 ) {
//    SendMessageToPC( GetFirstPC(), "IPS_generateRandomIntensity: remainingFeaturePoints="+FloatToString(remainingFeaturePoints)+", factor="+FloatToString(fcp.factor)+", maxLevel="+IntToString(fcp.maxLevel) );
    struct IPS_FeatureIntensityAndCost result;
    if( remainingFeaturePoints >= fcp.factor && fcp.maxLevel > 0 ) {
        // sorteo de la cantidad tentativa de feature points que se consumirán por la propiedad. La distribucion no es uniforme, si tal que haya mas chance de valores altos.
        float randomCost = pow( IntToFloat(Random(101))/100.0, probabilityDistributionModifier ) * remainingFeaturePoints; // medido en featurePoints
        // se objtiene el nivel correspondiente al costo generado al azar. El 0.5 es para redondear.
        result.intensity = FloatToInt( 0.5 + IPS_Feature_calculateLevel( randomCost, fcp.factor, fcp.exponent ) );
        if( result.intensity > fcp.maxLevel )
            result.intensity = fcp.maxLevel;
        else if( result.intensity == 0 )
            result.intensity = 1;
        result.cost = IPS_Feature_calculateCost( result.intensity, fcp.factor, fcp.exponent );
        // si el redondeo hacia arriba del nivel hizo que el costo (en feature points) de la propiedad supere la cantidad feature points disponibles, bajar un nivel y recalcular el costo
        if( result.cost > remainingFeaturePoints ) {
            result.intensity -= 1;
            result.cost = IPS_Feature_calculateCost( result.intensity, fcp.factor, fcp.exponent );
        }
    }
    return result;
}


////////////////////////////////////////////////////////////////////////////////
//////////// funciones secundarias para determinacion del costo ////////////////
////////////////////////////////////////////////////////////////////////////////

// (12/2026) peso de las propiedades de ataque segun el tamano del arma: invertido, las armas chicas cuestan mas y las grandes menos.
float IPS_Feature_pesoAtaque( int baseItemType );
float IPS_Feature_pesoAtaque( int baseItemType ) {
    if( baseItemType == BASE_ITEM_DOUBLEAXE || baseItemType == BASE_ITEM_DIREMACE || baseItemType == BASE_ITEM_TWOBLADEDSWORD )
        return 1.0;
    if( baseItemType == BASE_ITEM_GLOVES )
        return 0.6;
    switch( StringToInt( Get2DAStringAdapted( "baseItems", "WeaponSize", baseItemType ) ) ) {
        case 1: return 1.5;
        case 2: return 1.2;
        case 3: return 0.9;
        case 4: return 0.6;
    }
    return 9999999.0;
}

float IPS_Feature_pesoDano( int baseItemType );
float IPS_Feature_pesoDano( int baseItemType ) {
    if( baseItemType == BASE_ITEM_GLOVES )
        return 2.15; // 0.75 / 1 / (1+3) * (10+2) / pow(10/40,0.1) * 0.83
    int numDices = StringToInt( Get2DAStringAdapted( "baseItems", "NumDice", baseItemType ) );
    if( numDices == 0 ) // Se supone que Esta funcion es usada solo para armas. Pero por las dudas se llame equivocadamente, dar un modificador muy alto.
        return 9999999.0;
    int dieToRoll = StringToInt( Get2DAStringAdapted( "baseItems", "DieToRoll", baseItemType ) );
    int critThread = StringToInt( Get2DAStringAdapted( "baseItems", "CritThreat", baseItemType ) );
    int critHitMult = StringToInt( Get2DAStringAdapted( "baseItems", "CritHitMult", baseItemType ) );
    int reqFeat0 = StringToInt( Get2DAStringAdapted( "baseItems", "ReqFeat0", baseItemType ) );
    int tenthLBS = StringToInt( Get2DAStringAdapted( "baseItems", "TenthLBS", baseItemType ) );
    string equipableSlots = Get2DAStringAdapted( "baseItems", "EquipableSlots", baseItemType );

    if( tenthLBS <=0 )
        tenthLBS = 1;
    // si es un arma lanzable, multiplicar el peso por trescientos.
    if( baseItemType == BASE_ITEM_THROWINGAXE || baseItemType == BASE_ITEM_DART )
        tenthLBS * 300;

    float modifier = 0.75; // factor calculado para que 'modifier' valga uno cuando baseItemType es un longsword.
    modifier /= numDices * (1+dieToRoll); // cuando mas daño normal hace el arma base, menos cuestan las propiedades que aumentan el daño (el costo es inversamente proporcional al daño base)
    modifier *= 10 + critThread*(critHitMult-1); // cuanto mayor es la componente de daño critico, mas cuestan las propiedades que aumentan el daño
    modifier /= pow(tenthLBS/40.0,0.1); // cuanto mas pesada el arma, menos cuestan las propiedades que aumentan el daño
    if( reqFeat0 == FEAT_WEAPON_PROFICIENCY_EXOTIC ) modifier *= 0.94; // si el arma es exotica, las propiedades que aumentan el daño cuestan un 6% menos
    if( equipableSlots == "0x1C010" ) modifier *= 0.83; // si el arma requiere uso de ambas manos, las propiedades que aumentan el daño cuestan un 17% menos
    if( baseItemType == BASE_ITEM_DOUBLEAXE || baseItemType == BASE_ITEM_DIREMACE || baseItemType == BASE_ITEM_TWOBLADEDSWORD ) modifier *= 0.75; // si el arma es doble, las propiedades que aumentan el daño cuestan un 25% menos

    return modifier;
}


// (12/2026) Los pesos por arma se comprimen para que las propiedades de ataque de una daga cuesten en oro el doble que las de
// un mandoble. El oro crece como el factor elevado a 4/3, asi que la relacion entre factores es 2^(3/4). La espada larga no cambia.
const float IPS_ARMA_RELACION_DAGA_MANDOBLE = 1.6818;

float IPS_Feature_comprimirPeso( float peso, float daga, float mandoble, float espadaLarga );
float IPS_Feature_comprimirPeso( float peso, float daga, float mandoble, float espadaLarga ) {
    if( peso > 1000.0 || daga <= mandoble || mandoble <= 0.0 ) // no es arma, o 2da inesperado
        return peso;
    return espadaLarga * pow( peso / espadaLarga, log( IPS_ARMA_RELACION_DAGA_MANDOBLE ) / log( daga / mandoble ) );
}

float IPS_Feature_getAttackModifier( int baseItemType );
float IPS_Feature_getAttackModifier( int baseItemType ) {
    return IPS_Feature_comprimirPeso( IPS_Feature_pesoAtaque( baseItemType ),
        IPS_Feature_pesoAtaque( BASE_ITEM_DAGGER ), IPS_Feature_pesoAtaque( BASE_ITEM_GREATSWORD ), 0.9 );
}

float IPS_Feature_getDamageModifier( int baseItemType );
float IPS_Feature_getDamageModifier( int baseItemType ) {
    return IPS_Feature_comprimirPeso( IPS_Feature_pesoDano( baseItemType ),
        IPS_Feature_pesoDano( BASE_ITEM_DAGGER ), IPS_Feature_pesoDano( BASE_ITEM_GREATSWORD ), 1.0 );
}


////////////////////////////////////////////////////////////////////////////////
////////////////funciones determinadoras de costo///////////////////////////////
////////////////////////////////////////////////////////////////////////////////

struct IPS_FeatureCostParams IPS_Feature_AbilityBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_AbilityBonus_getCostParams( int baseItemType ) {
    return IPS_Curva_params( 1.0, 5 );
}

struct IPS_FeatureCostParams IPS_Feature_BonusSavingThrow_getCostParams( int baseItemType, int saveBaseType );
struct IPS_FeatureCostParams IPS_Feature_BonusSavingThrow_getCostParams( int baseItemType, int saveBaseType ) {
    // (12/2026) la universal sigue la curva principal; las tres especificas juntas cuestan lo mismo que la universal
    return IPS_Curva_params( saveBaseType == IP_CONST_SAVEVS_UNIVERSAL ? 1.0 : 1.0/3.0, 5 );
}


// (12/2026) peso segun la CA base de la armadura, para CA, inmunidad fisica y fortificacion: lo que sale en ropa (CA 0) cuesta en oro el doble que
// en placas (CA 8), y una armadura media (CA 4) pesa 1. Es 15,73 / (11,73 + CA base), con 8/11,73 + 1 = 2^(3/4).
float IPS_Feature_pesoArmadura( int armor2daIndex );
float IPS_Feature_pesoArmadura( int armor2daIndex ) {
    return armor2daIndex < 0 ? 1.0 : 15.73 / ( 11.73 + armor2daIndex );
}

struct IPS_FeatureCostParams IPS_Feature_DamageImmunityFisical_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_DamageImmunityFisical_getCostParams( int baseItemType, int armor2daIndex ) {
    struct IPS_FeatureCostParams fcp;
    fcp.exponent = 0.526; // (12/2026) paso 1 = +1 (CR 5), paso 5 = ~+3 (CR 12), paso 9 = +5 (CR 17)
    fcp.factor = IPS_CURVA_FACTOR;
    if( baseItemType == BASE_ITEM_ARMOR ) {
        fcp.factor *= IPS_Feature_pesoArmadura( armor2daIndex );
        switch( armor2daIndex ) {
            case -1: fcp.maxLevel = 0;  break;
            case 0:fcp.maxLevel = 3;   break;
            case 1:fcp.maxLevel = 5;   break;
            case 2:fcp.maxLevel = 6;   break;
            case 3:fcp.maxLevel = 7;   break;
            case 4:
            case 5:fcp.maxLevel = 8;   break;
            default:fcp.maxLevel = 9;   break;
        }
    } else switch( baseItemType ) {
        case BASE_ITEM_SMALLSHIELD:fcp.maxLevel = 4;   break;
        case BASE_ITEM_LARGESHIELD:fcp.maxLevel = 7;   break;
        case BASE_ITEM_TOWERSHIELD:fcp.maxLevel = 9;   break;
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_DamageImmunityElemental_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_DamageImmunityElemental_getCostParams( int baseItemType, int armor2daIndex ) {
    struct IPS_FeatureCostParams fcp;
    fcp.factor = IPS_CURVA_FACTOR;
    fcp.exponent = 0.526; // (12/2026) paso 1 = +1 (CR 5), paso 5 = ~+3 (CR 12), paso 9 = +5 (CR 17)
    if( baseItemType == BASE_ITEM_ARMOR ) {
        // (12/2026) peso invertido, igual que la resistencia a conjuros: barata en armaduras livianas y cara en las pesadas
        if( armor2daIndex >= 0 )
            fcp.factor *= ( 12.0 + armor2daIndex ) / 16.0;
        fcp.maxLevel = 9;
    } else switch( baseItemType ) {
        case BASE_ITEM_SMALLSHIELD: fcp.maxLevel = 3;   fcp.factor *= 0.8;  break;
        case BASE_ITEM_LARGESHIELD: fcp.maxLevel = 4;   break;
        case BASE_ITEM_TOWERSHIELD: fcp.maxLevel = 5;   fcp.factor *= 1.2;  break;
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_SkillBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_SkillBonus_getCostParams( int baseItemType ) {
    // (12/2026) +10 en una habilidad cuesta lo mismo que un +5 de la curva principal (+2, +4, +6, +8, +10 como +1..+5)
    struct IPS_FeatureCostParams fcp = IPS_Curva_params( 1.0, 10 );
    fcp.factor = IPS_Curva_puntos( 5.0 ) / pow( 10.0, IPS_CURVA_EXPONENTE );
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_ACBonus_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_ACBonus_getCostParams( int baseItemType, int armor2daIndex ) {
    struct IPS_FeatureCostParams fcp;
    fcp.exponent = IPS_CURVA_EXPONENTE;
    fcp.maxLevel = 5;
    switch( baseItemType ) {
        case BASE_ITEM_ARMOR:
            if( armor2daIndex < 0 )
                fcp.maxLevel = 0;
            else
                fcp.factor = IPS_Feature_pesoArmadura( armor2daIndex );
            break;

        case BASE_ITEM_SMALLSHIELD: fcp.factor = 1.4;  break;
        case BASE_ITEM_LARGESHIELD: fcp.factor = 1.0; break;
        case BASE_ITEM_TOWERSHIELD: fcp.factor = 0.8;  break;

        case BASE_ITEM_RING:        fcp.factor = 1.7;  break;
        case BASE_ITEM_AMULET:      fcp.factor = 1.7;  break;
        case BASE_ITEM_CLOAK:       fcp.factor = 1.6;  break;
        case BASE_ITEM_BOOTS:       fcp.factor = 1.3;  break;
        case BASE_ITEM_BRACER:      fcp.factor = 1.5;  break;
        case BASE_ITEM_HELMET:      fcp.factor = 1.2;  break;
        case BASE_ITEM_BELT:        fcp.factor = 1.5;  break;

        case BASE_ITEM_TWOBLADEDSWORD:
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_DOUBLEAXE:   fcp.factor = 1.0;  break;

        default:                    fcp.maxLevel = 0;  break;
    }
    fcp.factor *= IPS_CURVA_FACTOR;
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_Fortification_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_Fortification_getCostParams( int baseItemType, int armor2daIndex ) {
    struct IPS_FeatureCostParams fcp;
    // Por limitacion de la propiedad, hay que asegurar que un PJ no tenga mas de un item con fortification equipado. Para ello se elegio que solo las armaduras puedan tenerlo.
    if( baseItemType == BASE_ITEM_ARMOR && armor2daIndex >= 0 ) {
        fcp.exponent = 0.526; // (12/2026) paso 1 = +1 (CR 5), paso 5 = ~+3 (CR 12), paso 9 = +5 (CR 17)
        fcp.maxLevel = 9; //1->10%, 2->20%, ..., 9->90%
        fcp.factor = IPS_CURVA_FACTOR * IPS_Feature_pesoArmadura( armor2daIndex ); // (12/2026) como la inmunidad fisica
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_WeightReduction_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_WeightReduction_getCostParams( int baseItemType, int armor2daIndex ) {
    // (12/2026) solo en armaduras medias y pesadas (CA base 4 o mas) y escudos.
    // El 10% vale como un mejora +1 y el 80% como un +2.
    // Niveles 1..5 = 10, 20, 40, 60 y 80% (ver IPS_ItemProperty_WeightReduction_buildPorNivel)
    struct IPS_FeatureCostParams fcp;
    fcp.factor = IPS_CURVA_FACTOR;
    fcp.exponent = 0.31;
    if( ( baseItemType == BASE_ITEM_ARMOR && armor2daIndex >= 4 )
        || baseItemType == BASE_ITEM_SMALLSHIELD || baseItemType == BASE_ITEM_LARGESHIELD || baseItemType == BASE_ITEM_TOWERSHIELD )
        fcp.maxLevel = 5;
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_AttackBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_AttackBonus_getCostParams( int baseItemType ) {
    float peso = IPS_Feature_getAttackModifier( baseItemType );
    if( peso > 1000.0 ) {
        struct IPS_FeatureCostParams fcp;
        return fcp;
    }
    return IPS_Curva_params( peso / IPS_CURVA_DIVISOR_ARMA, 5 );
}

struct IPS_FeatureCostParams IPS_Feature_FisicalDamageBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_FisicalDamageBonus_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    switch( baseItemType ) {
        case BASE_ITEM_BOLT:    baseItemType = BASE_ITEM_LIGHTCROSSBOW; break;
        case BASE_ITEM_ARROW:   baseItemType = BASE_ITEM_SHORTBOW;      break;
        case BASE_ITEM_BULLET:  baseItemType = BASE_ITEM_SLING;         break;
    }
    int weaponType = StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) );
    if( weaponType > 0 ) {
        fcp.factor   = IPS_CURVA_FACTOR * IPS_Feature_getDamageModifier( baseItemType ) / IPS_CURVA_DIVISOR_ARMA;
        fcp.exponent = IPS_CURVA_EXPONENTE;
        fcp.maxLevel = 5;
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_ElementalDamageBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_ElementalDamageBonus_getCostParams( int baseItemType ) {
    // (12/2026) niveles 1..5 = 1d4, 1d6, 1d8, 1d10 y 2d6; cada uno cuesta lo mismo que ese nivel de dano solo
    return IPS_Feature_FisicalDamageBonus_getCostParams( baseItemType );
}

struct IPS_FeatureCostParams IPS_Feature_EnhancementBonus_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_EnhancementBonus_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    int weaponType = StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) );
    if( weaponType > 0 ) {
        fcp = IPS_Curva_params( ( IPS_Feature_getAttackModifier(baseItemType) + IPS_Feature_getDamageModifier(baseItemType) ) / IPS_CURVA_DIVISOR_ARMA, 5 );
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_MaxRangeStrengthMod_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_MaxRangeStrengthMod_getCostParams( int baseItemType ) {
    // (12/2026) mismo peso que el ataque solo; maximo +5 (honda +3, arco corto +4)
    struct IPS_FeatureCostParams fcp = IPS_Feature_AttackBonus_getCostParams( baseItemType );
    switch( baseItemType ) {
        case BASE_ITEM_SLING:       fcp.maxLevel = 3;  break;
        case BASE_ITEM_SHORTBOW:    fcp.maxLevel = 4;  break;
        case BASE_ITEM_LONGBOW:
        case BASE_ITEM_DART:
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_THROWINGAXE: fcp.maxLevel = 5;  break;
        default:                    fcp.maxLevel = 0;  break;
    }
    return fcp;
}

// (12/2026) Criticos masivos: armas que no pueden ser afiladas (no cortantes), niveles 1..5 (los dados dependen del arma:
// ver IPS_ItemProperty_MassiveCritical_apply). Mismo peso que el ataque solo.
struct IPS_FeatureCostParams IPS_Feature_MassiveCritical_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_MassiveCritical_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    int weaponType = StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) );
    if( weaponType > 0 && weaponType != 3 && baseItemType != BASE_ITEM_GLOVES )
        fcp = IPS_Feature_AttackBonus_getCostParams( baseItemType );
    return fcp;
}

// (12/2026) Resistencia a conjuros: niveles 1..6 = 10, 12, 14, 16, 18 y 20 (solo armaduras y escudos; no se apila).
// 10 cuesta como un +3 y 20 como un +5, con peso invertido al de la CA: barata en armaduras livianas y cara en las pesadas.
struct IPS_FeatureCostParams IPS_Feature_SpellResistance_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_SpellResistance_getCostParams( int baseItemType, int armor2daIndex ) {
    struct IPS_FeatureCostParams fcp;
    float peso = 0.0;
    switch( baseItemType ) {
        case BASE_ITEM_ARMOR:       if( armor2daIndex >= 0 ) peso = ( 12.0 + armor2daIndex ) / 16.0; break;
        case BASE_ITEM_SMALLSHIELD: peso = 0.8;  break;
        case BASE_ITEM_LARGESHIELD: peso = 1.0;  break;
        case BASE_ITEM_TOWERSHIELD: peso = 1.2;  break;
    }
    if( peso > 0.0 ) {
        fcp.factor = peso * IPS_Curva_puntos( 3.0 );
        fcp.exponent = 0.205; // nivel 6 = +5
        fcp.maxLevel = 6;
    }
    return fcp;
}

// (12/2026) Vorpal: cuesta como un encantamiento +5; solo armas cortantes, desde CR 17.
float IPS_Feature_Vorpal_getCost( int baseItemType );
float IPS_Feature_Vorpal_getCost( int baseItemType ) {
    if( StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) ) == 3 )
        return IPS_Curva_puntos( 5.0 );
    return 9999999.0;
}

struct IPS_FeatureCostParams IPS_Feature_SpellSequencer_getCostParams( int baseItemType, int armor2daIndex );
struct IPS_FeatureCostParams IPS_Feature_SpellSequencer_getCostParams( int baseItemType, int armor2daIndex ) {
    // (12/2026) 1, 2 y 3 conjuros cuestan como la regeneracion: +3, +4 y +5 de la curva principal
    struct IPS_FeatureCostParams fcp;
    fcp.factor = IPS_Curva_puntos( 3.0 );
    fcp.exponent = 0.335;
    fcp.maxLevel = 3;
    switch( baseItemType ) {
        case BASE_ITEM_ARMOR:
            if( armor2daIndex < 0 )
                fcp.maxLevel = 0;
            break;
        case BASE_ITEM_SMALLSHIELD:
        case BASE_ITEM_LARGESHIELD:
        case BASE_ITEM_TOWERSHIELD: break;
        default:
            if( StringToInt( Get2DAStringAdapted( "baseItems", "WeaponSize", baseItemType ) ) <= 0 )
                fcp.maxLevel = 0;
            break;
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_VampiricRegeneration_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_VampiricRegeneration_getCostParams( int baseItemType ) {
    // (12/2026) +1..+5, al precio del dano solo
    struct IPS_FeatureCostParams fcp = IPS_Feature_FisicalDamageBonus_getCostParams( baseItemType );
    return fcp;
}

// (12/2026) Regeneracion normal (no vampirica). Solo amuletos, anillos y cinturones; +1, +2 y +3 cuestan como un +3, +4 y +5 de la
// curva principal (encuentros de CR 12, 15 y 17); no se apila entre items (cuenta la mas alta).
struct IPS_FeatureCostParams IPS_Feature_Regeneration_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_Regeneration_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    if( baseItemType == BASE_ITEM_AMULET || baseItemType == BASE_ITEM_RING || baseItemType == BASE_ITEM_BELT ) {
        fcp.factor   = IPS_Curva_puntos( 3.0 );
        fcp.exponent = 0.335;
        fcp.maxLevel = 3;
    }
    return fcp;
}

// (12/2026) Arma inteligente: solo armas. Niveles 1 a 3 valen en oro 1,5 veces un encantamiento +3, +4 y +5 de la curva
// principal (~3.090, ~4.070 y ~5.040); CR 12, 15 y 17. El oro crece con puntos^(4/3): 1,5 en oro = 1,355 en puntos.
struct IPS_FeatureCostParams IPS_Feature_IntelligentWeapon_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_IntelligentWeapon_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    if( Get2DAString( "baseitems", "WeaponType", baseItemType ) != "" ) {
        fcp.factor   = IPS_Curva_puntos( 3.0 ) * 1.355;
        fcp.exponent = 0.335;
        fcp.maxLevel = 3;
    }
    return fcp;
}

// (12/2026) Arma danzante: solo armas cuerpo a cuerpo. Vale como un encantamiento +4 de la curva principal (~2.710).
struct IPS_FeatureCostParams IPS_Feature_DancingWeapon_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_DancingWeapon_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    if( Get2DAString( "baseitems", "WeaponType", baseItemType ) != "" && Get2DAString( "baseitems", "RangedWeapon", baseItemType ) == "" ) {
        fcp.factor   = IPS_Curva_puntos( 4.0 );
        fcp.exponent = 1.0;
        fcp.maxLevel = 1;
    }
    return fcp;
}

// (12/2026) Conjuros extra (solo anillos). Nueve escalones: tres grupos de niveles (1-3, 4-6, 7-9) x 1, 2 o 3 espacios por nivel.
// El escalon 1 cuesta el doble que un encantamiento +1 y el 9 el doble que un +5. Los grupos salen desde CR 12, 15 y 17.
struct IPS_FeatureCostParams IPS_Feature_ExtraSlots_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_ExtraSlots_getCostParams( int baseItemType ) {
    struct IPS_FeatureCostParams fcp;
    if( baseItemType == BASE_ITEM_RING ) {
        fcp.factor   = 2.0 * IPS_CURVA_FACTOR;
        fcp.exponent = 0.526;
        fcp.maxLevel = 9;
    }
    return fcp;
}

struct IPS_FeatureCostParams IPS_Feature_UnlimitedAmmo_getCostParams( int baseItemType );
struct IPS_FeatureCostParams IPS_Feature_UnlimitedAmmo_getCostParams( int baseItemType ) {
    // (12/2026) +1..+5 al precio del dano solo. No sale sin bono; las variantes de 1d6 elemental valen como un +2.
    return IPS_Feature_FisicalDamageBonus_getCostParams( baseItemType );
}

struct IPS_SpecialPropertyParamsAndCost { // recordar que por limitaciones de los 'IPS_ItemProperty_*_buildDescriptor()' con tres parametros, el rango de valores posible para los tres campos de esta estructura es de 0 a 61
    int subtype;
    int intensity;
    int specialParam;
    float cost;
};

struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitArmorCastSpell_getCostParams( int baseItemType, float remainingFeaturePoints );
struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitArmorCastSpell_getCostParams( int baseItemType, float remainingFeaturePoints ) {
    // (12/2026) valen como un encantamiento +2; nivel de lanzador 5
    struct IPS_SpecialPropertyParamsAndCost sppac;
    sppac.cost = IPS_Curva_puntos( 2.0 );
    if( remainingFeaturePoints >= sppac.cost ) {
        sppac.subtype = Random( 6 ) == 0 ? IP_CONST_ONHIT_CASTSPELL_INFESTATION_OF_MAGGOTS : IP_CONST_ONHIT_CASTSPELL_ONHIT_CHAOSSHIELD;
        sppac.intensity = 5;
    }
    return sppac;
}


struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitWeaponProps_generateRandom( int baseItemType, float remainingFeaturePoints );
struct IPS_SpecialPropertyParamsAndCost IPS_Feature_OnHitWeaponProps_generateRandom( int baseItemType, float remainingFeaturePoints ) {
    // (12/2026) todos valen como un encantamiento +2: 75% de probabilidad, 1 asalto y CD 14 (intensity = indice de CD + 1)
    struct IPS_SpecialPropertyParamsAndCost sppac;
    sppac.cost = IPS_Curva_puntos( 2.0 );
    if( remainingFeaturePoints < sppac.cost )
        return sppac;
                                                            //  doom    slow    deafnes blindne wounding
    struct WeightedSelector propertyDie = WeightedDie_create( "|006,150|009,100|015,200|016,080|025,200" );
    sppac.subtype = WeightedDie_throw( propertyDie );
    sppac.intensity = IP_CONST_ONHIT_SAVEDC_14 + 1;
    if( sppac.subtype != IP_CONST_ONHIT_WOUNDING )
        sppac.specialParam = IP_CONST_ONHIT_DURATION_75_PERCENT_1_ROUND;
    return sppac;
}


float IPS_Feature_Keen_getCost( int baseItemType );
float IPS_Feature_Keen_getCost( int baseItemType ) {
    // (12/2026) precio fijo para todas las armas cortantes: el de un dano +2 de una espada larga
    if( StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) ) == 3 )
        return IPS_Curva_puntos( 2.0 ) / IPS_CURVA_DIVISOR_ARMA;
    return 9999999.0;
}

float IPS_Feature_Feat_getCost( int baseItemType, int featId );
float IPS_Feature_Feat_getCost( int baseItemType, int featId ) {
    switch(featId) {
        case 260 /*IP_CONST_FEAT_GREATER_CLEAVE*/: {
            int weapontType = StringToInt( Get2DAStringAdapted( "baseItems", "WeaponType", baseItemType ) );
            return weapontType > 0 ? IPS_Curva_puntos( 2.0 ) / IPS_CURVA_DIVISOR_ARMA : 9999999.0; // (12/2026) como un dano +2
        }
    }
    return 9999999.0;
}

// (12/2026) cada maldicion descuenta del objeto el valor de un encantamiento +3 (= IPS_Curva_puntos(3.0))
const float IPS_Feature_ConfusionCurse_QUALITY_BONUS = 12.43;
const float IPS_Feature_HostilityCurse_QUALITY_BONUS = 12.43;
const float IPS_Feature_BloodlustCurse_QUALITY_BONUS = 12.43;




