// (12/2026) clic en el mercader que paga la carreta salvada. OBJECT_SELF = mercader.
#include "qst_inc"
void main() {
    if( GetListenPatternNumber() == -1 )
        CAR_cobroHablar( GetLastSpeaker(), OBJECT_SELF );
}
