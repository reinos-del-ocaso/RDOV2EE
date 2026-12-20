// Heartbeat de un PJ (lo llama qst_inc cada 30 s): journal de los eventos de tablon. OBJECT_SELF = PJ. Ver tablon_inc.
#include "tablon_inc"
void main() {
    TAB_heartbeatPJ( OBJECT_SELF );
}
