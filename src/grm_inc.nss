/************************ Gremios de jugadores ********************************
Autor: Claude para Reinos del Ocaso (12/2026).

FUNDAR: en el Registrador de gremios (junto al banco de Benzor, Brosna y Tobaro; lo crea grm_load) se pide nombre y
tratamiento ("como quieren que los llamen") y cuesta GRM_COSTO.
REGISTRADOR (ventana "grm_npc"): único acceso al banco (oro) del gremio. Cualquier miembro deposita; retirar pide el
permiso de bóveda. Oro y objetos cuentan en la balanza de intercambio (CIB): depositar la baja y retirar la sube.
COFRE DEL GREMIO (grm_cofre_inc): los objetos, en un inventario como el del cofre del banco. Desde acá se abandona el gremio y se reclama el mando si el líder
lleva más de GRM_DIAS_LIDER días sin entrar (lo puede reclamar el activo de rango más alto y más antiguo).
/GUILD (ventana "grm_panel"): para quien tenga algún permiso. Invitar (cursor -> el otro recibe "grm_invita" y acepta o
rechaza), subir o bajar de rango, echar; el líder además edita hasta GRM_RANGOS rangos, sus permisos y el tratamiento.
Rango 1 = líder (todos los permisos); número más alto = rango más bajo. Se promueve como máximo hasta el rango propio.
FAMA del gremio = suma de la fama que cada miembro gana DESDE QUE ENTRA menos la infamia que suma desde entonces (se actualiza al entrar y al abrir las ventanas).
Datos: base de campaña "rdo_gremio". Identidad del PJ: GetObjectUUID.
Scripts: grm_load (carga), grm_enter (al entrar), grm_conv (diálogo del NPC), grm_cmd (/guild), grm_tgt (cursor),
grm_cofre / grm_cofre_dist / grm_cofre_cie (cofre);
las ventanas se atienden desde qst_nui.
*********************************************************************************/

#include "nw_inc_nui"
#include "qst_inc"
#include "rdo_nom_inc"
#include "rdo_nwnx_inc"
#include "CIB_oro"
#include "kpb_trib_inc"

const string GRM_DB          = "rdo_gremio";
const int    GRM_COSTO       = 50000;
const int    GRM_RANGOS      = 5;
const int    GRM_DIAS_LIDER  = 30;
const int    GRM_MAX_OBJ     = 100;
const int    GRM_FAMA_TRATO  = 3;     // nivel de fama del gremio desde el que lo llaman por el tratamiento
const int    GRM_P_BOVEDA    = 1;     // retirar objetos y oro
const int    GRM_P_EJERCITO  = 2;     // disponer del ejército (todavía sin uso)
const int    GRM_P_INVITAR   = 4;
const int    GRM_P_PROMOVER  = 8;
const int    GRM_P_EXPULSAR  = 16;
const int    GRM_P_VENTANA   = 32;    // abrir la ventana de /guild
const int    GRM_P_TODOS     = 63;

sqlquery GRM_q( string sSql );
sqlquery GRM_q( string sSql ) {
    return SqlPrepareQueryCampaign( GRM_DB, sSql );
}

// Ejecuta una consulta con hasta dos enteros (@a, @b) y un texto (@s).
void GRM_exec( string sSql, int a = 0, int b = 0, string s = "" );
void GRM_exec( string sSql, int a = 0, int b = 0, string s = "" ) {
    sqlquery q = GRM_q( sSql );
    if( FindSubString( sSql, "@a" ) >= 0 ) SqlBindInt( q, "@a", a );
    if( FindSubString( sSql, "@b" ) >= 0 ) SqlBindInt( q, "@b", b );
    if( FindSubString( sSql, "@s" ) >= 0 ) SqlBindString( q, "@s", s );
    SqlStep( q );
}

