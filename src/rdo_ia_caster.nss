// rdo_ia_caster - (12/2026) perfil lanzador. Sin buffs propios en pelea. Cura si esta mal; el apoyo se tira solo sin
// amenaza y si rinde mas que atacar; elige el ataque por su valor (area solo sin aliados dentro); sin conjuros, pelea.
#include "rdo_ia_inc"

// valor de cada conjuro de ataque: dano promedio x10 por nivel (hasta tope) o fijo x10, cuanto neutraliza (0-100),
// que salvacion lo frena (1 fort, 2 reflejos, 3 voluntad), si es de area y si es mental.
int gDano10, gTope, gNeutral, gSalva, gArea, gMental, gFijo10;

void IA_d( int d, int t, int n, int s, int a, int m, int f ) {
    gDano10 = d; gTope = t; gNeutral = n; gSalva = s; gArea = a; gMental = m; gFijo10 = f;
}

void IA_datos( int nSpell ) {
    IA_d( 0, 0, 0, 0, 0, 0, 0 );
    switch( nSpell ) {
        case SPELL_METEOR_SWARM: IA_d( 0, 0, 0, 2, 1, 0, 700 ); break;
        case SPELL_HORRID_WILTING: IA_d( 45, 25, 0, 1, 1, 0, 0 ); break;
        case SPELL_FIRE_STORM: IA_d( 35, 20, 0, 2, 1, 0, 0 ); break;
        case SPELL_CHAIN_LIGHTNING: IA_d( 35, 20, 0, 2, 1, 0, 0 ); break;
        case SPELL_FLAME_STRIKE: IA_d( 35, 15, 0, 2, 1, 0, 0 ); break;
        case SPELL_CONE_OF_COLD: IA_d( 35, 15, 0, 2, 1, 0, 0 ); break;
        case SPELL_ICE_STORM: IA_d( 0, 0, 0, 0, 1, 0, 200 ); break;
        case SPELL_FIREBALL: IA_d( 35, 10, 0, 2, 1, 0, 0 ); break;
        case SPELL_LIGHTNING_BOLT: IA_d( 35, 10, 0, 2, 1, 0, 0 ); break;
        case SPELL_BURNING_HANDS: IA_d( 25, 5, 0, 2, 1, 0, 0 ); break;
        case SPELL_SOUND_BURST: IA_d( 0, 0, 50, 3, 1, 0, 45 ); break;
        case SPELL_CONFUSION: IA_d( 0, 0, 70, 3, 1, 1, 0 ); break;
        case SPELL_FEAR: IA_d( 0, 0, 65, 3, 1, 1, 0 ); break;
        case SPELL_SLEEP: IA_d( 0, 0, 75, 3, 1, 1, 0 ); break;
        case SPELL_COLOR_SPRAY: IA_d( 0, 0, 60, 3, 1, 1, 0 ); break;
        case SPELL_SLOW: IA_d( 0, 0, 40, 3, 1, 0, 0 ); break;
        case SPELL_EVARDS_BLACK_TENTACLES: IA_d( 0, 0, 60, 1, 1, 0, 100 ); break;
        case SPELL_STINKING_CLOUD: IA_d( 0, 0, 55, 1, 1, 0, 0 ); break;
        case SPELL_ENTANGLE: IA_d( 0, 0, 35, 2, 1, 0, 0 ); break;
        case SPELL_WEB: IA_d( 0, 0, 45, 2, 1, 0, 0 ); break;
        case SPELL_GREASE: IA_d( 0, 0, 25, 2, 1, 0, 0 ); break;
        case SPELL_FINGER_OF_DEATH: IA_d( 0, 0, 100, 1, 0, 0, 0 ); break;
        case SPELL_SLAY_LIVING: IA_d( 0, 0, 100, 1, 0, 0, 0 ); break;
        case SPELL_HOLD_MONSTER: IA_d( 0, 0, 90, 3, 0, 1, 0 ); break;
        case SPELL_HOLD_PERSON: IA_d( 0, 0, 90, 3, 0, 1, 0 ); break;
        case SPELL_SEARING_LIGHT: IA_d( 23, 10, 0, 0, 0, 0, 0 ); break;
        case SPELL_FLAME_ARROW: IA_d( 35, 20, 0, 2, 0, 0, 0 ); break;
        case SPELL_MELFS_ACID_ARROW: IA_d( 0, 0, 0, 0, 0, 0, 150 ); break;
        case SPELL_BESTOW_CURSE: IA_d( 0, 0, 30, 3, 0, 0, 0 ); break;
        case SPELL_BLINDNESS_AND_DEAFNESS: IA_d( 0, 0, 50, 1, 0, 0, 0 ); break;
        case SPELL_MAGIC_MISSILE: IA_d( 0, 0, 0, 0, 0, 0, 140 ); break;
        case SPELL_NEGATIVE_ENERGY_RAY: IA_d( 0, 0, 0, 3, 0, 0, 100 ); break;
        case SPELL_DOOM: IA_d( 0, 0, 15, 3, 0, 1, 0 ); break;
        case SPELL_DAZE: IA_d( 0, 0, 30, 3, 0, 1, 0 ); break;
        case SPELL_FLARE: IA_d( 0, 0, 8, 1, 0, 0, 0 ); break;
        case SPELL_RAY_OF_FROST: IA_d( 0, 0, 0, 0, 0, 0, 30 ); break;
        case SPELL_ACID_SPLASH: IA_d( 0, 0, 0, 0, 0, 0, 30 ); break;
        case SPELL_ELECTRIC_JOLT: IA_d( 0, 0, 0, 0, 0, 0, 30 ); break;
    }
}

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
    for( i = 0; ( n = nTipo == 0 ? IA_ataque( i ) : IA_cura( i ) ) >= 0; i++ )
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

