// (12/2026) Usar el paquete de utilidad asombroso de aventureros (mod_onactivate). OBJECT_SELF = quien lo usa.
#include "qst_inc"
void main() {
    DDC_usar( OBJECT_SELF, GetLocalObject( OBJECT_SELF, "DDCitem" ) );
}
