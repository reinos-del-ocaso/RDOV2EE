// (12/2026) Objetivo elegido con el cursor desde el libro de conjuros (lo llama rdo_nom_tgt).
#include "rdo_libro_inc"
void main() {
    object oPC = GetLastPlayerToSelectTarget();
    DeleteLocalString( oPC, NUI_SPELLBOOK_ON_TARGET_ACTION_VAR );
    object oSel = GetTargetingModeSelectedObject();
    vector v = GetTargetingModeSelectedPosition();
    if( !GetIsObjectValid( oSel ) && v == Vector() ) // canceló el cursor
        return;
    location lLugar = Location( GetArea( oPC ), v, 0.0 );
    if( GetIsObjectValid( oSel ) && oSel == GetArea( oPC ) )
        oSel = OBJECT_INVALID; // apuntó al suelo
    RDO_libroLanzar( oPC, oSel, lLugar );
}
