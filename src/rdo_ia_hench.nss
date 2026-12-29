// rdo_ia_hench - (12/2026) Que hace en la pelea un mercenario contratado. Lo llama HenchmenCombatRound (x0_inc_henai)
// en lugar de DetermineCombatRound, cuando las ordenes (quedarse, seguir, curar al amo, defender) ya se atendieron.
// Respeta la conversacion de estrategias: conjuros con cuidado / a todo su poder, sin conjuros de cerca, contrarrestar,
// arco si / no / a criterio. No se potencia solo.
// NewHenchChallenge: 2 = con cuidado, 0 = por defecto (conservador), -1 = moderado, -4 = a todo su poder.
#include "rdo_ia_magia_inc"
#include "rdo_ia_ficha_inc"

// perfil de cada uno segun sus clases: 1 lanzador, 2 hibrido, 3 de pelea
void H_ficha() {
    ExecuteScript( "rdo_armas", OBJECT_SELF );
    IA_inmunidades();
    IA_fichaDotes();
    IA_fichaAptitudes();
    int nLanza = IA_nivel( CLASS_TYPE_WIZARD, CLASS_TYPE_SORCERER, CLASS_TYPE_CLERIC ) + IA_nivel( CLASS_TYPE_DRUID, CLASS_TYPE_BARD );
    int nPerfil = nLanza * 2 > GetHitDice( OBJECT_SELF ) ? 1 : nLanza || IA_nivel( CLASS_TYPE_PALADIN, CLASS_TYPE_RANGER ) ? 2 : 3;
    SetLocalInt( OBJECT_SELF, "RDOhPerfil", nPerfil );
    SetLocalInt( OBJECT_SELF, "RDOmarcial", nPerfil != 1 );
    SetLocalString( OBJECT_SELF, "RDOiaConj", IA_tiene() );
    int nMod = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
    nMod = nSab > nMod ? nSab : nMod;
    SetLocalInt( OBJECT_SELF, "RDOiaMod", nCar > nMod ? nCar : nMod );
}

void H_tirar() {
    ClearAllActions();
    if( bZona )
        ActionCastSpellAtLocation( gApoyo, gZona );
    else
        ActionCastSpellAtObject( gApoyo, oApoyo );
}

// despues de un conjuro, cuanto espera para el proximo segun la orden
void H_esperar( int nModo ) {
    int nRondas = nModo == 0 ? 4 : nModo == 1 ? 2 : 0;
    if( nRondas ) {
        SetLocalInt( OBJECT_SELF, "RDOhEsp", TRUE );
        DelayCommand( 6.0 * nRondas, DeleteLocalInt( OBJECT_SELF, "RDOhEsp" ) );
    }
}

int IA_nivelDe( object o, int a, int b, int c ) {
    return GetLevelByClass( a, o ) + GetLevelByClass( b, o ) + ( c == CLASS_TYPE_INVALID ? 0 : GetLevelByClass( c, o ) );
}

// TRUE si uso un conjuro o aptitud
int H_magia( object o ) {
    float f = GetLocalFloat( OBJECT_SELF, "NewHenchChallenge" );
    int nModo = f <= -4.0 ? 3 : f < 0.0 ? 2 : f >= 2.0 ? 0 : 1;
    SetLocalInt( OBJECT_SELF, "RDOnoAliados", nModo < 3 );

    int nContra = GetLocalInt( OBJECT_SELF, "RDOcontra" ); // 1 arcanos, 2 divinos
    if( ( nContra == 1 && IA_nivelDe( o, CLASS_TYPE_WIZARD, CLASS_TYPE_SORCERER, CLASS_TYPE_BARD ) ) ||
        ( nContra == 2 && IA_nivelDe( o, CLASS_TYPE_CLERIC, CLASS_TYPE_DRUID, CLASS_TYPE_INVALID ) ) ) {
        ClearAllActions();
        ActionCounterSpell( o );
        return TRUE;
    }

    int nArma = IA_valorArma( o );
    // curar no se guarda: el amo ya lo atendio BioWare, aca el resto de los suyos
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    IA_curas();
    if( gApoyo >= 0 && gValor >= nArma ) {
        H_tirar();
        return TRUE;
    }
    if( GetLocalInt( OBJECT_SELF, "RDOhEsp" ) )
        return FALSE;
    // conservador: no gasta en un flojo que anda solo; con cuidado: solo contra uno fuerte o contra varios
    int nDif = GetHitDice( o ) - GetHitDice( OBJECT_SELF );
    object o3 = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 3, CREATURE_TYPE_IS_ALIVE, TRUE );
    int bVarios = GetIsObjectValid( o3 ) && GetDistanceToObject( o3 ) <= 15.0;
    if( nModo == 0 && nDif < -1 && !bVarios )
        return FALSE;
    object o2 = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 2, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( nModo == 1 && nDif <= -5 && !( GetIsObjectValid( o2 ) && GetDistanceToObject( o2 ) <= 15.0 ) )
        return FALSE;
    if( IA_aptitud( o ) ) {
        H_esperar( nModo );
        return TRUE;
    }
    // cuanto mas que pegar tiene que rendir el conjuro
    int nPiso = nArma * ( nModo == 0 ? 250 : nModo == 1 ? 150 : nModo == 2 ? 120 : 100 ) / 100;
    gApoyo = -1;
    gValor = 0;
    int nEscudo = IA_escudo( o );
    if( nModo >= 2 ) { // apoyo y disipar: solo si le sueltan la mano
        if( !GetIsObjectValid( IA_amenaza() ) )
            IA_apoyo();
        IA_disipar( o, nEscudo );
    }
    IA_toque( o, nEscudo );
    if( IA_atacar( o, gValor > nPiso ? gValor : nPiso, nEscudo ) ) {
        H_esperar( nModo );
        return TRUE;
    }
    if( gApoyo >= 0 && gValor >= nPiso ) {
        H_tirar();
        H_esperar( nModo );
        return TRUE;
    }
    return FALSE;
}

void main() {
    object o = GetLocalObject( OBJECT_SELF, "RDOhBlanco" );
    if( !GetIsObjectValid( o ) || GetIsDead( o ) )
        return;
    if( !GetLocalInt( OBJECT_SELF, "RDOhPerfil" ) )
        H_ficha();
    if( IA_ocupado() || IA_zona( o ) )
        return;
    // HenchmenCombatRound pone 10 con "sin conjuros de cerca"
    if( GetLocalInt( OBJECT_SELF, "X2_L_STOPCASTING" ) != 10 && ( IA_purga() || H_magia( o ) ) )
        return;
    if( IA_dote( o ) )
        return;
    // HenchRange: -1 sin arco, 0 a su criterio, mas = dispara si el enemigo esta mas lejos (100 = siempre)
    float fRango = GetLocalFloat( OBJECT_SELF, "HenchRange" );
    float d = GetDistanceToObject( o );
    int nTiene = GetLocalInt( OBJECT_SELF, "RDOarma" );
    int bArco = fRango >= 100.0 || ( fRango > 0.0 && d > fRango ) ||
                ( fRango == 0.0 && d > 3.0 && ( nTiene == 2 || ( nTiene && IA_trabado() ) ) );
    if( bArco )
        IA_disparar( o );
    else
        IA_pegar( o );
}
