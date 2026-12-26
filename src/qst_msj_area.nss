// (12/2026) Mensajero: el PJ con correspondencia entra a un mapa (la llama rs_onenter). OBJECT_SELF = area. Ver qst_msj_inc.
#include "qst_inc"
void main() {
    object pc = GetLocalObject( OBJECT_SELF, "QSTmsjPj" );
    DeleteLocalObject( OBJECT_SELF, "QSTmsjPj" );
    if( GetIsObjectValid( pc ) )
        QST_msjAlEntrar( pc, OBJECT_SELF );
}
