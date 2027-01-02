/****************** Script Generador de Encuentros *****************************
script name: sgekarakfalla
areas: cavernas de la falla bajo Karak Kadrim (kkabyss001..018)
Fauna de las profundidades; magma y fuego en la Laguna de Lava, tierra en la
Caverna de los cristales, y siervos dominados en los asentamientos y sus accesos.
********************************************************************************/
#include "karak_sge_inc"

void main() {
    struct RS_DatosSGE datosSGE = RS_getDatosSGE();
    string nombre = GetName( OBJECT_SELF );
    string salida = KK_salidaCercana( datosSGE.ubicacionEncuentro );
    float total = 0.0;

    // 1 fauna, 2 elementales de tierra y xorn, 3 magma y fuego, 4 basiliscos, 5 siervos,
    // 6 contemplador (12/2026): comparte las cavernas con los elementales
    string caras = "001,050|002,020|004,015|005,015|006,012|";
    if( FindSubString( nombre, "Lava" ) >= 0 )
        caras = "001,020|003,080|006,015|";
    else if( FindSubString( nombre, "cristales" ) >= 0 )
        caras = "001,020|002,060|004,020|006,015|";
    else if( FindSubString( nombre, "Asentamiento" ) >= 0 )
        caras = "001,015|005,085|";

    // cerca del acceso a la ciudad suben patrullas de siervos
    if( GetStringLeft( salida, 5 ) == "karak" )
        caras = "001,030|005,070|";

    struct WeightedSelector dado = WeightedDie_create( caras );
    do {
        int selector = WeightedDie_throw( dado );
        switch( selector ) {
            case 1: total = RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar(
                        ADE_Aberrations_Underground_getVariado(), ADE_Cienos_getVariado() ) ); break;
            case 2: total = RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar(
                        ADE_Elemental_Earth_getVariado(), ADE_Planar_Xorn_getVariado() ) ); break;
            case 3: total = RS_generarGrupo( datosSGE, RS_ArregloDMDs_sumar(
                        ADE_Paraelemental_Magma_getVariado(), ADE_Elemental_Fire_getVariado() ) ); break;
            case 4: total = RS_generarGrupo( datosSGE,
                        "007,M,023,110,????????,basilisk001      " +
                        "015,M,023,110,????????,basilisk002      " ); break;
            case 5: total = KK_siervos( datosSGE, Random(3) + 1 ); break;
            case 6:
                total = 0.0;
                if( !GetIsObjectValid( GetLocalObject( OBJECT_SELF, "RDObeholder" ) )
                    || GetIsDead( GetLocalObject( OBJECT_SELF, "RDObeholder" ) ) ) { // nunca dos a la vez
                    struct RS_DatosSGE datosPropios = datosSGE; // faccion propia
                    datosPropios.onCreatureGeneratedHL = HL_addBack( datosPropios.onCreatureGeneratedHL, "rdo_fac_kk" );
                    total = RS_generarSolitario( datosPropios, ADE_Aberrations_Beholder_getVariado() );
                }
                break;
        }
        dado = WeightedDie_removeFace( dado, selector );
    } while( total == 0.0 && dado.totalWeight > 0 );
}
