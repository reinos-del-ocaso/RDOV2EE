/************************ Infamia (matar jugadores) ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
 - Matar a otro jugador da 1000-1500 puntos de infamia, mas el oro que suelta el cuerpo (bolsa del cuerpo). Ver ExecDeathActions y Muerte_perdidaDeBienes.
 - El nivel de infamia usa la misma tabla que la fama (QST_nivelFama): 2 desde 1.000, 3 desde 3.000, 4 desde 6.000...
 - Matar a un guardia da 1000-1500, sin oro (INF_onMuerteGuardia, desde x2_def_ondeath).
 - Ganar fama resta infamia punto por punto (QST_sumarFama llama a INF_restar).
 - Con infamia nivel 3 o mas el jugador es "buscado": matarlo no da infamia y los guardias pueden reconocerlo (guardia_inc).
 - Persistencia: campaign DB "rdo_guardia", tabla infamia(clave, puntos). Cache en el PJ (INFpts / INFcargado).
 Sin dependencias: lo incluyen qst_inc, muerte_inc, muerte_goodslost, guardia_inc y x2_def_ondeath.
*********************************************************************************/

const int INF_NIVEL_BUSCADO = 3;
const int INF_PVP_MIN       = 1000;
const int INF_PVP_VAR       = 500;

string INF_clave( object oPC );
string INF_clave( object oPC ) {
    return GetPCPublicCDKey( oPC ) + "|" + GetName( oPC );
}

// Mismo calculo que QST_nivelFama.
int INF_nivel( int nPuntos );
int INF_nivel( int nPuntos ) {
    int n = 1;
    while( n < 40 && ( n * ( n + 1 ) / 2 ) * 1000 <= nPuntos )
        n++;
    return n;
}

// Puntos con los que se llega al nivel n.
int INF_umbral( int n );
int INF_umbral( int n ) {
    return ( n * ( n - 1 ) / 2 ) * 1000;
}

void INF_crearTabla();
void INF_crearTabla() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "INFtabla" ) )
        return;
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "CREATE TABLE IF NOT EXISTS infamia(clave TEXT PRIMARY KEY, puntos INTEGER);" );
    SqlStep( q );
    SetLocalInt( oMod, "INFtabla", TRUE );
}

// Puntos de infamia del jugador.
int INF_get( object oPC );
int INF_get( object oPC ) {
    if( !GetLocalInt( oPC, "INFcargado" ) ) {
        INF_crearTabla();
        sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT puntos FROM infamia WHERE clave=@c;" );
        SqlBindString( q, "@c", INF_clave( oPC ) );
        SetLocalInt( oPC, "INFpts", SqlStep( q ) ? SqlGetInt( q, 0 ) : 0 );
        SetLocalInt( oPC, "INFcargado", TRUE );
    }
    return GetLocalInt( oPC, "INFpts" );
}

void INF_set( object oPC, int nPuntos );
void INF_set( object oPC, int nPuntos ) {
    if( nPuntos < 0 )
        nPuntos = 0;
    INF_crearTabla();
    SetLocalInt( oPC, "INFpts", nPuntos );
    SetLocalInt( oPC, "INFcargado", TRUE );
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "INSERT INTO infamia(clave, puntos) VALUES(@c, @p) ON CONFLICT(clave) DO UPDATE SET puntos = excluded.puntos;" );
    SqlBindString( q, "@c", INF_clave( oPC ) );
    SqlBindInt( q, "@p", nPuntos );
    SqlStep( q );
}

void INF_sumar( object oPC, int nDelta );
void INF_sumar( object oPC, int nDelta ) {
    if( nDelta <= 0 || !GetIsObjectValid( oPC ) )
        return;
    int nAntes = INF_get( oPC );
    INF_set( oPC, nAntes + nDelta );
    SendMessageToPC( oPC, "Tu infamia crece (+" + IntToString( nDelta ) + ")." );
    int nNivel = INF_nivel( nAntes + nDelta );
    if( nNivel != INF_nivel( nAntes ) )
        SendMessageToPC( oPC, "Nivel de infamia: " + IntToString( nNivel ) + "." + ( nNivel >= INF_NIVEL_BUSCADO && INF_nivel( nAntes ) < INF_NIVEL_BUSCADO ? " Los guardias empezaran a reconocerte." : "" ) );
}

// Guardia de una ciudad o de la posada: se llama "Guardia..." o tiene el latido de guardia.
int INF_esGuardia( object o );
int INF_esGuardia( object o ) {
    if( !GetIsObjectValid( o ) || GetIsPC( o ) || GetIsObjectValid( GetMaster( o ) ) )
        return FALSE;
    return GetStringLeft( GetName( o ), 7 ) == "Guardia"
        || GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT ) == "dw_weaponcheck";
}

