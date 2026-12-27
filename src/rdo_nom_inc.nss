/************************ Nombres de jugadores (NWNX Rename) en Reinos del Ocaso ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
Cada jugador ve a los demas como "Desconocido" (gris) hasta que les pone nombre con /nombre (ver rdo_nom_ui).
- Base de campana "rdo_nombres": nom_jugador (ultima conexion), nom_nombre (nombres puestos), nom_disfraz (disfraces activos),
  nom_vencido (quien ya tiro Spot contra ese disfraz y si gano).
- Regla: al observar a X, si X tiene disfraz y el observador NO lo vencio, ve el apodo del disfraz (si lo puso) o "Desconocido";
  si no, ve el nombre base que puso o "Desconocido". El apodo de un disfraz se borra cuando termina el disfraz.
- Limpieza: jugadores sin conectarse en RDO_NOM_DIAS_INACTIVO dias pierden sus nombres; los disfraces duran RDO_NOM_DIAS_DISFRAZ dias.
- Disfrazarse: RDO_nomDisfrazActivar / RDO_nomDisfrazQuitar (el objeto que las llama se define aparte).
- Percepcion: RDO_nomPercibir(PJ) se llama desde PerceptionSys_playerHandler (pct_obj_inc).
INTERRUPTOR: RDO_RENAME_ACTIVO. Ponerlo en FALSE si se desactiva NWNX_RENAME en el servidor (compose.yml).
Los nombres reales NO cambian para los scripts (NWNX_RENAME_OVERWRITE_DISPLAY_NAME=false): GetName sigue dando el real.
*********************************************************************************/

#include "nwnx_core"
#include "nwnx_rename"
#include "nwnx_player"
#include "rdo_const_skill"

const int RDO_RENAME_ACTIVO = TRUE;
const string RDO_NOM_DB = "rdo_nombres";
const int RDO_NOM_DIAS_INACTIVO = 90;        // sin conectarse: se olvidan sus nombres
const int RDO_NOM_DIAS_DISFRAZ = 30;         // un disfraz activo se descarta pasado este tiempo
const float RDO_NOM_DISTANCIA = 20.0;        // 60 pies: distancia maxima para la tirada y para el aviso
const float RDO_NOM_AVISO_ESPERA = 3600.0;   // el aviso de /nombre se da como mucho una vez por hora real
const int RDO_NOM_SKILL_DISFRAZ = SKILL_DISGUISE; // skill del disfrazado en la contratirada contra el Spot del observador
const string RDO_NOM_DESCONOCIDO = "Desconocido";
const string RDO_NOM_GRIS = "<c~~~>";

// TRUE si NWNX y su plugin Rename estan cargados. Se pregunta una vez y se guarda en el modulo.
int RDO_nomActivo();
int RDO_nomActivo() {
    if( !RDO_RENAME_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxRen" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Rename" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxRen", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Rename disponible." : "RDO: NWNX Rename NO disponible; los jugadores se ven con su nombre real." );
    }
    return n == 1;
}

// Crea las tablas una vez por arranque.
void RDO_nomTablas();
void RDO_nomTablas() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "RDOnomTab" ) )
        return;
    SetLocalInt( oMod, "RDOnomTab", TRUE );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_jugador(pj TEXT PRIMARY KEY, ultima INTEGER NOT NULL);" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_nombre(obs TEXT NOT NULL, obj TEXT NOT NULL, disfraz TEXT NOT NULL DEFAULT '', nombre TEXT NOT NULL, PRIMARY KEY(obs, obj, disfraz));" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_disfraz(pj TEXT PRIMARY KEY, desde INTEGER NOT NULL, token TEXT NOT NULL);" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_vencido(pj TEXT NOT NULL, obs TEXT NOT NULL, gano INTEGER NOT NULL, PRIMARY KEY(pj, obs));" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_retrato(pj TEXT PRIMARY KEY, retrato TEXT NOT NULL);" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_forma(pj TEXT PRIMARY KEY, forma TEXT NOT NULL);" ) );
}

// Identificador persistente de un PJ (UUID del personaje).
string RDO_nomId( object oPJ );
string RDO_nomId( object oPJ ) {
    return GetObjectUUID( oPJ );
}

