// rdo_ia_caster - (12/2026) perfil lanzador. Sin buffs propios en pelea. Cura si esta mal; haste al que mejor pega si
// nadie lo amenaza; area solo con 2 o mas enemigos juntos y sin aliados dentro; si no, a uno; sin conjuros, pelea.
#include "rdo_ia_inc"

int IA_area( int i ) {
    switch( i ) {
        case 0: return SPELL_METEOR_SWARM;
        case 1: return SPELL_FIRE_STORM;
        case 2: return SPELL_HORRID_WILTING;
        case 3: return SPELL_CHAIN_LIGHTNING;
        case 4: return SPELL_FLAME_STRIKE;
        case 5: return SPELL_CONE_OF_COLD;
        case 6: return SPELL_ICE_STORM;
        case 7: return SPELL_FIREBALL;
        case 8: return SPELL_LIGHTNING_BOLT;
        case 9: return SPELL_CONFUSION;
        case 10: return SPELL_SLOW;
        case 11: return SPELL_FEAR;
        case 12: return SPELL_EVARDS_BLACK_TENTACLES;
        case 13: return SPELL_STINKING_CLOUD;
        case 14: return SPELL_ENTANGLE;
        case 15: return SPELL_WEB;
        case 16: return SPELL_GREASE;
        case 17: return SPELL_SOUND_BURST;
        case 18: return SPELL_SLEEP;
        case 19: return SPELL_COLOR_SPRAY;
        case 20: return SPELL_BURNING_HANDS;
    }
    return -1;
}

int IA_uno( int i ) {
    switch( i ) {
        case 0: return SPELL_FINGER_OF_DEATH;
        case 1: return SPELL_SLAY_LIVING;
        case 2: return SPELL_HOLD_MONSTER;
        case 3: return SPELL_SEARING_LIGHT;
        case 4: return SPELL_FLAME_ARROW;
        case 5: return SPELL_HOLD_PERSON;
        case 6: return SPELL_MELFS_ACID_ARROW;
        case 7: return SPELL_BESTOW_CURSE;
        case 8: return SPELL_BLINDNESS_AND_DEAFNESS;
        case 9: return SPELL_MAGIC_MISSILE;
        case 10: return SPELL_NEGATIVE_ENERGY_RAY;
        case 11: return SPELL_DOOM;
        case 12: return SPELL_DAZE;
        case 13: return SPELL_FLARE;
        case 14: return SPELL_RAY_OF_FROST;
        case 15: return SPELL_ACID_SPLASH;
        case 16: return SPELL_ELECTRIC_JOLT;
    }
    return -1;
}

int IA_cura( int i ) {
    switch( i ) {
        case 0: return SPELL_HEAL;
        case 1: return SPELL_CURE_CRITICAL_WOUNDS;
        case 2: return SPELL_CURE_SERIOUS_WOUNDS;
        case 3: return SPELL_CURE_MODERATE_WOUNDS;
        case 4: return SPELL_CURE_LIGHT_WOUNDS;
    }
    return -1;
}

// que conjuros de la lista tiene cada modelo: se mira una vez por resref y queda en el modulo
string IA_tiene( int nTipo ) {
    object oMod = GetModule();
    string sClave = "RDOia" + IntToString( nTipo ) + GetResRef( OBJECT_SELF );
    string s = GetLocalString( oMod, sClave );
    if( s != "" )
        return s;
    int i, n;
    for( i = 0; ( n = nTipo == 0 ? IA_area( i ) : nTipo == 1 ? IA_uno( i ) : IA_cura( i ) ) >= 0; i++ )
        if( GetHasSpell( n ) > 0 )
            s += IntToString( n ) + ",";
    if( s == "" )
        s = ",";
    SetLocalString( oMod, sClave, s );
    return s;
}

// lanza el primero de la lista que le quede
int IA_lanzar( int nTipo, object o ) {
    string s = IA_tiene( nTipo );
    int p = FindSubString( s, "," );
    while( p > 0 ) {
        int nSpell = StringToInt( GetStringLeft( s, p ) );
        if( GetHasSpell( nSpell ) > 0 && !GetHasSpellEffect( nSpell, o ) ) {
            ClearAllActions();
            ActionCastSpellAtObject( nSpell, o );
            return TRUE;
        }
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
    }
    return FALSE;
}

// sin nadie encima: haste al aliado cercano que esta peleando y mejor pega
int IA_haste() {
    if( GetHasSpell( SPELL_HASTE ) <= 0 || Random( 2 ) )
        return FALSE;
    object oMejor = OBJECT_INVALID;
    int n;
    for( n = 1; n <= 4; n++ ) {
        object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 15.0 )
            break;
        if( GetIsInCombat( o ) && !GetHasSpellEffect( SPELL_HASTE, o ) && GetBaseAttackBonus( o ) > GetBaseAttackBonus( oMejor ) )
            oMejor = o;
    }
    if( !GetIsObjectValid( oMejor ) )
        return FALSE;
    ClearAllActions();
    ActionCastSpellAtObject( SPELL_HASTE, oMejor );
    return TRUE;
}

void main() {
    if( IA_ocupado() )
        return;
    if( GetCurrentHitPoints() * 10 < GetMaxHitPoints() * 4 && ( IA_lanzar( 2, OBJECT_SELF ) || IA_pocion() ) )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) )
        return;
    IA_grito();
    if( !GetIsObjectValid( IA_amenaza() ) && IA_haste() )
        return;
    // La reputacion se mide contra o: sus "amigos" son otros enemigos mios y sus "enemigos" son mi bando.
    // Area: otro enemigo a 5 m del blanco y ninguno de mi bando (ni yo) a 6 m.
    object oMio = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, o, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    object oJunto = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, o, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( GetIsObjectValid( oJunto ) && GetDistanceBetween( o, oJunto ) <= 5.0 &&
        ( !GetIsObjectValid( oMio ) || GetDistanceBetween( o, oMio ) > 6.0 ) &&
        GetDistanceToObject( o ) > 6.0 && IA_lanzar( 0, o ) )
        return;
    if( IA_lanzar( 1, o ) )
        return;
    if( GetLocalInt( OBJECT_SELF, "RDOarma" ) && GetDistanceToObject( o ) > 3.0 )
        IA_disparar( o );
    else
        IA_pegar( o );
}
