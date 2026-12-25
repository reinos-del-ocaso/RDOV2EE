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

// Derribar, desarmar, embestir y golpe de escudo: sustituyen un golpe, no gastan la accion.
void RDO_maniobra( object oTarget, int nMov ) {
    object oPC = OBJECT_SELF;
    if( GetIsDead( oPC ) || GetIsDead( oTarget ) || GetLocalInt( oPC, "RDOmaniobra" ) )
        return;
    if( GetArea( oTarget ) != GetArea( oPC ) || ( !GetIsInMeleeRange( oPC, oTarget ) && GetDistanceBetween( oPC, oTarget ) > 3.0 ) ) {
        FloatingTextStringOnCreature( "No alcanzaste al objetivo.", oPC, FALSE );
        return;
    }
    SetLocalInt( oPC, "RDOmaniobra", TRUE ); // una por asalto
    DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOmaniobra" ) );
    if( nMov == COMBAT_BULL_RUSH )
        DoBullRush( oPC, oTarget, 0 );
    else if( nMov == COMBAT_TRIP )
        DoTrip( oPC, oTarget, 0 );
    else if( nMov == COMBAT_DISARM )
        DoDisarm( oPC, oTarget );
    else
        DoShieldBash( oPC, oTarget );
    DelayCommand( 1.0, RDO_seguirPeleando( oTarget ) );
}

void RDO_irYManiobrar( object oTarget, int nMov ) {
    if( GetIsInMeleeRange( OBJECT_SELF, oTarget ) ) {
        RDO_maniobra( oTarget, nMov );
        return;
    }
    ClearAllActions( TRUE );
    ActionMoveToObject( oTarget, TRUE, 1.0 );
    ActionDoCommand( RDO_maniobra( oTarget, nMov ) );
}

int RDO_impedido( object oPC ) {
    if( GetIsDead( oPC ) || !GetCommandable( oPC ) )
        return TRUE;
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        int nTipo = GetEffectType( e );
        if( nTipo == EFFECT_TYPE_PARALYZE || nTipo == EFFECT_TYPE_STUNNED || nTipo == EFFECT_TYPE_SLEEP
            || nTipo == EFFECT_TYPE_PETRIFY || nTipo == EFFECT_TYPE_ENTANGLE || nTipo == EFFECT_TYPE_CUTSCENEIMMOBILIZE )
            return TRUE;
        e = GetNextEffect( oPC );
    }
    return FALSE;
}

// Arrollar: la carrera es el costo. Admite una criatura o un punto del suelo.
void RDO_arrollar( object oTarget ) {
    object oPC = OBJECT_SELF;
    location lDestino;
    if( GetIsObjectValid( oTarget ) && oTarget != oPC )
        lDestino = GetLocation( oTarget );
    else {
        oTarget = OBJECT_INVALID;
        lDestino = Location( GetArea( oPC ), Vector( StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_X" ) ),
            StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_Y" ) ),
            StringToFloat( NWNX_Events_GetEventData( "TARGET_POSITION_Z" ) ) ), GetFacing( oPC ) );
    }
    float fDist = GetDistanceBetweenLocations( GetLocation( oPC ), lDestino );
    if( fDist < 0.0 || fDist > 20.0 ) {
        FloatingTextStringOnCreature( "Demasiado lejos para arrollar.", oPC, FALSE );
        return;
    }
    SetLocalInt( oPC, "RDOmaniobra", TRUE );
    DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOmaniobra" ) );
    DoOverrun( oPC, oTarget, lDestino );
}

void main() {
    int nDote = StringToInt( NWNX_Events_GetEventData( "FEAT_ID" ) );
    int nSub = StringToInt( NWNX_Events_GetEventData( "SUBFEAT_ID" ) );
    int nMov = 0;
    if( nDote == 2823 ) nMov = COMBAT_CHARGE;
    else if( nDote == 3413 ) nMov = COMBAT_CHARGE_BULL_RUSH;
    else if( nDote == 3256 ) nMov = COMBAT_SHIELD_CHARGE;
    else if( nDote == 3257 ) nMov = COMBAT_SHIELD_SLAM;
    else if( nDote == 2810 ) nMov = COMBAT_BULL_RUSH;
    else if( nDote == 2811 ) nMov = COMBAT_OVERRUN;
    else if( nDote == 2822 ) nMov = COMBAT_TRIP;
    else if( nDote == 2898 || nDote == 5195 ) { // menus radiales de maniobras (la presa gasta accion)
        if( nSub == COMBAT_CHARGE || nSub == COMBAT_CHARGE_BULL_RUSH || nSub == COMBAT_BULL_RUSH || nSub == COMBAT_OVERRUN
            || nSub == COMBAT_TRIP || nSub == COMBAT_DISARM || nSub == COMBAT_SHIELD_BASH ) nMov = nSub;
        else WriteTimestampedLogEntry( "MANIOBRA radial dote=" + IntToString( nDote ) + " sub=" + IntToString( nSub ) );
    }
    if( !nMov )
        return;
    object oPC = OBJECT_SELF;
    object oTarget = StringToObject( NWNX_Events_GetEventData( "TARGET_OBJECT_ID" ) );
    if( nMov == COMBAT_OVERRUN ) {
        NWNX_Events_SkipEvent();
        if( !RDO_impedido( oPC ) && !GetLocalInt( oPC, "RDOmaniobra" ) )
            RDO_arrollar( oTarget );
        return;
    }
    if( !GetIsObjectValid( oTarget ) || oTarget == oPC || GetObjectType( oTarget ) != OBJECT_TYPE_CREATURE )
        return;
    if( nMov == COMBAT_BULL_RUSH || nMov == COMBAT_TRIP || nMov == COMBAT_DISARM || nMov == COMBAT_SHIELD_BASH ) {
        NWNX_Events_SkipEvent();
        if( !RDO_impedido( oPC ) && !GetLocalInt( oPC, "RDOmaniobra" ) && GetArea( oTarget ) == GetArea( oPC ) )
            AssignCommand( oPC, RDO_irYManiobrar( oTarget, nMov ) );
        return;
    }
    float fDist = GetDistanceBetween( oPC, oTarget );
    // el golpe de escudo de cerca no es una carga: sigue como siempre
    if( nMov == COMBAT_SHIELD_SLAM && MetersToFeet( fDist ) < 10.0 )
        return;
    NWNX_Events_SkipEvent();
    if( RDO_impedido( oPC ) || GetLocalInt( oPC, "RDOcargando" ) )
        return;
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
