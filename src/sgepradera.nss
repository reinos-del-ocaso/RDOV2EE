/****************** Script Generador de Encuentros - COMPUESTO****************
template author: Inquisidor
script name: sgepradera
script author: Inquisidor y Lobofiel
names of the areas this script is asociated with:

********************************************************************************/
#include "RS_fge_inc"

void main()
{
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    // (12/2026) sin tope de medio encuentro por criatura: con el CR reducido por el fta no salia nada
    RS_generarMezclado( datosSGE, FGE_Pradera_getVariado() );
}
