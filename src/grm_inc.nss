/************************ Gremios de jugadores ********************************
Autor: Claude para Reinos del Ocaso (12/2026).

FUNDAR: en el Registrador de gremios (junto al banco de Benzor, Brosna y Tobaro; lo crea grm_load) se pide nombre y
tratamiento ("como quieren que los llamen") y cuesta GRM_COSTO.
REGISTRADOR (ventana "grm_npc"): único acceso a la bóveda (objetos) y al banco (oro) del gremio. Cualquier miembro
deposita; retirar pide el permiso de bóveda. Cada depósito queda con quién lo hizo, y la balanza de cada miembro baja al
depositar y sube al retirar (objetos por su valor). Desde acá se abandona el gremio y se reclama el mando si el líder
lleva más de GRM_DIAS_LIDER días sin entrar (lo puede reclamar el activo de rango más alto y más antiguo).
/GUILD (ventana "grm_panel"): para quien tenga algún permiso. Invitar (cursor -> el otro recibe "grm_invita" y acepta o
rechaza), subir o bajar de rango, echar; el líder además edita hasta GRM_RANGOS rangos, sus permisos y el tratamiento.
Rango 1 = líder (todos los permisos); número más alto = rango más bajo. Se promueve como máximo hasta el rango propio.
FAMA del gremio = suma de la fama de los miembros menos su infamia (se actualiza al entrar y al abrir las ventanas).
Datos: base de campaña "rdo_gremio". Identidad del PJ: GetObjectUUID.
Scripts: grm_load (carga), grm_enter (al entrar), grm_conv (diálogo del NPC), grm_cmd (/guild), grm_tgt (cursor);
las ventanas se atienden desde qst_nui.
*********************************************************************************/

#include "nw_inc_nui"
#include "qst_inc"
#include "rdo_nom_inc"
#include "rdo_nwnx_inc"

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
const int    GRM_P_TODOS     = 31;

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
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_miembro(pj TEXT PRIMARY KEY, grm INTEGER NOT NULL, nombre TEXT, rango INTEGER NOT NULL, ingreso INTEGER, ultima INTEGER, fama INTEGER DEFAULT 0, infamia INTEGER DEFAULT 0, balanza INTEGER DEFAULT 0);" );
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_rango(grm INTEGER, rango INTEGER, nombre TEXT, permisos INTEGER, PRIMARY KEY(grm, rango));" );
    GRM_exec( "CREATE TABLE IF NOT EXISTS grm_objeto(id INTEGER PRIMARY KEY AUTOINCREMENT, grm INTEGER NOT NULL, pj TEXT, quien TEXT, nombre TEXT, valor INTEGER, obj BLOB);" );
}

