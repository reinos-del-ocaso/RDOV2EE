// OnDamaged de los trolls (12/2026): regeneracion (troll_inc) y despues el OnDamaged normal del modulo, que
// incluye el aporte al combate del sistema de premios. Si el troll quedo tirado, solo se registra el aporte
// (sin la IA, que lo haria levantarse a pelear).
#include "troll_inc"
#include "SPC_inc"
void main() {
    if( GetPlotFlag( OBJECT_SELF ) )
        return;
    Troll_onDamaged();
    if( GetLocalInt( OBJECT_SELF, "trollCaido" ) && !GetIsDead( OBJECT_SELF ) )
        SisPremioCombate_onDamage( GetLastDamager(), GetTotalDamageDealt() );
    else
        ExecuteScript( "x2_def_ondamage", OBJECT_SELF );
}
