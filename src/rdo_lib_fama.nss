// (12/2026) fama por salvar a un enano de Karak Kadrim (rdo_liberar). OBJECT_SELF = el PJ
#include "qst_inc"

void main() {
    int nFama = GetLocalInt( OBJECT_SELF, "RDOlibFama" );
    DeleteLocalInt( OBJECT_SELF, "RDOlibFama" );
    QST_sumarFama( OBJECT_SELF, nFama );
}