// Limpieza al arrancar el modulo.
void RDO_nomPurgarCarga();
void RDO_nomPurgarCarga() {
    string sInact = "(SELECT pj FROM nom_jugador WHERE ultima < CAST(strftime('%s','now') AS INTEGER) - " + IntToString( RDO_NOM_DIAS_INACTIVO * 86400 ) + ")";
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE obs IN " + sInact + " OR obj IN " + sInact + ";" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_disfraz WHERE pj IN " + sInact + ";" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_vencido WHERE pj IN " + sInact + " OR obs IN " + sInact + ";" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_jugador WHERE ultima < CAST(strftime('%s','now') AS INTEGER) - " + IntToString( RDO_NOM_DIAS_INACTIVO * 86400 ) + ";" ) );
    // disfraces viejos y todo lo que dependia de ellos (apodos y tiradas)
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_disfraz WHERE desde < CAST(strftime('%s','now') AS INTEGER) - " + IntToString( RDO_NOM_DIAS_DISFRAZ * 86400 ) + ";" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_vencido WHERE pj NOT IN (SELECT pj FROM nom_disfraz);" ) );
    SqlStep( SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE disfraz <> '' AND disfraz NOT IN (SELECT token FROM nom_disfraz);" ) );
}

// Si oObs ya tiro contra el disfraz actual de sPj: -1 = no tiro, 0 = tiro y perdio, 1 = tiro y gano.
int RDO_nomTirada( string sPj, string sObs );
int RDO_nomTirada( string sPj, string sObs ) {
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT gano FROM nom_vencido WHERE pj = @p AND obs = @o;" );
    SqlBindString( q, "@p", sPj );
    SqlBindString( q, "@o", sObs );
    if( SqlStep( q ) )
        return SqlGetInt( q, 0 );
    return -1;
}

// Token del disfraz bajo el cual oObs ve a oObj ("" si lo ve sin disfraz: nunca tiene disfraz o lo desenmascaro).
string RDO_nomDisfrazVisto( object oObj, object oObs );
string RDO_nomDisfrazVisto( object oObj, object oObs ) {
    string sTok = GetLocalString( oObj, "RDOdisfTok" );
    if( sTok == "" )
        return "";
    if( RDO_nomTirada( RDO_nomId( oObj ), RDO_nomId( oObs ) ) == 1 )
        return "";
    return sTok;
}

// (12/2026) Nombre de la forma adoptada mientras dura un polimorfismo ("" si no lo hay o la apariencia no esta en la lista).
// La apariencia 298 (humano vacio que usa el PRC al volver a la forma propia) queda fuera a proposito.
string RDO_nomForma( object oPJ );
string RDO_nomForma( object oPJ ) {
    // cambio de forma del PRC (Cambiaformas, Alterar el propio aspecto...): nombre de la plantilla, lo anota prc_inc_shifting
    string sPrc = GetLocalString( oPJ, "RDOformaPrc" );
    if( sPrc != "" )
        return sPrc;
    effect e = GetFirstEffect( oPJ );
    while( GetIsEffectValid( e ) && GetEffectType( e ) != EFFECT_TYPE_POLYMORPH )
        e = GetNextEffect( oPJ );
    if( !GetIsEffectValid( e ) )
        return "";
    switch( GetAppearanceType( oPJ ) ) {
        case 171: return "Hombre lobo";
        case 170: return "Hombre rata";
        case 99: return "Hombre gato";
        case 159: return "Araña gigante";
        case 167: return "Troll";
        case 168: return "Mole sombría";
        case 55: return "Pixie";
        case 198: return "Zombi";
        case 49: return "Dragón rojo";
        case 80: return "Gigante de fuego";
        case 38: return "Balor";
        case 152: return "Slaad de la muerte";
        case 89: return "Gólem de hierro";
        case 60:
        case 61: return "Elemental de fuego";
        case 69:
        case 68: return "Elemental de agua";
        case 56:
        case 57: return "Elemental de tierra";
        case 52:
        case 53: return "Elemental de aire";
        case 13: return "Oso pardo";
        case 202: return "Pantera";
        case 181: return "Lobo";
        case 21: return "Jabalí";
        case 8: return "Tejón";
        case 206:
        case 537:
        case 538:
        case 539:
        case 540:
        case 541: return "Pingüino";
        case 34: return "Vaca";
        case 40: return "Caballero de la muerte";
        case 285: return "Yuan-ti";
        case 105: return "Diablillo";
        case 106: return "Quasit";
        case 163: return "Súcubo";
        case 15: return "Oso terrible";
        case 175: return "Lobo terrible";
        case 22: return "Jabalí terrible";
        case 9: return "Tejón terrible";
        case 294: return "Vengador celestial";
        case 101: return "Vrock";
        case 31: return "Gallina";
        case 81: return "Gigante";
        case 350: return "Giganta";
        case 370: return "Heurodis";
        case 10: return "Murciélago";
        case 375: return "Dracónido";
        case 376: return "Cría de dragón rojo";
        case 377: return "Cría de dragón azul";
        case 378: return "Cría de dragón negro";
        case 379: return "Cría de dragón verde";
        case 380: return "Cría de dragón blanco";
        case 420: return "Autómata";
        case 366: return "Mantícora";
        case 216:
        case 215:
        case 476:
        case 479: return "Drow";
        case 419: return "Arpía";
        case 369: return "Basilisco";
        case 406:
        case 407: return "Drider";
        case 401: return "Contemplador";
        case 352: return "Medusa";
        case 73: return "Gárgola";
        case 120:
        case 121: return "Minotauro";
        case 413: return "Azotamentes";
        case 95: return "Tigre terrible";
        case 47: return "Dragón azul";
        case 48: return "Dragón verde";
        case 46: return "Dragón dorado";
        case 425: return "Dragón prismático";
        case 289:
        case 288: return "Vampiro";
        case 39: return "Señor resucitado";
        case 156: return "Espectro";
        case 469: return "Mímico";
        case 241: return "Niño";
        case 242: return "Niña";
        case 134:
        case 131: return "Hombre lagarto";
        case 302: return "Kóbold";
        case 116: return "Fuego fatuo";
        case 428:
        case 429: return "Azer";
        case 293:
        case 290: return "Rakshasa";
        case 92: return "Gólem de piedra";
        case 468: return "Gólem de carne demoníaca";
        case 184: return "Lobo invernal";
        case 473: return "Barca";
        case 88: return "Ent";
        case 15046: return "Añublo de ramas";
        case 353: return "Algoide";
    }
    return "";
}

