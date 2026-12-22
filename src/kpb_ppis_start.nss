// OnUsed del baul personal (ppis_start_store): abre un contenedor invisible con lo guardado. Ver kpb_ppis_inc.
#include "kpb_ppis_inc"

void main() {
    object oPC = GetLastUsedBy();
    if( GetCampaignInt( PPIS_DB_NAME, "KPB_BANK_RENTAL", oPC ) != 1 ) {
        SendMessageToPC( oPC, "Debes pagar el derecho de usar esto!" );
        return;
    }
    // uno por personaje: se guarda y se rehace el anterior (tambien si quedo de antes de reconectarse)
    string sID = PPIS_clave( oPC );
    object oCofre = GetLocalObject( GetModule(), sID );
    if( GetIsObjectValid( oCofre ) ) {
        PPIS_guardar( oCofre );
        PPIS_destruir( oCofre );
    }
    vector v = GetPosition( OBJECT_SELF );
    oCofre = CreateObject( OBJECT_TYPE_PLACEABLE, "ppis_invis_store",
        Location( GetArea( OBJECT_SELF ), Vector( v.x, v.y, v.z - 10.0 ), GetFacing( OBJECT_SELF ) ), FALSE, sID );
    if( !GetIsObjectValid( oCofre ) )
        return;
    SetLocalObject( oCofre, "PPISpj", oPC );
    if( !PPIS_cargar( oCofre ) ) {
        PPIS_destruir( oCofre );
        WriteTimestampedLogEntry( "PPIS: no se pudo cargar el baul " + sID );
        SendMessageToPC( oPC, "No se pudo abrir tu baúl. Avisa a un DM." );
        return;
    }
    SetLocalInt( oCofre, "PPIScargado", TRUE );
    SetLocalObject( GetModule(), sID, oCofre );
    SetEventScript( oCofre, EVENT_SCRIPT_PLACEABLE_ON_CLOSED, "kpb_ppis_cierre" );
    SendMessageToPC( oPC, "Usted tiene " + IntToString( PPIS_contar( oCofre ) ) + " items guardados." );
    AssignCommand( oPC, ActionInteractObject( oCofre ) );
}
