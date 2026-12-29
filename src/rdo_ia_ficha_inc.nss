// rdo_ia_ficha_inc - (12/2026) La ficha de IA: lo que no cambia se mira una vez. La usan rdo_ia_perfil (criaturas) y
// rdo_ia_hench (mercenarios).
#include "x2_inc_switches"
#include "rdo_ia_buffs_inc"

int IA_nivel( int a, int b = CLASS_TYPE_INVALID, int c = CLASS_TYPE_INVALID ) {
    return GetLevelByClass( a ) + ( b == CLASS_TYPE_INVALID ? 0 : GetLevelByClass( b ) ) +
           ( c == CLASS_TYPE_INVALID ? 0 : GetLevelByClass( c ) );
}

// ---- la ficha: todo lo que no cambia se mira una vez al aparecer y en combate solo se lee ----
int IA_ataque( int i ) {
    switch( i ) {
        case 0: return SPELL_METEOR_SWARM;
        case 1: return SPELL_HORRID_WILTING;
        case 2: return SPELL_FIRE_STORM;
        case 3: return SPELL_CHAIN_LIGHTNING;
        case 4: return SPELL_FLAME_STRIKE;
        case 5: return SPELL_CONE_OF_COLD;
        case 6: return SPELL_ICE_STORM;
        case 7: return SPELL_FIREBALL;
        case 8: return SPELL_LIGHTNING_BOLT;
        case 9: return SPELL_BURNING_HANDS;
        case 10: return SPELL_SOUND_BURST;
        case 11: return SPELL_CONFUSION;
        case 12: return SPELL_FEAR;
        case 13: return SPELL_SLEEP;
        case 14: return SPELL_COLOR_SPRAY;
        case 15: return SPELL_SLOW;
        case 16: return SPELL_EVARDS_BLACK_TENTACLES;
        case 17: return SPELL_STINKING_CLOUD;
        case 18: return SPELL_ENTANGLE;
        case 19: return SPELL_WEB;
        case 20: return SPELL_GREASE;
        case 21: return SPELL_FINGER_OF_DEATH;
        case 22: return SPELL_SLAY_LIVING;
        case 23: return SPELL_HOLD_MONSTER;
        case 24: return SPELL_HOLD_PERSON;
        case 25: return SPELL_SEARING_LIGHT;
        case 26: return SPELL_FLAME_ARROW;
        case 27: return SPELL_MELFS_ACID_ARROW;
        case 28: return SPELL_BESTOW_CURSE;
        case 29: return SPELL_BLINDNESS_AND_DEAFNESS;
        case 30: return SPELL_MAGIC_MISSILE;
        case 31: return SPELL_NEGATIVE_ENERGY_RAY;
        case 32: return SPELL_DOOM;
        case 33: return SPELL_DAZE;
        case 34: return SPELL_FLARE;
        case 35: return SPELL_RAY_OF_FROST;
        case 36: return SPELL_ACID_SPLASH;
        case 37: return SPELL_ELECTRIC_JOLT;
        case 38: return 1970; // enmaranar racial (yuan-ti)
        case 39: return SPELL_DARKNESS;
        case 40: return 11;
        case 41: return 60;
        case 42: return 516;
        case 43: return 437;
        case 44: return 569;
        case 45: return 3147;
        case 46: return 3103;
        case 47: return 3109;
        case 48: return 3178;
        case 49: return 521;
        case 50: return 520;
        case 51: return 366;
        case 52: return 485;
        case 53: return 64;
    }
    return -1;
}

// conjuros de ataque de la lista que tiene cada modelo: se mira una vez por resref y queda en el modulo
string IA_tiene() {
    object oMod = GetModule();
    string sClave = "RDOiaAt" + GetResRef( OBJECT_SELF );
    string s = GetLocalString( oMod, sClave );
    if( s != "" )
        return s;
    int i, n;
    for( i = 0; ( n = IA_ataque( i ) ) >= 0; i++ )
        if( GetHasSpell( n ) > 0 )
            s += IntToString( n ) + ",";
    if( s == "" )
        s = ",";
    SetLocalString( oMod, sClave, s );
    return s;
}

// aptitudes de apoyo (curar, bendecir, disipar): las usa el perfil lanzador
int IA_aptApoyo( string s ) {
    return s == "Aid" || s == "Bless" || GetStringLeft( s, 5 ) == "Cure_" || s == "Neutralize_Poison" || s == "Remove_Disease" ||
           s == "Dispel_Magic" || s == "Greater_Dispelling" || s == "PROTECTION_FROM_ALIGNMENT" || s == "Aura_versus_Alignment";
}