// TRUE si oObs sabe quien esta bajo la forma: lo vio transformarse o tiene Vision Verdadera (conjuro 186, poder 14186,
// arco simple 16404 o el efecto del juego).
int RDO_nomSabeForma( object oObj, object oObs, string sForma );
int RDO_nomSabeForma( object oObj, object oObs, string sForma ) {
    if( GetLocalString( oObs, "RDOvio_" + RDO_nomId( oObj ) ) == sForma )
        return TRUE;
    if( GetHasSpellEffect( 186, oObs ) || GetHasSpellEffect( 14186, oObs ) || GetHasSpellEffect( 16404, oObs ) )
        return TRUE;
    effect e = GetFirstEffect( oObs );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_TRUESEEING )
            return TRUE;
        e = GetNextEffect( oObs );
    }
    return FALSE;
}

// Nombre que oObs le puso a oObj, sin contar la forma ("" = Desconocido).
string RDO_nomNombreBase( object oObj, object oObs );
string RDO_nomNombreBase( object oObj, object oObs ) {
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT nombre FROM nom_nombre WHERE obs = @o AND obj = @t AND disfraz = @d;" );
    SqlBindString( q, "@o", RDO_nomId( oObs ) );
    SqlBindString( q, "@t", RDO_nomId( oObj ) );
    SqlBindString( q, "@d", RDO_nomDisfrazVisto( oObj, oObs ) );
    if( SqlStep( q ) )
        return SqlGetString( q, 0 );
    return "";
}

// Nombre con el que oObs ve a oObj ("" = Desconocido). Transformado: la forma, salvo que sepa quien es.
string RDO_nomNombreVisible( object oObj, object oObs );
string RDO_nomNombreVisible( object oObj, object oObs ) {
    string sForma = RDO_nomForma( oObj );
    if( sForma == "" )
        return RDO_nomNombreBase( oObj, oObs );
    if( !RDO_nomSabeForma( oObj, oObs, sForma ) )
        return sForma;
    string sNombre = RDO_nomNombreBase( oObj, oObs );
    if( sNombre == "" )
        sNombre = RDO_NOM_DESCONOCIDO;
    return sNombre + " (polimorfizado: " + sForma + ")";
}

// (12/2026) COPIAS Y CUERPOS. La copia que queda al desloguear y el cadaver no son PJ: NWNX Rename no los cubre, su nombre por
// observador va con NWNX Player. El item "cuerpo" lo ve solo quien lo lleva, asi que se renombra con el nombre que puso el portador.
const string RDO_NOM_PJ_VN = "RDOnomPj";     // en la copia, cadaver o item cuerpo: id del PJ original
const string RDO_NOM_DISF_VN = "RDOnomDisf"; // token del disfraz que llevaba
const string RDO_NOM_CUERPO_TAG = "Cuerpo";  // = Muerte_PREFIJO_CADAVER_ITEM

