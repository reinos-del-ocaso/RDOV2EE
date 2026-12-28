// (12/2026) clic en el mensajero que trae el resultado de una correspondencia. OBJECT_SELF = mensajero.
#include "qst_inc"
void main() {
    if( GetListenPatternNumber() == -1 )
        QST_msjResultadoHablar( GetLastSpeaker(), OBJECT_SELF );
}
