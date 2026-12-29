// rdo_ia_caster - (12/2026) perfil lanzador. Sin buffs propios en pelea. Cura si esta mal; el apoyo se tira solo sin
// amenaza y si rinde mas que atacar; elige el ataque por su valor (area solo sin aliados dentro); sin conjuros, pelea.
#include "rdo_ia_inc"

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

// que conjuros de la lista tiene cada modelo: se mira una vez por resref y queda en el modulo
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

// Apoyo: cuanto dano EXTRA rinde en lo que queda de pelea, en puntos de golpe. Se compara con el mejor ataque, que es
// lo que se pierde por gastar el turno. +1 al golpe = 5% mas por ataque: sobre uno solo tarda unos 10 turnos en
// pagarse; sobre un grupo de 5, unos 2.
int gApoyo;          // conjuro de apoyo elegido
object oApoyo;       // sobre quien

int gValor;          // su valor

void IA_proponer( int nSpell, object o, int nValor ) {
    nValor = nValor * ( 85 + Random( 31 ) ) / 100;
    if( nValor > gValor && GetHasSpell( nSpell ) > 0 && !GetHasSpellEffect( nSpell, o ) ) {
        gValor = nValor;
        gApoyo = nSpell;
        oApoyo = o;
    }
}

// curar y sacar estados pesan como el resto: lo que se recupera (el doble si esta por caer) o los turnos que se
// devuelven. Vale tambien con alguien encima.
void IA_curas() {
    int nCL = GetHitDice( OBJECT_SELF ), n;
    for( n = 0; n <= 5; n++ ) {
        object o = n ? GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n ) : OBJECT_SELF;
        if( !GetIsObjectValid( o ) || ( n && GetDistanceToObject( o ) > 15.0 ) )
            break;
        int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
        if( nFalta * 3 > GetMaxHitPoints( o ) ) { // recien con un tercio perdido
            int nPeso = GetCurrentHitPoints( o ) * 10 < GetMaxHitPoints( o ) * 3 ? 2 : 1;
            int i;
            for( i = 0; i < 5; i++ ) {
                int nSpell = i == 0 ? SPELL_CURE_LIGHT_WOUNDS : i == 1 ? SPELL_CURE_MODERATE_WOUNDS :
                             i == 2 ? SPELL_CURE_SERIOUS_WOUNDS : i == 3 ? SPELL_CURE_CRITICAL_WOUNDS : SPELL_HEAL;
                int nTope = 5 * ( i + 1 );
                int nCura = i == 4 ? nFalta : 9 * ( i + 1 ) / 2 + ( nCL < nTope ? nCL : nTope );
                IA_proponer( nSpell, o, ( nCura < nFalta ? nCura : nFalta ) * nPeso - ( i + 1 ) * 2 );
            }
        }
        // estados: lo que ese deja de pegar en unos 3 turnos, mas un fijo por dejarlo indefenso
        int nVuelve = IA_ataques( o ) * IA_golpe( o ) * 3 / 2 + 10;
        effect e = GetFirstEffect( o );
        while( GetIsEffectValid( e ) ) {
            int t = GetEffectType( e );
            if( t == EFFECT_TYPE_PARALYZE )
                IA_proponer( SPELL_REMOVE_PARALYSIS, o, nVuelve * 2 );
            else if( t == EFFECT_TYPE_BLINDNESS )
                IA_proponer( SPELL_REMOVE_BLINDNESS_AND_DEAFNESS, o, nVuelve );
            else if( t == EFFECT_TYPE_FRIGHTENED )
                IA_proponer( SPELL_REMOVE_FEAR, o, nVuelve );
            e = GetNextEffect( o );
        }
    }
}

