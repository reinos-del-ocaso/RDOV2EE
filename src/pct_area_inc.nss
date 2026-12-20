/**************************** Perception - area **********************
Package: Perception - Area - faccade
Author: Inquisidor
Version: 0.1
Descripcon: funciones dispersas en distintos handlers que brindan informacion
al los personajes en funcion de las habilidades que posea.
*******************************************************************************/
#include "RS_itf"
#include "Dice_roll_check"
#include "rdo_const_skill"


// (12/2026) Conocimiento del terreno: al entrar a un area se hace (como mucho cada 10 minutos reales por jugador) una tirada de
// Saber local, geografia o naturaleza (la mejor; naturaleza solo cuenta en areas exteriores) contra 5 + el CR efectivo del area.
// Si sale bien, el jugador deja anotada el area en sus mapas y desde entonces el mapa se le revela, en silencio, cada vez que entra.
// Persistencia: tabla mapa_conocido(clave, area) en la base de campana "rdo_mapas"; clave = CD key publica + "|" + nombre del personaje (igual que QST_clave).
const string PCT_MAPAS_DB = "rdo_mapas";
const int PCT_MAPA_ESPERA = 600; // segundos reales entre tiradas

// Segundos reales (epoch) segun SQLite.
int PCT_ahoraReal();
int PCT_ahoraReal() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// CR efectivo del area (con el factor de transito), igual que QST_crEfectivo.
int PCT_crEfectivo( object area );
int PCT_crEfectivo( object area ) {
    int nCr = GetLocalInt( area, RS_crArea_PN );
    int nFta = GetLocalInt( area, RS_factorTransitoArea_PN );
    if( nCr <= 0 || nFta == 0 )
        return nCr;
    int nEf = FloatToInt( IntToFloat( nCr * ( 100 + nFta ) ) / 100.0 + 0.5 );
    return nEf < 1 ? 1 : nEf;
}

void PCT_revelarMapa( object pc, object area );
void PCT_revelarMapa( object pc, object area ) {
    if( GetIsObjectValid( pc ) && GetArea( pc ) == area )
        ExploreAreaForPlayer( area, pc );
}

int PCT_mapaConocido( object pc, string sRef );
int PCT_mapaConocido( object pc, string sRef ) {
    SqlStep( SqlPrepareQueryCampaign( PCT_MAPAS_DB, "CREATE TABLE IF NOT EXISTS mapa_conocido(clave TEXT NOT NULL, area TEXT NOT NULL, PRIMARY KEY(clave, area)) WITHOUT ROWID;" ) );
    sqlquery q = SqlPrepareQueryCampaign( PCT_MAPAS_DB, "SELECT 1 FROM mapa_conocido WHERE clave = @c AND area = @a;" );
    SqlBindString( q, "@c", GetPCPublicCDKey( pc ) + "|" + GetName( pc ) );
    SqlBindString( q, "@a", sRef );
    return SqlStep( q );
}

void PCT_conocimientoDelTerreno( object pc );
void PCT_conocimientoDelTerreno( object pc ) {
    object area = OBJECT_SELF;
    string sRef = GetResRef( area );
    if( PCT_mapaConocido( pc, sRef ) ) {
        DelayCommand( 2.0, PCT_revelarMapa( pc, area ) ); // un momento despues, cuando el cliente ya cargo el area
        return;
    }
    int nAhora = PCT_ahoraReal();
    if( nAhora <= 0 || GetLocalInt( pc, "PCTmapaProx" ) > nAhora )
        return;
    SetLocalInt( pc, "PCTmapaProx", nAhora + PCT_MAPA_ESPERA );
    int nRango = GetSkillRank( SKILL_LORE_LOCAL, pc );
    if( GetSkillRank( SKILL_LORE_GEOGRAPHY, pc ) > nRango )
        nRango = GetSkillRank( SKILL_LORE_GEOGRAPHY, pc );
    if( !GetIsAreaInterior( area ) && GetSkillRank( SKILL_LORE_NATURE, pc ) > nRango )
        nRango = GetSkillRank( SKILL_LORE_NATURE, pc );
    if( d20() + nRango >= 5 + PCT_crEfectivo( area ) ) {
        sqlquery q = SqlPrepareQueryCampaign( PCT_MAPAS_DB, "INSERT OR IGNORE INTO mapa_conocido(clave, area) VALUES(@c, @a);" );
        SqlBindString( q, "@c", GetPCPublicCDKey( pc ) + "|" + GetName( pc ) );
        SqlBindString( q, "@a", sRef );
        SqlStep( q );
        SendMessageToPC( pc, "Logras captar todo de tus inmediaciones y lo apuntas en tus mapas." );
        DelayCommand( 2.0, PCT_revelarMapa( pc, area ) );
    }
}

void PerceptionSys_onPjEnterArea( object pjIntruso );
void PerceptionSys_onPjEnterArea( object pjIntruso ) {
    PCT_conocimientoDelTerreno( pjIntruso );

    // Percepcion de explorador
        int pjBaseSurvivalModifier = DRC_survivalModifier( pjIntruso, TRUE );
        if ( GetIsAreaNatural(OBJECT_SELF) )
            pjBaseSurvivalModifier += 1 + GetLevelByClass(CLASS_TYPE_RANGER, pjIntruso)/2;
        int crArea = GetLocalInt( OBJECT_SELF, RS_crArea_PN );
        if( 3*pjBaseSurvivalModifier > 2*crArea ) {
                                        // Esta variable se define en el SGE del area
            int cantidadDescripciones = GetLocalInt(OBJECT_SELF, "cantidadDescripciones");
            if (cantidadDescripciones <= 0)
                SendMessageToPC( pjIntruso, "percepcion de explorador: el grado de difucultad de este area es " + IntToString(crArea) );
            else
                SendMessageToPC( pjIntruso, GetLocalString(OBJECT_SELF, "descripcion_"+IntToString(Random(cantidadDescripciones))) );
        }
}
