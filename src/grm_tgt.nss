// Cursor elegido para el gremio (rdo_nom_tgt deja el objetivo en GRMobj).
#include "grm_inc"
void main() {
    int nModo = GetLocalInt( OBJECT_SELF, "GRMesp" );
    object oObj = GetLocalObject( OBJECT_SELF, "GRMobj" );
    DeleteLocalInt( OBJECT_SELF, "GRMesp" );
    DeleteLocalObject( OBJECT_SELF, "GRMobj" );
    GRM_objetivo( OBJECT_SELF, nModo, oObj );
}
