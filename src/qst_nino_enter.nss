// (12/2026) Mision del nino perdido: la llama RS_onPcEntersArea antes del spawn (area = OBJECT_SELF). Ver qst_nino_inc.
#include "qst_inc"
void main() {
    object pc = GetLocalObject( OBJECT_SELF, "NINpjEntra" );
    DeleteLocalObject( OBJECT_SELF, "NINpjEntra" );
    NIN_onEnter( OBJECT_SELF, pc );
}
