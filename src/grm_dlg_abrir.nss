// Dialogo grm_registro: abre la ventana (fundar o cuenta del gremio, segun sea miembro).
#include "grm_inc"
void main() {
    object oPJ = GetPCSpeaker();
    SetLocalObject( oPJ, "GRMnpc", OBJECT_SELF );
    GRM_ventanaNpc( oPJ );
}