int GRM_de( object oPJ );
int GRM_de( object oPJ ) {
    return GRM_num( "SELECT grm FROM grm_miembro WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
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
    sqlquery q = GRM_q( "UPDATE grm_miembro SET nombre = @n, ultima = CAST(strftime('%s','now') AS INTEGER), fama = @f, infamia = @i WHERE pj = @p;" );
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
    return GRM_num( "SELECT COALESCE(SUM(fama - infamia), 0) FROM grm_miembro WHERE grm = @a;", nGrm );
}

string GRM_textoFama( int nGrm );
string GRM_textoFama( int nGrm ) {
    int n = GRM_fama( nGrm );
    if( n >= 0 )
        return "Fama del gremio: " + IntToString( n ) + " (nivel " + IntToString( QST_nivelFama( n ) ) + ")";
    return "Infamia del gremio: " + IntToString( -n ) + " (nivel " + IntToString( QST_nivelFama( -n ) ) + ")";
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
        jCol = GRM_agregar( jCol, GRM_campo( "grm_titulo", "Por ejemplo: Señores del Alba", 30, 360.0 ) );
        jCol = GRM_agregar( jCol, GRM_boton( "Fundar", "grm_fundar", 160.0 ) );
        int nTok = GRM_abrir( oPJ, "grm_npc", "Registro de gremios", jCol, 420.0, 300.0 );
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

    jCol = GRM_agregar( jCol, GRM_label( "BANCO: " + IntToString( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) ) + " po   (tu balanza: " +
        IntToString( GRM_num( "SELECT balanza FROM grm_miembro WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) ) ) + ")" ) );
    json jFila = JsonArray();
    jFila = JsonArrayInsert( jFila, GRM_campo( "grm_oro", "Cantidad", 9, 130.0 ) );
    jFila = JsonArrayInsert( jFila, GRM_boton( "Depositar", "grm_dep", 110.0 ) );
    jFila = JsonArrayInsert( jFila, GRM_boton( "Retirar", "grm_ret", 110.0, bRetira ) );
    jCol = GRM_agregar( jCol, NuiRow( jFila ) );

    int nObj = GRM_num( "SELECT COUNT(*) FROM grm_objeto WHERE grm = @a;", nGrm );
    jCol = GRM_agregar( jCol, GRM_label( "BÓVEDA: " + IntToString( nObj ) + " de " + IntToString( GRM_MAX_OBJ ) + " objetos" ) );
    jCol = GRM_agregar( jCol, GRM_boton( "Depositar un objeto", "grm_depobj", 220.0 ) );
    sqlquery q = GRM_q( "SELECT id, nombre, quien, valor FROM grm_objeto WHERE grm = @g ORDER BY nombre;" );
    SqlBindInt( q, "@g", nGrm );
    while( SqlStep( q ) )
        jCol = GRM_agregar( jCol, GRM_fila(
            GRM_label( SqlGetString( q, 1 ) + " (" + IntToString( SqlGetInt( q, 3 ) ) + " po, " + SqlGetString( q, 2 ) + ")", 380.0 ),
            GRM_boton( "Retirar", "grm_obj_" + IntToString( SqlGetInt( q, 0 ) ), 80.0, bRetira ) ) );

    jCol = GRM_agregar( jCol, GRM_boton( "Abandonar el gremio", "grm_salir", 220.0 ) );
    if( GRM_puedeReclamar( oPJ ) )
        jCol = GRM_agregar( jCol, GRM_boton( "Reclamar el mando", "grm_reclamar", 220.0 ) );
    int nTok = GRM_abrir( oPJ, "grm_npc", "Gremio", jCol, 520.0, 520.0 );
    NuiSetBind( oPJ, nTok, "grm_oro", JsonString( "" ) );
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
    GRM_exec( "INSERT INTO grm_rango VALUES(@a, 2, 'Oficial', @b);", nGrm, GRM_P_BOVEDA | GRM_P_INVITAR | GRM_P_PROMOVER | GRM_P_EXPULSAR );
    GRM_exec( "INSERT INTO grm_rango VALUES(@a, 3, 'Miembro', 0);", nGrm );
    GRM_ingresar( oPJ, nGrm, 1 );
    ExportSingleCharacter( oPJ );
    SendMessageToPC( oPJ, "Has fundado " + sNombre + ". Escribe /guild para administrarlo." );
    GRM_ventanaNpc( oPJ );
}

void GRM_oro( object oPJ, int nOro, int bRetirar );
void GRM_oro( object oPJ, int nOro, int bRetirar ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || nOro <= 0 )
        return;
    string sPj = GetObjectUUID( oPJ );
    if( bRetirar ) {
        if( !( GRM_permisos( oPJ ) & GRM_P_BOVEDA ) || GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) < nOro ) {
            SendMessageToPC( oPJ, "No puedes retirar esa cantidad." );
            return;
        }
        GRM_exec( "UPDATE grm SET fondos = fondos - @b WHERE id = @a;", nGrm, nOro );
        GiveGoldToCreature( oPJ, nOro );
        GRM_exec( "UPDATE grm_miembro SET balanza = balanza + @a WHERE pj = @s;", nOro, 0, sPj );
    } else {
        if( GRM_num( "SELECT fondos FROM grm WHERE id = @a;", nGrm ) > 2000000000 - nOro || !GRM_cobrar( oPJ, nOro ) ) {
            SendMessageToPC( oPJ, "No tienes esa cantidad." );
            return;
        }
        GRM_exec( "UPDATE grm SET fondos = fondos + @b WHERE id = @a;", nGrm, nOro );
        GRM_exec( "UPDATE grm_miembro SET balanza = balanza - @a WHERE pj = @s;", nOro, 0, sPj );
    }
    ExportSingleCharacter( oPJ );
    GRM_avisar( nGrm, GetName( oPJ ) + ( bRetirar ? " retiró " : " depositó " ) + IntToString( nOro ) + " po." );
    GRM_ventanaNpc( oPJ );
}

// TRUE si el PJ esta transformado (no se exporta el personaje en ese estado).
int GRM_polimorfado( object oPJ );
int GRM_polimorfado( object oPJ ) {
    effect e = GetFirstEffect( oPJ );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_POLYMORPH )
            return TRUE;
        e = GetNextEffect( oPJ );
    }
    return FALSE;
}

