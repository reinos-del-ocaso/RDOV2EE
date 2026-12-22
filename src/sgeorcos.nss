/********************
Author: Claude para Reinos del Ocaso (12/2026)
Descripcion: invasion de orcos (FGE_Humanoid_Orco: lanzadores y combatientes, CR 3 a 19) para los eventos de tablon.
Ubicacion: ninguna (SGE de reserva, no esta asignado a ningun mapa)
*********************/
#include "RS_FGE_inc"


void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE; // los blueprints son de la faccion Orcos
    FGE_Humanoid_Orco( datosSGE );
}
