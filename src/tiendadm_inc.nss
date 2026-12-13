const string TiendaDM_tiendaActiva_VN = "tiendaDMactiva";

const string TiendaDM_conversacion_RN = "tiendadm_conv";

const string TiendaDM_conversationStep_VN   = "TiendaDM_conversationStep_VN";

const string TiendaDM_nombre_VN = "TiendaDM_nombre_VN";
const string TiendaDM_descripcion_VN = "TiendaDM_descripcion_VN";

void TiendaDM_reset( object tienda );
void TiendaDM_reset( object tienda )
{
    object itemIterator = GetFirstItemInInventory( tienda );
    while( GetIsObjectValid(itemIterator) ) {
        DestroyObject( itemIterator );
        itemIterator = GetNextItemInInventory( tienda );
    }
}