// Nombre con el que oObs ve a una copia o cuerpo ("Desconocido" si no le puso nombre o no vencio el disfraz).
string RDO_nomNombreDeCopia( object oCopia, object oObs );
string RDO_nomNombreDeCopia( object oCopia, object oObs ) {
    string sPj = GetLocalString( oCopia, RDO_NOM_PJ_VN );
    string sObs = RDO_nomId( oObs );
    string sTok = GetLocalString( oCopia, RDO_NOM_DISF_VN );
    if( sTok != "" && RDO_nomTirada( sPj, sObs ) == 1 )
        sTok = "";
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT nombre FROM nom_nombre WHERE obs = @o AND obj = @t AND disfraz = @d;" );
    SqlBindString( q, "@o", sObs );
    SqlBindString( q, "@t", sPj );
    SqlBindString( q, "@d", sTok );
    if( SqlStep( q ) )
        return SqlGetString( q, 0 );
    return RDO_NOM_DESCONOCIDO;
}

// Anota en oDestino (copia o item cuerpo) de quien es. No pisa lo ya anotado.
void RDO_nomMarcar( object oDestino, object oPJ );
void RDO_nomMarcar( object oDestino, object oPJ ) {
    if( !GetIsObjectValid( oPJ ) || !GetIsPC( oPJ ) || GetLocalString( oDestino, RDO_NOM_PJ_VN ) != "" )
        return;
    SetLocalString( oDestino, RDO_NOM_PJ_VN, RDO_nomId( oPJ ) );
    SetLocalString( oDestino, RDO_NOM_DISF_VN, GetLocalString( oPJ, "RDOdisfTok" ) );
}

// Muestra a oObs la copia con el nombre que le corresponde.
void RDO_nomCopiaAplicar( object oCopia, object oObs );
void RDO_nomCopiaAplicar( object oCopia, object oObs ) {
    if( GetIsDM( oObs ) || GetLocalString( oCopia, RDO_NOM_PJ_VN ) == "" )
        return;
    if( !NWNX_Core_PluginExists( "NWNX_Player" ) ) { // respaldo: nadie ve el nombre real
        SetName( oCopia, RDO_NOM_DESCONOCIDO );
        return;
    }
    string sNombre = GetLocalString( oCopia, RDO_NOM_PJ_VN ) == RDO_nomId( oObs ) ? GetName( oCopia ) : RDO_nomNombreDeCopia( oCopia, oObs );
    NWNX_Player_SetCreatureNameOverride( oObs, oCopia, sNombre );
}

// Registra una copia o cadaver recien creado y la muestra con su nombre a todos los conectados.
void RDO_nomCopiaNueva( object oCopia );
void RDO_nomCopiaNueva( object oCopia ) {
    if( !RDO_nomActivo() || !GetIsObjectValid( oCopia ) || GetLocalString( oCopia, RDO_NOM_PJ_VN ) == "" )
        return;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnCopias" );
    int i = 1;
    while( i <= n && GetIsObjectValid( GetLocalObject( oMod, "RDOcopia" + IntToString( i ) ) ) && GetLocalObject( oMod, "RDOcopia" + IntToString( i ) ) != oCopia )
        i++; // reusa huecos de copias ya destruidas
    SetLocalObject( oMod, "RDOcopia" + IntToString( i ), oCopia );
    if( i > n )
        SetLocalInt( oMod, "RDOnCopias", i );
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        RDO_nomCopiaAplicar( oCopia, o );
        o = GetNextPC();
    }
}

// El item cuerpo que lleva oPortador toma el nombre que el portador le puso a ese PJ.
void RDO_nomCuerpoItem( object oItem, object oPortador );
void RDO_nomCuerpoItem( object oItem, object oPortador ) {
    if( !RDO_nomActivo() || !GetIsPC( oPortador ) || GetIsDM( oPortador ) || GetLocalString( oItem, RDO_NOM_PJ_VN ) == "" )
        return;
    SetName( oItem, "Cuerpo de " + RDO_nomNombreDeCopia( oItem, oPortador ) );
}

// Todo lo que oObs ve: copias y cadaveres del mundo y los cuerpos que lleva encima (al entrar y al cambiar un nombre).
void RDO_nomCopiasPara( object oObs );
void RDO_nomCopiasPara( object oObs ) {
    object oMod = GetModule();
    int i = GetLocalInt( oMod, "RDOnCopias" );
    for( ; i > 0; i-- ) {
        object oCopia = GetLocalObject( oMod, "RDOcopia" + IntToString( i ) );
        if( GetIsObjectValid( oCopia ) )
            RDO_nomCopiaAplicar( oCopia, oObs );
    }
    object oItem = GetFirstItemInInventory( oObs );
    while( GetIsObjectValid( oItem ) ) {
        if( GetStringLeft( GetTag( oItem ), 6 ) == RDO_NOM_CUERPO_TAG )
            RDO_nomCuerpoItem( oItem, oObs );
        oItem = GetNextItemInInventory( oObs );
    }
}

