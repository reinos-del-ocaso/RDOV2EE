/********************
Author: Claude para Reinos del Ocaso (12/2026)
Descripcion: encuentro de dragones cromaticos (negro, azul, verde, rojo, blanco) y de sombras, CR 2 a 23.
Todos son de la faccion Dragones (hostil a todos salvo kobolds, ver Repute.fac): NO se fuerza la faccion aqui.
Ubicacion: ninguna (SGE de reserva, no esta asignado a ningun mapa)
*********************/
#include "RS_FGE_inc"
#include "RS_ADE"


void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    RS_generarGrupo( datosSGE, ADE_Dragon_Cromatico_get() );
}
