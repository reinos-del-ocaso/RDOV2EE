// Dialogo de Gloin (arena de El Troll Ebrio): abre la ventana del reto. Lo asigna arn_load.
#include "arn_inc"

void main() {
    if( GetListenPatternNumber() != -1 )
        return;
    object pc = GetLastSpeaker();
    if( GetIsPC( pc ) && !GetIsDM( pc ) )
        ARN_ventana( pc, OBJECT_SELF );
}
