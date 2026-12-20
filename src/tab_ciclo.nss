// Arranque del ciclo de eventos de tablon (lo llama qst_inc al cargar el modulo). OBJECT_SELF = modulo. Ver tablon_inc.
#include "tablon_inc"
void main() {
    SetLocalInt( OBJECT_SELF, "TABproximo", QST_ahora() + 180 );
    DelayCommand( 90.0, TAB_ciclo() );
}
