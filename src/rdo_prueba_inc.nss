// (12/2026) Modo de prueba para el responsable del modulo, sin claves escritas en el repo.
// - Un DM escribe /prueba: su clave de CD queda habilitada (base de campana rdo_prueba). Otra vez /prueba como DM: la deshabilita.
//   Sin DM, desde el servidor: la clave en la tabla "habilitados" de la misma base (ver el skill, rdo_prueba).
// - Despues, con cualquiera de sus personajes, /prueba prende o apaga el modo. Se apaga al desconectarse.
// Lo usan: rdo_huella_inc (siempre encuentra, reconoce todo, sin esperas, muestra las dificultades) y rdo_clima_inc (/clima).
// - Con el modo encendido, /quest <tipo> [sub] fuerza una mision (tablas qst_debug y qst_debug_forzar, ver qst_inc); /quest a secas la apaga,
//   y tambien se apaga al apagar el modo de prueba o al volver a entrar.
const string PRB_BASE = "rdo_prueba";
const string PRB_BASE_QST = "rdo_misiones"; // QST_DB de qst_inc
const string PRB_QUEST_AYUDA = "/quest <tipo> [sub]: 1 jefe (sub 1 solo, 2 grupo), 2 cacería, 3 escolta (sub 1, 2 o 3), 4 carta, 5 niño (sub 1 niño, 2 demonio), " +
    "6 mercader ambulante (sub 1 normal, 2 carreta rota), 7 mercenarios, 8 mercenario (sub 1 herido, 2 reencuentro, 3 reencuentro muerto, 4 su grupo de mercenarios, 5 emboscada de bandidos), 9 abre los encargos del tablón, 10 comerciante dudoso (sub 1 verdad, 2 engaño), 11 perro perdido (sub 1 solo, 2 tesoro, 3 bandidos, 4 monstruo), 12 mapa del tesoro (te da uno; sub 1 sin bandidos, 2 al cerrar, 3 al cavar, 4 ya cavado, 5 vacío, 6 rumor en taberna), 13 ritual de sectarios (sub 1 falla, 2 sale demonio, 3 sale portal, 4 te da el amuleto). /quest a secas lo apaga.";

int PRB_habilitado( object pc );
int PRB_habilitado( object pc ) {
    string sClave = GetPCPublicCDKey( pc );
    if( GetCampaignInt( PRB_BASE, "ok_" + sClave ) )
        return TRUE;
    // claves cargadas a mano con sqlite3
    SqlStep( SqlPrepareQueryCampaign( PRB_BASE, "CREATE TABLE IF NOT EXISTS habilitados(cdkey TEXT PRIMARY KEY)" ) );
    sqlquery q = SqlPrepareQueryCampaign( PRB_BASE, "SELECT 1 FROM habilitados WHERE cdkey = @c" );
    SqlBindString( q, "@c", sClave );
    return SqlStep( q );
}

int PRB_activo( object pc );
int PRB_activo( object pc ) {
    // la marca vale solo para esta conexion: al volver a entrar, el modulo la borra (mod_onenter)
    return GetLocalInt( pc, "PRBactivo" ) && PRB_habilitado( pc );
}

void PRB_questSql( object pc, string sSql, int nTipo, int nSub );
void PRB_questSql( object pc, string sSql, int nTipo, int nSub ) {
    sqlquery q = SqlPrepareQueryCampaign( PRB_BASE_QST, sSql );
    SqlBindString( q, "@k", GetPCPublicCDKey( pc ) );
    if( nTipo >= 0 ) {
        SqlBindInt( q, "@t", nTipo );
        SqlBindInt( q, "@s", nSub );
    }
    SqlStep( q );
}

// qst_inc guarda 30 s lo que leyo: que lo vuelva a leer ya
void PRB_questReleer( object pc );
void PRB_questReleer( object pc ) {
    DeleteLocalInt( pc, "QSTdbgHasta" );
    DeleteLocalInt( pc, "QSTdbgFHasta" );
    DeleteLocalInt( pc, "QSTdbgTipo" );
    DeleteLocalInt( pc, "QSTdbgSub" );
}