// Aplica en el plugin lo que oObs debe ver de oObj y lo recuerda en oObs (RDOn_<uuid>) para el aviso.
void RDO_nomAplicar( object oObj, object oObs );
void RDO_nomAplicar( object oObj, object oObs ) {
    if( !RDO_nomActivo() || oObj == oObs || !GetIsObjectValid( oObj ) || !GetIsObjectValid( oObs ) )
        return;
    string sNombre = RDO_nomNombreVisible( oObj, oObs );
    SetLocalString( oObs, "RDOn_" + RDO_nomId( oObj ), sNombre );
    if( sNombre == "" )
        NWNX_Rename_ClearPCNameOverride( oObj, oObs ); // vuelve a regir el "Desconocido" global
    else
        NWNX_Rename_SetPCNameOverride( oObj, sNombre, "", "", NWNX_RENAME_PLAYERNAME_DEFAULT, oObs );
}

// Re-aplica lo que ven todos los demas jugadores de oPJ.
void RDO_nomReaplicarA( object oPJ );
void RDO_nomReaplicarA( object oPJ ) {
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( o != oPJ && !GetIsDM( o ) )
            RDO_nomAplicar( oPJ, o );
        o = GetNextPC();
    }
}

// (12/2026) Disfraz: retrato generico (el juego solo trae uno generico de humano, segun el sexo). El retrato es el mismo
// para todos los que miran; el propio se guarda en "nom_retrato" y vuelve al quitarse el disfraz o al entrar si vencio.
void RDO_nomRetratoPoner( object oPJ );
void RDO_nomRetratoPoner( object oPJ ) {
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR IGNORE INTO nom_retrato(pj, retrato) VALUES(@p, @r);" );
    SqlBindString( q, "@p", RDO_nomId( oPJ ) );
    SqlBindString( q, "@r", GetPortraitResRef( oPJ ) );
    SqlStep( q );
    SetPortraitResRef( oPJ, GetGender( oPJ ) == GENDER_FEMALE ? "po_hu_f_99_" : "po_hu_m_99_" );
}

void RDO_nomRetratoDevolver( object oPJ );
void RDO_nomRetratoDevolver( object oPJ ) {
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT retrato FROM nom_retrato WHERE pj = @p;" );
    SqlBindString( q, "@p", RDO_nomId( oPJ ) );
    if( !SqlStep( q ) )
        return;
    SetPortraitResRef( oPJ, SqlGetString( q, 0 ) );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_retrato WHERE pj = @p;" );
    SqlBindString( q, "@p", RDO_nomId( oPJ ) );
    SqlStep( q );
}

// oPJ se transformo o volvio a su forma: quien lo ve en ese momento recuerda quien es; al volver se olvida.
void RDO_nomFormaCambio( object oPJ );
void RDO_nomFormaCambio( object oPJ ) {
    if( !RDO_nomActivo() || GetIsDM( oPJ ) || !GetIsObjectValid( oPJ ) )
        return;
    RDO_nomTablas();
    string sId = RDO_nomId( oPJ );
    string sForma = RDO_nomForma( oPJ );
    string sPrc = GetLocalString( oPJ, "RDOformaPrc" ); // el cambio del PRC persiste entre sesiones
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, sPrc == "" ? "DELETE FROM nom_forma WHERE pj = @p;" : "INSERT OR REPLACE INTO nom_forma(pj, forma) VALUES(@p, @f);" );
    SqlBindString( q, "@p", sId );
    if( sPrc != "" )
        SqlBindString( q, "@f", sPrc );
    SqlStep( q );
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( sForma == "" )
            DeleteLocalString( o, "RDOvio_" + sId );
        else if( o != oPJ && GetArea( o ) == GetArea( oPJ ) && GetObjectSeen( oPJ, o ) )
            SetLocalString( o, "RDOvio_" + sId, sForma );
        o = GetNextPC();
    }
    RDO_nomReaplicarA( oPJ );
}

