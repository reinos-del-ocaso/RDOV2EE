//:: Door Auto-Close and Lock System (David Poole, 2004)
#include "rdo_ruta_inc"
void main()
{
    // (12/2026) cierra y traba a los 15 s, salvo que la puerta este en el camino de una mision (rdo_ruta_inc)
    object oDoor = OBJECT_SELF;
    DelayCommand( 15.0, RUTA_cerrar( oDoor, TRUE ) );
}
