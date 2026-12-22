// Al cargar el modulo (lo llama QST_onModuleLoad): tablas de gremios y Registradores y cofres junto a los del banco (ver grm_inc).
#include "grm_inc"
#include "Colors_inc"

object GRM_area( string sArea ) {
    object oArea = GetFirstArea();
    while( GetIsObjectValid( oArea ) && GetResRef( oArea ) != sArea )
        oArea = GetNextArea();
    return oArea;
}

// Cofre del gremio a 1,4 m del cofre personal del banco; si ese banco no tiene, en (x, y).
void GRM_cofre( string sArea, float x, float y ) {
    object oArea = GRM_area( sArea );
    if( !GetIsObjectValid( oArea ) )
        return;
    vector v = Vector( x, y, 0.0 );
    float fMira = 90.0;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_PLACEABLE && GetTag( o ) == "ppis_start_store" ) {
            v = GetPosition( o );
            v.y += 1.4;
            fMira = GetFacing( o );
            break;
        }
        o = GetNextObjectInArea( oArea );
    }
    object oCofre = CreateObject( OBJECT_TYPE_PLACEABLE, "ppis_start_store", Location( oArea, v, fMira ), FALSE, "GRM_cofre" );
    if( !GetIsObjectValid( oCofre ) ) {
        WriteTimestampedLogEntry( "GRM: no se pudo crear el cofre en " + sArea );
        return;
    }
    SetName( oCofre, ColorString( "Cofre del gremio", COLOR_YELLOW ) );
    SetEventScript( oCofre, EVENT_SCRIPT_PLACEABLE_ON_USED, "grm_cofre" );
}

// Crea el Registrador junto al banquero de esa area.
void GRM_registrador( string sArea, float x, float y ) {
    object oArea = GRM_area( sArea );
    if( !GetIsObjectValid( oArea ) )
        return;
    object oNpc = CreateObject( OBJECT_TYPE_CREATURE, "banker", Location( oArea, Vector( x, y, 0.0 ), 0.0 ), FALSE, "GRM_npc" );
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
    GRM_registrador( "bancodebenzor", 8.3, 8.8 );
    GRM_registrador( "brobank", 26.0, 18.9 );
    GRM_registrador( "tobarobank", 26.3, 8.6 );
    GRM_cofre( "bancodebenzor", 11.1, 14.0 );
    GRM_cofre( "brobank", 28.8, 18.9 );
    GRM_cofre( "tobarobank", 46.5, 15.4 );
}