// Motivo por el que el objeto no puede ir a la bóveda ("" = puede).
string GRM_objetoValido( object oPJ, object oItem );
string GRM_objetoValido( object oPJ, object oItem ) {
    if( !GetIsObjectValid( oItem ) || GetObjectType( oItem ) != OBJECT_TYPE_ITEM || GetItemPossessor( oItem ) != oPJ )
        return "Elige un objeto de tu inventario.";
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ )
        if( GetItemInSlot( i, oPJ ) == oItem )
            return "Primero quítatelo.";
    if( GetPlotFlag( oItem ) || GetItemCursedFlag( oItem ) )
        return "Ese objeto no se puede guardar.";
    if( GetHasInventory( oItem ) && GetIsObjectValid( GetFirstItemInInventory( oItem ) ) )
        return "Vacía la bolsa antes de guardarla.";
    return "";
}

void GRM_depositarObjeto( object oPJ, object oItem );
void GRM_depositarObjeto( object oPJ, object oItem ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || !GRM_cerca( oPJ ) || GetLocalInt( oItem, "GRMguardado" ) )
        return;
    string sNo = GRM_objetoValido( oPJ, oItem );
    if( sNo == "" && GRM_polimorfado( oPJ ) )
        sNo = "Vuelve a tu forma primero.";
    if( sNo == "" && GRM_num( "SELECT COUNT(*) FROM grm_objeto WHERE grm = @a;", nGrm ) >= GRM_MAX_OBJ )
        sNo = "La bóveda está llena.";
    if( sNo != "" ) {
        SendMessageToPC( oPJ, sNo );
        return;
    }
    int nValor = GetGoldPieceValue( oItem );
    string sNombre = GetName( oItem );
    if( GetItemStackSize( oItem ) > 1 )
        sNombre += " x" + IntToString( GetItemStackSize( oItem ) );
    sqlquery q = GRM_q( "INSERT INTO grm_objeto(grm, pj, quien, nombre, valor, obj) VALUES(@g, @p, @q, @n, @v, @o);" );
    SqlBindInt( q, "@g", nGrm );
    SqlBindString( q, "@p", GetObjectUUID( oPJ ) );
    SqlBindString( q, "@q", GetName( oPJ ) );
    SqlBindString( q, "@n", sNombre );
    SqlBindInt( q, "@v", nValor );
    SqlBindObject( q, "@o", oItem, TRUE );
    SqlStep( q );
    if( SqlGetError( q ) != "" ) {
        SendMessageToPC( oPJ, "No se pudo guardar el objeto." );
        return;
    }
    SetLocalInt( oItem, "GRMguardado", TRUE );
    DestroyObject( oItem );
    GRM_exec( "UPDATE grm_miembro SET balanza = balanza - @a WHERE pj = @s;", nValor, 0, GetObjectUUID( oPJ ) );
    DelayCommand( 0.5, ExportSingleCharacter( oPJ ) );
    GRM_avisar( nGrm, GetName( oPJ ) + " guardó " + sNombre + " en la bóveda." );
    DelayCommand( 0.6, GRM_ventanaNpc( oPJ ) );
}

void GRM_retirarObjeto( object oPJ, int nId );
void GRM_retirarObjeto( object oPJ, int nId ) {
    int nGrm = GRM_de( oPJ );
    if( !nGrm || !( GRM_permisos( oPJ ) & GRM_P_BOVEDA ) || GRM_polimorfado( oPJ ) )
        return;
    sqlquery q = GRM_q( "SELECT obj, nombre, valor FROM grm_objeto WHERE id = @i AND grm = @g;" );
    SqlBindInt( q, "@i", nId );
    SqlBindInt( q, "@g", nGrm );
    if( !SqlStep( q ) ) {
        SendMessageToPC( oPJ, "Ese objeto ya no está." );
        GRM_ventanaNpc( oPJ );
        return;
    }
    object oItem = SqlGetObject( q, 0, GetLocation( oPJ ), oPJ, TRUE );
    string sNombre = SqlGetString( q, 1 );
    int nValor = SqlGetInt( q, 2 );
    if( !GetIsObjectValid( oItem ) ) {
        SendMessageToPC( oPJ, "No se pudo sacar el objeto. Avisa a un DM." );
        return;
    }
    DeleteLocalInt( oItem, "GRMguardado" );
    GRM_exec( "DELETE FROM grm_objeto WHERE id = @a;", nId );
    GRM_exec( "UPDATE grm_miembro SET balanza = balanza + @a WHERE pj = @s;", nValor, 0, GetObjectUUID( oPJ ) );
    ExportSingleCharacter( oPJ );
    GRM_avisar( nGrm, GetName( oPJ ) + " retiró " + sNombre + " de la bóveda." );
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
        GRM_avisar( nGrm, GetName( oPJ ) + " abandonó el gremio." );
    }
    NuiDestroy( oPJ, NuiFindWindow( oPJ, "grm_panel" ) );
    GRM_ventanaNpc( oPJ );
}

