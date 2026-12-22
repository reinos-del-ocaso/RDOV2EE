// Dialogo grm_registro: el PJ es miembro con permiso para abrir /guild.
#include "grm_inc"
int StartingConditional() {
    object oPJ = GetPCSpeaker();
    return GRM_de( oPJ ) && ( GRM_permisos( oPJ ) & GRM_P_VENTANA ) != 0;
}
