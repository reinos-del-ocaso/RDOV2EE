// Muerte de una criatura que da XP a un PJ con mision de NPC o es el jefe de un evento de tablon (la llama spc_cre_ondeath; ver qst_inc y tablon_inc).
#include "tablon_inc"
void main() {
    object miembro = GetLocalObject( GetModule(), "QSTmiembro" );
    QST_onMuerteCriatura( OBJECT_SELF, miembro );
    TAB_onMuerteCriatura( OBJECT_SELF, miembro );
}