// Al conectarse un jugador: se registra, se limpian los nombres de jugadores que ya no estan activos y se aplica todo.
void RDO_nomEntrar( object oPJ );
void RDO_nomEntrar( object oPJ ) {
    if( !RDO_nomActivo() || GetIsDM( oPJ ) )
        return;
    RDO_nomTablas();
    string sId = RDO_nomId( oPJ );
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_jugador(pj, ultima) VALUES(@p, CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    // nombres que este jugador puso a gente que ya no esta activa
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE obs = @p AND obj NOT IN (SELECT pj FROM nom_jugador WHERE ultima >= CAST(strftime('%s','now') AS INTEGER) - " + IntToString( RDO_NOM_DIAS_INACTIVO * 86400 ) + ");" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    // disfraz vigente (persiste entre sesiones)
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT token FROM nom_disfraz WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    if( SqlStep( q ) ) {
        SetLocalString( oPJ, "RDOdisfTok", SqlGetString( q, 0 ) );
        RDO_nomRetratoPoner( oPJ );
    }
    else {
        DeleteLocalString( oPJ, "RDOdisfTok" );
        RDO_nomRetratoDevolver( oPJ );
    }
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT forma FROM nom_forma WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    if( SqlStep( q ) )
        SetLocalString( oPJ, "RDOformaPrc", SqlGetString( q, 0 ) );
    // todos lo ven "Desconocido" salvo el mismo
    NWNX_Rename_SetPCNameOverride( oPJ, RDO_NOM_DESCONOCIDO, RDO_NOM_GRIS, "</c>", NWNX_RENAME_PLAYERNAME_DEFAULT );
    NWNX_Rename_SetPCNameOverride( oPJ, GetName( oPJ, TRUE ), "", "", NWNX_RENAME_PLAYERNAME_DEFAULT, oPJ );
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( o != oPJ && !GetIsDM( o ) ) {
            RDO_nomAplicar( o, oPJ );
            RDO_nomAplicar( oPJ, o );
        }
        o = GetNextPC();
    }
    RDO_nomCopiasPara( oPJ ); // (12/2026) copias, cadaveres y cuerpos que ya estan en el mundo
}

// Al salir: se anota la ultima conexion.
void RDO_nomSalir( object oPJ );
void RDO_nomSalir( object oPJ ) {
    if( !RDO_nomActivo() || GetIsDM( oPJ ) )
        return;
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_jugador(pj, ultima) VALUES(@p, CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@p", RDO_nomId( oPJ ) );
    SqlStep( q );
}

// Quita todos los caracteres que no sirven en un nombre ('<' y '>' por los codigos de color, controles) y recorta a 30.
string RDO_nomLimpiar( string sNombre );
string RDO_nomLimpiar( string sNombre ) {
    string sOut = "";
    int n = GetStringLength( sNombre );
    int i;
    for( i = 0; i < n && GetStringLength( sOut ) < 30; i++ ) {
        string c = GetSubString( sNombre, i, 1 );
        if( c == "<" || c == ">" || c == "\n" ) // (12/2026) NWScript no conoce \r ni \t: valen "r" y "t" y se borraban de los nombres
            continue;
        sOut += c;
    }
    while( GetStringLeft( sOut, 1 ) == " " )
        sOut = GetStringRight( sOut, GetStringLength( sOut ) - 1 );
    while( GetStringRight( sOut, 1 ) == " " )
        sOut = GetStringLeft( sOut, GetStringLength( sOut ) - 1 );
    if( GetStringLength( sOut ) < 2 )
        return "";
    return sOut;
}

// oObs le pone (o quita, con "") nombre a oObj. Si lo ve disfrazado y no lo desenmascaro, es un apodo atado al disfraz.
void RDO_nomGuardar( object oObs, object oObj, string sNombre );
void RDO_nomGuardar( object oObs, object oObj, string sNombre ) {
    if( !RDO_nomActivo() )
        return;
    string sLimpio = RDO_nomLimpiar( sNombre );
    string sDisf = RDO_nomDisfrazVisto( oObj, oObs );
    sqlquery q;
    if( sLimpio == "" ) {
        q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE obs = @o AND obj = @t AND disfraz = @d;" );
        SqlBindString( q, "@o", RDO_nomId( oObs ) );
        SqlBindString( q, "@t", RDO_nomId( oObj ) );
        SqlBindString( q, "@d", sDisf );
    }
    else {
        q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_nombre(obs, obj, disfraz, nombre) VALUES(@o, @t, @d, @n);" );
        SqlBindString( q, "@o", RDO_nomId( oObs ) );
        SqlBindString( q, "@t", RDO_nomId( oObj ) );
        SqlBindString( q, "@d", sDisf );
        SqlBindString( q, "@n", sLimpio );
    }
    SqlStep( q );
    RDO_nomAplicar( oObj, oObs );
    RDO_nomCopiasPara( oObs );
}

// Un PJ se pone un disfraz nuevo: todos pasan a verlo "Desconocido" (o con su apodo, que se reinicia) y vuelven a tirar.
void RDO_nomQuitarBono( object oPJ );
void RDO_nomQuitarBono( object oPJ ) {
    effect e = GetFirstEffect( oPJ );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOCaras" )
            RemoveEffect( oPJ, e );
        e = GetNextEffect( oPJ );
    }
}

