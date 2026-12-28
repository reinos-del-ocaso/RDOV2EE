// OnInventoryDisturbed del contenedor del baul personal (ppis_invis_store). Ver kpb_ppis_inc.
#include "kpb_ppis_inc"
#include "rdo_oro_inc"

void main() {
    object oPC = GetLastDisturbed();
    object oItem = GetInventoryDisturbItem();
    if( !GetIsPC( oPC ) || !GetIsObjectValid( oItem ) ) {
        PPIS_guardarLuego();
        return;
    }
    if( GetInventoryDisturbType() == INVENTORY_DISTURB_TYPE_ADDED ) {
        if( RDO_oroDevolverDelBaul( oPC, oItem ) ) {
            PPIS_guardarLuego();
            return;
        }
        string sNo = "";
        if( GetTag( oItem ) == "ENCparte" ) // (12/2026) partes de criaturas de los encargos
            sNo = "¡Ay, por Dios! Esa asquerosidad aquí no.";
        else if( GetTag( oItem ) == "ENCcarga" )
            sNo = "La carga de un encargo no se puede guardar aquí.";
        else if( GetResRef( oItem ) == CIB_Oro_item_RR || GetItemStackSize( oItem ) > 1 )
            sNo = "No se puede guardar Oro ni objetos apilados aquí.";
        else if( GetHasInventory( oItem ) )
            sNo = "No puedes poner bolsas aquí.";
        else if( PPIS_contar( OBJECT_SELF ) > PPIS_MAX )
            sNo = "No puedes guardar más de " + IntToString( PPIS_MAX ) + " items.";
        if( sNo != "" ) {
            SendMessageToPC( oPC, sNo );
            // el oro y las bolsas (con su contenido) vuelven por accion; el resto en el acto
            if( GetHasInventory( oItem ) || GetResRef( oItem ) == CIB_Oro_item_RR ) {
                SetLocalInt( oItem, "PPISrech", TRUE );
                ActionGiveItem( oItem, oPC );
            }
            else if( GetIsObjectValid( CopyItem( oItem, oPC, TRUE ) ) ) {
                SetLocalInt( oItem, "PPISrech", TRUE ); // se destruye al terminar el script: que no se guarde
                DestroyObject( oItem );
            }
            PPIS_guardarLuego();
            return;
        }
        DeleteLocalInt( oItem, "PPISrech" );
        // hace propietario a quien guarda: evita burlar el CIB dejando en el baul un item que aun no es suyo
        CIB_asignarPropietario( oItem, oPC );
    }
    else if( GetInventoryDisturbType() == INVENTORY_DISTURB_TYPE_REMOVED && GetLocalInt( oItem, "PPISrech" ) ) {
        DeleteLocalInt( oItem, "PPISrech" ); // termino de volver un rechazado
        PPIS_guardarLuego();
        return;
    }
    PPIS_guardar( OBJECT_SELF );
    PPIS_guardarLuego();
    DelayCommand( 1.0, PPIS_exportar( oPC ) );
    SendMessageToPC( oPC, "Tienes " + IntToString( PPIS_contar( OBJECT_SELF ) ) + " Items guardados" );
}