void PRB_questTablas();
void PRB_questTablas() {
    SqlStep( SqlPrepareQueryCampaign( PRB_BASE_QST, "CREATE TABLE IF NOT EXISTS qst_debug(cdkey TEXT PRIMARY KEY);" ) );
    SqlStep( SqlPrepareQueryCampaign( PRB_BASE_QST, "CREATE TABLE IF NOT EXISTS qst_debug_forzar(cdkey TEXT PRIMARY KEY, tipo INTEGER NOT NULL DEFAULT 0, sub INTEGER NOT NULL DEFAULT 0);" ) );
}

// Apaga lo que prendio /quest (lo cargado a mano con sqlite3 no se toca si nunca se uso el comando). TRUE si habia algo prendido.
int PRB_questApagar( object pc );
int PRB_questApagar( object pc ) {
    string sVar = "quest_" + GetPCPublicCDKey( pc );
    if( !GetCampaignInt( PRB_BASE, sVar ) )
        return FALSE;
    PRB_questTablas();
    PRB_questSql( pc, "DELETE FROM qst_debug WHERE cdkey = @k;", -1, 0 );
    PRB_questSql( pc, "DELETE FROM qst_debug_forzar WHERE cdkey = @k;", -1, 0 );
    SetCampaignInt( PRB_BASE, sVar, FALSE );
    PRB_questReleer( pc );
    return TRUE;
}

// "/quest" o "/quest <tipo> [sub]"
void PRB_quest( object pc, string sArg );
void PRB_quest( object pc, string sArg ) {
    if( sArg == "" ) {
        if( PRB_questApagar( pc ) )
            SendMessageToPC( pc, "Quest de prueba apagada." );
        else
            SendMessageToPC( pc, PRB_QUEST_AYUDA );
        return;
    }
    if( !PRB_activo( pc ) ) {
        SendMessageToPC( pc, "Primero enciende el modo de prueba con /prueba." );
        return;
    }
    int nEsp = FindSubString( sArg, " " );
    int nTipo = StringToInt( sArg );
    int nSub = nEsp < 0 ? 0 : StringToInt( GetStringRight( sArg, GetStringLength( sArg ) - nEsp - 1 ) );
    if( nTipo < 1 || nTipo > 13 || nSub < 0 || nSub > ( nTipo == 8 ? 5 : ( nTipo == 11 || nTipo == 13 ? 4 : ( nTipo == 12 ? 6 : 3 ) ) ) ) { // 8: todo lo del mercenario
        SendMessageToPC( pc, PRB_QUEST_AYUDA );
        return;
    }
    if( nTipo == 9 ) { // (12/2026) encargos del tablon (qst_enc_inc)
        ExecuteScript( "qst_enc_abrir", pc );
        return;
    }
    PRB_questTablas();
    PRB_questSql( pc, "INSERT OR IGNORE INTO qst_debug(cdkey) VALUES(@k);", -1, 0 );
    PRB_questSql( pc, "INSERT OR REPLACE INTO qst_debug_forzar(cdkey, tipo, sub) VALUES(@k, @t, @s);", nTipo, nSub );
    SetCampaignInt( PRB_BASE, "quest_" + GetPCPublicCDKey( pc ), TRUE );
    PRB_questReleer( pc );
    SendMessageToPC( pc, "Quest de prueba: tipo " + IntToString( nTipo ) + ", sub " + IntToString( nSub ) + "." );
}

// (1/2027) /plot: invulnerable para probar. La marca de plot queda en el .bic: apagarla al salir del modo y al entrar.
void PRB_plotApagar( object pc );
void PRB_plotApagar( object pc ) {
    if( !GetLocalInt( pc, "PRBplot" ) )
        return;
    DeleteLocalInt( pc, "PRBplot" );
    SetPlotFlag( pc, FALSE );
    SendMessageToPC( pc, "Modo plot apagado." );
}

