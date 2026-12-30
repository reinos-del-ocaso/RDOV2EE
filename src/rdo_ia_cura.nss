// rdo_ia_cura - (12/2026) Orden "solo dedicate a curarnos": el clerigo mercenario no ataca, se aparta de los
// enemigos y cura. Se llama a si mismo cada pocos segundos mientras la orden siga (la activa usacurar).
#include "rdo_cura_inc"

// Se aleja del enemigo; hacia el amo si por ahi queda mas lejos del peligro
void H_escapar( object oAmo, object oEnemigo ) {
    ClearAllActions();
    if( GetArea( oAmo ) == GetArea( OBJECT_SELF )
            && GetDistanceBetween( oAmo, oEnemigo ) > GetDistanceToObject( oEnemigo ) + 3.0 )
        ActionMoveToObject( oAmo, TRUE, 2.0 );
    else
        ActionMoveAwayFromObject( oEnemigo, TRUE, 10.0 );
}

void main() {
    object oAmo = GetMaster();
    if( !GetLocalInt( OBJECT_SELF, "RDOhSoloCura" ) || !GetIsPC( oAmo ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOhCuraCiclo" );
        return;
    }
    DelayCommand( 2.0, ExecuteScript( "rdo_ia_cura", OBJECT_SELF ) );
    if( GetIsDead( OBJECT_SELF ) || IsInConversation( OBJECT_SELF ) || GetCurrentAction() == ACTION_CASTSPELL )
        return;

    object oEnemigo = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    float fEnemigo = GetIsObjectValid( oEnemigo ) ? GetDistanceToObject( oEnemigo ) : 100.0;
    int bPelea = fEnemigo <= 25.0;
    int bEncima = fEnemigo <= 5.0;
    if( GetCurrentAction() == ACTION_ATTACKOBJECT )
        ClearAllActions( TRUE );
    if( !bEncima )
        SetActionMode( OBJECT_SELF, ACTION_MODE_DEFENSIVE_CAST, FALSE );

    // con un enemigo encima y sin concentracion para aguantarlo, primero escapa
    if( bEncima && !RDO_concentracionAlcanza( 2 ) ) {
        H_escapar( oAmo, oEnemigo );
        return;
    }

    // en pelea cura al que perdio mas de un cuarto; fuera de ella, mas de un decimo
    if( H_curarGrupo( oAmo, bPelea ? 4 : 10, bEncima ) )
        return;
    if( bEncima ) {
        H_escapar( oAmo, oEnemigo );
        return;
    }
    // no hay cura propia y el amo esta mal: lo mismo que hace la orden manual
    if( GetArea( oAmo ) == GetArea( OBJECT_SELF ) && GetCurrentHitPoints( oAmo ) * 2 < GetMaxHitPoints( oAmo ) )
        ExecuteScript( "rdo_cura_orden", OBJECT_SELF );
    if( GetCurrentAction() == ACTION_CASTSPELL )
        return;

    // sigue al amo de cerca, sin meterse entre los enemigos
    if( GetArea( oAmo ) != GetArea( OBJECT_SELF ) || GetDistanceToObject( oAmo ) > 15.0
            || ( GetDistanceToObject( oAmo ) > 3.5 && fEnemigo > 8.0 ) ) {
        if( GetCurrentAction() != ACTION_FOLLOW ) {
            ClearAllActions();
            ActionForceFollowObject( oAmo, 2.5 );
        }
    }
}
