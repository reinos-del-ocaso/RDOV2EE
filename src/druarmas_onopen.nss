////////////
// Evento OnOpened de la tienda de armas de los druidas (Hogar del Gran Druida, benwood14). Copia de weapons_onopen (12/2026)
// que solo genera las armas cuerpo a cuerpo de druida. Dardos y hondas salen en la de armas a distancia (ranged_onopen).
//
// ADVERTENCIA: La clave formada con los primeros 16 caracteres del tag de una instancia de Store, debe ser única dentro del area donde este ubicada.
////////////////

#include "IPS_RTG_inc"
#include "Store_inc"
#include "Skills_sinergy"

const int Store_DESIRED_ITEMS_QUANTITY = 18;

// Mismos descriptores que ALL_MELEE_WEAPONS_DESCRIPTORS_ARRAY_* : garrote, daga, baston, cimitarra, hoz y lanza corta
const string DRUID_MELEE_WEAPONS_DESCRIPTORS_ARRAY = "|nw_wblcl001     ,002,028,100|nw_wswdg001     ,004,022,100|nw_wdbqs001     ,002,050,100|nw_wswsc001     ,036,053,100|nw_wspsc001     ,012,060,100|nw_wplss001     ,002,058,100";

void Store_generateItems( int actualTime, int expectedItemsQuality, int lacking ) {

    if ( lacking > Store_MAXIMUM_ITEMS_TO_GENERATE_IN_ONE_STEP ) {
        DelayCommand( 5.0, Store_generateItems( actualTime, expectedItemsQuality, lacking - Store_MAXIMUM_ITEMS_TO_GENERATE_IN_ONE_STEP ) );
        lacking = Store_MAXIMUM_ITEMS_TO_GENERATE_IN_ONE_STEP;
    }

    object item;
    while( --lacking >= 0 ) {
        float quality = Random_generateLevel( expectedItemsQuality );
        item = IPS_Item_generateMeleeWeapon( OBJECT_SELF, quality, DRUID_MELEE_WEAPONS_DESCRIPTORS_ARRAY, TRUE );
        Store_setExpirationDate( item, actualTime );
    }
}


void main() {
    if( !GetLocalInt( OBJECT_SELF, Store_wasOpenedBefore_VN ) )
        Store_initialize( OBJECT_SELF );

    object cliente = GetLastOpenedBy();
    if( GetIsPC( cliente ) ) {
        Skills_Sinergy_storeOnOpen( cliente, STORE_TYPE_WEAPON );
        Store_actualizarPrecioItemsArrivoCliente( cliente );
        IPS_Subject_onOpenStore( GetLastOpenedBy() );

    }

    int expectedItemsQuality = GetLocalInt(OBJECT_SELF, Store_itemsExpectedQuality_PN );
    int actualTime = Time_secondsSince1300();
    int lacking = Store_DESIRED_ITEMS_QUANTITY - Store_getNumberOfNotExpiredItemsAndDestroyTheOthers( actualTime );
    Store_generateItems( actualTime, expectedItemsQuality, lacking );
}