// Primer entero de una consulta con los mismos parámetros que GRM_exec (0 si no hay filas).
int GRM_num( string sSql, int a = 0, int b = 0, string s = "" );
int GRM_num( string sSql, int a = 0, int b = 0, string s = "" ) {
    sqlquery q = GRM_q( sSql );
    if( FindSubString( sSql, "@a" ) >= 0 ) SqlBindInt( q, "@a", a );
    if( FindSubString( sSql, "@b" ) >= 0 ) SqlBindInt( q, "@b", b );
    if( FindSubString( sSql, "@s" ) >= 0 ) SqlBindString( q, "@s", s );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

string GRM_txt( string sSql, int a = 0, int b = 0, string s = "" );
string GRM_txt( string sSql, int a = 0, int b = 0, string s = "" ) {
    sqlquery q = GRM_q( sSql );
    if( FindSubString( sSql, "@a" ) >= 0 ) SqlBindInt( q, "@a", a );
    if( FindSubString( sSql, "@b" ) >= 0 ) SqlBindInt( q, "@b", b );
    if( FindSubString( sSql, "@s" ) >= 0 ) SqlBindString( q, "@s", s );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : "";
}

void GRM_tablas();
void GRM_tablas() {
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm(id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL UNIQUE COLLATE NOCASE, titulo TEXT, fondos INTEGER NOT NULL DEFAULT 0, creado INTEGER);" );
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_miembro(pj TEXT PRIMARY KEY, grm INTEGER NOT NULL, nombre TEXT, rango INTEGER NOT NULL, ingreso INTEGER, ultima INTEGER, fama INTEGER DEFAULT 0, infamia INTEGER DEFAULT 0, balanza INTEGER DEFAULT 0, fama0 INTEGER, infamia0 INTEGER);" );
    // (12/2026) bases anteriores: fama e infamia que el miembro ya traia al entrar (se completan en GRM_refrescar)
    if( !GRM_num( "SELECT COUNT(*) FROM pragma_table_info('grm_miembro') WHERE name = 'fama0';" ) ) {
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN fama0 INTEGER;" );
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN infamia0 INTEGER;" );
    }
    // (12/2026) cuanto dejo y saco cada uno: oro de la cuenta y valor de objetos de la boveda
    if( !GRM_num( "SELECT COUNT(*) FROM pragma_table_info('grm_miembro') WHERE name = 'oro_dep';" ) ) {
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN oro_dep INTEGER NOT NULL DEFAULT 0;" );
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN oro_ret INTEGER NOT NULL DEFAULT 0;" );
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN obj_dep INTEGER NOT NULL DEFAULT 0;" );
        GRM_exec( "ALTER TABLE grm_miembro ADD COLUMN obj_ret INTEGER NOT NULL DEFAULT 0;" );
    }
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_rango(grm INTEGER, rango INTEGER, nombre TEXT, permisos INTEGER, PRIMARY KEY(grm, rango));" );
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_objeto(id INTEGER PRIMARY KEY AUTOINCREMENT, grm INTEGER NOT NULL, pj TEXT, quien TEXT, nombre TEXT, valor INTEGER, obj BLOB);" );
}

int GRM_de( object oPJ );
int GRM_de( object oPJ ) {
    return GRM_num( "SELECT grm FROM grm_miembro WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
}

// Cambia @v por @n en una consulta.
void GRM_mudar( string sDb, string sSql, string sViejo, string sNuevo );
void GRM_mudar( string sDb, string sSql, string sViejo, string sNuevo ) {
    sqlquery q = SqlPrepareQueryCampaign( sDb, sSql );
    SqlBindString( q, "@v", sViejo );
    SqlBindString( q, "@n", sNuevo );
    SqlStep( q );
}

// (12/2026) Un personaje rehecho (rdo_rehacer_inc) tiene otro UUID: le pasa su gremio y sus apodos. Se hace una sola vez.
// A los rehechos antes de guardar el UUID viejo se los reconoce por nombre: el registro de rehacer ya prueba cuenta + nombre.
void GRM_vincularRehecho( object oPJ );
void GRM_vincularRehecho( object oPJ ) {
    if( !GetCampaignInt( "rdo_rehacer", "estado", oPJ ) || GetCampaignInt( "rdo_rehacer", "vinculado", oPJ ) )
        return;
    SetCampaignInt( "rdo_rehacer", "vinculado", 1, oPJ );
    string sNuevo = GetObjectUUID( oPJ );
    string sViejo = GetCampaignString( "rdo_rehacer", "uuid", oPJ );
    if( sViejo == "" && GRM_num( "SELECT COUNT(*) FROM grm_miembro WHERE nombre = @s;", 0, 0, GetName( oPJ ) ) == 1 )
        sViejo = GRM_txt( "SELECT pj FROM grm_miembro WHERE nombre = @s;", 0, 0, GetName( oPJ ) );
    if( sViejo == "" || sViejo == sNuevo )
        return;
    RDO_nomTablas();
    GRM_mudar( RDO_NOM_DB, "UPDATE OR IGNORE nom_nombre SET obs = @n WHERE obs = @v;", sViejo, sNuevo );
    GRM_mudar( RDO_NOM_DB, "UPDATE OR IGNORE nom_nombre SET obj = @n WHERE obj = @v;", sViejo, sNuevo );
    if( GRM_num( "SELECT COUNT(*) FROM grm_miembro WHERE pj = @s;", 0, 0, sNuevo ) ||
        !GRM_num( "SELECT COUNT(*) FROM grm_miembro WHERE pj = @s;", 0, 0, sViejo ) )
        return;
    GRM_mudar( GRM_DB, "UPDATE grm_miembro SET pj = @n WHERE pj = @v;", sViejo, sNuevo );
    GRM_mudar( GRM_DB, "UPDATE grm_objeto SET pj = @n WHERE pj = @v;", sViejo, sNuevo );
    WriteTimestampedLogEntry( "GRM: gremio recuperado para " + GetPCPlayerName( oPJ ) + " / " + GetName( oPJ ) );
    SendMessageToPC( oPJ, "Recuperaste tu lugar en el gremio." );
}

int GRM_rango( object oPJ );
int GRM_rango( object oPJ ) {
    return GRM_num( "SELECT rango FROM grm_miembro WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
}

int GRM_permisos( object oPJ );
int GRM_permisos( object oPJ ) {
    int nRango = GRM_rango( oPJ );
    if( nRango == 1 )
        return GRM_P_TODOS;
    return GRM_num( "SELECT permisos FROM grm_rango WHERE grm = @a AND rango = @b;", GRM_de( oPJ ), nRango );
}

// Rango más bajo (número más alto) del gremio.
int GRM_ultimoRango( int nGrm );
int GRM_ultimoRango( int nGrm ) {
    return GRM_num( "SELECT MAX(rango) FROM grm_rango WHERE grm = @a;", nGrm );
}

// Guarda nombre, última conexión, fama e infamia del miembro.
void GRM_refrescar( object oPJ );
void GRM_refrescar( object oPJ ) {
    if( !GRM_de( oPJ ) )
        return;
    sqlquery q = GRM_q( "UPDATE grm_miembro SET nombre = @n, ultima = CAST(strftime('%s','now') AS INTEGER), fama = @f, infamia = @i, fama0 = MIN(COALESCE(fama0, @f), @f), infamia0 = MIN(COALESCE(infamia0, @i), @i) WHERE pj = @p;" );
    SqlBindString( q, "@n", GetName( oPJ ) );
    SqlBindInt( q, "@f", QST_getFama( oPJ ) );
    SqlBindInt( q, "@i", INF_get( oPJ ) );
    SqlBindString( q, "@p", GetObjectUUID( oPJ ) );
    SqlStep( q );
}

void GRM_refrescarTodos( int nGrm );
void GRM_refrescarTodos( int nGrm ) {
    object oPJ = GetFirstPC();
    while( GetIsObjectValid( oPJ ) ) {
        if( !GetIsDM( oPJ ) && GRM_de( oPJ ) == nGrm )
            GRM_refrescar( oPJ );
        oPJ = GetNextPC();
    }
}

int GRM_fama( int nGrm );
int GRM_fama( int nGrm ) {
    return GRM_num( "SELECT COALESCE(SUM((fama - fama0) - (infamia - infamia0)), 0) FROM grm_miembro WHERE grm = @a;", nGrm );
}

string GRM_textoFama( int nGrm );
string GRM_textoFama( int nGrm ) {
    int n = GRM_fama( nGrm );
    if( n >= 0 )
        return "Fama del gremio: " + IntToString( n ) + " (nivel " + IntToString( QST_nivelFama( n ) ) + ")";
    return "Infamia del gremio: " + IntToString( -n ) + " (nivel " + IntToString( QST_nivelFama( -n ) ) + ")";
}

// Nombre con el que oObs ve al miembro sPj: el que le puso con /nombre. Por dentro siempre se usa el UUID.
string GRM_nombre( string sPj, object oObs );
string GRM_nombre( string sPj, object oObs ) {
    if( sPj == GetObjectUUID( oObs ) )
        return GetName( oObs );
    if( !RDO_nomActivo() ) { // sin NWNX Rename todos se ven con su nombre real
        object oPJ = GetObjectByUUID( sPj );
        return GetIsObjectValid( oPJ ) ? GetName( oPJ ) : GRM_txt( "SELECT nombre FROM grm_miembro WHERE pj = @s;", 0, 0, sPj );
    }
    RDO_nomTablas();
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT nombre FROM nom_nombre WHERE obs = @o AND obj = @t AND disfraz = '';" );
    SqlBindString( q, "@o", RDO_nomId( oObs ) );
    SqlBindString( q, "@t", sPj );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : RDO_NOM_DESCONOCIDO;
}

// Aviso al gremio sobre un miembro: cada uno lo lee con el nombre que le tiene puesto.
void GRM_avisarDe( int nGrm, string sPj, string sDespues );
void GRM_avisarDe( int nGrm, string sPj, string sDespues ) {
    object oPJ = GetFirstPC();
    while( GetIsObjectValid( oPJ ) ) {
        if( !GetIsDM( oPJ ) && GRM_de( oPJ ) == nGrm )
            SendMessageToPC( oPJ, "[Gremio] " + GRM_nombre( sPj, oPJ ) + sDespues );
        oPJ = GetNextPC();
    }
}

void GRM_avisar( int nGrm, string sMsg );
void GRM_avisar( int nGrm, string sMsg ) {
    object oPJ = GetFirstPC();
    while( GetIsObjectValid( oPJ ) ) {
        if( !GetIsDM( oPJ ) && GRM_de( oPJ ) == nGrm )
            SendMessageToPC( oPJ, "[Gremio] " + sMsg );
        oPJ = GetNextPC();
    }
}

// Cobra oro de inmediato. FALSE si no le alcanza o hay un cobro pendiente.
int GRM_cobrar( object oPJ, int nOro );
int GRM_cobrar( object oPJ, int nOro ) {
    if( nOro <= 0 || GetGold( oPJ ) < nOro || GetLocalInt( oPJ, "GRMpago" ) )
        return FALSE;
    if( RDO_nwnxCreature() )
        NWNX_Creature_SetGold( oPJ, GetGold( oPJ ) - nOro );
    else {
        SetLocalInt( oPJ, "GRMpago", TRUE );
        AssignCommand( oPJ, TakeGoldFromCreature( nOro, oPJ, TRUE ) );
        DelayCommand( 1.0, DeleteLocalInt( oPJ, "GRMpago" ) );
    }
    CIB_Oro_ajustarTrueque( oPJ, -nOro );
    return TRUE;
}

// El PJ sigue junto al Registrador con el que abrió la ventana.
int GRM_cerca( object oPJ );
int GRM_cerca( object oPJ ) {
    object oNpc = GetLocalObject( oPJ, "GRMnpc" );
    return GetIsObjectValid( oNpc ) && GetArea( oNpc ) == GetArea( oPJ ) && GetDistanceBetween( oNpc, oPJ ) <= 8.0;
}

// Alta de un miembro.
void GRM_ingresar( object oPJ, int nGrm, int nRango );
void GRM_ingresar( object oPJ, int nGrm, int nRango ) {
    sqlquery q = GRM_q( "INSERT OR REPLACE INTO grm_miembro(pj, grm, nombre, rango, ingreso, ultima) VALUES(@p, @g, @n, @r, CAST(strftime('%s','now') AS INTEGER), CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@p", GetObjectUUID( oPJ ) );
    SqlBindInt( q, "@g", nGrm );
    SqlBindString( q, "@n", GetName( oPJ ) );
    SqlBindInt( q, "@r", nRango );
    SqlStep( q );
    GRM_refrescar( oPJ );
}

// El líder lleva demasiado sin entrar y oPJ es el primero de los activos en la línea de mando.
int GRM_puedeReclamar( object oPJ );
int GRM_puedeReclamar( object oPJ ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || GRM_rango( oPJ ) == 1 )
        return FALSE;
    string sLim = "CAST(strftime('%s','now') AS INTEGER) - " + IntToString( GRM_DIAS_LIDER * 86400 );
    if( GRM_num( "SELECT COUNT(*) FROM grm_miembro WHERE grm = @a AND rango = 1 AND ultima >= " + sLim + ";", nGrm ) )
        return FALSE;
    return GRM_txt( "SELECT pj FROM grm_miembro WHERE grm = @a AND rango > 1 AND ultima >= " + sLim + " ORDER BY rango, ingreso LIMIT 1;", nGrm ) == GetObjectUUID( oPJ );
}

// ---------------------------------------------------------------------------- piezas de las ventanas

json GRM_agregar( json jCol, json jElem );
json GRM_agregar( json jCol, json jElem ) {
    return JsonArrayInsert( jCol, jElem );
}

json GRM_label( string s, float fAncho = 0.0 );
json GRM_label( string s, float fAncho = 0.0 ) {
    json j = NuiHeight( NuiLabel( JsonString( s ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 28.0 );
    return fAncho > 0.0 ? NuiWidth( j, fAncho ) : j;
}

json GRM_boton( string s, string sId, float fAncho, int bActivo = TRUE );
json GRM_boton( string s, string sId, float fAncho, int bActivo = TRUE ) {
    json j = NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( s ) ), sId ), fAncho ), 30.0 );
    return bActivo ? j : NuiEnabled( j, JsonBool( FALSE ) );
}