// Apoyo: cuanto dano EXTRA rinde en lo que queda de pelea, en puntos de golpe. Se compara con el mejor ataque, que es
// lo que se pierde por gastar el turno. +1 al golpe = 5% mas por ataque: sobre uno solo tarda unos 10 turnos en
// pagarse; sobre un grupo de 5, unos 2.
int gApoyo;          // conjuro de apoyo elegido
object oApoyo;       // sobre quien

int IA_golpe( object o ) { return 5 + GetAbilityModifier( ABILITY_STRENGTH, o ); }
int IA_ataques( object o ) { int n = 1 + ( GetBaseAttackBonus( o ) - 1 ) / 5; return n > 4 ? 4 : n; }
int gValor;          // su valor

void IA_proponer( int nSpell, object o, int nValor ) {
    nValor = nValor * ( 85 + Random( 31 ) ) / 100;
    if( nValor > gValor && GetHasSpell( nSpell ) > 0 && !GetHasSpellEffect( nSpell, o ) ) {
        gValor = nValor;
        gApoyo = nSpell;
        oApoyo = o;
    }
}

// solo sin nadie encima. Turnos que quedan: 2 mas los enemigos a la vista (hasta 8).
void IA_apoyo() {
    gValor = 0;
    gApoyo = -1;
    int nTurnos = 2;
    while( nTurnos < 8 && GetIsObjectValid( IA_enemigo( nTurnos - 1 ) ) )
        nTurnos++;
    int n, nGrupo = 0; // suma de lo que rinde un +1 en cada uno de mi bando que pelea cerca
    object oMejor = OBJECT_INVALID;
    for( n = 1; n <= 6; n++ ) {
        object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 10.0 )
            break;
        if( !GetIsInCombat( o ) )
            continue;
        nGrupo += IA_ataques( o ) * IA_golpe( o ) * 5; // en centesimos
        if( !GetHasSpellEffect( SPELL_HASTE, o ) && GetBaseAttackBonus( o ) > GetBaseAttackBonus( oMejor ) )
            oMejor = o;
    }
    if( GetIsObjectValid( oMejor ) ) {
        // haste: un ataque mas (mitad de las veces pega) y algo de defensa
        IA_proponer( SPELL_HASTE, oMejor, IA_golpe( oMejor ) * nTurnos * 3 / 4 );
        // aid: +1 a uno y unos puntos de vida temporales
        IA_proponer( SPELL_AID, oMejor, IA_ataques( oMejor ) * IA_golpe( oMejor ) * 5 * nTurnos / 100 + 4 );
    }
    IA_proponer( SPELL_BLESS, OBJECT_SELF, nGrupo * nTurnos / 100 );
    IA_proponer( SPELL_PRAYER, OBJECT_SELF, nGrupo * nTurnos * 2 / 100 ); // suma a los mios y resta a los otros
    // favor divino (solo yo): +1 cada 3 niveles al golpe y al dano
    int nBono = GetHitDice( OBJECT_SELF ) / 3;
    nBono = nBono < 1 ? 1 : nBono > 5 ? 5 : nBono;
    IA_proponer( SPELL_DIVINE_FAVOR, OBJECT_SELF, IA_ataques( OBJECT_SELF ) * nBono * ( IA_golpe( OBJECT_SELF ) * 5 + 50 ) * nTurnos / 100 );
}

