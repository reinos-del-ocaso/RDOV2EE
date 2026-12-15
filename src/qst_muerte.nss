// Muerte de una criatura que da XP a un PJ con mision de NPC (la llama spc_inc; ver qst_inc).
#include "qst_inc"
void main() {
    QST_onMuerteCriatura( OBJECT_SELF, GetLocalObject( GetModule(), "QSTmiembro" ) );
}
