// NWNX_ON_USE_FEAT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien usa la dote. (12/2026)
// Las cargas no gastan accion: se cancela el "lanzamiento" de la dote y se corre la carga directo, hasta 40 m.
// El golpe sale al llegar; si interrumpe la carrera cae derribado. Una carga por asalto.
#include "nwnx_events"
#include "prc_inc_combmove"

void RDO_seguirPeleando( object oTarget ) {
    if( GetCurrentAction() == ACTION_INVALID && !GetIsDead( oTarget ) )
        ActionAttack( oTarget );
}

void RDO_cargaSinVelocidad() {
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOcarga" )
            RemoveEffect( OBJECT_SELF, e );
        e = GetNextEffect( OBJECT_SELF );
    }
}

// Llego al objetivo: el golpe de la carga, con la distancia recorrida.
void RDO_cargaGolpe( object oTarget, int nMov, float fRecorrido ) {
    object oPC = OBJECT_SELF;
    RDO_cargaSinVelocidad(); // la carga pone la suya (con la penalizacion a la CA)
    SetLocalFloat( oPC, "RDOcargaLlego", MetersToFeet( fRecorrido ) );
    if( nMov == COMBAT_CHARGE )
        DoCharge( oPC, oTarget );
    else if( nMov == COMBAT_CHARGE_BULL_RUSH )
        DoCharge( oPC, oTarget, FALSE, TRUE, 0, -1, TRUE );
    else
        DoShieldCharge( oPC, oTarget, nMov == COMBAT_SHIELD_SLAM );
    DeleteLocalFloat( oPC, "RDOcargaLlego" );
    // al terminar el asalto sigue peleando si no le ordenaron otra cosa
    DelayCommand( 6.0, RDO_seguirPeleando( oTarget ) );
}

void RDO_cargaFallida( string sTexto ) {
    RDO_cargaSinVelocidad();
    FloatingTextStringOnCreature( sTexto, OBJECT_SELF, FALSE );
    ClearAllActions( TRUE );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, ExtraordinaryEffect( EffectKnockdown() ), OBJECT_SELF, 6.0 );
}

// Sigue la carrera: si la interrumpe (se detiene, hace otra cosa o se desvia) cae al suelo.
void RDO_cargaPaso( object oTarget, int nMov, float fRecorrido, vector vAntes, int nPaso, int nQuieto ) {
    object oPC = OBJECT_SELF;
    if( GetIsDead( oPC ) || GetIsDead( oTarget ) || GetArea( oTarget ) != GetArea( oPC ) ) {
        RDO_cargaSinVelocidad();
        return;
    }
    if( GetIsInMeleeRange( oPC, oTarget ) || GetDistanceBetween( oPC, oTarget ) <= 2.5 ) {
        RDO_cargaGolpe( oTarget, nMov, fRecorrido );
        return;
    }
    vector vAhora = GetPosition( oPC );
    vector vPaso = vAhora - vAntes;
    float fPaso = VectorMagnitude( vPaso );
    int nAccion = GetCurrentAction( oPC );
    if( nPaso > 1 ) { // los primeros instantes son de arranque
        nQuieto = fPaso < 0.1 ? nQuieto + 1 : 0;
        vector vHacia = GetPosition( oTarget ) - vAntes;
        int bDesvio = fPaso >= 0.1 && ( vPaso.x * vHacia.x + vPaso.y * vHacia.y ) < 0.5 * fPaso * VectorMagnitude( vHacia );
        int bOtraCosa = nAccion != ACTION_MOVETOPOINT && !( nAccion == ACTION_ATTACKOBJECT && GetAttackTarget( oPC ) == oTarget );
        if( bDesvio || bOtraCosa || nQuieto >= 3 ) {
            RDO_cargaFallida( "¡Interrumpiste la carga y pierdes el equilibrio!" );
            return;
        }
    }
    if( nPaso >= 40 ) { // 10 segundos
        RDO_cargaSinVelocidad();
        FloatingTextStringOnCreature( "No alcanzaste al objetivo: la carga se pierde.", oPC, FALSE );
        return;
    }
    DelayCommand( 0.25, RDO_cargaPaso( oTarget, nMov, fRecorrido, vAhora, nPaso + 1, nQuieto ) );
}

void RDO_cargaInicio( object oTarget, int nMov, float fRecorrido ) {
    effect eVel = TagEffect( ExtraordinaryEffect( EffectMovementSpeedIncrease( 99 ) ), "RDOcarga" );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, eVel, OBJECT_SELF, 10.0 );
    SetIsCharging( OBJECT_SELF );
    ClearAllActions( TRUE );
    ActionMoveToObject( oTarget, TRUE );
    DelayCommand( 0.25, RDO_cargaPaso( oTarget, nMov, fRecorrido, GetPosition( OBJECT_SELF ), 1, 0 ) );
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
    if( MetersToFeet( fDist ) < 10.0 ) {
        FloatingTextStringOnCreature( "Estás demasiado cerca para cargar.", oPC, FALSE );
        return;
    }
    SetLocalInt( oPC, "RDOcargando", TRUE );
    DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOcargando" ) );
    AssignCommand( oPC, RDO_cargaInicio( oTarget, nMov, fDist ) );
}
