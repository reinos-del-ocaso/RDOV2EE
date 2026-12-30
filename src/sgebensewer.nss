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

    // (12/2026) la rata terrible sale con 2 ratas rat003 aunque el grupo pase el tamano normal (sin XP extra)
    SetLocalFloat( OBJECT_SELF, "RSlidExceso_ratdire002", 0.4 );
    // (12/2026) con tope de intentos: si ninguna opcion llegaba a 0.5 (area sin lugar, o criatura unica de una mision)
    // el bucle no terminaba: TOO MANY INSTRUCTIONS. Se suma lo generado en cada intento.
    float fae = 0.0;
    int intentos = 0;
    do {
        int selector = Random(20);
        if( selector <= 10 ) {
            fae += RS_generarMezclado(
                datosSGE,
                ADE_Insect_Spider_getVariado()
                + ADE_Animales_Alimanias_getVariado()
                + ADE_Insects_Beetle_getVariado()
                + ADE_Cienos_getVariado()
            );
        } else if( selector <= 14 ) {
            fae += RS_generarGrupo( datosSGE, ADE_NPC_Bandits_get() );
        } else if( selector <= 17 ) {
            fae += RS_generarGrupo( datosSGE, ADE_Insects_Ants_get() );
        } else if( selector <= 19 ) {
            fae += FGE_NPC_mercenary_generar( datosSGE );
        } else {
            fae += RS_generarGrupo( datosSGE, ADE_Humanoid_Lizardmen_getMelee() );
        }
    } while( fae < 0.5 && ++intentos < 6 );
}

