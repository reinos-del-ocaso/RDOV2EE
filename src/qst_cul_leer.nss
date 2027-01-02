// Usar el amuleto del culto (mod_onactivate). OBJECT_SELF = el PJ; CULamu = el amuleto.
#include "qst_inc"
void main() {
    CUL_leer( OBJECT_SELF, GetLocalObject( OBJECT_SELF, "CULamu" ) );
}