// lo que rinde la criatura llamada (unos 2 DG por nivel del conjuro) medida contra uno mismo: con menos de un cuarto
// de mis DG no vale nada.
int IA_valorInvocar( int i, int nTurnos ) {
    int nSuyo = 2 * i, nMio = GetHitDice( OBJECT_SELF );
    if( nSuyo * 4 < nMio )
        return 0;
    int nParte = 100 * nSuyo / ( nMio > 0 ? nMio : 1 );
    if( nParte > 100 )
        nParte = 100;
    return ( 3 + 2 * i ) * ( nTurnos - 1 ) * nParte / 100 - i * 3;
}

// solo sin nadie encima. Turnos que quedan: 2 mas los enemigos a la vista (hasta 8).
void IA_apoyo() {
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
    // invocar: cuanto antes, mas turnos rinde. Con uno ya llamado, no.
    if( !GetIsObjectValid( GetAssociate( ASSOCIATE_TYPE_SUMMONED ) ) ) {
        int i;
        for( i = 1; i <= 9; i++ )
            IA_proponer( i == 1 ? SPELL_SUMMON_CREATURE_I : i == 2 ? SPELL_SUMMON_CREATURE_II : i == 3 ? SPELL_SUMMON_CREATURE_III :
                         i == 4 ? SPELL_SUMMON_CREATURE_IV : i == 5 ? SPELL_SUMMON_CREATURE_V : i == 6 ? SPELL_SUMMON_CREATURE_VI :
                         i == 7 ? SPELL_SUMMON_CREATURE_VII : i == 8 ? SPELL_SUMMON_CREATURE_VIII : SPELL_SUMMON_CREATURE_IX,
                         OBJECT_SELF, IA_valorInvocar( i, nTurnos ) );
    }
    // favor divino (solo yo): +1 cada 3 niveles al golpe y al dano
    int nBono = GetHitDice( OBJECT_SELF ) / 3;
    nBono = nBono < 1 ? 1 : nBono > 5 ? 5 : nBono;
    IA_proponer( SPELL_DIVINE_FAVOR, OBJECT_SELF, IA_ataques( OBJECT_SELF ) * nBono * ( IA_golpe( OBJECT_SELF ) * 5 + 50 ) * nTurnos / 100 );
}

// el conjuro que mas vale ahora, medido en puntos de golpe: dano (sin pasarse de la vida del blanco) mas la parte
// del blanco que deja fuera de juego, por la probabilidad de que no salve, por cuantos toma. Cuesta 3 por nivel.
int IA_atacar( object o, int nPiso ) {
    string s = IA_tiene();
    int p = FindSubString( s, "," );
    if( p <= 0 )
        return FALSE;
    int nHD = GetHitDice( OBJECT_SELF ), nVida = GetCurrentHitPoints( o ), nGrupo = IA_grupo( o );
    int nMod = GetLocalInt( OBJECT_SELF, "RDOiaMod" );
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
        int nFalla = 100; // % de que no salve
        if( gSalva ) {
            int nSalva = gSalva == 1 ? GetFortitudeSavingThrow( o ) : gSalva == 2 ? GetReflexSavingThrow( o ) : GetWillSavingThrow( o );
            nFalla = ( 9 + gNivel + nMod - nSalva ) * 5;
            nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        }
        int nDano = ( gDano10 * ( nHD < gTope ? nHD : gTope ) + gFijo10 ) / 10;
        nDano = nDano * ( 100 + nFalla ) / 200; // salvando hace la mitad
        if( nDano > nVida )
            nDano = nVida;
        int nValor = ( nDano + nVida * gNeutral / 100 * nFalla / 100 ) * nCuantos - gNivel * 3;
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
    if( !GetHasSpell( SPELL_CURE_LIGHT_WOUNDS ) && !GetHasSpell( SPELL_CURE_MODERATE_WOUNDS ) && IA_pocion() )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) ) {
        IA_buscar();
        return;
    }
    IA_anotar( o );
    IA_grito();
    if( IA_aptitud( o ) )
        return;
    gApoyo = -1;
    gValor = 0;
    IA_curas();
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
