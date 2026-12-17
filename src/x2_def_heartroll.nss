// OnHeartbeat de los trolls (12/2026): regeneracion (troll_inc) y despues el heartbeat normal del modulo.
#include "troll_inc"
void main() {
    Troll_onHeartbeat();
    ExecuteScript( "x2_def_heartbeat", OBJECT_SELF );
}
