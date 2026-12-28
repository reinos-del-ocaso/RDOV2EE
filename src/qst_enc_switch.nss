// (12/2026) /mercaderes en modo de prueba: prende o apaga los encargos del tablon (queda en la base). OBJECT_SELF = PJ.
#include "qst_inc"
void main() {
    ENC_tablas();
    SendMessageToPC( OBJECT_SELF, ENC_interruptor() ? "Encargos de los comerciantes ACTIVADOS para todos." :
        "Encargos de los comerciantes apagados: solo se ven en modo de prueba." );
}
