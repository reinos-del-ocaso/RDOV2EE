// (12/2026) Buscar huellas: dote 27152 (conjuro 19623) y comando /huellas. OBJECT_SELF es el personaje.
#include "rdo_huella_inc"

void main() {
    if( !GetIsPC( OBJECT_SELF ) || GetIsDM( OBJECT_SELF ) )
        return;
    if( GetLocalInt( OBJECT_SELF, "PERrastro" ) ) // (12/2026) perro perdido: el rastro es el suyo
        ExecuteScript( "qst_per_huella", OBJECT_SELF );
    else if( GetLocalInt( GetArea( OBJECT_SELF ), "TESperdido" ) && GetLocalObject( GetArea( OBJECT_SELF ), "TESpj" ) == OBJECT_SELF ) // (12/2026) tesoro perdido
        ExecuteScript( "qst_tes_buscar", OBJECT_SELF );
    else
        HUE_buscar( OBJECT_SELF );
}
