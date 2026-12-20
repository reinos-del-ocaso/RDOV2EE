// Oro de los comerciantes al arrancar el modulo (12/2026) y cada hora. Se ejecuta desde mod_onmoduleload con el modulo como OBJECT_SELF.
// Antes el oro persistente y el oro pasivo se cargaban recien al abrir la tienda (OnOpen), cuando la ventana ya se habia mostrado con el valor
// anterior; por eso hacia falta abrirla dos veces despues de un reinicio. Ahora cada tienda ya tiene su oro al abrirse.
#include "store_inc"

void main() {
    object oArea = GetFirstArea();
    while( GetIsObjectValid( oArea ) ) {
        object o = GetFirstObjectInArea( oArea );
        while( GetIsObjectValid( o ) ) {
            if( GetObjectType( o ) == OBJECT_TYPE_STORE && GetStoreGold( o ) >= 0 ) {
                if( !GetLocalInt( o, "RDOtiendaCargada" ) ) { // solo la primera vez: lee el oro guardado
                    SetLocalInt( o, "RDOtiendaCargada", TRUE );
                    Store_initialize( o );
                }
                Store_ingresoPasivo( o );
                Store_actualizePersistence( o );
            }
            o = GetNextObjectInArea( oArea );
        }
        oArea = GetNextArea();
    }
    DelayCommand( 3600.0, ExecuteScript( "store_load", GetModule() ) );
}
