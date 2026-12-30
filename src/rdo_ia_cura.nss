// rdo_ia_cura - (12/2026) Orden "solo dedicate a curarnos": el clerigo mercenario no ataca, se aparta de los
// enemigos y cura. Se llama a si mismo cada pocos segundos mientras la orden siga (la activa usacurar).
#include "rdo_cura_inc"

void main() {
    object oAmo = GetMaster();
    if( !GetLocalInt( OBJECT_SELF, "RDOhSoloCura" ) || !GetIsPC( oAmo ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOhCuraCiclo" );
        return;
    }
    DelayCommand( 3.0, ExecuteScript( "rdo_ia_cura", OBJECT_SELF ) );
    if( GetIsDead( OBJECT_SELF ) || IsInConversation( OBJECT_SELF ) || GetCurrentAction() == ACTION_CASTSPELL )
        return;

    object oEnemigo = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    int bPelea = GetIsObjectValid( oEnemigo ) && GetDistanceToObject( oEnemigo ) <= 25.0;
    if( bPelea || GetCurrentAction() == ACTION_ATTACKOBJECT )
        ClearAllActions( TRUE );
    if( H_curar() )
        return;
    if( !bPelea )
        return;
    // sin nada que curar: lejos de los enemigos, sin perder al amo
    if( GetArea( oAmo ) != GetArea( OBJECT_SELF ) || GetDistanceToObject( oAmo ) > 18.0 )
        ActionMoveToObject( oAmo, TRUE, 3.0 );
    else if( GetDistanceToObject( oEnemigo ) < 10.0 )
        ActionMoveAwayFromObject( oEnemigo, TRUE, 12.0 );
}
