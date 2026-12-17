// OnDamaged de los trolls (12/2026): regeneracion (troll_inc) y despues el OnDamaged normal del modulo, que
// incluye el aporte al combate del sistema de premios.
#include "troll_inc"
void main() {
    if( GetPlotFlag( OBJECT_SELF ) )
        return;
    Troll_onDamaged();
    ExecuteScript( "x2_def_ondamage", OBJECT_SELF );
}
