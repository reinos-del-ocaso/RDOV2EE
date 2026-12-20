// NWNX_ON_INVENTORY_REMOVE_GOLD_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = el PJ que pierde oro. Ver rdo_oro_inc. (12/2026)
#include "nwnx_events"
#include "rdo_oro_inc"

void main() {
    object oPj = OBJECT_SELF;
    if( !GetIsPC( oPj ) || GetIsDM( oPj ) )
        return;
    int nMonto = StringToInt( NWNX_Events_GetEventData( "GOLD" ) );
    if( nMonto <= 0 )
        return;
    RDO_oroRecorrer( oPj, 0 ); // anota los "Gold Piece" que ya hay
    DelayCommand( RDO_ORO_ESPERA, RDO_oroResolver( oPj, nMonto ) );
}
