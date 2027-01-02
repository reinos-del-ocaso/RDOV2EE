/****************** Script Generador de Encuentros *****************************
script name: sgekarak
areas: ciudad de Karak Kadrim (tomada por los contempladores)
Segun la salida que haya cerca: muertos (Salas del Descanso), fauna de la falla
(bocas de las cavernas) o enanos cautivos (mazmorras).
********************************************************************************/
#include "karak_sge_inc"

void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    string salida = KK_salidaCercana( datosSGE.ubicacionEncuentro );
    float total = 0.0;

    if( GetStringLeft( salida, 7 ) == "kktombs" && Random(3) != 0 )
        total = Random(2) ? FGE_Undead_Fantasma( datosSGE ) : FGE_Undead_Esqueleto( datosSGE );
    else if( GetStringLeft( salida, 7 ) == "kkabyss" && Random(3) != 0 )
        total = RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar(
            ADE_Aberrations_Underground_getVariado(), ADE_Cienos_getVariado() ) );
    else if( salida == "kkjail" && Random(3) != 0 )
        total = KK_siervos( datosSGE, 6 );
    if( total > 0.0 )
        return;

    // 1-6 siervos, 7 contemplador (solo donde el CR da), 8 defensas enanas
    struct WeightedSelector dado = WeightedDie_create( "001,025|002,008|003,008|004,012|005,012|006,015|007,015|008,015|" );
    do {
        int selector = WeightedDie_throw( dado );
        struct RS_DatosSGE datosPropios = datosSGE; // contemplador y defensas: faccion propia
        datosPropios.onCreatureGeneratedHL = HL_addBack( datosPropios.onCreatureGeneratedHL, "rdo_fac_kk" );
        if( selector == 7 && ( !GetIsObjectValid( GetLocalObject( OBJECT_SELF, "RDObeholder" ) )
                              || GetIsDead( GetLocalObject( OBJECT_SELF, "RDObeholder" ) ) ) ) // nunca dos a la vez
            total = RS_generarSolitario( datosPropios, ADE_Aberrations_Beholder_getVariado() );
        else if( selector == 8 && ( !GetIsObjectValid( GetLocalObject( OBJECT_SELF, "RDOgolem" ) )
                                 || GetIsDead( GetLocalObject( OBJECT_SELF, "RDOgolem" ) ) ) ) // nunca dos golems a la vez
            total = RS_generarSolitario( datosPropios, RS_ArregloDMDs_sumar( // (12/2026) los golems salen solos
                RS_ArregloDMDs_sumar( ADE_Golem_Stone_getVariado(), ADE_Golem_Iron_getVariado() ),
                ADE_Golem_Guard_getVariado() ) );
        else if( selector <= 6 )
            total = KK_siervos( datosSGE, selector );
        else
            total = 0.0;
        dado = WeightedDie_removeFace( dado, selector );
    } while( total == 0.0 && dado.totalWeight > 0 );
}
