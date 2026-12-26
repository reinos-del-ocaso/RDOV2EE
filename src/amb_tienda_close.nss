// (12/2026) OnClose de la tienda del mercader ambulante: como store_def_onclos, sin persistencia (la tienda es temporal). Ver qst_amb_inc.
#include "Store_inc"
#include "Skills_sinergy"
void main() {
    object cliente = GetLastClosedBy();
    if( GetIsPC( cliente ) ) {
        Store_actualizarPrecioItemsPartidaCliente( cliente );
        IPS_Subject_onCloseStore( cliente );
        Skills_Sinergy_storeOnClose( cliente );
    }
}
