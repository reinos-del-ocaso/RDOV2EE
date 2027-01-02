#include "rdo_ruta_inc"
void main()
{
    // (12/2026) no cierra si la puerta esta en el camino de una mision (rdo_ruta_inc)
    object oDoor = OBJECT_SELF;
    DelayCommand( 30.0, RUTA_cerrar( oDoor, FALSE ) );
}
