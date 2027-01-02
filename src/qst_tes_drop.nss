// Al morir una criatura: puede caer un mapa del tesoro (12/2026).
#include "qst_inc"

void main() {
    if( !GetLocalInt( OBJECT_SELF, "SPCsinBotin" ) && !GetLocalInt( OBJECT_SELF, "CULbicho" ) )
        TES_caida( OBJECT_SELF );
}
