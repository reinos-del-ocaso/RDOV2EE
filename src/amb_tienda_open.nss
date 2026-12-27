// (12/2026) OnOpen de la tienda del mercader ambulante: mismas reglas que las de ciudad (store_def_onopen), pero no compra nada.
// Ver qst_amb_inc.
#include "Store_inc"
#include "Skills_sinergy"
void main() {
    object cliente = GetLastOpenedBy();
    if( GetIsPC( cliente ) ) {
        Skills_Sinergy_storeOnOpen( cliente, STORE_TYPE_NONE );
        Store_actualizarPrecioItemsArrivoCliente( cliente );
        IPS_Subject_onOpenStore( cliente );
    }
    SetStoreGold( OBJECT_SELF, 0 ); // no compra nada
    SetStoreMaxBuyPrice( OBJECT_SELF, 0 );
}
