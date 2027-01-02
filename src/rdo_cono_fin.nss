// rdo_cono_fin - (1/2027) Repone los objetos que apago rdo_cono. Corre al vencer, desde el beholder (salio del cono) y desde fugue.nss con
// "RDOconoYa" (repone ya). Si se desconecto, lo hace IPS_Pj_onWorldEnter.
#include "IPS_inc"
#include "rdo_cono_inc"

void main() {
    object o = OBJECT_SELF;
    int bYa = GetLocalInt( o, "RDOconoYa" );
    DeleteLocalInt( o, "RDOconoYa" );
    if( !bYa && RDO_bajoCono( o ) )
        return; // lo volvio a mirar: sigue apagado (el efecto nuevo dura hasta su propia reposicion)
    int i, s, n = GetLocalInt( o, "RDOconoI" );
    for( i = 0; i < n; i++ ) {
        object item = GetLocalObject( o, "RDOconoI" + IntToString( i ) );
        DeleteLocalObject( o, "RDOconoI" + IntToString( i ) );
        if( !GetIsObjectValid( item ) )
            continue;
        // puede haber cambiado de manos o de lugar mientras estaba apagado
        object duenio = GetItemPossessor( item ), equiper = OBJECT_INVALID;
        for( s = 0; s < NUM_INVENTORY_SLOTS; s++ )
            if( GetItemInSlot( s, duenio ) == item )
                equiper = duenio;
        IPS_Item_enableProperties( item, equiper );
    }
    DeleteLocalInt( o, "RDOconoI" );
}
