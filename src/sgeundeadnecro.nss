/********************
Author: Claude para Reinos del Ocaso (12/2026)
Descripcion: no-muertos con un nigromante: ~25% del poder son clerigos de Bane (ADE_Iglesia_Bane_getCaster, sin guardias negros)
y el resto no-muertos (FGE_Undead_get: esqueletos, zombis, momias, tumulo y fantasmas, mas vampiros).
Ubicacion: ninguna (SGE de reserva, no esta asignado a ningun mapa)
*********************/
#include "RS_FGE_inc"
#include "RS_ADE"


void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE; // clerigos, no-muertos y vampiros son de facciones distintas
    float faeNigromante = RS_generarGrupo( datosSGE, ADE_Iglesia_Bane_getCaster(), 0.25, 0.10, 0, 0.3, 3 ); // no poner casters con FAE > 30%
    RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar( FGE_Undead_get(), ADE_Undead_Vampire_getMelee() ), 1.0 - faeNigromante, 0.1, 1, 1.1 );
}
