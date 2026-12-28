// (12/2026) /quest 9 en modo de prueba: abre todos los encargos cerrados. OBJECT_SELF = PJ.
#include "qst_inc"
void main() {
    ENC_tablas();
    int i;
    for( i = 1; i <= ENC_TOTAL; i++ )
        if( !ENC_abierto( i ) )
            ENC_abrir( i );
    SendMessageToPC( OBJECT_SELF, "Todos los encargos están abiertos en los tablones." );
}
