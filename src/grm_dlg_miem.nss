// Dialogo grm_registro: el PJ es miembro de un gremio.
#include "grm_inc"
int StartingConditional() {
    return GRM_de( GetPCSpeaker() ) != 0;
}
