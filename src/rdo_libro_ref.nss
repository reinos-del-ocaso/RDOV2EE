// (12/2026) Refresca el libro de conjuros (usos que quedan) solo si el jugador todavía lo tiene abierto.
#include "prc_nui_consts"
void main() {
    if( NuiFindWindow( OBJECT_SELF, PRC_SPELLBOOK_NUI_WINDOW_ID ) )
    {
        SetLocalInt( OBJECT_SELF, "RDOLibroCuerpo", TRUE ); // sin recrear la ventana
        ExecuteScript( "prc_nui_sb_view", OBJECT_SELF );
    }
}
