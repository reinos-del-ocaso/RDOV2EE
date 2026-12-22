// Al cargar el modulo (lo llama QST_onModuleLoad): tablas de gremios y Registradores y cofres junto a los del banco (ver grm_inc).
#include "grm_inc"
#include "Colors_inc"

object GRM_area( string sArea ) {
    object oArea = GetFirstArea();
    while( GetIsObjectValid( oArea ) && GetResRef( oArea ) != sArea )
        oArea = GetNextArea();
    return oArea;
}

// Orientacion del cofre personal puesto en el area (los placeables no usan los mismos angulos que las criaturas:
// se copia la de uno que ya se ve bien en vez de calcularla).
float GRM_miraCofre( string sArea ) {
    object oArea = GRM_area( sArea );
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_PLACEABLE && GetTag( o ) == "ppis_start_store" )
            return GetFacing( o );
        o = GetNextObjectInArea( oArea );
    }
    WriteTimestampedLogEntry( "GRM: no hay cofre personal en " + sArea );
    return 0.0;
}

// Las posiciones van del lado de la reja donde estan los jugadores.
void GRM_cofre( string sArea, float x, float y, float fMira ) {
    object oArea = GRM_area( sArea );
    if( !GetIsObjectValid( oArea ) )
        return;
    object oCofre = CreateObject( OBJECT_TYPE_PLACEABLE, "ppis_start_store", Location( oArea, Vector( x, y, 0.0 ), fMira ), FALSE, "GRM_cofre" );
    if( !GetIsObjectValid( oCofre ) ) {
        WriteTimestampedLogEntry( "GRM: no se pudo crear el cofre en " + sArea );
        return;
    }
    SetName( oCofre, ColorString( "Cofre del gremio", COLOR_YELLOW ) );
    SetEventScript( oCofre, EVENT_SCRIPT_PLACEABLE_ON_USED, "grm_cofre" );
}

// Crea el Registrador junto al banquero de esa area.
void GRM_registrador( string sArea, float x, float y, float fMira ) {
    object oArea = GRM_area( sArea );
    if( !GetIsObjectValid( oArea ) )
        return;
    object oNpc = CreateObject( OBJECT_TYPE_CREATURE, "banker", Location( oArea, Vector( x, y, 0.0 ), fMira ), FALSE, "GRM_npc" );
    if( !GetIsObjectValid( oNpc ) ) {
        WriteTimestampedLogEntry( "GRM: no se pudo crear el Registrador en " + sArea );
        return;
    }
    SetName( oNpc, ColorString( "Registrador de gremios", COLOR_YELLOW ) );
    SetPlotFlag( oNpc, TRUE );
    SetEventScript( oNpc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "grm_conv" );
}

void main() {
    GRM_tablas();
    SetEventScript( GetModule(), EVENT_SCRIPT_MODULE_ON_PLAYER_TARGET, "rdo_nom_tgt" );
    // Registradores mirando como su banquero: Benzor al este (0), Brosna y Tobaro al norte (90)
    GRM_registrador( "bancodebenzor", 8.3, 8.8, 0.0 );
    GRM_registrador( "brobank", 26.0, 18.9, 90.0 );
    GRM_registrador( "tobarobank", 26.3, 8.6, 90.0 );
    // la reja de Brosna y la de Tobaro miran igual, asi que ambas usan la orientacion del cofre personal de Tobaro
    float fNorte = GRM_miraCofre( "tobarobank" );
    GRM_cofre( "bancodebenzor", 11.1, 14.0, GRM_miraCofre( "bancodebenzor" ) );
    GRM_cofre( "brobank", 31.2, 20.9, fNorte );
    GRM_cofre( "tobarobank", 31.2, 10.9, fNorte );
    // Brosna no tenia cofre personal (el de Tobaro se movio en tobarobank.git: estaba en una sala sin acceso)
    object oBrosna = GRM_area( "brobank" );
    if( GetIsObjectValid( oBrosna ) )
        CreateObject( OBJECT_TYPE_PLACEABLE, "ppis_start_store", Location( oBrosna, Vector( 29.8, 20.9, 0.0 ), fNorte ) );
}
