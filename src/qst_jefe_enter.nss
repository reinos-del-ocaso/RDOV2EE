// (12/2026) OnEnter temporal de la zona de una mision de jefe mientras el jefe esta oculto: corre el script original del
// area y, si entra el dueno de la mision, lo revela en el acto. Ver QST_ocultarJefe / QST_revelarJefe en qst_inc.
#include "qst_inc"
void main() {
    string sOrig = GetLocalString( OBJECT_SELF, "QSTenterOrig" );
    if( sOrig != "" )
        ExecuteScript( sOrig, OBJECT_SELF );
    object pc = GetEnteringObject();
    if( GetIsPC( pc ) && !GetIsDM( pc ) )
        QST_revelarJefe( pc );
}
