// Hook de hechizos del modulo (12/2026), variable de modulo X2_S_UD_SPELLSCRIPT (la pone mod_onmoduleload).
// Corre antes de cada hechizo lanzado por un PJ (ver X2PreSpellCastCode). Solo bloquea el teleport de quien lleva al demonio disfrazado de nino (qst_nino_inc).
#include "troll_inc"
#include "x2_inc_switches"
#include "infamia_inc"
void main() {
    // (12/2026) sectarios del ritual (qst_cul_inc): el lanzamiento es real (se puede contrarrestar) pero no hace nada
    if( GetLocalInt( OBJECT_SELF, "CULsectario" ) ) {
        SetLocalInt( OBJECT_SELF, "CULlanzo", TRUE );
        SetModuleOverrideSpellScriptFinished();
        SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_END );
        return;
    }
    Troll_onSpellHook();
    INF_anotarConjuro(); // (12/2026) muertes por accidente con conjuros de area
    ExecuteScript("rdo_ia_zona", OBJECT_SELF); // (12/2026) la IA aprende donde no meterse
    // (12/2026) encargos del tablon: con la carga encima y sobrecargado no hay teletransporte
    if( Get2DAString( "spells", "ImpactScript", GetSpellId() ) == "sp_teleport" ) {
        ExecuteScript( "qst_enc_tp", OBJECT_SELF );
        if( GetLocalInt( GetModule(), "ENCbloqueo" ) ) {
            DeleteLocalInt( GetModule(), "ENCbloqueo" );
            SetModuleOverrideSpellScriptFinished();
            SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_END );
            return;
        }
    }
    // (12/2026) nino perdido: si el que lleva al nino (que en realidad es un demonio) intenta teleportarse, se contrarresta (qst_nino_inc)
    if( GetIsObjectValid( GetLocalObject( OBJECT_SELF, "NINnino" ) ) && Get2DAString( "spells", "ImpactScript", GetSpellId() ) == "sp_teleport" ) {
        ExecuteScript( "qst_nino_tp", OBJECT_SELF );
        if( GetLocalInt( GetModule(), "NINbloqueo" ) ) {
            DeleteLocalInt( GetModule(), "NINbloqueo" );
            SetModuleOverrideSpellScriptFinished();
            SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_END );
            return;
        }
    }
    SetExecutedScriptReturnValue( X2_EXECUTE_SCRIPT_CONTINUE );
}
