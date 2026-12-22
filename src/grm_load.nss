// Al cargar el modulo (lo llama QST_onModuleLoad): tablas de gremios y Registradores junto a los bancos (ver grm_inc).
#include "grm_inc"

// Crea el Registrador a 2 m del banquero de esa area.
void GRM_registrador( string sArea, float x, float y ) {
    object oArea = GetFirstArea();
    while( GetIsObjectValid( oArea ) && GetResRef( oArea ) != sArea )
        oArea = GetNextArea();
    if( !GetIsObjectValid( oArea ) )
        return;
    object oNpc = CreateObject( OBJECT_TYPE_CREATURE, "banker", Location( oArea, Vector( x, y, 0.0 ), 0.0 ), FALSE, "GRM_npc" );
    if( !GetIsObjectValid( oNpc ) ) {
        WriteTimestampedLogEntry( "GRM: no se pudo crear el Registrador en " + sArea );
        return;
    }
    SetName( oNpc, "Registrador de gremios" );
    SetPlotFlag( oNpc, TRUE );
    SetEventScript( oNpc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "grm_conv" );
}

void main() {
    GRM_tablas();
    SetEventScript( GetModule(), EVENT_SCRIPT_MODULE_ON_PLAYER_TARGET, "rdo_nom_tgt" );
    GRM_registrador( "bancodebenzor", 8.3, 9.6 );
    GRM_registrador( "brobank", 25.2, 18.9 );
    GRM_registrador( "tobarobank", 25.5, 8.6 );
}