// (12/2026) Matar a un guardia da la misma infamia que matar a un jugador (sin el oro). Vale tambien si lo mata un compañero.
void INF_onMuerteGuardia( object oGuardia, object oAsesino );
void INF_onMuerteGuardia( object oGuardia, object oAsesino ) {
    if( !INF_esGuardia( oGuardia ) )
        return;
    while( GetIsObjectValid( GetMaster( oAsesino ) ) )
        oAsesino = GetMaster( oAsesino );
    if( GetIsPC( oAsesino ) && !GetIsDM( oAsesino ) && !GetIsDMPossessed( oAsesino ) )
        INF_sumar( oAsesino, INF_PVP_MIN + Random( INF_PVP_VAR + 1 ) );
}

// Ganar fama resta infamia punto por punto.
void INF_restar( object oPC, int nDelta );
void INF_restar( object oPC, int nDelta ) {
    if( nDelta <= 0 || !GetIsObjectValid( oPC ) )
        return;
    int nAntes = INF_get( oPC );
    if( nAntes <= 0 )
        return;
    int nDespues = nAntes - nDelta;
    if( nDespues < 0 )
        nDespues = 0;
    INF_set( oPC, nDespues );
    SendMessageToPC( oPC, "Tu infamia baja (-" + IntToString( nAntes - nDespues ) + ")." );
    if( INF_nivel( nDespues ) != INF_nivel( nAntes ) )
        SendMessageToPC( oPC, "Nivel de infamia: " + IntToString( INF_nivel( nDespues ) ) + "." );
}

// Nivel de infamia de un jugador que puede no estar conectado, por su clave (CDKey|nombre).
int INF_nivelPorClave( string sClave );
int INF_nivelPorClave( string sClave ) {
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT puntos FROM infamia WHERE clave=@c;" );
    SqlBindString( q, "@c", sClave );
    return INF_nivel( SqlStep( q ) ? SqlGetInt( q, 0 ) : 0 );
}

// Clave de un jugador con infamia buscandolo por nombre (cuerpos viejos sin la clave guardada). "" si no hay.
string INF_clavePorNombre( string sNombre );
string INF_clavePorNombre( string sNombre ) {
    if( sNombre == "" )
        return "";
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT clave FROM infamia WHERE clave LIKE @n LIMIT 1;" );
    SqlBindString( q, "@n", "%|" + sNombre );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : "";
}

// Entrega de cuerpos pendiente (dueño desconectado): se aplica cuando entra al plano de la fuga. Tabla infamia_pena(clave, minutos).
void INF_guardarPena( string sClave, int nMinutos );
void INF_guardarPena( string sClave, int nMinutos ) {
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "CREATE TABLE IF NOT EXISTS infamia_pena(clave TEXT PRIMARY KEY, minutos INTEGER);" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_guardia", "INSERT INTO infamia_pena(clave, minutos) VALUES(@c, @m) ON CONFLICT(clave) DO UPDATE SET minutos = excluded.minutos;" );
    SqlBindString( q, "@c", sClave );
    SqlBindInt( q, "@m", nMinutos );
    SqlStep( q );
}

// Devuelve los minutos pendientes (0 si no hay) y los borra.
int INF_tomarPena( string sClave );
int INF_tomarPena( string sClave ) {
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "CREATE TABLE IF NOT EXISTS infamia_pena(clave TEXT PRIMARY KEY, minutos INTEGER);" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT minutos FROM infamia_pena WHERE clave=@c;" );
    SqlBindString( q, "@c", sClave );
    int nMin = SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
    if( nMin > 0 ) {
        q = SqlPrepareQueryCampaign( "rdo_guardia", "DELETE FROM infamia_pena WHERE clave=@c;" );
        SqlBindString( q, "@c", sClave );
        SqlStep( q );
    }
    return nMin;
}

// Baja un nivel de infamia (al salir de la carcel): resta el ancho del nivel actual.
void INF_bajarNivel( object oPC );
void INF_bajarNivel( object oPC ) {
    int nAntes = INF_get( oPC );
    int n = INF_nivel( nAntes );
    if( n <= 1 )
        return;
    INF_set( oPC, nAntes - ( INF_umbral( n ) - INF_umbral( n - 1 ) ) );
    SendMessageToPC( oPC, "Tu infamia baja a nivel " + IntToString( INF_nivel( INF_get( oPC ) ) ) + "." );
}
