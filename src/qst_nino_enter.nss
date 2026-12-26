// (12/2026) Mision del nino perdido y mercader ambulante: la llama RS_onPcEntersArea antes del spawn (area = OBJECT_SELF). Ver qst_nino_inc.
#include "qst_inc"
void main() {
    object pc = GetLocalObject( OBJECT_SELF, "NINpjEntra" );
    DeleteLocalObject( OBJECT_SELF, "NINpjEntra" );
    NIN_onEnter( OBJECT_SELF, pc );
    AMB_onEnter( OBJECT_SELF, pc ); // (12/2026) mercader ambulante (qst_amb_inc); no sale si ya aparecio el nino
}
