// (12/2026) Modo de prueba para el responsable del modulo, sin claves escritas en el repo.
// - Un DM escribe /prueba: su clave de CD queda habilitada (base de campana rdo_prueba). Otra vez /prueba como DM: la deshabilita.
//   Sin DM, desde el servidor: la clave en la tabla "habilitados" de la misma base (ver el skill, rdo_prueba).
// - Despues, con cualquiera de sus personajes, /prueba prende o apaga el modo. Se apaga al desconectarse.
// Lo usan: rdo_huella_inc (siempre encuentra, reconoce todo, sin esperas, ve su propio rastro y las dificultades) y rdo_clima_inc (/clima).
const string PRB_BASE = "rdo_prueba";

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

// Comando /prueba. TRUE si el mensaje era para esto.
int PRB_chat( object pc, string sMensaje );
int PRB_chat( object pc, string sMensaje ) {
    if( GetStringLowerCase( sMensaje ) != "/prueba" )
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
    SendMessageToPC( pc, bPrender ? "Modo de prueba encendido: /huellas siempre acierta y puedes usar /clima." : "Modo de prueba apagado." );
    return TRUE;
}
