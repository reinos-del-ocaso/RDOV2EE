// Cursor elegido para invitar al gremio (rdo_nom_tgt deja el objetivo en GRMobj).
#include "grm_inc"
void main() {
    object oObj = GetLocalObject( OBJECT_SELF, "GRMobj" );
    DeleteLocalInt( OBJECT_SELF, "GRMesp" );
    DeleteLocalObject( OBJECT_SELF, "GRMobj" );
    if( GetIsObjectValid( oObj ) )
        GRM_invitar( OBJECT_SELF, oObj );
}
