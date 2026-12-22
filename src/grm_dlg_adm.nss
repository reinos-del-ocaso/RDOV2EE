// Dialogo grm_registro: el PJ es miembro con algun permiso de administracion.
#include "grm_inc"
int StartingConditional() {
    object oPJ = GetPCSpeaker();
    return GRM_de( oPJ ) && GRM_permisos( oPJ ) != 0;
}
