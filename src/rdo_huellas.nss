// (12/2026) Buscar huellas: dote 27152 (conjuro 19623) y comando /huellas. OBJECT_SELF es el personaje.
#include "rdo_huella_inc"

void main() {
    if( GetIsPC( OBJECT_SELF ) && !GetIsDM( OBJECT_SELF ) )
        HUE_buscar( OBJECT_SELF );
}
