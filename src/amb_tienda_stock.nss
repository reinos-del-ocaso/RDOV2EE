// (12/2026) Mercader ambulante: carga la tienda (OBJECT_SELF) con 5 a 10 objetos de CR = nivel del PJ que lo encontro + 2 (AMBnivel), conocidos y sin
// maldiciones, como los de las tiendas de ciudad. Ver qst_amb_inc.
#include "Store_inc"
#include "RTG_inc"
void main() {
    object oTienda = OBJECT_SELF;
    object it = GetFirstItemInInventory( oTienda ); // lo que traiga el blueprint base
    while( GetIsObjectValid( it ) ) {
        DestroyObject( it );
        it = GetNextItemInInventory( oTienda );
    }
    int nCr = GetLocalInt( oTienda, "AMBnivel" ) + 2; // (12/2026) nivel del PJ + 2; los mercenarios siguen con el CR del mapa
    object npc = GetLocalObject( oTienda, "AMBnpc" );
    struct RTG_RacialDistribution dist = RTG_getRacialDistribution( npc );
    int nAhora = Store_ahoraReal();
    int nQuiero = 5 + Random( 6 );
    int nHechos = 0;
    int nIntentos = 0;
    SetLocalFloat( GetModule(), "IPScrEncuentro", IntToFloat( nCr ) );
    while( nHechos < nQuiero && nIntentos < 30 ) {
        nIntentos++;
        object item = RTG_generateItem( dist.singularItemTypeDistribution, oTienda, IPS_crToLevel( Random_generateItemCr( nCr ) ) );
        if( !GetIsObjectValid( item ) )
            continue;
        if( Store_hasItemExpiredOrIsCursed( item, nAhora ) ) { // como en las tiendas: nada maldito
            DestroyObject( item );
            continue;
        }
        IPS_Item_setAsKnown( item, OBJECT_INVALID );
        nHechos++;
    }
    DeleteLocalFloat( GetModule(), "IPScrEncuentro" );
}
