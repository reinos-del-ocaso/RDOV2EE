// (12/2026) onCreatureGenerated: faccion del contemplador o de las defensas enanas de Karak Kadrim
#include "karak_fac_inc"

void main() {
    if( GetStringLeft( GetResRef( OBJECT_SELF ), 8 ) == "beholder" )
        KK_faccion( OBJECT_SELF, "rdo_fac_beh" );
    else {
        KK_faccion( OBJECT_SELF, "rdo_fac_gol" );
        SetLocalObject( GetArea( OBJECT_SELF ), "RDOgolem", OBJECT_SELF ); // sgekarak no saca otro mientras viva
    }
}
