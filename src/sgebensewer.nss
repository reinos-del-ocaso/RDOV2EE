/************** Script Generador de Encuentros - Grupales simples *******************
template author: Inquisidor
script name: sgebensewer
script author: Inquisidor
names of the areas this script is asociated with: alcantarillas de benzor
********************************************************************************/
#include "RS_FGE_inc"

void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE;

    float fae;
    do {
        int selector = Random(20);
        // (12/2026) ratas: la tabla de alimanias empieza en CR 3 y con el fta aqui no salia ninguna
        if( selector <= 5 ) {
            // la manada es 50% mas grande, pero paga la XP y el botin de un encuentro normal
            float fPremio = datosSGE.factorPremio;
            datosSGE.factorPremio = fPremio / 1.5;
            fae = RS_generarMezclado(
                datosSGE,
                "001,M,018,110,????????,rat003           " // Rata negra D&D (CR 1/6, 2 pg)
                + "001,M,018,110,????????,rata001          " // Rata
                + "002,M,018,110,????????,rata002          " // Rata Negra
                + "001,L,018,150,????????,natural001       " // Rata terrible (lider)
                + "001,L,018,150,????????,ratdire002       " // Rata terrible (lider)
                , 1.1, 1.5 // 1.5: con CR 2 el lider necesita lugar para al menos 2 seguidores
            );
            datosSGE.factorPremio = fPremio;
        } else if( selector <= 10 ) {
            fae = RS_generarMezclado(
                datosSGE,
                ADE_Insect_Spider_getVariado()
                + ADE_Animales_Alimanias_getVariado()
                + ADE_Insects_Beetle_getVariado()
                + ADE_Cienos_getVariado()
            );
        } else if( selector <= 14 ) {
            fae = RS_generarGrupo( datosSGE, ADE_NPC_Bandits_get() );
        } else if( selector <= 17 ) {
            fae = RS_generarGrupo( datosSGE, ADE_Insects_Ants_get() );
        } else if( selector <= 19 ) {
            fae = RS_generarGrupo( datosSGE, FGE_NPC_mercenary_get() );
        } else {
            fae = RS_generarGrupo( datosSGE, ADE_Humanoid_Lizardmen_getMelee() );
        }
    } while( fae < 0.5 );
}

