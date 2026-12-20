// OnEnter de las areas vecinas del evento del dragon: ejecuta el script original y avisa. Ver tablon_inc.
#include "tablon_inc"
void main() {
    string sOrig = GetLocalString( OBJECT_SELF, "TABenterOrig" );
    if( sOrig != "" )
        ExecuteScript( sOrig, OBJECT_SELF );
    object pc = GetEnteringObject();
    if( GetIsPC( pc ) && !GetIsDM( pc ) && GetLocalInt( OBJECT_SELF, "TABaviso" ) )
        TAB_avisoEntrada( pc );
}