void RDO_nomDisfrazActivar( object oPJ );
void RDO_nomDisfrazActivar( object oPJ ) {
    RDO_nomQuitarBono( oPJ ); // (12/2026) bono de Face-Changer
    if( !RDO_nomActivo() || GetIsDM( oPJ ) )
        return;
    RDO_nomTablas();
    string sId = RDO_nomId( oPJ );
    string sTok = "d" + IntToString( Random( 2000000000 ) );
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_disfraz(pj, desde, token) VALUES(@p, CAST(strftime('%s','now') AS INTEGER), @t);" );
    SqlBindString( q, "@p", sId );
    SqlBindString( q, "@t", sTok );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_vencido WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE obj = @p AND disfraz <> '';" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    SetLocalString( oPJ, "RDOdisfTok", sTok );
    RDO_nomRetratoPoner( oPJ );
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        DeleteLocalString( o, "RDOt_" + sId );
        o = GetNextPC();
    }
    RDO_nomReaplicarA( oPJ );
}

// El PJ se quita el disfraz: se borran sus apodos y las tiradas; cada uno vuelve a ver el nombre base (o Desconocido).
void RDO_nomDisfrazQuitar( object oPJ );
void RDO_nomDisfrazQuitar( object oPJ ) {
    RDO_nomQuitarBono( oPJ ); // (12/2026) bono de Face-Changer
    if( !RDO_nomActivo() || GetIsDM( oPJ ) )
        return;
    RDO_nomTablas();
    string sId = RDO_nomId( oPJ );
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_disfraz WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_vencido WHERE pj = @p;" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "DELETE FROM nom_nombre WHERE obj = @p AND disfraz <> '';" );
    SqlBindString( q, "@p", sId );
    SqlStep( q );
    DeleteLocalString( oPJ, "RDOdisfTok" );
    RDO_nomRetratoDevolver( oPJ );
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        DeleteLocalString( o, "RDOt_" + sId );
        o = GetNextPC();
    }
    RDO_nomReaplicarA( oPJ );
}

// Arranque del modulo: tablas y limpieza.
void RDO_nomCargaModulo();
void RDO_nomCargaModulo() {
    if( !RDO_nomActivo() )
        return;
    RDO_nomTablas();
    RDO_nomPurgarCarga();
    SetEventScript( GetModule(), EVENT_SCRIPT_MODULE_ON_PLAYER_TARGET, "rdo_nom_tgt" ); // elegir jugador con el cursor (/nombre)
}

// (12/2026) Deformidades de las dotes aberrantes (filas 5387 a 5398): quien se acerca
// las nota, mas cuantas mas dotes haya. Una vez por dia real por observador y PJ.
string RDO_nomRasgo( int nFeat );
string RDO_nomRasgo( int nFeat ) {
    switch( nFeat ) {
        case 5387: return "ojos que no son normales";
        case 5388: return "brazos de proporciones extrañas";
        case 5389: return "un cuerpo que parece segmentado";
        case 5390: return "dedos anormalmente largos";
        case 5391: return "una cola";
        case 5392: return "una piel dura y bestial";
        case 5393: return "tentáculos";
        case 5394: return "una carne antinaturalmente resistente";
        case 5395: return "una mirada que ve donde no debería";
        case 5396: return "unas fauces que tragarían cualquier cosa";
        case 5397: return "gestos de una mente retorcida";
        case 5398: return "un cuerpo que no termina de tener una forma fija";
    }
    return "";
}

