// NWNX_ON_USE_FEAT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien usa la dote. (12/2026)
// Las cargas no gastan accion: se cancela el "lanzamiento" de la dote y se corre la carga directo, hasta 40 m.
// Una carga por asalto.
#include "nwnx_events"
#include "prc_inc_combmove"

void RDO_seguirPeleando( object oTarget ) {
    if( GetCurrentAction() == ACTION_INVALID && !GetIsDead( oTarget ) )
        ActionAttack( oTarget );
}

void main() {
    int nDote = StringToInt( NWNX_Events_GetEventData( "FEAT_ID" ) );
    int nSub = StringToInt( NWNX_Events_GetEventData( "SUBFEAT_ID" ) );
    int nMov = 0;
    if( nDote == 2823 ) nMov = COMBAT_CHARGE;
    else if( nDote == 3413 ) nMov = COMBAT_CHARGE_BULL_RUSH;
    else if( nDote == 3256 ) nMov = COMBAT_SHIELD_CHARGE;
    else if( nDote == 3257 ) nMov = COMBAT_SHIELD_SLAM;
    else if( nDote == 2898 ) { // menu radial de maniobras
        if( nSub == COMBAT_CHARGE || nSub == COMBAT_CHARGE_BULL_RUSH ) nMov = nSub;
        else WriteTimestampedLogEntry( "CARGA radial sub=" + IntToString( nSub ) );
    }
    if( !nMov )
        return;
    object oPC = OBJECT_SELF;
    object oTarget = StringToObject( NWNX_Events_GetEventData( "TARGET_OBJECT_ID" ) );
    if( !GetIsObjectValid( oTarget ) || oTarget == oPC || GetObjectType( oTarget ) != OBJECT_TYPE_CREATURE )
        return;
    float fDist = GetDistanceBetween( oPC, oTarget );
    // el golpe de escudo de cerca no es una carga: sigue como siempre
    if( nMov == COMBAT_SHIELD_SLAM && MetersToFeet( fDist ) < 10.0 )
        return;
    NWNX_Events_SkipEvent();
    if( GetIsDead( oPC ) || !GetCommandable( oPC ) || GetLocalInt( oPC, "RDOcargando" ) )
        return;
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        int nTipo = GetEffectType( e );
        if( nTipo == EFFECT_TYPE_PARALYZE || nTipo == EFFECT_TYPE_STUNNED || nTipo == EFFECT_TYPE_SLEEP
            || nTipo == EFFECT_TYPE_PETRIFY || nTipo == EFFECT_TYPE_ENTANGLE || nTipo == EFFECT_TYPE_CUTSCENEIMMOBILIZE )
            return;
        e = GetNextEffect( oPC );
    }
    if( GetArea( oTarget ) != GetArea( oPC ) || fDist > 40.0 ) {
        FloatingTextStringOnCreature( "Demasiado lejos para cargar.", oPC, FALSE );
        return;
    }
    if( !LineOfSightObject( oPC, oTarget ) ) {
        FloatingTextStringOnCreature( "No tienes linea recta hasta el objetivo.", oPC, FALSE );
        return;
    }
    SetLocalInt( oPC, "RDOcargando", TRUE );
    DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOcargando" ) );
    if( nMov == COMBAT_CHARGE )
        DoCharge( oPC, oTarget );
    else if( nMov == COMBAT_CHARGE_BULL_RUSH )
        DoCharge( oPC, oTarget, FALSE, TRUE, 0, -1, TRUE );
    else
        DoShieldCharge( oPC, oTarget, nMov == COMBAT_SHIELD_SLAM );
    // al terminar el asalto sigue peleando si no le ordenaron otra cosa
    DelayCommand( 6.0, AssignCommand( oPC, RDO_seguirPeleando( oTarget ) ) );
}
