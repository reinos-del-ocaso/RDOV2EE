// SONDA TEMPORAL de oro con NWNX Events (12/2026): escribe en el log cada vez que un jugador pierde oro, gana oro o tira un objeto.
// Sirve para ver que dispara cada accion de la interfaz (dar, tirar, tienda, banco, racionador) antes de interceptar el oro.
// Se quita cuando se implemente la bolsa de oro. Solo anota; no cambia nada.
#include "nwnx_events"

void main() {
    object oPj = OBJECT_SELF;
    if( !GetIsPC( oPj ) || GetIsDM( oPj ) )
        return;
    string sEv = NWNX_Events_GetCurrentEvent();
    string sDato;
    if( sEv == "NWNX_ON_INPUT_DROP_ITEM_BEFORE" ) {
        object oItem = StringToObject( NWNX_Events_GetEventData( "ITEM" ) );
        sDato = "item=" + GetTag( oItem ) + " (" + GetName( oItem ) + "), tipo=" + IntToString( GetBaseItemType( oItem ) ) + ", pos=" +
            NWNX_Events_GetEventData( "POS_X" ) + "," + NWNX_Events_GetEventData( "POS_Y" );
    }
    else
        sDato = "oro=" + NWNX_Events_GetEventData( "GOLD" );
    WriteTimestampedLogEntry( "ORO-EV " + sEv + ": pj=" + GetName( oPj ) + ", " + sDato + ", oro ahora=" + IntToString( GetGold( oPj ) ) +
        ", accion=" + IntToString( GetCurrentAction( oPj ) ) + ", area=" + GetTag( GetArea( oPj ) ) );
}
