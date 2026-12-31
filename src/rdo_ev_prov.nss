// NWNX_ON_USE_SKILL_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien usa la habilidad.
#include "nwnx_events"
#include "rdo_prov_inc"

void main()
{
    object oPj = OBJECT_SELF;
    if( !GetIsPC( oPj ) || GetIsDM( oPj ) )
        return;
    if( StringToInt( NWNX_Events_GetEventData( "SKILL_ID" ) ) != SKILL_TAUNT )
        return;
    object oNpc = StringToObject( NWNX_Events_GetEventData( "TARGET_OBJECT_ID" ) );
    if( GetObjectType( oNpc ) != OBJECT_TYPE_CREATURE || GetIsPC( oNpc ) || GetIsDead( oNpc )
            || !GetIsEnemy( oPj, oNpc ) )
        return;

    // Solo si ya esta pegando cuerpo a cuerpo
    object oBlanco = GetAttackTarget( oNpc );
    if( !GetIsObjectValid( oBlanco ) || GetDistanceBetween( oNpc, oBlanco ) > 5.0 )
        return;
    if( GetWeaponRanged( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oNpc ) ) )
        return;

    int nAsaltos = 2 + GetSkillRank( SKILL_TAUNT, oPj, TRUE ) / 5;
    int nSerie = GetLocalInt( oNpc, RDO_PROV_SERIE ) + 1;
    SetLocalInt( oNpc, RDO_PROV_SERIE, nSerie );
    SetLocalObject( oNpc, RDO_PROV_PJ, oPj );
    AssignCommand( oNpc, DelayCommand( nAsaltos * 6.0, RDO_provFin( nSerie ) ) );

    // Cambia ya de blanco solo si esta atacando; si esta usando otra cosa, lo
    // toma la IA en su proxima decision
    if( oBlanco != oPj && GetCommandable( oNpc ) && GetCurrentAction( oNpc ) == ACTION_ATTACKOBJECT ) {
        AssignCommand( oNpc, ClearAllActions() );
        AssignCommand( oNpc, ActionAttack( oPj ) );
    }
    FloatingTextStringOnCreature( GetName( oNpc ) + " va por vos (" + IntToString( nAsaltos ) + " asaltos).", oPj, FALSE );
}
