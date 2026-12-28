// (12/2026) Datos que muestra /prueba (rdo_prueba_inc). OBJECT_SELF = el personaje.
#include "nw_inc_nui"
#include "rdo_rehacer_inc"

void main() {
    SendMessageToPC( OBJECT_SELF, RDO_habilDiagnostico( OBJECT_SELF ) );
}
