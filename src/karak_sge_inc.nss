// (12/2026) Karak Kadrim: grupos comunes a los generadores de la ciudad y de la falla
#include "RS_fge_inc"
#include "Random_inc"

const float KK_RADIO_SALIDA = 30.0;

// resref del area a la que lleva la transicion (puerta o disparador) mas cercana al encuentro
string KK_salidaCercana( location lugar );
string KK_salidaCercana( location lugar ) {
    int i = 1;
    object salida = GetNearestObjectToLocation( OBJECT_TYPE_DOOR | OBJECT_TYPE_TRIGGER, lugar, i );
    while( GetIsObjectValid( salida ) && GetDistanceBetweenLocations( lugar, GetLocation( salida ) ) <= KK_RADIO_SALIDA ) {
        object destino = GetTransitionTarget( salida );
        if( GetIsObjectValid( destino ) && GetArea( destino ) != OBJECT_SELF )
            return GetStringLowerCase( GetResRef( GetArea( destino ) ) );
        salida = GetNearestObjectToLocation( OBJECT_TYPE_DOOR | OBJECT_TYPE_TRIGGER, lugar, ++i );
    }
    return "";
}

// siervos dominados: el caso elige que pueblo. Devuelve el FAE generado
float KK_siervos( struct RS_DatosSGE datosSGE, int caso );
float KK_siervos( struct RS_DatosSGE datosSGE, int caso ) {
    datosSGE.onCreatureGeneratedHL = HL_addBack( datosSGE.onCreatureGeneratedHL, "rs_fge_dominado" );
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE;
    float fae = 0.0;
    switch( caso ) {
        case 1: // orcos
            fae = RS_generarCaster( datosSGE, ADE_Humanoid_Orco_getCaster(), 0.3 );
            fae += RS_generarGrupo( datosSGE, ADE_Humanoid_Orco_getMelee(), 1.0 - fae );
            break;
        case 2: // trogloditas
            fae = RS_generarCaster( datosSGE, ADE_Humanoid_Saurion_getCaster(), 0.3 );
            fae += RS_generarGrupo( datosSGE, ADE_Humanoid_Saurion_getMelee(), 1.0 - fae );
            break;
        case 3: // trasgos de las cavernas
            fae = RS_generarCaster( datosSGE, ADE_Humanoid_TrasgoCaverna_getCaster(), 0.3 );
            fae += RS_generarGrupo( datosSGE, ADE_Humanoid_TrasgoCaverna_getMelee(), 1.0 - fae );
            break;
        case 4: fae = RS_generarGrupo( datosSGE, ADE_Humanoid_Minotauro_get() ); break;
        case 5: fae = RS_generarGrupo( datosSGE, ADE_Giant_Ettin_getVariado() ); break;
        case 6: fae = RS_generarGrupo( datosSGE, ADE_NPC_DwarfMercenary_get() ); break; // enanos cautivos
    }
    return fae;
}
