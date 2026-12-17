// Hook de hechizos del modulo (12/2026), variable de modulo X2_S_UD_SPELLSCRIPT (la pone mod_onmoduleload).
// Corre antes de cada hechizo lanzado por un PJ (ver X2PreSpellCastCode). No bloquea ningun hechizo.
#include "troll_inc"
#include "x2_inc_switches"
void main() {
    Troll_onSpellHook();
    SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE );
}
