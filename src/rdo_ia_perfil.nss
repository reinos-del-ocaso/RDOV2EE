// rdo_ia_perfil - (12/2026) Al final de nw_c2_default9: le pone a la criatura su script de decision en combate.
// Sin perfil (queda la IA de siempre): dragones, aptitudes no contempladas (hoy, beholders), plot, seguidores, civiles y los que ya
// traen uno propio.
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

void main() {
    if( GetRacialType( OBJECT_SELF ) == RACIAL_TYPE_DRAGON || GetPlotFlag() || GetIsObjectValid( GetMaster() ) ||
        GetLocalInt( OBJECT_SELF, "INFcivil" ) || GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" ) != "" )
        return;
    DelayCommand( 1.0, ExecuteScript( "rdo_ia_buff", OBJECT_SELF ) ); // potenciadores y auras, con cualquier IA
    DelayCommand( 3.0, IA_inmunidades() ); // con los buffs iniciales ya puestos
    // solo si sabe usar todas sus aptitudes (ataque o estado con datos, apoyo, potenciador, aura, invocacion); con
    // otras (cambiar de forma aparte, que se ignora) sigue la IA de siempre
    int i, bApoya = FALSE;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        int n = GetSpellAbilitySpell( OBJECT_SELF, i );
        string sApt = Get2DAString( "spells", "Label", n ), k = IntToString( n );
        object oMod = GetModule();
        if( IA_aptApoyo( sApt ) )
            bApoya = TRUE;
        else if( !( GetLocalInt( oMod, "IAd" + k ) + GetLocalInt( oMod, "IAn" + k ) + GetLocalInt( oMod, "IAf" + k ) ) &&
                 !RDO_esBuff( n ) && !RDO_esInvocacion( n ) && GetStringLeft( sApt, 5 ) != "Aura_" &&
                 FindSubString( ",Darkness,Race_Darkness,Continual_Flame,Light,Identify,Legend_Lore,Race_Clair,Clairaudience_and_Clairvoyance,Etherealness,Polymorph_Self,Animate_Dead,Create_Undead,Remove_Curse,Remove_Fear,Heal,GWildShape_DriderDarkness,Invisibility_Sphere,EyeballRay0,Wilder_WildSurge_6-10_RadialMaster,", "," + sApt + "," ) < 0 )
            return;
    }
    int nHD = GetHitDice( OBJECT_SELF );
    int nLanza = IA_nivel( CLASS_TYPE_WIZARD, CLASS_TYPE_SORCERER, CLASS_TYPE_CLERIC ) + IA_nivel( CLASS_TYPE_DRUID, CLASS_TYPE_BARD );
    int nPelea = IA_nivel( CLASS_TYPE_FIGHTER, CLASS_TYPE_ROGUE, CLASS_TYPE_HUMANOID ) +
                 IA_nivel( CLASS_TYPE_MONSTROUS, CLASS_TYPE_ANIMAL, CLASS_TYPE_VERMIN ) +
                 IA_nivel( CLASS_TYPE_GIANT, CLASS_TYPE_UNDEAD, CLASS_TYPE_COMMONER ) +
                 IA_nivel( CLASS_TYPE_BARBARIAN, CLASS_TYPE_MONK ) +
                 IA_nivel( CLASS_TYPE_PALADIN, CLASS_TYPE_RANGER, CLASS_TYPE_ABERRATION ) +
                 IA_nivel( CLASS_TYPE_CONSTRUCT, CLASS_TYPE_ELEMENTAL, CLASS_TYPE_FEY ) +
                 IA_nivel( CLASS_TYPE_BEAST, CLASS_TYPE_MAGICAL_BEAST, CLASS_TYPE_OUTSIDER ) +
                 IA_nivel( CLASS_TYPE_SHAPECHANGER, CLASS_TYPE_ASSASSIN, CLASS_TYPE_BLACKGUARD ) +
                 IA_nivel( 38 /* cieno */, 52 /* Battlerager */, 56 /* Warpriest */ ); // dragones no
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
    string s = "";
    int bPelea = !nLanza && nPelea == nHD;
    // paladines y exploradores van siempre al hibrido, tengan o no conjuros
    if( IA_nivel( CLASS_TYPE_PALADIN, CLASS_TYPE_RANGER ) )
        bApoya = TRUE;
    // lanzador: mas de la mitad de sus niveles; hibrido: pelea y ademas conjuros o apoyo (y las mezclas y clases que no
    // entran en lo demas); el resto, cuerpo a cuerpo o a distancia segun el arma
    if( nLanza * 2 > nHD )
        s = "rdo_ia_caster";
    else if( !bPelea || bApoya )
        s = "rdo_ia_hibrido";
    else
        s = GetLocalInt( OBJECT_SELF, "RDOarma" ) == 2 ? "rdo_ia_rango" : "rdo_ia_melee";
    if( s == "rdo_ia_caster" || s == "rdo_ia_hibrido" ) {
        SetLocalInt( OBJECT_SELF, "RDOmarcial", s == "rdo_ia_hibrido" );
        SetLocalString( OBJECT_SELF, "RDOiaConj", IA_tiene() );
        int nMod = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
        nMod = nSab > nMod ? nSab : nMod;
        SetLocalInt( OBJECT_SELF, "RDOiaMod", nCar > nMod ? nCar : nMod ); // para la CD de sus conjuros
    }
    if( s != "" ) {
        SetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT", s );
        IA_fichaAptitudes();
        // entrenado en sigilo: espera escondido
        // Sin "esconderse a plena vista" se la presta un segundo: aparece escondido aunque ya lo esten mirando.
        if( GetSkillRank( SKILL_HIDE ) + GetSkillRank( SKILL_MOVE_SILENTLY ) > 2 * GetHitDice( OBJECT_SELF ) ) {
            if( !GetHasFeat( FEAT_HIDE_IN_PLAIN_SIGHT ) )
                ApplyEffectToObject( DURATION_TYPE_TEMPORARY, SupernaturalEffect( EffectBonusFeat( FEAT_HIDE_IN_PLAIN_SIGHT ) ),
                                     OBJECT_SELF, 1.0 );
            else // lo tiene de verdad: puede volver a esconderse en plena pelea (IA_esconderse)
                SetLocalInt( OBJECT_SELF, "RDOdotes", f | 262144 );
            DelayCommand( 0.1, SetActionMode( OBJECT_SELF, ACTION_MODE_STEALTH, TRUE ) );
        }
    }
}
