// NWNX_ON_USE_FEAT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien usa la dote. (12/2026)
// La dote Volar no gasta accion: el costo ya es la animacion. Se cancela el uso normal y se corre feat_fly directo.
#include "nwnx_events"

void main() {
    if( StringToInt( NWNX_Events_GetEventData( "FEAT_ID" ) ) != 27133 )
        return;
    object oPC = OBJECT_SELF;
    NWNX_Events_SkipEvent();
    if( GetIsDead( oPC ) || !GetCommandable( oPC ) )
        return;
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        int nTipo = GetEffectType( e );
        if( nTipo == EFFECT_TYPE_PARALYZE || nTipo == EFFECT_TYPE_STUNNED || nTipo == EFFECT_TYPE_SLEEP
            || nTipo == EFFECT_TYPE_PETRIFY || nTipo == EFFECT_TYPE_ENTANGLE || nTipo == EFFECT_TYPE_CUTSCENEIMMOBILIZE )
            return;
        e = GetNextEffect( oPC );
    }
    object oTarget = StringToObject( NWNX_Events_GetEventData( "TARGET_OBJECT_ID" ) );
    if( !GetIsObjectValid( oTarget ) || GetObjectType( oTarget ) == 0 ) // punto del terreno
        oTarget = OBJECT_INVALID;
    location lDestino = GetIsObjectValid( oTarget ) ? GetLocation( oTarget ) :
        Location( GetArea( oPC ), Vector( StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_X" ) ),
                                          StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_Y" ) ),
                                          StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_Z" ) ) ), GetFacing( oPC ) );
    SetLocalInt( oPC, "RDOvolarDirecto", TRUE );
    SetLocalObject( oPC, "RDOvolarObj", oTarget );
    SetLocalLocation( oPC, "RDOvolarLoc", lDestino );
    ExecuteScript( "feat_fly", oPC );
    DeleteLocalInt( oPC, "RDOvolarDirecto" );
    DeleteLocalObject( oPC, "RDOvolarObj" );
    DeleteLocalLocation( oPC, "RDOvolarLoc" );
}