// una sola vez al aparecer: que peligros puede ignorar (formato en rdo_ia_inc, IA_leDaIgual)
void IA_inmunidades() {
    int r = GetRacialType( OBJECT_SELF ), a = GetAppearanceType( OBJECT_SELF );
    int bBruto = GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 5;
    int m = 0;
    if( r == RACIAL_TYPE_OOZE || GetCreatureFlag( OBJECT_SELF, CREATURE_VAR_IS_INCORPOREAL ) ||
        ( bBruto && ( r == RACIAL_TYPE_UNDEAD || r == RACIAL_TYPE_CONSTRUCT ||
                      r == 52 /* planta (PRC) */ || a == 1492 || a == 1496 || a == 1497 ) ) )
        m = 1;
    if( GetIsImmune( OBJECT_SELF, IMMUNITY_TYPE_POISON ) )
        m |= 8;
    if( GetIsImmune( OBJECT_SELF, IMMUNITY_TYPE_MIND_SPELLS ) )
        m |= 16;
    if( GetIsImmune( OBJECT_SELF, IMMUNITY_TYPE_ENTANGLE ) || GetHasFeat( FEAT_WOODLAND_STRIDE ) )
        m |= 32;
    string sC = ",";
    object oPiel = GetItemInSlot( INVENTORY_SLOT_CARMOUR );
    itemproperty ip = GetFirstItemProperty( oPiel );
    while( GetIsItemPropertyValid( ip ) ) {
        int t = GetItemPropertyType( ip );
        if( t == ITEM_PROPERTY_IMMUNITY_SPECIFIC_SPELL )
            sC += Get2DAString( "iprp_spellcost", "SpellIndex", GetItemPropertyCostTableValue( ip ) ) + ",";
        else if( t == ITEM_PROPERTY_DAMAGE_RESISTANCE ) { // RDOres<tipo IP> = puntos que aguanta
            int nAguanta = 5 * GetItemPropertyCostTableValue( ip );
            int nTipo = GetItemPropertySubType( ip );
            SetLocalInt( OBJECT_SELF, "RDOres" + IntToString( nTipo ), nAguanta );
            if( nAguanta >= 15 && nTipo == IP_CONST_DAMAGETYPE_FIRE )
                m |= 2;
            else if( nAguanta >= 15 && nTipo == IP_CONST_DAMAGETYPE_ACID )
                m |= 4;
        }
        else if( t == ITEM_PROPERTY_IMMUNITY_DAMAGE_TYPE && GetItemPropertyCostTableValue( ip ) >= 5 ) { // 75% o mas
            if( GetItemPropertySubType( ip ) == IP_CONST_DAMAGETYPE_FIRE )
                m |= 2;
            else if( GetItemPropertySubType( ip ) == IP_CONST_DAMAGETYPE_ACID )
                m |= 4;
        }
        ip = GetNextItemProperty( oPiel );
    }
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) ) {
        int t = GetEffectType( e );
        if( t == EFFECT_TYPE_SPELL_IMMUNITY )
            sC += IntToString( GetEffectInteger( e, 0 ) ) + ",";
        else if( t == EFFECT_TYPE_DAMAGE_IMMUNITY_INCREASE && GetEffectInteger( e, 1 ) >= 75 ) {
            if( GetEffectInteger( e, 0 ) == DAMAGE_TYPE_FIRE )
                m |= 2;
            else if( GetEffectInteger( e, 0 ) == DAMAGE_TYPE_ACID )
                m |= 4;
        }
        e = GetNextEffect( OBJECT_SELF );
    }
    SetLocalInt( OBJECT_SELF, "RDOinm", m );
    SetLocalString( OBJECT_SELF, "RDOinmC", sC );
}

// aptitudes que sabe usar (con datos de rdo_ia_carga), sin repetidas: "192,230,"
void IA_fichaAptitudes() {
    object oMod = GetModule();
    string s = "";
    int i, nAntes = -1;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        int n = GetSpellAbilitySpell( OBJECT_SELF, i );
        string k = IntToString( n );
        if( n != nAntes && GetLocalInt( oMod, "IAd" + k ) + GetLocalInt( oMod, "IAn" + k ) + GetLocalInt( oMod, "IAf" + k ) )
            s += k + ",";
        nAntes = n;
    }
    SetLocalString( OBJECT_SELF, "RDOiaApt", s );
}

// que dotes de combate tiene, en bits (los lee IA_dote)
int IA_fichaDotes() {
    int f = ( GetHasFeat( FEAT_POWER_ATTACK ) ? 1 : 0 ) | ( GetHasFeat( FEAT_KNOCKDOWN ) ? 2 : 0 ) |
            ( GetHasFeat( FEAT_BARBARIAN_RAGE ) ? 4 : 0 ) | ( GetHasFeat( FEAT_SMITE_GOOD ) || GetHasFeat( FEAT_SMITE_EVIL ) ? 8 : 0 ) |
            ( GetHasFeat( FEAT_RAPID_SHOT ) ? 16 : 0 ) | ( GetHasFeat( FEAT_FLURRY_OF_BLOWS ) ? 32 : 0 ) |
            ( GetHasFeat( FEAT_TURN_UNDEAD ) ? 64 : 0 ) | ( GetHasFeat( FEAT_BARD_SONGS ) ? 128 : 0 ) |
            ( GetHasFeat( FEAT_EXPERTISE ) ? 256 : 0 ) | ( GetHasFeat( FEAT_IMPROVED_EXPERTISE ) ? 512 : 0 ) |
            ( GetHasFeat( FEAT_IMPROVED_POWER_ATTACK ) ? 1024 : 0 ) | ( GetHasFeat( FEAT_IMPROVED_KNOCKDOWN ) ? 2048 : 0 ) |
            ( GetHasFeat( FEAT_DISARM ) ? 4096 : 0 ) | ( GetHasFeat( FEAT_IMPROVED_DISARM ) ? 8192 : 0 ) |
            ( GetHasFeat( FEAT_STUNNING_FIST ) ? 16384 : 0 ) | ( GetHasFeat( FEAT_CALLED_SHOT ) ? 32768 : 0 ) |
            ( GetSkillRank( SKILL_TAUNT ) * 2 > GetHitDice( OBJECT_SELF ) ? 65536 : 0 ) |
            ( GetHasFeat( FEAT_SNEAK_ATTACK ) || GetLevelByClass( CLASS_TYPE_ROGUE ) ? 131072 : 0 );
    SetLocalInt( OBJECT_SELF, "RDOdotes", f );
    return f;
}
