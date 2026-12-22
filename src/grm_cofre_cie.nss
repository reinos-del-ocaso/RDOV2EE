// OnClosed del contenedor del Cofre del gremio.
#include "grm_cofre_inc"
void main() {
    GRM_sincronizar( OBJECT_SELF );
    DeleteLocalObject( OBJECT_SELF, "GRMusa" ); // libre para otro miembro
}
