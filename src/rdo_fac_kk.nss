// (12/2026) onCreatureGenerated: faccion del contemplador o de las defensas enanas de Karak Kadrim
#include "karak_fac_inc"

void main() {
    KK_faccion( OBJECT_SELF, GetStringLeft( GetResRef( OBJECT_SELF ), 8 ) == "beholder" ? "rdo_fac_beh" : "rdo_fac_gol" );
}
