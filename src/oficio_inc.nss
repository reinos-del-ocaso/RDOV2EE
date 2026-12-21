// Oficio (SKILL_PROFESSION) - ingresos por el tiempo desconectado (12/2026).
// Al conectarse, un PJ con rangos en Oficio cobra por cada semana de juego (7 dias de juego) transcurrida desde su ultima conexion:
// RDO_OFICIO_ORO_RANGO * rangos de oro por semana como base, y la suerte de la semana (d20) lo multiplica de 1,0 a 2,0: (d20+19)/20, o el doble con un 20 natural
// (promedio 1,48). El cobro se limita a RDO_OFICIO_TOPE: lo que sobra se pierde y se le avisa al jugador. No cuenta Sabiduria.
// La semana de juego sale de HoursToSeconds (con 3 min por hora de juego: 1 semana = 8,4 h reales; el rango 20 gana 10.000 por semana real).
// Base de campana "rdo_oficio": tabla ofi_ultima (pj TEXT, ultima INTEGER = segundos reales de la ultima salida).
// Se anota al salir (mod_onleave) y al cobrar (mod_onenter). Si el servidor se cae sin anotar la salida, se paga tambien el tiempo conectado (aceptado).

#include "rdo_const_skill"

const string RDO_OFICIO_DB = "rdo_oficio";
const int RDO_OFICIO_ORO_RANGO = 25;      // oro por rango y por semana de juego
const int RDO_OFICIO_TOPE = 10000;        // oro maximo por cobro (lo que sobra se pierde y se avisa)
const int RDO_OFICIO_SEMANAS_MAX = 2000;  // limite de semanas a calcular (unas 100 semanas reales)

void RDO_oficioTabla();
void RDO_oficioTabla() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "RDOofiTab" ) )
        return;
    SetLocalInt( oMod, "RDOofiTab", TRUE );
    SqlStep( SqlPrepareQueryCampaign( RDO_OFICIO_DB, "CREATE TABLE IF NOT EXISTS ofi_ultima(pj TEXT PRIMARY KEY, ultima INTEGER NOT NULL);" ) );
}

// Anota el momento actual como ultima conexion del PJ.
void RDO_oficioAnotar( object oPC );
void RDO_oficioAnotar( object oPC ) {
    RDO_oficioTabla();
    sqlquery q = SqlPrepareQueryCampaign( RDO_OFICIO_DB, "INSERT OR REPLACE INTO ofi_ultima(pj, ultima) VALUES(@p, CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@p", GetObjectUUID( oPC ) );
    SqlStep( q );
}

// Oro SIN limitar por las semanas de juego transcurridas (maximo RDO_OFICIO_SEMANAS_MAX semanas). El modulo guarda en "RDOofiSuerte" cuantas semanas fueron 20 naturales.
int RDO_oficioOro( int nRangos, int nSegundosReales );
int RDO_oficioOro( int nRangos, int nSegundosReales ) {
    SetLocalInt( GetModule(), "RDOofiSuerte", 0 );
    int nSemana = FloatToInt( HoursToSeconds( 168 ) );
    if( nRangos <= 0 || nSemana <= 0 || nSegundosReales <= 0 )
        return 0;
    int nSemanas = nSegundosReales / nSemana;
    if( nSemanas > RDO_OFICIO_SEMANAS_MAX )
        nSemanas = RDO_OFICIO_SEMANAS_MAX;
    int nOro = 0;
    int nSuerte = 0;
    int nBase = RDO_OFICIO_ORO_RANGO * nRangos;
    int i;
    for( i = 0; i < nSemanas; i++ ) {
        int nD = d20();
        if( nD == 20 ) {
            nOro += nBase * 2;
            nSuerte++;
        }
        else
            nOro += nBase * ( nD + 19 ) / 20;
    }
    SetLocalInt( GetModule(), "RDOofiSuerte", nSuerte );
    return nOro;
}

// Al conectarse: cobra lo del tiempo desconectado y anota la conexion.
void RDO_oficioCobrar( object oPC );
void RDO_oficioCobrar( object oPC ) {
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) )
        return;
    RDO_oficioTabla();
    string sId = GetObjectUUID( oPC );
    int nSeg = 0;
    sqlquery q = SqlPrepareQueryCampaign( RDO_OFICIO_DB, "SELECT CAST(strftime('%s','now') AS INTEGER) - ultima FROM ofi_ultima WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    if( SqlStep( q ) )
        nSeg = SqlGetInt( q, 0 );
    RDO_oficioAnotar( oPC );
    int nRangos = GetSkillRank( SKILL_PROFESSION, oPC, TRUE );
    int nOro = RDO_oficioOro( nRangos, nSeg );
    if( nOro <= 0 )
        return;
    int nSuerte = GetLocalInt( GetModule(), "RDOofiSuerte" );
    int nSemanas = nSeg / FloatToInt( HoursToSeconds( 168 ) );
    int nPerdido = 0;
    if( nOro > RDO_OFICIO_TOPE ) {
        nPerdido = nOro - RDO_OFICIO_TOPE;
        nOro = RDO_OFICIO_TOPE;
    }
    GiveGoldToCreature( oPC, nOro );
    string sMsg = "Tu oficio rindio mientras estabas fuera: " + IntToString( nSemanas ) + " semanas de juego de trabajo, " + IntToString( nOro ) + " de oro.";
    if( nSuerte > 0 )
        sMsg += " Tuviste suerte en " + IntToString( nSuerte ) + ( nSuerte == 1 ? " semana." : " semanas." );
    if( nPerdido > 0 )
        sMsg += " Se alcanzo el maximo de " + IntToString( RDO_OFICIO_TOPE ) + " por cobro y perdiste " + IntToString( nPerdido ) + " de oro extra. Conectate mas seguido para no perder el extra.";
    SendMessageToPC( oPC, sMsg );
}
