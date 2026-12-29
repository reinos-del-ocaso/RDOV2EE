/************************ Infamia (matar jugadores) ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
 - Matar a otro jugador da 1000-1500 puntos de infamia, mas el oro que suelta el cuerpo (bolsa del cuerpo). Ver ExecDeathActions y Muerte_perdidaDeBienes.
 - El nivel de infamia usa la misma tabla que la fama (QST_nivelFama): 2 desde 1.000, 3 desde 3.000, 4 desde 6.000...
 - Hay un contador por ciudad. Matar jugadores suma en las tres (INF_sumar); matar guardias, solo en la suya (INF_sumarCiudad).
 - Ganar fama resta infamia punto por punto (QST_sumarFama llama a INF_restar).
 - Con infamia nivel 3 o mas el jugador es "buscado": matarlo no da infamia y los guardias pueden reconocerlo (guardia_inc).
 - Persistencia: campaign DB "rdo_guardia", tabla infamia(clave, puntos). Cache en el PJ (INFpts / INFcargado).
 Sin dependencias: lo incluyen qst_inc, muerte_inc, muerte_goodslost, guardia_inc y grd_agresion.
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

// Guardia de una ciudad o de la posada: se llama "Guardia..." o tiene el latido de guardia.
int INF_esGuardia( object o );
int INF_esGuardia( object o ) {
    if( !GetIsObjectValid( o ) || GetIsPC( o ) || GetIsObjectValid( GetMaster( o ) ) )
        return FALSE;
    return GetStringLeft( GetName( o ), 7 ) == "Guardia"
        || GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT ) == "dw_weaponcheck";
}

// Tres contadores, uno por ciudad: "benz" (Benzor y el resto), "bro" (Brosna, con Sholo) y "tob" (Tobaro).
string INF_ciudadDeGuardia( object oGuardia );
string INF_ciudadDeGuardia( object oGuardia ) {
    string s = GetName( oGuardia );
    if( FindSubString( s, "Silencioso" ) >= 0 || FindSubString( s, "de Tyr" ) >= 0 )
        return "bro";
    if( FindSubString( s, "de Torm" ) >= 0 )
        return "tob";
    return "benz";
}

string INF_nombreCiudad( string sCiudad );
string INF_nombreCiudad( string sCiudad ) {
    return sCiudad == "bro" ? "Brosna" : ( sCiudad == "tob" ? "Tobaro" : "Benzor" );
}

// Puntos guardados para una ciudad. Sin fila propia vale la antigua, que era general.
int INF_leer( string sClave, string sCiudad );
int INF_leer( string sClave, string sCiudad ) {
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT puntos FROM infamia WHERE clave=@c;" );
    SqlBindString( q, "@c", sClave + "|#" + sCiudad );
    if( SqlStep( q ) )
        return SqlGetInt( q, 0 );
    q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT puntos FROM infamia WHERE clave=@c;" );
    SqlBindString( q, "@c", sClave );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// Puntos de infamia del jugador en una ciudad; con "" la mayor de las tres.
int INF_get( object oPC, string sCiudad = "" );
int INF_get( object oPC, string sCiudad = "" ) {
    if( sCiudad == "" ) {
        int a = INF_get( oPC, "benz" ), b = INF_get( oPC, "bro" ), c = INF_get( oPC, "tob" );
        if( b > a ) a = b;
        return c > a ? c : a;
    }
    if( !GetLocalInt( oPC, "INFcargado_" + sCiudad ) ) {
        SetLocalInt( oPC, "INFpts_" + sCiudad, INF_leer( INF_clave( oPC ), sCiudad ) );
        SetLocalInt( oPC, "INFcargado_" + sCiudad, TRUE );
    }
    return GetLocalInt( oPC, "INFpts_" + sCiudad );
}

void INF_set( object oPC, string sCiudad, int nPuntos );
void INF_set( object oPC, string sCiudad, int nPuntos ) {
    if( nPuntos < 0 )
        nPuntos = 0;
    INF_crearTabla();
    SetLocalInt( oPC, "INFpts_" + sCiudad, nPuntos );
    SetLocalInt( oPC, "INFcargado_" + sCiudad, TRUE );
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "INSERT INTO infamia(clave, puntos) VALUES(@c, @p) ON CONFLICT(clave) DO UPDATE SET puntos = excluded.puntos;" );
    SqlBindString( q, "@c", INF_clave( oPC ) + "|#" + sCiudad );
    SqlBindInt( q, "@p", nPuntos );
    SqlStep( q );
}

// Infamia en una sola ciudad (por ejemplo, por matar a sus guardias).
void INF_sumarCiudad( object oPC, string sCiudad, int nDelta );
void INF_sumarCiudad( object oPC, string sCiudad, int nDelta ) {
    if( nDelta <= 0 || !GetIsObjectValid( oPC ) )
        return;
    int nAntes = INF_get( oPC, sCiudad );
    INF_set( oPC, sCiudad, nAntes + nDelta );
    SendMessageToPC( oPC, "Tu infamia en " + INF_nombreCiudad( sCiudad ) + " crece (+" + IntToString( nDelta ) + ")." );
    int nNivel = INF_nivel( nAntes + nDelta );
    if( nNivel != INF_nivel( nAntes ) )
        SendMessageToPC( oPC, "Nivel de infamia en " + INF_nombreCiudad( sCiudad ) + ": " + IntToString( nNivel ) + "." + ( nNivel >= INF_NIVEL_BUSCADO && INF_nivel( nAntes ) < INF_NIVEL_BUSCADO ? " Sus guardias empezaran a reconocerte." : "" ) );
}

// Infamia general (matar jugadores): suma en las tres ciudades.
void INF_sumar( object oPC, int nDelta );
void INF_sumar( object oPC, int nDelta ) {
    INF_sumarCiudad( oPC, "benz", nDelta );
    INF_sumarCiudad( oPC, "bro", nDelta );
    INF_sumarCiudad( oPC, "tob", nDelta );
}

/////////////////////////////// muertes por accidente ///////////////////////////////

// (12/2026) Una muerte por un conjuro de area que tambien alcanzo a enemigos (bola de fuego en plena pelea) cuenta poco.
const int   INF_ACCIDENTE_PCT  = 20;   // % de la pena
const int   INF_AREA_SEG       = 30;   // cuanto dura el recuerdo del ultimo conjuro de area (las nubes persisten)
const float INF_AREA_ALCANCE   = 30.0; // del punto del conjuro a la victima (rayos y conos)
const float INF_AREA_VECINOS   = 10.0; // de la victima a los otros alcanzados

int INF_ahora();
int INF_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    SqlStep( q );
    return SqlGetInt( q, 0 );
}

// Lo llama rdo_spellhook (OBJECT_SELF = el PJ): recuerda su ultimo conjuro hostil de area.
void INF_anotarConjuro();
void INF_anotarConjuro() {
    int nId = GetSpellId();
    if( Get2DAString( "spells", "HostileSetting", nId ) != "1" || Get2DAString( "spells", "TargetShape", nId ) == "" )
        return;
    SetLocalInt( OBJECT_SELF, "RDOaoeT", INF_ahora() );
    SetLocalLocation( OBJECT_SELF, "RDOaoeLoc", GetSpellTargetLocation() );
}

// TRUE si la victima pudo caer dentro del area y junto a ella hay enemigos que el mismo PJ mato o hirio.
int INF_muerteAccidental( object pc, object oVictima, location lMuerte );
int INF_muerteAccidental( object pc, object oVictima, location lMuerte ) {
    if( INF_ahora() - GetLocalInt( pc, "RDOaoeT" ) > INF_AREA_SEG )
        return FALSE;
    location lConjuro = GetLocalLocation( pc, "RDOaoeLoc" );
    if( GetAreaFromLocation( lConjuro ) != GetAreaFromLocation( lMuerte ) || GetDistanceBetweenLocations( lConjuro, lMuerte ) > INF_AREA_ALCANCE )
        return FALSE;
    object o = GetFirstObjectInShape( SHAPE_SPHERE, INF_AREA_VECINOS, lMuerte, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( o != oVictima && o != pc && !GetIsPC( o ) && !GetIsObjectValid( GetMaster( o ) ) && !GetLocalInt( o, "INFcivil" ) &&
            !INF_esGuardia( o ) && GetStandardFactionReputation( STANDARD_FACTION_DEFENDER, o ) < 50 ) {
            object oPego = GetLastDamager( o );
            while( GetIsObjectValid( GetMaster( oPego ) ) )
                oPego = GetMaster( oPego );
            if( oPego == pc && ( GetIsDead( o ) || GetIsEnemy( o, pc ) ) )
                return TRUE;
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, INF_AREA_VECINOS, lMuerte, FALSE, OBJECT_TYPE_CREATURE );
    }
    return FALSE;
}

void INF_aplicarMuerte( object pc, object oVictima, location lMuerte, string sCiudad, int nDelta );
void INF_aplicarMuerte( object pc, object oVictima, location lMuerte, string sCiudad, int nDelta ) {
    if( INF_muerteAccidental( pc, oVictima, lMuerte ) ) {
        nDelta = nDelta * INF_ACCIDENTE_PCT / 100;
        SendMessageToPC( pc, "La muerte pareció un accidente en medio de la pelea: la infamia es mucho menor." );
    }
    if( sCiudad == "" )
        INF_sumar( pc, nDelta );
    else
        INF_sumarCiudad( pc, sCiudad, nDelta );
}

// Infamia por matar a alguien: en una ciudad, o en las tres con sCiudad "". Se calcula un momento despues, cuando el
// conjuro ya alcanzo a todos.
void INF_sumarMuerte( object pc, object oVictima, string sCiudad, int nDelta );
void INF_sumarMuerte( object pc, object oVictima, string sCiudad, int nDelta ) {
    if( nDelta <= 0 || !GetIsObjectValid( pc ) )
        return;
    location lMuerte = GetLocation( oVictima );
    AssignCommand( GetModule(), DelayCommand( 1.5, INF_aplicarMuerte( pc, oVictima, lMuerte, sCiudad, nDelta ) ) );
}

// Ganar fama resta infamia punto por punto, en las tres ciudades.
void INF_restarCiudad( object oPC, string sCiudad, int nDelta );
void INF_restarCiudad( object oPC, string sCiudad, int nDelta ) {
    int nAntes = INF_get( oPC, sCiudad );
    if( nAntes <= 0 )
        return;
    int nDespues = nAntes - nDelta;
    if( nDespues < 0 )
        nDespues = 0;
    INF_set( oPC, sCiudad, nDespues );
    SendMessageToPC( oPC, "Tu infamia en " + INF_nombreCiudad( sCiudad ) + " baja (-" + IntToString( nAntes - nDespues ) + ")." );
}

void INF_restar( object oPC, int nDelta );
void INF_restar( object oPC, int nDelta ) {
    if( nDelta <= 0 || !GetIsObjectValid( oPC ) )
        return;
    INF_restarCiudad( oPC, "benz", nDelta );
    INF_restarCiudad( oPC, "bro", nDelta );
    INF_restarCiudad( oPC, "tob", nDelta );
}

// Nivel de infamia de un jugador que puede no estar conectado, por su clave (CDKey|nombre). Con "" la mayor.
int INF_nivelPorClave( string sClave, string sCiudad = "" );
int INF_nivelPorClave( string sClave, string sCiudad = "" ) {
    if( sCiudad != "" )
        return INF_nivel( INF_leer( sClave, sCiudad ) );
    int a = INF_leer( sClave, "benz" ), b = INF_leer( sClave, "bro" ), c = INF_leer( sClave, "tob" );
    if( b > a ) a = b;
    return INF_nivel( c > a ? c : a );
}

// Clave de un jugador con infamia buscandolo por nombre (cuerpos viejos sin la clave guardada). "" si no hay.
string INF_clavePorNombre( string sNombre );
string INF_clavePorNombre( string sNombre ) {
    if( sNombre == "" )
        return "";
    INF_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT clave FROM infamia WHERE clave LIKE @n OR clave LIKE @m LIMIT 1;" );
    SqlBindString( q, "@n", "%|" + sNombre );
    SqlBindString( q, "@m", "%|" + sNombre + "|#%" );
    if( !SqlStep( q ) )
        return "";
    string s = SqlGetString( q, 0 );
    int n = FindSubString( s, "|#" );
    return n >= 0 ? GetStringLeft( s, n ) : s;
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

// Baja un nivel de infamia en la ciudad donde cumplio la condena: resta el ancho del nivel actual.
void INF_bajarNivel( object oPC, string sCiudad );
void INF_bajarNivel( object oPC, string sCiudad ) {
    int nAntes = INF_get( oPC, sCiudad );
    int n = INF_nivel( nAntes );
    if( n <= 1 )
        return;
    INF_set( oPC, sCiudad, nAntes - ( INF_umbral( n ) - INF_umbral( n - 1 ) ) );
    SendMessageToPC( oPC, "Tu infamia en " + INF_nombreCiudad( sCiudad ) + " baja a nivel " + IntToString( INF_nivel( INF_get( oPC, sCiudad ) ) ) + "." );
}