// cuantos enemigos hay juntos en el blanco (hasta 4); 0 si alguno de mi bando quedaria dentro
int IA_grupo( object o ) {
    // La reputacion se mide contra o: sus "amigos" son otros enemigos mios y sus "enemigos" son mi bando.
    object oMio = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, o, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( GetDistanceToObject( o ) <= 6.0 || ( GetIsObjectValid( oMio ) && GetDistanceBetween( o, oMio ) <= 6.0 ) )
        return 0;
    int n;
    for( n = 1; n < 4; n++ ) {
        object c = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, o, n, CREATURE_TYPE_IS_ALIVE, TRUE );
        if( !GetIsObjectValid( c ) || GetDistanceBetween( o, c ) > 5.0 )
            break;
    }
    return n;
}

// el conjuro que mas vale ahora, medido en puntos de golpe: dano (sin pasarse de la vida del blanco) mas la parte
// del blanco que deja fuera de juego, por la probabilidad de que no salve, por cuantos toma. Cuesta 3 por nivel.
int IA_atacar( object o, int nPiso ) {
    string s = IA_tiene( 0 );
    int p = FindSubString( s, "," );
    if( p <= 0 )
        return FALSE;
    int nHD = GetHitDice( OBJECT_SELF ), nVida = GetCurrentHitPoints( o ), nGrupo = IA_grupo( o );
    int nInt = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
    int nMod = nInt > nSab ? nInt : nSab;
    if( nCar > nMod )
        nMod = nCar;
    int nMejor = -1, nValorMejor = nPiso;
    while( p > 0 ) {
        int nSpell = StringToInt( GetStringLeft( s, p ) );
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
        IA_datos( nSpell );
        int nCuantos = gArea ? nGrupo : 1;
        if( !nCuantos || GetHasSpell( nSpell ) <= 0 || GetHasSpellEffect( nSpell, o ) )
            continue;
        if( gMental && GetIsImmune( o, IMMUNITY_TYPE_MIND_SPELLS ) )
            continue;
        int nNivel = StringToInt( Get2DAString( "spells", "Innate", nSpell ) );
        int nFalla = 100; // % de que no salve
        if( gSalva ) {
            int nSalva = gSalva == 1 ? GetFortitudeSavingThrow( o ) : gSalva == 2 ? GetReflexSavingThrow( o ) : GetWillSavingThrow( o );
            nFalla = ( 9 + nNivel + nMod - nSalva ) * 5;
            nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        }
        int nDano = ( gDano10 * ( nHD < gTope ? nHD : gTope ) + gFijo10 ) / 10;
        nDano = nDano * ( 100 + nFalla ) / 200; // salvando hace la mitad
        if( nDano > nVida )
            nDano = nVida;
        int nValor = ( nDano + nVida * gNeutral / 100 * nFalla / 100 ) * nCuantos - nNivel * 3;
        nValor = nValor * ( 85 + Random( 31 ) ) / 100;
        if( nValor > nValorMejor ) {
            nValorMejor = nValor;
            nMejor = nSpell;
        }
    }
    if( nMejor < 0 )
        return FALSE;
    ClearAllActions();
    ActionCastSpellAtObject( nMejor, o );
    return TRUE;
}

void main() {
    if( IA_ocupado() )
        return;
    if( GetCurrentHitPoints() * 10 < GetMaxHitPoints() * 4 && ( IA_lanzar( 1, OBJECT_SELF ) || IA_pocion() ) )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) )
        return;
    IA_grito();
    gApoyo = -1;
    gValor = 0;
    if( !GetIsObjectValid( IA_amenaza() ) ) // con uno en la cara no se buffea
        IA_apoyo();
    if( IA_atacar( o, gValor ) )
        return;
    if( gApoyo >= 0 ) {
        ClearAllActions();
        ActionCastSpellAtObject( gApoyo, oApoyo );
        return;
    }
    if( GetLocalInt( OBJECT_SELF, "RDOarma" ) && GetDistanceToObject( o ) > 3.0 )
        IA_disparar( o );
    else
        IA_pegar( o );
}
