// rdo_moral - (12/2026) Moral de los enemigos. OBJECT_SELF = la criatura que acaba de morir (lo llama nw_c2_default7).
// Cada aliado cercano acumula peso por las bajas que ve (1 si era mas debil, 2 si era igual o mas fuerte, 4 si era el lider).
// Con peso 2 o mas tira d20 + Voluntad (+2 si queda un jefe mas fuerte) contra 10 + peso; si falla, huye. Varias muertes juntas (una bola de fuego) se resuelven en una sola tirada, 1,5 s despues.
// Solo corre al morir alguien: no hay latidos.
// El mas fuerte del grupo no chequea. No tienen miedo: alimanas, no muertos, constructos, cienos, plantas e inmunes al miedo.
#include "infamia_inc"

const float RDO_MORAL_RADIO = 30.0;

int RDO_poder( object o ) {
    return GetHitDice( o ) * 1000 + GetMaxHitPoints( o );
}

int RDO_sinMiedo( object o ) {
    int r = GetRacialType( o );
    int a = GetAppearanceType( o ); // treants y enredaderas cargados con otra raza: 1492, 1496, 1497
    return r == RACIAL_TYPE_VERMIN || r == RACIAL_TYPE_UNDEAD || r == RACIAL_TYPE_CONSTRUCT || r == RACIAL_TYPE_OOZE ||
        r == 52 /* planta (PRC) */ || a == 1492 || a == 1496 || a == 1497 || GetIsImmune( o, IMMUNITY_TYPE_FEAR );
}

int RDO_delGrupo( object o, object oMuerto, object oEnemigo ) {
    return o != oMuerto && !GetIsDead( o ) && !GetIsPC( o ) && !GetIsObjectValid( GetMaster( o ) ) &&
        GetFactionEqual( o, oMuerto ) && GetIsEnemy( oEnemigo, o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO;
}

// mientras huye: si lo alcanzan se da vuelta y pelea; a los 30 s deja de correr
void RDO_huir( object oEnemigo, int nPulsos ) {
    if( GetIsDead( OBJECT_SELF ) )
        return;
    object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC );
    int bAcorralado = nPulsos > 0 && GetIsObjectValid( pc ) && GetDistanceToObject( pc ) < 2.5;
    if( bAcorralado || nPulsos >= 5 ) {
        DeleteLocalInt( OBJECT_SELF, "AI_TOGGLE" ); // vuelve la IA
        ClearAllActions( TRUE );
        return;
    }
    ClearAllActions( TRUE );
    ActionMoveAwayFromObject( GetIsObjectValid( pc ) ? pc : oEnemigo, TRUE, 40.0 );
    DelayCommand( 6.0, RDO_huir( oEnemigo, nPulsos + 1 ) );
}

// una sola tirada por todas las bajas acumuladas. OBJECT_SELF = quien duda
void RDO_tirarMoral( object oEnemigo ) {
    DeleteLocalInt( OBJECT_SELF, "RDOmoralPend" );
    if( GetIsDead( OBJECT_SELF ) || GetLocalInt( OBJECT_SELF, "RDOhuyo" ) )
        return;
    int nPeso = GetLocalInt( OBJECT_SELF, "RDOmoralBaja" );
    int nTirada = d20() + GetWillSavingThrow( OBJECT_SELF ) + GetLocalInt( OBJECT_SELF, "RDOmoralJefe" );
    if( nTirada >= 10 + nPeso )
        return;
    SetLocalInt( OBJECT_SELF, "RDOhuyo", TRUE );
    SetLocalInt( OBJECT_SELF, "AI_TOGGLE", TRUE ); // apaga la IA de Jasperre
    if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) >= 6 && Random( 2 ) )
        SpeakString( Random( 2 ) ? "¡Huyamos!" : "¡Sálvese quien pueda!" );
    RDO_huir( oEnemigo, 0 );
}

void main() {
    object oMuerto = OBJECT_SELF;
    object oEnemigo = GetLastKiller();
    while( GetIsObjectValid( GetMaster( oEnemigo ) ) )
        oEnemigo = GetMaster( oEnemigo );
    if( !GetIsPC( oEnemigo ) || GetIsPC( oMuerto ) || GetIsObjectValid( GetMaster( oMuerto ) ) )
        return;

    // el lider caido es el que superaba en dados de golpe a todos los que quedan; el mas fuerte vivo no chequea
    object oFuerte = OBJECT_INVALID;
    int nMaxHD = 0, n = 1;
    object o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO ) {
        if( RDO_delGrupo( o, oMuerto, oEnemigo ) ) {
            if( !GetIsObjectValid( oFuerte ) || RDO_poder( o ) > RDO_poder( oFuerte ) )
                oFuerte = o;
            if( GetHitDice( o ) > nMaxHD )
                nMaxHD = GetHitDice( o );
        }
        o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, ++n );
    }
    int bLider = nMaxHD > 0 && GetHitDice( oMuerto ) > nMaxHD;

    n = 1;
    o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO ) {
        object c = o;
        o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, ++n );
        if( !RDO_delGrupo( c, oMuerto, oEnemigo ) || RDO_sinMiedo( c ) || GetPlotFlag( c ) || GetLocalInt( c, "RDOhuyo" ) ||
            GetLocalInt( c, "merc" ) || GetLocalInt( c, "INFcivil" ) || INF_esGuardia( c ) )
            continue;
        int nPeso = GetLocalInt( c, "RDOmoralBaja" ) + ( bLider ? 4 : GetHitDice( oMuerto ) >= GetHitDice( c ) ? 2 : 1 );
        SetLocalInt( c, "RDOmoralBaja", nPeso );
        if( nPeso < 2 || ( c == oFuerte && !bLider ) )
            continue;
        SetLocalInt( c, "RDOmoralJefe", !bLider && GetHitDice( oFuerte ) > GetHitDice( c ) ? 2 : 0 );
        if( !GetLocalInt( c, "RDOmoralPend" ) ) {
            SetLocalInt( c, "RDOmoralPend", TRUE );
            AssignCommand( c, DelayCommand( 1.5, RDO_tirarMoral( oEnemigo ) ) );
        }
    }
}
