// OnPlayerTarget del modulo: /nombre (ver rdo_nom_ui).
#include "rdo_nom_ui"
void main() {
    object oPJ = GetLastPlayerToSelectTarget();
    if( GetLocalInt( oPJ, "GRMesp" ) ) { // (12/2026) gremios: invitar o guardar un objeto (grm_inc)
        SetLocalObject( oPJ, "GRMobj", GetTargetingModeSelectedObject() );
        ExecuteScript( "grm_tgt", oPJ );
        return;
    }
    RDO_nomTarget();
}
