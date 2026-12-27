// (12/2026) Manda a OBJECT_SELF a pelear con su local "RDOobjetivo" usando la IA de combate (patrulla y grupos mercenarios).
#include "nw_i0_generic"
void main() {
    object t = GetLocalObject( OBJECT_SELF, "RDOobjetivo" );
    if( GetIsObjectValid( t ) && !GetIsDead( t ) && !GetIsInCombat() )
        DetermineCombatRound( t );
}