// ---------------------------------------------------------------------------- panel /guild

void GRM_panel( object oPJ );
void GRM_panel( object oPJ ) {
    int nGrm = GRM_de( oPJ );
    int nPerm = nGrm ? GRM_permisos( oPJ ) : 0;
    if( !nPerm ) {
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
    jCol = GRM_agregar( jCol, GRM_boton( "Invitar (elegir con el cursor)", "grm_invitar", 260.0, ( nPerm & GRM_P_INVITAR ) != 0 ) );
    jCol = GRM_agregar( jCol, GRM_label( "MIEMBROS" ) );

    sqlquery q = GRM_q( "SELECT m.pj, m.nombre, m.rango, r.nombre, m.balanza FROM grm_miembro m LEFT JOIN grm_rango r ON r.grm = m.grm AND r.rango = m.rango WHERE m.grm = @g ORDER BY m.rango, m.ingreso;" );
    SqlBindInt( q, "@g", nGrm );
    int i = 0;
    while( SqlStep( q ) ) {
        string sM = SqlGetString( q, 0 );
        int nR = SqlGetInt( q, 2 );
        string sI = IntToString( i );
        SetLocalString( oPJ, "GRMm_" + sI, sM );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, GRM_label( SqlGetString( q, 1 ) + " - " + SqlGetString( q, 3 ) + " (" + IntToString( SqlGetInt( q, 4 ) ) + ")", 300.0 ) );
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
        i++;
    }

    int r;
    if( nYo == 1 ) {
        jCol = GRM_agregar( jCol, GRM_label( "RANGOS: nombre y permisos (bóveda, ejército, invitar, promover, echar)" ) );
        for( r = 1; r <= nUlt; r++ ) {
            string sR = IntToString( r );
            json jFila = JsonArray();
            jFila = JsonArrayInsert( jFila, GRM_campo( "grm_rn_" + sR, "Nombre del rango", 20, 180.0 ) );
            if( r > 1 ) {
                int b;
                for( b = 0; b < 5; b++ ) {
                    string sB = b == 0 ? "Bóv." : ( b == 1 ? "Ejér." : ( b == 2 ? "Inv." : ( b == 3 ? "Prom." : "Echar" ) ) );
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

    int nTok = GRM_abrir( oPJ, "grm_panel", "Administración del gremio", jCol, 660.0, 540.0 );
    if( nYo != 1 )
        return;
    NuiSetBind( oPJ, nTok, "grm_titulo", JsonString( GRM_txt( "SELECT titulo FROM grm WHERE id = @a;", nGrm ) ) );
    for( r = 1; r <= nUlt; r++ ) {
        string sR = IntToString( r );
        NuiSetBind( oPJ, nTok, "grm_rn_" + sR, JsonString( GRM_txt( "SELECT nombre FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, r ) ) );
        int nP = GRM_num( "SELECT permisos FROM grm_rango WHERE grm = @a AND rango = @b;", nGrm, r );
        int b;
        for( b = 0; b < 5; b++ )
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
        for( b = 0; r > 1 && b < 5; b++ )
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
    GRM_avisar( nGrm, GetName( oPJ ) + " se unió al gremio." );
}

// ---------------------------------------------------------------------------- eventos

// OnPlayerTarget (vía rdo_nom_tgt -> grm_tgt).
void GRM_objetivo( object oPJ, int nModo, object oObj );
void GRM_objetivo( object oPJ, int nModo, object oObj ) {
    if( !GetIsObjectValid( oObj ) )
        return;
    if( nModo == 1 )
        GRM_invitar( oPJ, oObj );
    else
        GRM_depositarObjeto( oPJ, oObj );
}

// Acciones sobre un miembro desde el panel: sube, baja, echa, cede.
void GRM_sobreMiembro( object oPJ, string sAccion, string sM );
void GRM_sobreMiembro( object oPJ, string sAccion, string sM ) {
    int nGrm = GRM_de( oPJ );
    int nYo = GRM_rango( oPJ );
    int nPerm = GRM_permisos( oPJ );
    int nR = GRM_num( "SELECT rango FROM grm_miembro WHERE pj = @s AND grm = @a;", nGrm, 0, sM );
    if( !nR || nR <= nYo )
        return;
    string sNombre = GRM_txt( "SELECT nombre FROM grm_miembro WHERE pj = @s;", 0, 0, sM );
    if( sAccion == "sube" && ( nPerm & GRM_P_PROMOVER ) && nR > 2 && nR - 1 >= nYo ) {
        GRM_exec( "UPDATE grm_miembro SET rango = rango - 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisar( nGrm, sNombre + " subió de rango." );
    } else if( sAccion == "baja" && ( nPerm & GRM_P_PROMOVER ) && nR < GRM_ultimoRango( nGrm ) ) {
        GRM_exec( "UPDATE grm_miembro SET rango = rango + 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisar( nGrm, sNombre + " bajó de rango." );
    } else if( sAccion == "echa" && ( nPerm & GRM_P_EXPULSAR ) ) {
        GRM_avisar( nGrm, sNombre + " fue expulsado del gremio." );
        GRM_exec( "DELETE FROM grm_miembro WHERE pj = @s;", 0, 0, sM );
    } else if( sAccion == "cede" && nYo == 1 ) {
        GRM_exec( "UPDATE grm_miembro SET rango = 2 WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
        GRM_exec( "UPDATE grm_miembro SET rango = 1 WHERE pj = @s;", 0, 0, sM );
        GRM_avisar( nGrm, sNombre + " es el nuevo líder." );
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
        if( sElem == "grm_fundar" )
            GRM_fundar( oPJ, JsonGetString( NuiGetBind( oPJ, nTok, "grm_nombre" ) ), JsonGetString( NuiGetBind( oPJ, nTok, "grm_titulo" ) ) );
        else if( sElem == "grm_dep" || sElem == "grm_ret" )
            GRM_oro( oPJ, StringToInt( JsonGetString( NuiGetBind( oPJ, nTok, "grm_oro" ) ) ), sElem == "grm_ret" );
        else if( sElem == "grm_depobj" ) {
            DeleteLocalInt( oPJ, "RDOnomEsp" );
            SetLocalInt( oPJ, "GRMesp", 2 );
            SendMessageToPC( oPJ, "Elige con el cursor un objeto de tu inventario." );
            EnterTargetingMode( oPJ, OBJECT_TYPE_ITEM );
        }
        else if( GetStringLeft( sElem, 8 ) == "grm_obj_" )
            GRM_retirarObjeto( oPJ, StringToInt( GetSubString( sElem, 8, 12 ) ) );
        else if( sElem == "grm_salir" )
            GRM_abandonar( oPJ );
        else if( sElem == "grm_reclamar" && GRM_puedeReclamar( oPJ ) ) {
            int nGrm = GRM_de( oPJ );
            GRM_exec( "UPDATE grm_miembro SET rango = 2 WHERE grm = @a AND rango = 1;", nGrm );
            GRM_exec( "UPDATE grm_miembro SET rango = 1 WHERE pj = @s;", 0, 0, GetObjectUUID( oPJ ) );
            GRM_avisar( nGrm, GetName( oPJ ) + " reclamó el mando." );
            GRM_ventanaNpc( oPJ );
        }
        return;
    }

    if( sWin != "grm_panel" || !GRM_de( oPJ ) )
        return;
    if( sElem == "grm_invitar" ) {
        DeleteLocalInt( oPJ, "RDOnomEsp" );
        SetLocalInt( oPJ, "GRMesp", 1 );
        SendMessageToPC( oPJ, "Elige con el cursor a quién invitar." );
        EnterTargetingMode( oPJ, OBJECT_TYPE_CREATURE );
        return;
    }
    if( sAcc == "sube" || sAcc == "baja" || sAcc == "echa" || sAcc == "cede" )
        GRM_sobreMiembro( oPJ, sAcc, GetLocalString( oPJ, "GRMm_" + GetSubString( sElem, 9, 4 ) ) );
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
