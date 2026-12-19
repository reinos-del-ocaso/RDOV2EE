/********************
Author: Claude para Reinos del Ocaso (12/2026)
Descripcion: encuentro de diablos (baatezu): ADE_Planar_Devil_get + abishai (ADE_Demon_Abisai_get), CR 2 a 18.
Los CR de las tablas estan muy separados, por eso se usan los parametros de varianza del antiguo FGE_Planar_Demon.
Ubicacion: ninguna (SGE de reserva, no esta asignado a ningun mapa)
*********************/
#include "RS_FGE_inc"
#include "RS_ADE"


void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE; // por si algun blueprint de la tabla es de otra faccion
    RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar( ADE_Planar_Devil_get(), ADE_Demon_Abisai_get() ), 1.0, 0.1, 1, 1.1, 0, 0.18 );
}
