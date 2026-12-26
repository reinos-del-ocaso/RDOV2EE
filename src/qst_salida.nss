// (12/2026) Desconexion de un PJ con mision u oferta de NPC (la llama mod_onleave; ver QST_onSalirPJ en qst_inc).
#include "qst_inc"
void main() {
    QST_onSalirPJ( OBJECT_SELF );
}