// Comandos /prueba, /plot, /quest, /mercaderes y /rehacer. TRUE si el mensaje era para esto.
int PRB_chat( object pc, string sMensaje );
int PRB_chat( object pc, string sMensaje ) {
    string s = GetStringLowerCase( sMensaje );
    while( GetStringRight( s, 1 ) == " " )
        s = GetStringLeft( s, GetStringLength( s ) - 1 );
    if( s == "/quest" || GetStringLeft( s, 7 ) == "/quest " ) {
        if( GetIsDM( pc ) || !PRB_habilitado( pc ) )
            return FALSE;
        PRB_quest( pc, s == "/quest" ? "" : GetStringRight( s, GetStringLength( s ) - 7 ) );
        return TRUE;
    }
    if( s == "/tablon" || GetStringLeft( s, 8 ) == "/tablon " ) { // (12/2026) evento de tablon a pedido (tab_debug)
        if( GetIsDM( pc ) || !PRB_habilitado( pc ) )
            return FALSE;
        if( !PRB_activo( pc ) )
            SendMessageToPC( pc, "Primero enciende el modo de prueba con /prueba." );
        else {
            SetLocalString( pc, "TABdbg", s == "/tablon" ? "" : GetStringRight( s, GetStringLength( s ) - 8 ) );
            ExecuteScript( "tab_debug", pc );
        }
        return TRUE;
    }
    if( s == "/mercaderes" ) { // (12/2026) interruptor de los encargos del tablon
        if( GetIsDM( pc ) || !PRB_habilitado( pc ) )
            return FALSE;
        if( !PRB_activo( pc ) )
            SendMessageToPC( pc, "Enciende primero el modo de prueba (/prueba)." );
        else
            ExecuteScript( "qst_enc_switch", pc );
        return TRUE;
    }
    if( s == "/rehacer" ) {
        if( GetIsDM( pc ) || !PRB_habilitado( pc ) )
            return FALSE;
        if( PRB_activo( pc ) )
            ExecuteScript( "rdo_reh_lista", pc ); // rdo_rehpide_inc
        else
            SendMessageToPC( pc, "Primero enciende el modo de prueba con /prueba." );
        return TRUE;
    }
    if( s == "/plot" ) {
        if( GetIsDM( pc ) || !PRB_habilitado( pc ) )
            return FALSE;
        if( !PRB_activo( pc ) )
            SendMessageToPC( pc, "Primero enciende el modo de prueba con /prueba." );
        else if( GetLocalInt( pc, "PRBplot" ) )
            PRB_plotApagar( pc );
        else {
            SetLocalInt( pc, "PRBplot", TRUE );
            SetPlotFlag( pc, TRUE );
            SendMessageToPC( pc, "Modo plot encendido. /plot otra vez para apagarlo." );
        }
        return TRUE;
    }
    if( s != "/prueba" )
        return FALSE;
    if( GetIsDM( pc ) ) {
        int bNuevo = !PRB_habilitado( pc );
        SetCampaignInt( PRB_BASE, "ok_" + GetPCPublicCDKey( pc ), bNuevo );
        SendMessageToPC( pc, bNuevo ? "Modo de prueba habilitado para tus personajes. Entra con uno y escribe /prueba." : "Modo de prueba deshabilitado para tus personajes." );
        return TRUE;
    }
    if( !PRB_habilitado( pc ) )
        return FALSE;
    ExecuteScript( "rdo_prueba_info", pc );
    int bPrender = !GetLocalInt( pc, "PRBactivo" );
    SetLocalInt( pc, "PRBactivo", bPrender );
    if( !bPrender )
        PRB_plotApagar( pc );
    if( !bPrender && PRB_questApagar( pc ) )
        SendMessageToPC( pc, "Quest de prueba apagada." );
    SendMessageToPC( pc, bPrender ? "Modo de prueba encendido: /huellas siempre acierta y puedes usar /plot, /clima, /quest, /tablon y /rehacer." : "Modo de prueba apagado." );
    return TRUE;
}
