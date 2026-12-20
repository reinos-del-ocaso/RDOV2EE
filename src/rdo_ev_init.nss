// Suscribe los eventos de NWNX Events que usa el modulo (lo llama mod_onmoduleload despues de NWNX_Init). (12/2026)
// Hoy: sonda temporal de oro (rdo_ev_sonda) para ver que eventos dispara dar o tirar oro con la interfaz.
#include "rdo_nwnx_inc"
#include "nwnx_events"

void main() {
    if( !RDO_nwnxEventos() )
        return;
    NWNX_Events_SubscribeEvent( "NWNX_ON_INVENTORY_REMOVE_GOLD_BEFORE", "rdo_ev_sonda" );
    NWNX_Events_SubscribeEvent( "NWNX_ON_INVENTORY_ADD_GOLD_BEFORE", "rdo_ev_sonda" );
    NWNX_Events_SubscribeEvent( "NWNX_ON_INPUT_DROP_ITEM_BEFORE", "rdo_ev_sonda" );
}