json GRM_campo( string sBind, string sAyuda, int nMax, float fAncho );
json GRM_campo( string sBind, string sAyuda, int nMax, float fAncho ) {
    return NuiHeight( NuiWidth( NuiTextEdit( JsonString( sAyuda ), NuiBind( sBind ), nMax, FALSE ), fAncho ), 30.0 );
}

json GRM_fila( json a, json b );
json GRM_fila( json a, json b ) {
    return NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), a ), b ) );
}

int GRM_abrir( object oPJ, string sId, string sTitulo, json jCol, float fAncho, float fAlto );
int GRM_abrir( object oPJ, string sId, string sTitulo, json jCol, float fAncho, float fAlto ) {
    int nViejo = NuiFindWindow( oPJ, sId );
    if( nViejo != 0 )
        NuiDestroy( oPJ, nViejo );
    json jRaiz = NuiGroup( NuiCol( jCol ), FALSE, NUI_SCROLLBARS_Y );
    json jVentana = NuiWindow( jRaiz, JsonString( sTitulo ), NuiRect( -1.0, -1.0, fAncho, fAlto ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    return NuiCreate( oPJ, jVentana, sId );
}

// ---------------------------------------------------------------------------- Registrador

void GRM_ventanaNpc( object oPJ );
void GRM_ventanaNpc( object oPJ ) {
    int nGrm = GRM_de( oPJ );
    json jCol = JsonArray();
    DeleteLocalString( oPJ, "GRMconf" );
    if( !nGrm ) {
        jCol = GRM_agregar( jCol, GRM_label( "Fundar un gremio cuesta " + IntToString( GRM_COSTO ) + " po." ) );
        jCol = GRM_agregar( jCol, GRM_label( "Nombre del gremio" ) );
        jCol = GRM_agregar( jCol, GRM_campo( "grm_nombre", "Nombre", 30, 360.0 ) );
        jCol = GRM_agregar( jCol, GRM_label( "¿Cómo quieren que los llamen cuando tengan fama?" ) );
        jCol = GRM_agregar( jCol, GRM_campo( "grm_titulo", "Por ejemplo: Un caballero del Alba", 30, 360.0 ) );
        jCol = GRM_agregar( jCol, GRM_label( "Ejemplo de lo que les dirán:" ) );
        jCol = GRM_agregar( jCol, GRM_label( "\"Un caballero del Alba. Es un honor.\"" ) );
        jCol = GRM_agregar( jCol, GRM_fila( GRM_boton( "Aceptar", "grm_fundar", 140.0 ), GRM_boton( "Cancelar", "grm_cancelar", 140.0 ) ) );
        int nTok = GRM_abrir( oPJ, "grm_npc", "Registro de gremios", jCol, 420.0, 370.0 );
        NuiSetBind( oPJ, nTok, "grm_nombre", JsonString( "" ) );
        NuiSetBind( oPJ, nTok, "grm_titulo", JsonString( "" ) );
        return;
    }

    GRM_refrescarTodos( nGrm );
    int nPerm = GRM_permisos( oPJ );
    int bRetira = ( nPerm & GRM_P_BOVEDA ) != 0;
    string sRango = GRM_txt( "SELECT nombre FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, GRM_rango( oPJ ) );
    jCol = GRM_agregar( jCol, GRM_label( GRM_txt( "SELECT nombre FROM grm WHERE id = @a;", nGrm ) + " - " + sRango ) );
    jCol = GRM_agregar( jCol, GRM_label( GRM_textoFama( nGrm ) ) );

    jCol = GRM_agregar( jCol, GRM_label( "BANCO: " + IntToString( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) ) + " po   (tu aporte neto: " +
        IntToString( -GRM_num( "SELECT balanza FROM grm_miembro WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) ) ) + ")" ) );
    json jFila = JsonArray();
    jFila = JsonArrayInsert( jFila, GRM_campo( "grm_oro", "Cantidad", 9, 130.0 ) );
    jFila = JsonArrayInsert( jFila, GRM_boton( "Depositar", "grm_dep", 110.0 ) );
    jFila = JsonArrayInsert( jFila, GRM_boton( "Retirar", "grm_ret", 110.0, bRetira ) );
    jCol = GRM_agregar( jCol, NuiRow( jFila ) );
    jCol = GRM_agregar( jCol, NuiHeight( NuiLabel( NuiBind( "grm_aviso" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 26.0 ) );
    jCol = GRM_agregar( jCol, NuiEnabled( GRM_boton( "Confirmar depósito", "grm_conf", 220.0 ), NuiBind( "grm_confirmar" ) ) );

    jCol = GRM_agregar( jCol, GRM_label( "Los objetos se guardan en el Cofre del gremio, en este banco." ) );
    jCol = GRM_agregar( jCol, GRM_boton( "Abandonar el gremio", "grm_salir", 220.0 ) );
    if( GRM_puedeReclamar( oPJ ) )
        jCol = GRM_agregar( jCol, GRM_boton( "Reclamar el mando", "grm_reclamar", 220.0 ) );
    int nTok = GRM_abrir( oPJ, "grm_npc", "Gremio", jCol, 480.0, 420.0 );
    DeleteLocalInt( oPJ, "GRMdep" );
    NuiSetBind( oPJ, nTok, "grm_oro", JsonString( "" ) );
    NuiSetBind( oPJ, nTok, "grm_aviso", JsonString( "Hay tributo si la cuenta supera " + IntToString( KPB_TRIBUTO_GREMIO ) + " po." ) );
    NuiSetBind( oPJ, nTok, "grm_confirmar", JsonBool( FALSE ) );
}

void GRM_fundar( object oPJ, string sNombre, string sTitulo );
void GRM_fundar( object oPJ, string sNombre, string sTitulo ) {
    if( GRM_de( oPJ ) )
        return;
    sNombre = RDO_nomLimpiar( sNombre );
    sTitulo = RDO_nomLimpiar( sTitulo );
    if( sNombre == "" || sTitulo == "" ) {
        SendMessageToPC( oPJ, "El nombre y el tratamiento deben tener entre 2 y 30 caracteres (sin < ni >)." );
        return;
    }
    if( GRM_num( "SELECT id FROM grm WHERE nombre = @s;", 0, 0, sNombre ) ) {
        SendMessageToPC( oPJ, "Ya existe un gremio con ese nombre." );
        return;
    }
    if( !GRM_cobrar( oPJ, GRM_COSTO ) ) {
        SendMessageToPC( oPJ, "Fundar un gremio cuesta " + IntToString( GRM_COSTO ) + " po." );
        return;
    }
    sqlquery q = GRM_q( "INSERT INTO grm(nombre, titulo, creado) VALUES(@n, @t, CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@n", sNombre );
    SqlBindString( q, "@t", sTitulo );
    SqlStep( q );
    int nGrm = GRM_num( "SELECT id FROM grm WHERE nombre = @s;", 0, 0, sNombre );
    GRM_exec( "INSERT INTO grm_rango VALUES(@a, 1, 'Líder', @b);", nGrm, GRM_P_TODOS );
    GRM_exec( "INSERT INTO grm_rango VALUES(@a, 2, 'Oficial', @b);", nGrm, GRM_P_BOVEDA | GRM_P_INVITAR | GRM_P_PROMOVER | GRM_P_EXPULSAR | GRM_P_VENTANA );
    GRM_exec( "INSERT INTO grm_rango VALUES(@a, 3, 'Miembro', 0);", nGrm );
    GRM_ingresar( oPJ, nGrm, 1 );
    ExportSingleCharacter( oPJ );
    SendMessageToPC( oPJ, "Has fundado " + sNombre + " por " + IntToString( GRM_COSTO ) + " po." );
    SendMessageToPC( oPJ, "Escribe /guild en el chat para administrar tu gremio: invitar, rangos y permisos." );
    NuiDestroy( oPJ, NuiFindWindow( oPJ, "grm_npc" ) );
}

void GRM_oro( object oPJ, int nOro, int bRetirar, int bConfirmado = FALSE );
void GRM_oro( object oPJ, int nOro, int bRetirar, int bConfirmado = FALSE ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || nOro <= 0 )
        return;
    string sPj = GetObjectUUID( oPJ );
    // el oro del gremio cuenta en la balanza de intercambio (CIB): depositar la baja, retirar la sube
    struct CIB_Balance balance = CIB_getBalance( GetName( oPJ, TRUE ) );
    int nPorc;
    if( bRetirar ) {
        if( !( GRM_permisos( oPJ ) & GRM_P_BOVEDA ) || GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) < nOro ) {
            SendMessageToPC( oPJ, "No puedes retirar esa cantidad." );
            return;
        }
        if( !CIB_examinarPosibilidadAdquirir( balance, nOro ) ) {
            SendMessageToPC( oPJ, "Tu balanza de intercambio está muy elevada para retirar esa cantidad." );
            return;
        }
        GRM_exec( "UPDATE grm SET fondos = fondos - @b WHERE id = @a;", nGrm, nOro );
        GiveGoldToCreature( oPJ, nOro );
        CIB_Oro_ajustarTrueque( oPJ, nOro );
        nPorc = CIB_getBalancePorcentual( CIB_registrarAdquisicion( balance, nOro ), balance );
        GRM_exec( "UPDATE grm_miembro SET balanza = balanza + @a, oro_ret = oro_ret + @a WHERE pj = @s;", nOro, 0, sPj );
    } else {
        // (12/2026) las cuentas de gremio pagan tributo recien a partir de un millon; si toca, se pide repetir
        int nTributo = KPB_tributoDe( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ), nOro, KPB_TRIBUTO_GREMIO );
        // si el tributo subio desde que se mostro (deposito otro miembro), se vuelve a preguntar
        if( nTributo > 0 && ( !bConfirmado || nTributo > GetLocalInt( oPJ, "GRMtrib" ) ) ) {
            int nTok = NuiFindWindow( oPJ, "grm_npc" );
            SetLocalInt( oPJ, "GRMdep", nOro );
            SetLocalInt( oPJ, "GRMtrib", nTributo );
            NuiSetBind( oPJ, nTok, "grm_aviso", JsonString( "Tributo: " + IntToString( nTributo ) + " po. Entran " + IntToString( nOro - nTributo ) + " al gremio." ) );
            NuiSetBind( oPJ, nTok, "grm_confirmar", JsonBool( TRUE ) );
            return;
        }
        DeleteLocalInt( oPJ, "GRMdep" );
        if( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) > 2000000000 - nOro || !GRM_cobrar( oPJ, nOro ) ) {
            SendMessageToPC( oPJ, "No tienes esa cantidad." );
            return;
        }
        GRM_exec( "UPDATE grm SET fondos = fondos + @b WHERE id = @a;", nGrm, nOro - nTributo );
        if( nTributo > 0 )
            SendMessageToPC( oPJ, "La ciudad retuvo " + IntToString( nTributo ) + " po de tributo." );
        nPorc = CIB_getBalancePorcentual( CIB_registrarPerdida( balance, nOro ), balance );
        GRM_exec( "UPDATE grm_miembro SET balanza = balanza - @a, oro_dep = oro_dep + @a WHERE pj = @s;", nOro - nTributo, 0, sPj );
    }
    SendMessageToPC( oPJ, "Tu balanza de intercambio quedó en " + IntToString( nPorc ) + "%." );
    ExportSingleCharacter( oPJ );
    GRM_avisarDe( nGrm, sPj, ( bRetirar ? " retiró " : " depositó " ) + IntToString( nOro ) + " po." );
    GRM_ventanaNpc( oPJ );
}

void GRM_abandonar( object oPJ );
void GRM_abandonar( object oPJ ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm )
        return;
    string sPj = GetObjectUUID( oPJ );
    int bLider = GRM_rango( oPJ ) == 1;
    string sHeredero = GRM_txt( "SELECT pj FROM grm_miembro WHERE grm = @a AND pj <> @s ORDER BY rango, ingreso LIMIT 1;", nGrm, 0, sPj );
    if( sHeredero == "" ) {
        if( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) > 0 || GRM_num( "SELECT COUNT(*) FROM grm_objeto WHERE grm = @a;", nGrm ) > 0 ) {
            SendMessageToPC( oPJ, "Eres el último miembro: vacía el banco y la bóveda antes de disolver el gremio." );
            return;
        }
        GRM_exec( "DELETE FROM grm_miembro WHERE grm = @a;", nGrm );
        GRM_exec( "DELETE FROM grm_rango WHERE grm = @a;", nGrm );
        GRM_exec( "DELETE FROM grm WHERE id = @a;", nGrm );
        SendMessageToPC( oPJ, "El gremio se ha disuelto." );
    } else {
        GRM_exec( "DELETE FROM grm_miembro WHERE pj = @s;", 0, 0, sPj );
        if( bLider )
            GRM_exec( "UPDATE grm_miembro SET rango = 1 WHERE pj = @s;", 0, 0, sHeredero );
        SendMessageToPC( oPJ, "Has abandonado el gremio." );
        GRM_avisarDe( nGrm, sPj, " abandonó el gremio." );
    }
    NuiDestroy( oPJ, NuiFindWindow( oPJ, "grm_panel" ) );
    GRM_ventanaNpc( oPJ );
}

// ---------------------------------------------------------------------------- panel /guild

void GRM_panel( object oPJ );
void GRM_panel( object oPJ ) {
    int nGrm = GRM_de( oPJ );
    int nPerm = nGrm ? GRM_permisos( oPJ ) : 0;
    if( !( nPerm & GRM_P_VENTANA ) ) {
        SendMessageToPC( oPJ, nGrm ? "No tienes permisos para administrar el gremio." : "No perteneces a ningún gremio. Se fundan en el Registro de gremios, junto a los bancos." );
        return;
    }
    GRM_refrescarTodos( nGrm );
    DeleteLocalString( oPJ, "GRMconf" );
    int nYo = GRM_rango( oPJ );
    int nUlt = GRM_ultimoRango( nGrm );
    string sPj = GetObjectUUID( oPJ );
    json jCol = JsonArray();
    jCol = GRM_agregar( jCol, GRM_label( GRM_txt( "SELECT nombre FROM grm WHERE id = @a;", nGrm ) + " - \"" + GRM_txt( "SELECT titulo FROM grm WHERE id = @a;", nGrm ) + "\"" ) );
    jCol = GRM_agregar( jCol, GRM_label( GRM_textoFama( nGrm ) ) );
    int nTab = nYo == 1 ? GetLocalInt( oPJ, "GRMtab" ) : 0;
    if( nYo == 1 )
        jCol = GRM_agregar( jCol, GRM_fila( GRM_boton( "Integrantes", "grm_tab0", 160.0, nTab != 0 ), GRM_boton( "Rangos y permisos", "grm_tab1", 200.0, nTab != 1 ) ) );
    if( nTab == 0 ) {
        jCol = GRM_agregar( jCol, GRM_boton( "Invitar (elegir con el cursor)", "grm_invitar", 260.0, ( nPerm & GRM_P_INVITAR ) != 0 ) );
        jCol = GRM_agregar( jCol, GRM_label( "INTEGRANTES" ) );
    }

    sqlquery q = GRM_q( "SELECT m.pj, m.rango, r.nombre, m.balanza, m.oro_dep, m.oro_ret, m.obj_dep, m.obj_ret FROM grm_miembro m LEFT JOIN grm_rango r ON r.grm = m.grm AND r.rango = m.rango WHERE m.grm = @g AND @t = 0 ORDER BY m.rango, m.ingreso;" );
    SqlBindInt( q, "@g", nGrm );
    SqlBindInt( q, "@t", nTab );
    int i = 0, nSin = 0;
    while( SqlStep( q ) ) {
        string sM = SqlGetString( q, 0 );
        int nR = SqlGetInt( q, 1 );
        string sNom = GRM_nombre( sM, oPJ );
        if( sNom == RDO_NOM_DESCONOCIDO )
            sNom += " " + IntToString( ++nSin );
        string sI = IntToString( i );
        SetLocalString( oPJ, "GRMm_" + sI, sM );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, GRM_label( sNom + " - " + SqlGetString( q, 2 ) + " (" + IntToString( -SqlGetInt( q, 3 ) ) + ")", 300.0 ) );
        if( sM != sPj && nR > nYo ) {
            if( nPerm & GRM_P_PROMOVER ) {
                jFila = JsonArrayInsert( jFila, GRM_boton( "Subir", "grm_sube_" + sI, 60.0, nR - 1 >= nYo && nR > 2 ) );
                jFila = JsonArrayInsert( jFila, GRM_boton( "Bajar", "grm_baja_" + sI, 60.0, nR < nUlt ) );
            }
            if( nPerm & GRM_P_EXPULSAR )
                jFila = JsonArrayInsert( jFila, GRM_boton( "Echar", "grm_echa_" + sI, 60.0 ) );
            if( nYo == 1 )
                jFila = JsonArrayInsert( jFila, GRM_boton( "Ceder mando", "grm_cede_" + sI, 110.0 ) );
        }
        jCol = GRM_agregar( jCol, NuiRow( jFila ) );
        jCol = GRM_agregar( jCol, GRM_label( "      Cuenta: dejó " + IntToString( SqlGetInt( q, 4 ) ) + ", sacó " + IntToString( SqlGetInt( q, 5 ) ) +
            "   |   Bóveda: dejó " + IntToString( SqlGetInt( q, 6 ) ) + ", sacó " + IntToString( SqlGetInt( q, 7 ) ) + " (valor en po)" ) );
        i++;
    }

    int r;
    if( nTab == 1 ) {
        jCol = GRM_agregar( jCol, GRM_label( "Hasta 5 rangos. Sin \"Ventana\" no se puede abrir /guild." ) );
        for( r = 1; r <= nUlt; r++ ) {
            string sR = IntToString( r );
            json jFila = JsonArray();
            jFila = JsonArrayInsert( jFila, GRM_campo( "grm_rn_" + sR, "Nombre del rango", 20, 180.0 ) );
            if( r > 1 ) {
                int b;
                for( b = 0; b < 6; b++ ) {
                    string sB = b == 0 ? "Bóv." : ( b == 1 ? "Ejér." : ( b == 2 ? "Inv." : ( b == 3 ? "Prom." : ( b == 4 ? "Echar" : "Ventana" ) ) ) );
                    jFila = JsonArrayInsert( jFila, NuiHeight( NuiWidth( NuiCheck( JsonString( sB ), NuiBind( "grm_p_" + sR + "_" + IntToString( b ) ) ), 72.0 ), 28.0 ) );
                }
            }
            jCol = GRM_agregar( jCol, NuiRow( jFila ) );
        }
        jCol = GRM_agregar( jCol, GRM_label( "Cómo quieren que los llamen" ) );
        jCol = GRM_agregar( jCol, GRM_campo( "grm_titulo", "Tratamiento", 30, 260.0 ) );
        json jB = JsonArray();
        jB = JsonArrayInsert( jB, GRM_boton( "Guardar", "grm_guardar", 110.0 ) );
        jB = JsonArrayInsert( jB, GRM_boton( "Agregar rango", "grm_mas", 150.0, nUlt < GRM_RANGOS ) );
        jB = JsonArrayInsert( jB, GRM_boton( "Quitar último rango", "grm_menos", 180.0, nUlt > 2 ) );
        jCol = GRM_agregar( jCol, NuiRow( jB ) );
    }

    int nTok = GRM_abrir( oPJ, "grm_panel", "Administración del gremio", jCol, 800.0, 540.0 );
    if( nTab != 1 )
        return;
    NuiSetBind( oPJ, nTok, "grm_titulo", JsonString( GRM_txt( "SELECT titulo FROM grm WHERE id = @a;", nGrm ) ) );
    for( r = 1; r <= nUlt; r++ ) {
        string sR = IntToString( r );
        NuiSetBind( oPJ, nTok, "grm_rn_" + sR, JsonString( GRM_txt( "SELECT nombre FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, r ) ) );
        int nP = GRM_num( "SELECT permisos FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, r );
        int b;
        for( b = 0; b < 6; b++ )
            NuiSetBind( oPJ, nTok, "grm_p_" + sR + "_" + IntToString( b ), JsonBool( ( nP & ( 1 << b ) ) != 0 ) );
    }
}

void GRM_guardarRangos( object oPJ, int nTok );
void GRM_guardarRangos( object oPJ, int nTok ) {
    int nGrm = GRM_de( oPJ );
    int r, nUlt = GRM_ultimoRango( nGrm );
    for( r = 1; r <= nUlt; r++ ) {
        string sR = IntToString( r );
        string sNombre = RDO_nomLimpiar( JsonGetString( NuiGetBind( oPJ, nTok, "grm_rn_" + sR ) ) );
        int nP = r == 1 ? GRM_P_TODOS : 0;
        int b;
        for( b = 0; r > 1 && b < 6; b++ )
            if( JsonGetInt( NuiGetBind( oPJ, nTok, "grm_p_" + sR + "_" + IntToString( b ) ) ) )
                nP = nP | ( 1 << b );
        GRM_exec( "UPDATE grm_rango SET permisos = @b WHERE grm = @a AND rango = " + sR + ";", nGrm, nP );
        if( sNombre != "" )
            GRM_exec( "UPDATE grm_rango SET nombre = @s WHERE grm = @a AND rango = " + sR + ";", nGrm, 0, sNombre );
    }
    string sTitulo = RDO_nomLimpiar( JsonGetString( NuiGetBind( oPJ, nTok, "grm_titulo" ) ) );
    if( sTitulo != "" )
        GRM_exec( "UPDATE grm SET titulo = @s WHERE id = @a;", nGrm, 0, sTitulo );
}

// ---------------------------------------------------------------------------- invitaciones

void GRM_invitar( object oPJ, object oOtro );
void GRM_invitar( object oPJ, object oOtro ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || !( GRM_permisos( oPJ ) & GRM_P_INVITAR ) || !GetIsObjectValid( oOtro ) )
        return;
    string sNo = "";
    if( oOtro == oPJ || !GetIsPC( oOtro ) || GetIsDM( oOtro ) )
        sNo = "Solo puedes invitar a otros jugadores.";
    else if( !GetObjectSeen( oOtro, oPJ ) )
        sNo = "No lo ves.";
    else if( GRM_de( oOtro ) )
        sNo = "Ya pertenece a un gremio.";
    if( sNo != "" ) {
        SendMessageToPC( oPJ, sNo );
        return;
    }
    SetLocalInt( oOtro, "GRMinv", nGrm );
    SetLocalObject( oOtro, "GRMinvDe", oPJ );
    string sQuien = RDO_nomNombreVisible( oPJ, oOtro );
    if( sQuien == "" )
        sQuien = "Un desconocido";
    json jCol = JsonArray();
    jCol = GRM_agregar( jCol, GRM_label( sQuien + " te invita a unirte al gremio" ) );
    jCol = GRM_agregar( jCol, GRM_label( GRM_txt( "SELECT nombre FROM grm WHERE id = @a;", nGrm ) ) );
    jCol = GRM_agregar( jCol, GRM_fila( GRM_boton( "Aceptar", "grm_aceptar", 120.0 ), GRM_boton( "Rechazar", "grm_rechazar", 120.0 ) ) );
    GRM_abrir( oOtro, "grm_invita", "Invitación", jCol, 420.0, 180.0 );
    SendMessageToPC( oPJ, "Invitación enviada." );
}

void GRM_responder( object oPJ, int bAcepta );
void GRM_responder( object oPJ, int bAcepta ) {
    int nGrm = GetLocalInt( oPJ, "GRMinv" );
    object oDe = GetLocalObject( oPJ, "GRMinvDe" );
    DeleteLocalInt( oPJ, "GRMinv" );
    DeleteLocalObject( oPJ, "GRMinvDe" );
    if( !nGrm )
        return;
    if( !bAcepta ) {
        if( GetIsObjectValid( oDe ) )
            SendMessageToPC( oDe, "Han rechazado tu invitación." );
        return;
    }
    if( GRM_de( oPJ ) || !GetIsObjectValid( oDe ) || GRM_de( oDe ) != nGrm || !( GRM_permisos( oDe ) & GRM_P_INVITAR ) ) {
        SendMessageToPC( oPJ, "La invitación ya no vale." );
        return;
    }
    GRM_ingresar( oPJ, nGrm, GRM_ultimoRango( nGrm ) );
    GRM_avisarDe( nGrm, GetObjectUUID( oPJ ), " se unió al gremio." );
    // (12/2026) quien tenga abierta la lista de integrantes la ve actualizada (no en "Rangos y permisos": se perderia lo escrito)
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( o != oPJ && GRM_de( o ) == nGrm && NuiFindWindow( o, "grm_panel" ) && ( GRM_rango( o ) != 1 || !GetLocalInt( o, "GRMtab" ) ) )
            GRM_panel( o );
        o = GetNextPC();
    }
}

// ---------------------------------------------------------------------------- eventos

// Acciones sobre un miembro desde el panel: sube, baja, echa, cede.
void GRM_sobreMiembro( object oPJ, string sAccion, string sM );
void GRM_sobreMiembro( object oPJ, string sAccion, string sM ) {
    int nGrm = GRM_de( oPJ );
    int nYo = GRM_rango( oPJ );
    int nPerm = GRM_permisos( oPJ );
    int nR = GRM_num( "SELECT rango FROM grm_miembro WHERE pj = @s AND grm = @a;", nGrm, 0, sM );
    if( !nR || nR <= nYo )
        return;
    if( sAccion == "sube" && ( nPerm & GRM_P_PROMOVER ) && nR > 2 && nR - 1 >= nYo ) {
        GRM_exec( "UPDATE grm_miembro SET rango = rango - 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisarDe( nGrm, sM, " subió de rango." );
    } else if( sAccion == "baja" && ( nPerm & GRM_P_PROMOVER ) && nR < GRM_ultimoRango( nGrm ) ) {
        GRM_exec( "UPDATE grm_miembro SET rango = rango + 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisarDe( nGrm, sM, " bajó de rango." );
    } else if( sAccion == "echa" && ( nPerm & GRM_P_EXPULSAR ) ) {
        GRM_avisarDe( nGrm, sM, " fue expulsado del gremio." );
        GRM_exec( "DELETE FROM grm_miembro WHERE pj = @s;", 0, 0, sM );
    } else if( sAccion == "cede" && nYo == 1 ) {
        GRM_exec( "UPDATE grm_miembro SET rango = 2 WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
        GRM_exec( "UPDATE grm_miembro SET rango = 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisarDe( nGrm, sM, " es el nuevo líder." );
    }
}

// Eventos NUI de las ventanas "grm_*" (los despacha qst_nui).
void GRM_onNui();
void GRM_onNui() {
    object oPJ = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    string sWin = NuiGetWindowId( oPJ, nTok );
    if( GetStringLeft( sWin, 4 ) != "grm_" || NuiGetEventType() != "click" || GetIsDM( oPJ ) )
        return;
    string sElem = NuiGetEventElement();

    if( sWin == "grm_invita" ) {
        NuiDestroy( oPJ, nTok );
        GRM_responder( oPJ, sElem == "grm_aceptar" );
        return;
    }

    // echar, ceder y abandonar piden un segundo clic
    string sAcc = GetSubString( sElem, 4, 4 );
    if( sElem == "grm_salir" || sAcc == "echa" || sAcc == "cede" ) {
        if( GetLocalString( oPJ, "GRMconf" ) != sElem ) {
            SetLocalString( oPJ, "GRMconf", sElem );
            SendMessageToPC( oPJ, "Pulsa otra vez para confirmar." );
            return;
        }
    }
    DeleteLocalString( oPJ, "GRMconf" );

    if( sWin == "grm_npc" ) {
        if( !GRM_cerca( oPJ ) ) {
            NuiDestroy( oPJ, nTok );
            SendMessageToPC( oPJ, "Acércate al Registrador de gremios." );
            return;
        }
        if( sElem == "grm_cancelar" )
            NuiDestroy( oPJ, nTok );
        else if( sElem == "grm_fundar" )
            GRM_fundar( oPJ, JsonGetString( NuiGetBind( oPJ, nTok, "grm_nombre" ) ), JsonGetString( NuiGetBind( oPJ, nTok, "grm_titulo" ) ) );
        else if( sElem == "grm_dep" || sElem == "grm_ret" )
            GRM_oro( oPJ, StringToInt( JsonGetString( NuiGetBind( oPJ, nTok, "grm_oro" ) ) ), sElem == "grm_ret" );
        else if( sElem == "grm_conf" && GetLocalInt( oPJ, "GRMdep" ) > 0 )
            GRM_oro( oPJ, GetLocalInt( oPJ, "GRMdep" ), FALSE, TRUE );
        else if( sElem == "grm_salir" )
            GRM_abandonar( oPJ );
        else if( sElem == "grm_reclamar" && GRM_puedeReclamar( oPJ ) ) {
            int nGrm = GRM_de( oPJ );
            GRM_exec( "UPDATE grm_miembro SET rango = 2 WHERE grm = @a AND rango = 1;", nGrm );
            GRM_exec( "UPDATE grm_miembro SET rango = 1 WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
            GRM_avisarDe( nGrm, GetObjectUUID( oPJ ), " reclamó el mando." );
            GRM_ventanaNpc( oPJ );
        }
        return;
    }

    if( sWin != "grm_panel" || !GRM_de( oPJ ) )
        return;
    if( !( GRM_permisos( oPJ ) & GRM_P_VENTANA ) ) { // le quitaron el permiso con la ventana abierta
        NuiDestroy( oPJ, nTok );
        return;
    }
    if( sAcc == "tab0" || sAcc == "tab1" )
        SetLocalInt( oPJ, "GRMtab", sAcc == "tab1" );
    if( sElem == "grm_invitar" ) {
        DeleteLocalInt( oPJ, "RDOnomEsp" );
        SetLocalInt( oPJ, "GRMesp", TRUE );
        SendMessageToPC( oPJ, "Elige con el cursor a quién invitar." );
        EnterTargetingMode( oPJ, OBJECT_TYPE_CREATURE );
        return;
    }
    if( sAcc == "sube" || sAcc == "baja" || sAcc == "echa" || sAcc == "cede" )
        GRM_sobreMiembro( oPJ, sAcc, GetLocalString( oPJ, "GRMm_" + GetSubString( sElem, 9, 4 ) ) );
    else if( sAcc == "tab0" || sAcc == "tab1" ) {
        // solo cambia de pestaña
    }
    else if( GRM_rango( oPJ ) != 1 )
        return;
    else if( sElem == "grm_guardar" ) {
        GRM_guardarRangos( oPJ, nTok );
        SendMessageToPC( oPJ, "Guardado." );
    }
    else if( sElem == "grm_mas" ) {
        int nGrm = GRM_de( oPJ );
        int nUlt = GRM_ultimoRango( nGrm );
        if( nUlt < GRM_RANGOS )
            GRM_exec( "INSERT INTO grm_rango VALUES(@a, @b, 'Recluta', 0);", nGrm, nUlt + 1 );
    }
    else if( sElem == "grm_menos" ) {
        int nGrm = GRM_de( oPJ );
        int nUlt = GRM_ultimoRango( nGrm );
        if( nUlt > 2 ) {
            GRM_exec( "UPDATE grm_miembro SET rango = @b - 1 WHERE grm = @a AND rango = @b;", nGrm, nUlt );
            GRM_exec( "DELETE FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, nUlt );
        }
    }
    GRM_panel( oPJ );
}