void RDO_nomDeformidades( object oPJ, object oObs );
void RDO_nomDeformidades( object oPJ, object oObs ) {
    string sLista; int nCant; int i;
    for( i = 5387; i <= 5398; i++ ) {
        if( !GetHasFeat( i, oPJ, TRUE ) )
            continue;
        nCant++;
        sLista += (sLista == "" ? "" : ", ") + RDO_nomRasgo( i );
    }
    if( nCant == 0 )
        return;

    string sId = RDO_nomId( oPJ ), sObs = RDO_nomId( oObs );
    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "CREATE TABLE IF NOT EXISTS nom_aberr(pj TEXT, obs TEXT, t INTEGER, PRIMARY KEY(pj, obs));" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "SELECT 1 FROM nom_aberr WHERE pj = @p AND obs = @o AND t > CAST(strftime('%s','now') AS INTEGER) - 86400;" );
    SqlBindString( q, "@p", sId );
    SqlBindString( q, "@o", sObs );
    if( SqlStep( q ) )
        return;
    q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_aberr(pj, obs, t) VALUES(@p, @o, CAST(strftime('%s','now') AS INTEGER));" );
    SqlBindString( q, "@p", sId );
    SqlBindString( q, "@o", sObs );
    SqlStep( q );

    string sMsg;
    if( nCant == 1 )
        sMsg = "Notas algo raro en esa persona: hay un rasgo de su cuerpo que no parece del todo natural.";
    else if( nCant == 2 )
        sMsg = "Notas que esa persona tiene rasgos antinaturales. Alcanzas a distinguir " + GetSubString( sLista, 0, FindSubString( sLista, ", " ) ) + ".";
    else
        sMsg = "El cuerpo de esa persona está claramente deformado: " + sLista + ".";
    SendMessageToPC( oObs, sMsg );
}

// Percepcion (heartbeat de oPJ): los demas jugadores que ven a oPJ dentro de 60 ft tiran Spot contra su disfraz (una sola vez por
// disfraz) y reciben el aviso de /nombre (una vez por hora) si le ven como Desconocido.
void RDO_nomPercibir( object oPJ );
void RDO_nomPercibir( object oPJ ) {
    if( !RDO_nomActivo() || GetIsDM( oPJ ) )
        return;
    if( RDO_nomForma( oPJ ) != "" ) { // transformado: solo se refresca a quien gana o pierde Vision Verdadera
        object o = GetFirstPC();
        while( GetIsObjectValid( o ) ) {
            if( o != oPJ && !GetIsDM( o ) && GetArea( o ) == GetArea( oPJ )
                && GetLocalString( o, "RDOn_" + RDO_nomId( oPJ ) ) != RDO_nomNombreVisible( oPJ, o ) )
                RDO_nomAplicar( oPJ, o );
            o = GetNextPC();
        }
        return;
    }
    string sTok = GetLocalString( oPJ, "RDOdisfTok" );
    string sId = RDO_nomId( oPJ );
    object oArea = GetArea( oPJ );
    object d = GetFirstPC();
    while( GetIsObjectValid( d ) ) {
        if( d != oPJ && !GetIsDM( d ) && GetArea( d ) == oArea && GetDistanceBetween( d, oPJ ) <= RDO_NOM_DISTANCIA && GetObjectSeen( oPJ, d ) ) {
            if( sTok != "" && GetLocalString( d, "RDOt_" + sId ) != sTok ) {
                SetLocalString( d, "RDOt_" + sId, sTok );
                if( RDO_nomTirada( sId, RDO_nomId( d ) ) == -1 ) {
                    int bGano = d20() + GetSkillRank( SKILL_SPOT, d ) >= d20() + GetSkillRank( RDO_NOM_SKILL_DISFRAZ, oPJ );
                    sqlquery q = SqlPrepareQueryCampaign( RDO_NOM_DB, "INSERT OR REPLACE INTO nom_vencido(pj, obs, gano) VALUES(@p, @o, @g);" );
                    SqlBindString( q, "@p", sId );
                    SqlBindString( q, "@o", RDO_nomId( d ) );
                    SqlBindInt( q, "@g", bGano );
                    SqlStep( q );
                    if( bGano ) {
                        RDO_nomAplicar( oPJ, d );
                        if( GetLocalString( d, "RDOn_" + sId ) == "" )
                            SendMessageToPC( d, "Notas que alguien lleva un disfraz, pero no sabes quien es." );
                        else
                            SendMessageToPC( d, "Ves a traves de un disfraz: reconoces a " + GetLocalString( d, "RDOn_" + sId ) + "." );
                    }
                }
            }
            // (12/2026) dotes aberrantes; el disfraz las tapa salvo que el observador lo haya vencido
            if( sTok == "" || RDO_nomTirada( sId, RDO_nomId( d ) ) == 1 )
                RDO_nomDeformidades( oPJ, d );
            // aviso de /nombre si lo ve como Desconocido
            if( GetLocalString( d, "RDOn_" + sId ) == "" && !GetLocalInt( d, "RDOnomAviso" ) ) {
                SendMessageToPC( d, "Ves a alguien que no conoces. Para ponerle un nombre, escribe /nombre y elige al jugador con el cursor." );
                SetLocalInt( d, "RDOnomAviso", TRUE );
                DelayCommand( RDO_NOM_AVISO_ESPERA, DeleteLocalInt( d, "RDOnomAviso" ) );
            }
        }
        d = GetNextPC();
    }
}
