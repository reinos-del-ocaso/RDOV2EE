// OnPlayerTarget del modulo: /nombre (ver rdo_nom_ui).
#include "rdo_nom_ui"
void main() {
    object oPJ = GetLastPlayerToSelectTarget();
    if( GetLocalInt( oPJ, "GRMesp" ) ) { // (12/2026) gremios: invitar o guardar un objeto (grm_inc)
        SetLocalObject( oPJ, "GRMobj", GetTargetingModeSelectedObject() );
        ExecuteScript( "grm_tgt", oPJ );
        return;
    }
    if( GetLocalString( oPJ, "ONPLAYERTARGET_ACTION" ) == "RDO_CANCEL" ) { // (12/2026) cancelar conjuros
        DeleteLocalString( oPJ, "ONPLAYERTARGET_ACTION" );
        object oSel = GetTargetingModeSelectedObject();
        vector v = GetTargetingModeSelectedPosition();
        if( !GetIsObjectValid( oSel ) && v == Vector() ) // canceló el cursor
            return;
        int bArea = GetObjectType( oSel ) != OBJECT_TYPE_CREATURE;
        SetLocalInt( oPJ, "RDOCancelArea", bArea );
        SetLocalObject( oPJ, "RDOCancelObj", bArea ? OBJECT_INVALID : oSel );
        SetLocalLocation( oPJ, "RDOCancelLoc", Location( GetArea( oPJ ), v, 0.0 ) );
        ExecuteScript( "rdo_cancel_tgt", oPJ );
        return;
    }
    if( GetLocalString( oPJ, "ONPLAYERTARGET_ACTION" ) == "RDO_LIBRO" ) { // (12/2026) libro de conjuros (clases del juego)
        ExecuteScript( "rdo_libro_tgt", OBJECT_SELF );
        return;
    }
    if( GetLocalString( oPJ, "ONPLAYERTARGET_ACTION" ) != "" ) { // (12/2026) cursor del PRC: salto y libro de conjuros
        ExecuteScript( "prc_onplaytarget", OBJECT_SELF );
        return;
    }
    RDO_nomTarget();
}
