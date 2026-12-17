// OnSpawn de los trolls (12/2026): el spawn normal del modulo y, ademas, la regeneracion (troll_inc).
#include "troll_inc"
void main() {
    ExecuteScript( "x2_def_spawn", OBJECT_SELF );
    if( GetIsObjectValid( OBJECT_SELF ) )
        Troll_onSpawn();
}
