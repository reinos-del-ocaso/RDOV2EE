/************************ Misiones de NPC (qst) ***********************************
Package: Misiones de NPC
Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC".

Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje
(o al lider del grupo) y le pide matar a un jefe en una zona vacia de su CR, a no mas de
10 areas de distancia. La zona sube a CR +2 y el encuentro se genera de antemano, sin
refuerzos. Hay 30 minutos para matarlo y volver. Al entregar se cobran entre 1000 y 1500 de
XP (la caceria, el doble y un botin) (mas oro, como la varita de premios de DM) y se puede regatear. La fama es persistente.

Enganches (todos de una linea):
  heartbeat_inc     -> QST_heartbeatPJ( oPC )
  mod_ondeath       -> QST_onMuertePJ( pjMatado )
  mod_onmoduleload  -> QST_onModuleLoad()
  spc_inc           -> marca "completada" a quien recibe XP del jefe (variables QSTid / QSTest)
  rs_sgeinterface   -> captura de las criaturas generadas (variable de area QSTcapt)
Scripts propios: qst_onconv (dialogo temporal del NPC), qst_nui (evento NUI del modulo).

Variables locales (se pierden con el reinicio del modulo, a proposito):
  PJ:   QSTid (string), QSTest (1 en mision, 2 completada), QSTnpc (object),
        QSTnpcPend (oferta pendiente), QSTreloj (segundos acumulados), QSTenfriar
  NPC:  QSTid, QSTestado (1 llamando, 2 ventana abierta, 3 mision activa), QSTpj, QSTdueno,
        QSTarea, QSTjefe, QSTforma, QSTcr, QSTinicio, QSTfin, QSTconvOrig
  Area: QSTid, QSTjefe, QSTcrOrig, QSTftaOrig, QSTpmcrOrig, QSTcN / QSTc<n> (criaturas del encuentro)
Persistentes: tabla qst_pj de la base de campana "rdo_misiones" (database/rdo_misiones.sqlite3),
  clave = CD key publica + "|" + nombre exacto. Columnas: fama, reloj (segundos acumulados hacia la
  proxima mision) y visto (hora unix del ultimo guardado). Al entrar, el tiempo desconectado desde
  "visto" se suma al reloj (1/4). Se puede editar a mano con sqlite3.
*********************************************************************************/

#include "XPW_inc"
#include "RS_inc"
#include "Area_generic"
#include "nw_inc_nui"
#include "rdo_const_skill"
#include "RTG_inc"
#include "Random_inc"

/////////////////////////////// configuracion ////////////////////////////////////

const string QST_DB                 = "rdo_misiones";
const string QST_DIARIO             = "rdo_mision";   // diario (module.jrl): "rdo_mision" 2 cumplida / 3 fallida; "rdo_mision1".."rdo_mision10" 1 activa
const int    QST_MAX_ACTIVAS        = 10;    // misiones (ofertas incluidas) a la vez en todo el modulo; cada una usa una ranura del diario
const int    QST_TOKEN_BASE         = 61000; // tokens 61000 + ranura*10 + 1..5: NPC, jefe, zona, area del NPC, minutos restantes (los usa module.jrl)
const int    QST_ESPERA             = 3600;  // reloj necesario para una mision (1 hora); al aceptar el reloj vuelve
                                             // a un valor entre 0 y -QST_ESPERA_AZAR, asi la espera es de 1 a 2 horas
const int    QST_ESPERA_AZAR        = 3600;  // segundos extra al azar de espera (0..1 hora)
const int    QST_DIVISOR_OFFLINE    = 4;     // el tiempo desconectado cuenta 1/4
const int    QST_PLAZO              = 1800;  // segundos para matar al jefe y volver (30 minutos)
const int    QST_ESPERA_ATENCION    = 210;   // segundos que el NPC llama antes de rendirse
const int    QST_ENFRIAMIENTO       = 300;   // segundos sin buscar NPC tras rechazar o ignorar
const int    QST_PROB_BUSCAR        = 10;    // % por chequeo (cada 30 s) de buscar NPC cuando el reloj llego
const float  QST_DIST_NPC           = 20.0;  // metros maximos al NPC que llama
const int    QST_DIST_AREAS         = 10;    // areas maximas de distancia a la zona de la mision
const int    QST_SUBA_CR            = 2;     // CR que sube la zona durante la mision
const int    QST_INTENTOS_ENCUENTRO = 4;     // intentos de generar un encuentro de jefe acorde (cada uno sortea de nuevo solo o grupo)
const float  QST_FAE_MIN            = 0.8;   // poder aceptado del encuentro generado, relativo al buscado (1.0)
const float  QST_FAE_MAX            = 1.25;
const int    QST_PROB_JEFE_SOLO     = 70;    // % de las misiones de jefe en que el encuentro es una sola criatura (con el poder de todo el encuentro)
const int    QST_DIST_SGE           = 4;
// Mision de caceria: cazar N criaturas en un grupo de areas conectadas (no toca las areas).
const int    QST_PROB_CAZA          = 30;    // % de las ofertas que son de caceria (el resto, de jefe)
const int    QST_PLAZO_CAZA         = 3600;  // segundos para cazar y volver (60 minutos)
const int    QST_CAZA_CR_MAS = 2;   // caceria: el CR de las areas sube 1 a este valor mientras dura
const int    QST_CAZA_DIST_SGE = 2; // caceria: el SGE "inusual" se toma de areas a hasta estos mapas del grupo
const int    QST_CAZA_MIN_AREAS     = 4;     // areas minimas del grupo
const int    QST_CAZA_MAX_AREAS     = 6;     // areas maximas del grupo
const int    QST_CAZA_GRUPOS_MIN    = 7;     // N = criaturas promedio por encuentro x grupos sorteados (7 a 10)
const int    QST_CAZA_GRUPOS_MAX    = 10;     // el encuentro puede venir del SGE de cualquier area a esta distancia de la zona
const float  QST_FACTOR_PREMIO      = 2.0;   // multiplica la XP y el botin del encuentro de la mision
const int    QST_XP_MIN             = 1000;  // XP al entregar una mision de jefe: al azar entre MIN y MAX (la fama sube lo mismo)
const int    QST_XP_MAX             = 1500;
const int    QST_FACTOR_XP_CAZA     = 2;     // la caceria da el doble (2000 a 3000) y ademas botin para quien la acepto
const float  QST_CAZA_TOKENS_BOTIN  = 5.0;   // botin de la caceria: como el de un ultimo refuerzo (x5), con el CR de la mision
const int    QST_FAMA_NOMBRE        = 5;     // nivel de fama desde el que te llaman por tu nombre
const int    QST_FAMA_TITULO        = 10;    // nivel de fama desde el que te llaman Lord/Lady + apellido
const string QST_SONDA              = "rata001";
// Modo depuracion: las CD keys publicas de la tabla qst_debug (base de campana "rdo_misiones") reciben
// mensajes de diagnostico cada 30 s y saltean el reloj, el enfriamiento y el sorteo. Se lee cada 30 s.

/////////////////////////////// utilidades /////////////////////////////////////

void QST_dbg( object pc, string sMsg );
int QST_ahora();

// TRUE si la CD key del PJ esta en la tabla qst_debug (modo depuracion). El resultado se guarda 30 s en el PJ.
int QST_esDebug( object pc );
int QST_esDebug( object pc ) {
    int nAhora = QST_ahora();
    if( GetLocalInt( pc, "QSTdbgHasta" ) > nAhora )
        return GetLocalInt( pc, "QSTdbg" );
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_debug(cdkey TEXT PRIMARY KEY);" ) );
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT 1 FROM qst_debug WHERE cdkey = @k;" );
    SqlBindString( q, "@k", GetPCPublicCDKey( pc ) );
    int bDebug = SqlStep( q );
    SetLocalInt( pc, "QSTdbg", bDebug );
    SetLocalInt( pc, "QSTdbgHasta", nAhora + 30 );
    return bDebug;
}

void QST_dbg( object pc, string sMsg ) {
    if( QST_esDebug( pc ) )
        SendMessageToPC( pc, "[QST] " + sMsg );
}

// Segundos desde 1970 (reloj del servidor).
int QST_ahora();
int QST_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    SqlStep( q );
    return SqlGetInt( q, 0 );
}

string QST_clave( object pc );
string QST_clave( object pc ) {
    return GetPCPublicCDKey( pc ) + "|" + GetName( pc );
}

int QST_nivelPj( object pc );
int QST_nivelPj( object pc ) {
    return GetHitDice( pc ) + GetLocalInt( pc, RDO_modificadorNivelSubraza_PN );
}

// XP que se cobra al entregar (y fama que se gana o pierde): la sorteada para la mision (1000-1500, caceria x2).
int QST_premio( object pc );
int QST_premio( object pc ) {
    int nXp = GetLocalInt( GetLocalObject( pc, "QSTnpc" ), "QSTxp" );
    return nXp > 0 ? nXp : ( QST_XP_MIN + QST_XP_MAX ) / 2;
}

void QST_diario( object pc, int nEstado );
void QST_diario( object pc, int nEstado ) {
    int nSlot = GetLocalInt( pc, "QSTslot" );
    if( nEstado == 1 ) {
        if( nSlot > 0 )
            AddJournalQuestEntry( QST_DIARIO + IntToString( nSlot ), 1, pc, FALSE, FALSE, TRUE );
        return;
    }
    // al terminar se saca la entrada de la ranura (que puede reusar otra mision) y queda el resultado generico
    if( nSlot > 0 )
        RemoveJournalQuestEntry( QST_DIARIO + IntToString( nSlot ), pc, FALSE, FALSE );
    AddJournalQuestEntry( QST_DIARIO, nEstado, pc, FALSE, FALSE, TRUE );
}

// Entrada de la ranura del diario segun la fase (1 en curso, 2 volver a cobrar) y el tipo de mision.
// Entradas: 1 jefe en curso, 2 jefe cumplido, 3 caceria en curso, 4 caceria cumplida.
void QST_diarioSlot( object pc, int nFase );
void QST_diarioSlot( object pc, int nFase ) {
    int nSlot = GetLocalInt( pc, "QSTslot" );
    if( nSlot <= 0 )
        return;
    int nEntrada = nFase + ( GetLocalInt( pc, "QSTtipo" ) == 2 ? 2 : 0 );
    AddJournalQuestEntry( QST_DIARIO + IntToString( nSlot ), nEntrada, pc, FALSE, FALSE, TRUE );
}

// Grupo de la oferta: al ofrecer la mision el NPC guarda quienes estaban en el grupo de quien la recibe en ese momento
// (si estaba solo, solo el). Al aceptar, la mision se reparte unicamente entre ellos: quien se une al grupo despues no la
// recibe, y quien recibio la oferta estando solo y luego se une a un grupo no la comparte (ni se salta el reloj de ese grupo).
void QST_guardarGrupoOferta( object npc, object pc );
void QST_guardarGrupoOferta( object npc, object pc ) {
    int n = 0;
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) ) {
            SetLocalObject( npc, "QSTgrp" + IntToString( n ), m );
            n++;
        }
        m = GetNextFactionMember( pc, TRUE );
    }
    if( n == 0 ) { // no deberia pasar (pc es PJ), pero la oferta siempre incluye a quien la recibe
        SetLocalObject( npc, "QSTgrp0", pc );
        n = 1;
    }
    SetLocalInt( npc, "QSTgrpN", n );
}

int QST_estaEnGrupoOferta( object npc, object m );
int QST_estaEnGrupoOferta( object npc, object m ) {
    int n = GetLocalInt( npc, "QSTgrpN" );
    int i;
    for( i = 0; i < n; i++ )
        if( GetLocalObject( npc, "QSTgrp" + IntToString( i ) ) == m )
            return TRUE;
    return FALSE;
}

// Primera ranura libre (1..QST_MAX_ACTIVAS) o 0 si ya hay el maximo de misiones a la vez.
int QST_slotLibre();
int QST_slotLibre() {
    int n;
    for( n = 1; n <= QST_MAX_ACTIVAS; n++ )
        if( GetLocalString( GetModule(), "QSTslot" + IntToString( n ) ) == "" )
            return n;
    return 0;
}

/////////////////////////////// persistencia ////////////////////////////////////

sqlquery QST_sql( string sSql );
sqlquery QST_sql( string sSql ) {
    if( !GetLocalInt( GetModule(), "QSTtablaOk" ) ) {
        SqlStep( SqlPrepareQueryCampaign( QST_DB,
            "CREATE TABLE IF NOT EXISTS qst_pj(clave TEXT PRIMARY KEY, fama INTEGER NOT NULL DEFAULT 0, " +
            "reloj INTEGER NOT NULL DEFAULT 0, visto INTEGER NOT NULL DEFAULT 0);" ) );
        SetLocalInt( GetModule(), "QSTtablaOk", TRUE );
    }
    return SqlPrepareQueryCampaign( QST_DB, sSql );
}

// Lee fama y reloj del PJ una vez por sesion. El tiempo desconectado desde el ultimo guardado se suma al reloj.
void QST_cargarPj( object pc );
void QST_cargarPj( object pc ) {
    // Las variables locales del PJ sobreviven a salir y volver a entrar mientras el modulo no se reinicie,
    // pero el objeto del PJ es otro: asi se detecta una nueva sesion y se vuelve a leer la base.
    string sYo = ObjectToString( pc );
    if( GetLocalString( pc, "QSTcargado" ) == sYo )
        return;
    SetLocalString( pc, "QSTcargado", sYo );
    // si la mision termino mientras estaba desconectado, se limpia (sin premio ni castigo)
    string sId = GetLocalString( pc, "QSTid" );
    if( sId != "" ) {
        object npcMision = GetLocalObject( pc, "QSTnpc" );
        if( !GetIsObjectValid( npcMision ) || GetLocalString( npcMision, "QSTid" ) != sId ) {
            QST_diario( pc, 3 );
            SendMessageToPC( pc, "La misión terminó mientras no estabas." );
            DeleteLocalString( pc, "QSTid" );
            DeleteLocalInt( pc, "QSTest" );
            DeleteLocalObject( pc, "QSTnpc" );
            DeleteLocalInt( pc, "QSTslot" );
            DeleteLocalInt( pc, "QSTtipo" );
        }
    }
    sqlquery q = QST_sql( "SELECT fama, reloj, visto FROM qst_pj WHERE clave = @c;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    int nFama = 0, nReloj = 0;
    if( SqlStep( q ) ) {
        nFama = SqlGetInt( q, 0 );
        nReloj = SqlGetInt( q, 1 );
        int nVisto = SqlGetInt( q, 2 );
        int nAhora = QST_ahora();
        if( nVisto > 0 && nAhora > nVisto )
            nReloj += ( nAhora - nVisto ) / QST_DIVISOR_OFFLINE;
        if( nReloj > QST_ESPERA )
            nReloj = QST_ESPERA;
    }
    SetLocalInt( pc, "QSTfama", nFama );
    SetLocalInt( pc, "QSTreloj", nReloj );
}

void QST_guardarPj( object pc );
void QST_guardarPj( object pc ) {
    sqlquery q = QST_sql( "INSERT INTO qst_pj(clave, fama, reloj, visto) VALUES(@c, @f, @r, @v) " +
        "ON CONFLICT(clave) DO UPDATE SET fama = excluded.fama, reloj = excluded.reloj, visto = excluded.visto;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    SqlBindInt( q, "@f", GetLocalInt( pc, "QSTfama" ) );
    SqlBindInt( q, "@r", GetLocalInt( pc, "QSTreloj" ) );
    SqlBindInt( q, "@v", QST_ahora() );
    SqlStep( q );
}

/////////////////////////////// fama ///////////////////////////////////////////

int QST_getFama( object pc );
int QST_getFama( object pc ) {
    QST_cargarPj( pc );
    return GetLocalInt( pc, "QSTfama" );
}

// Nivel de fama con la tabla de XP de D&D: 2 desde 1.000, 3 desde 3.000, 4 desde 6.000...
int QST_nivelFama( int nFama );
int QST_nivelFama( int nFama ) {
    int n = 1;
    while( n < 40 && ( n * ( n + 1 ) / 2 ) * 1000 <= nFama )
        n++;
    return n;
}

void QST_sumarFama( object pc, int nDelta );
void QST_sumarFama( object pc, int nDelta ) {
    if( nDelta == 0 || !GetIsObjectValid( pc ) )
        return;
    int nAntes = QST_getFama( pc );
    int nFama = nAntes + nDelta;
    if( nFama < 0 )
        nFama = 0;
    SetLocalInt( pc, "QSTfama", nFama );
    QST_guardarPj( pc );
    if( nDelta > 0 )
        SendMessageToPC( pc, "Tu fama crece (+" + IntToString( nDelta ) + ")." );
    else
        SendMessageToPC( pc, "Tu fama se resiente (" + IntToString( nFama - nAntes ) + ")." );
    int nNivelAntes = QST_nivelFama( nAntes );
    int nNivel = QST_nivelFama( nFama );
    if( nNivel != nNivelAntes )
        SendMessageToPC( pc, "Nivel de fama: " + IntToString( nNivel ) + "." );
}

/////////////////////////////// reloj //////////////////////////////////////////

int QST_getReloj( object pc );
int QST_getReloj( object pc ) {
    QST_cargarPj( pc );
    return GetLocalInt( pc, "QSTreloj" );
}

void QST_setReloj( object pc, int nSegundos, int bGuardar );
void QST_setReloj( object pc, int nSegundos, int bGuardar ) {
    QST_cargarPj( pc );
    SetLocalInt( pc, "QSTreloj", nSegundos );
    if( bGuardar )
        QST_guardarPj( pc );
}

/////////////////////////////// grafo de areas //////////////////////////////////
// Se arma en cada arranque (mod_onmoduleload) en la base SQLite del modulo, en tandas.

// CR efectivo de los encuentros del area: el CR del area con el factor de transito (fta) aplicado, con la misma
// cuenta que RS_getDatosSGE. Las areas CR 0 (seguras) quedan en 0.
int QST_crEfectivo( object a );
int QST_crEfectivo( object a ) {
    int nCr = GetLocalInt( a, RS_crArea_PN );
    int nFta = GetLocalInt( a, RS_factorTransitoArea_PN );
    if( nCr <= 0 || nFta == 0 )
        return nCr;
    int nEf = FloatToInt( IntToFloat( nCr * ( 100 + nFta ) ) / 100.0 + 0.5 );
    return nEf < 1 ? 1 : nEf;
}

void QST_grafoArea( object a );
void QST_grafoArea( object a ) {
    object oMod = GetModule();
    string sRef = GetResRef( a );
    SetLocalObject( oMod, "QSTA_" + sRef, a );
    sqlquery q = SqlPrepareQueryObject( oMod, "INSERT OR REPLACE INTO qst_area(ref, cr, sge) VALUES(@r, @c, @s);" );
    SqlBindString( q, "@r", sRef );
    SqlBindInt( q, "@c", QST_crEfectivo( a ) ); // CR real de sus encuentros (con el fta)
    SqlBindString( q, "@s", GetLocalString( a, RS_sge_PN ) );
    SqlStep( q );
    object o = GetFirstObjectInArea( a );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ) {
            object oDest = GetTransitionTarget( o );
            if( GetIsObjectValid( oDest ) ) {
                object b = GetArea( oDest );
                if( GetIsObjectValid( b ) && b != a ) {
                    string sRefB = GetResRef( b );
                    sqlquery v = SqlPrepareQueryObject( oMod, "INSERT OR IGNORE INTO qst_vec(a, b) VALUES(@a, @b), (@b, @a);" );
                    SqlBindString( v, "@a", sRef );
                    SqlBindString( v, "@b", sRefB );
                    SqlStep( v );
                }
            }
        }
        o = GetNextObjectInArea( a );
    }
}

void QST_grafoLote( int nDesde );
void QST_grafoLote( int nDesde ) {
    object oMod = GetModule();
    int nTotal = GetLocalInt( oMod, "QSTALn" );
    int i;
    for( i = nDesde; i < nDesde + 8 && i < nTotal; i++ )
        QST_grafoArea( GetLocalObject( oMod, "QSTAL" + IntToString( i ) ) );
    if( i < nTotal )
        DelayCommand( 0.2, QST_grafoLote( i ) );
    else {
        sqlquery q = SqlPrepareQueryObject( oMod, "SELECT COUNT(*) FROM qst_vec;" );
        SqlStep( q );
        WriteTimestampedLogEntry( "QST: grafo de areas listo: " + IntToString( nTotal ) + " areas, " + IntToString( SqlGetInt( q, 0 ) / 2 ) + " conexiones." );
        SetLocalInt( oMod, "QSTgrafoListo", TRUE );
    }
}

void QST_grafoConstruir();
void QST_grafoConstruir() {
    object oMod = GetModule();
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS qst_area(ref TEXT PRIMARY KEY, cr INTEGER, sge TEXT);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS qst_vec(a TEXT, b TEXT, PRIMARY KEY(a, b));" ) );
    int n = 0;
    object a = GetFirstArea();
    while( GetIsObjectValid( a ) ) {
        SetLocalObject( oMod, "QSTAL" + IntToString( n ), a );
        n++;
        a = GetNextArea();
    }
    SetLocalInt( oMod, "QSTALn", n );
    DelayCommand( 5.0, QST_grafoLote( 0 ) ); // despues de que termine el resto del arranque
}

/////////////////////////////// zona de la mision ///////////////////////////////

// Zona vacia del CR del nivel dado (+-1), a 10 areas o menos de 'origen'. Sortea entre las 3 mejores.
object QST_buscarZona( object origen, int nNivel );
object QST_buscarZona( object origen, int nNivel ) {
    object oMod = GetModule();
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return OBJECT_INVALID;
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT a.ref, MIN(r.d) AS d FROM r JOIN qst_area a ON a.ref = r.ref " +
        "WHERE a.cr BETWEEN @lo AND @hi AND a.sge <> '' AND a.ref <> @o " +
        "GROUP BY a.ref ORDER BY MIN(r.d) + 2 * ABS(a.cr - @n) LIMIT 20;" );
    SqlBindString( q, "@o", GetResRef( origen ) );
    SqlBindInt( q, "@max", QST_DIST_AREAS );
    SqlBindInt( q, "@lo", nNivel );
    SqlBindInt( q, "@hi", nNivel + 2 );
    SqlBindInt( q, "@n", nNivel + 1 ); // prefiere el centro del rango
    object o1 = OBJECT_INVALID, o2 = OBJECT_INVALID, o3 = OBJECT_INVALID;
    int nValidas = 0;
    while( nValidas < 3 && SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( a )
            && GetLocalInt( a, RS_estado_VN ) == RS_Estado_PASIVO
            && GetLocalString( a, "QSTid" ) == ""
            && GetLocalString( a, "QSTcaza" ) == "" && !GetLocalInt( a, "QSTcazaAlt" )
            && !Area_isAPjInside( a ) ) {
            nValidas++;
            if( nValidas == 1 ) o1 = a;
            else if( nValidas == 2 ) o2 = a;
            else o3 = a;
        }
    }
    if( nValidas == 0 )
        return OBJECT_INVALID;
    int nSorteo = Random( nValidas );
    return nSorteo == 0 ? o1 : ( nSorteo == 1 ? o2 : o3 );
}

// Area de donde "vienen" las criaturas: una al azar, con spawn propio, a QST_DIST_SGE areas o menos de la zona
// (la zona misma incluida). Su SGE se ejecuta en la zona, con el CR de la zona.
object QST_elegirFuente( object zona );
object QST_elegirFuente( object zona ) {
    object oMod = GetModule();
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @z, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT DISTINCT a.ref FROM r JOIN qst_area a ON a.ref = r.ref WHERE a.sge <> '' AND a.cr > 0 ORDER BY random() LIMIT 1;" );
    SqlBindString( q, "@z", GetResRef( zona ) );
    SqlBindInt( q, "@max", QST_DIST_SGE );
    if( SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( a ) )
            return a;
    }
    return zona;
}

// Camino mas corto de 'origen' a 'destino' por el grafo de areas. Devuelve la cantidad de pasos y deja
// en la variable local del modulo "QSTcamino" los nombres de las areas (sin el origen), separados por " > ".
int QST_camino( object origen, object destino );
int QST_camino( object origen, object destino ) {
    object oMod = GetModule();
    string sDest = GetResRef( destino );
    string sCur = GetResRef( origen );
    string sCamino = "";
    int nPasos = 0;
    while( sCur != sDest && nPasos < QST_DIST_AREAS + 2 ) {
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( q, "@dest", sDest );
        SqlBindString( q, "@cur", sCur );
        SqlBindInt( q, "@max", QST_DIST_AREAS + 1 );
        if( !SqlStep( q ) )
            break;
        sCur = SqlGetString( q, 0 );
        nPasos++;
        object a = GetLocalObject( oMod, "QSTA_" + sCur );
        sCamino += ( sCamino == "" ? "" : " > " ) + GetName( a );
    }
    SetLocalString( oMod, "QSTcamino", sCamino );
    return nPasos;
}

// Ruta hasta el objetivo para el diario y el chat: " (ruta desde <area del NPC>: A > B > C)", o "" si no hay camino.
// Sale de la variable "QSTcamino" del NPC, que se guarda al ofrecer la mision (QST_camino).
string QST_rutaDiario( object npc );
string QST_rutaDiario( object npc ) {
    string sCamino = GetLocalString( npc, "QSTcamino" );
    if( sCamino == "" )
        return "";
    return " (ruta desde " + GetName( GetArea( npc ) ) + ": " + sCamino + ")";
}

// Un punto caminable al azar del area: se crea una sonda y se toma donde la deja el motor.
// Devuelve la sonda (la llamadora la destruye) u OBJECT_INVALID.
// Caster: niveles en una clase lanzadora completa (bardo, clerigo, druida, hechicero, mago, sacerdote de guerra)
// o la variable int "RScaster" = 1 en la plantilla (casters raciales: ogro mago, capataz formicida, etc.).
int QST_esCaster( object c );
int QST_esCaster( object c ) {
    if( GetLocalInt( c, "RScaster" ) )
        return TRUE;
    return GetLevelByClass( CLASS_TYPE_BARD, c ) > 0 || GetLevelByClass( CLASS_TYPE_CLERIC, c ) > 0
        || GetLevelByClass( CLASS_TYPE_DRUID, c ) > 0 || GetLevelByClass( CLASS_TYPE_SORCERER, c ) > 0
        || GetLevelByClass( CLASS_TYPE_WIZARD, c ) > 0 || GetLevelByClass( 56, c ) > 0; // 56: Warpriest
}

// Lider natural: la plantilla tiene la variable int "RSlider" = 1 (sargentos, capitanes, caciques, etc. de las
// listas que se generan con RS_generarGrupo) o es un lider "L" con seguidores (RSps) creado como criatura suelta.
int QST_esLiderNatural( object c );
int QST_esLiderNatural( object c ) {
    return GetLocalInt( c, "RSlider" ) || GetLocalString( c, "RSps" ) != "";
}

// Encuentro con grupo sin lider "L" generado por RS_generarVariado: si un lider natural o un caster es el de mayor
// nivel del grupo (o empata en el mayor nivel), lo marca como lider (QSTlider) y devuelve TRUE. Entre varios
// candidatos empatados elige uno al azar.
int QST_marcarLiderGrupo( object area, int nCapt );
int QST_marcarLiderGrupo( object area, int nCapt ) {
    if( nCapt < 2 )
        return FALSE;
    int nMax = -1;
    int i;
    for( i = 0; i < nCapt; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( GetIsObjectValid( c ) && GetHitDice( c ) > nMax )
            nMax = GetHitDice( c );
    }
    object oLider = OBJECT_INVALID;
    int nCandidatos = 0;
    for( i = 0; i < nCapt; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( GetIsObjectValid( c ) && GetHitDice( c ) == nMax && ( QST_esLiderNatural( c ) || QST_esCaster( c ) ) ) {
            nCandidatos++;
            if( Random( nCandidatos ) == 0 )
                oLider = c;
        }
    }
    if( !GetIsObjectValid( oLider ) )
        return FALSE;
    SetLocalInt( oLider, "QSTlider", TRUE );
    return TRUE;
}

object QST_sondaAzar( object area );
object QST_sondaAzar( object area ) {
    float fAncho = IntToFloat( GetAreaSize( AREA_WIDTH, area ) * 10 );
    float fAlto  = IntToFloat( GetAreaSize( AREA_HEIGHT, area ) * 10 );
    int i;
    for( i = 0; i < 5; i++ ) {
        float x = fAncho * ( 0.15 + 0.70 * IntToFloat( Random( 1000 ) ) / 1000.0 );
        float y = fAlto  * ( 0.15 + 0.70 * IntToFloat( Random( 1000 ) ) / 1000.0 );
        object oSonda = CreateObject( OBJECT_TYPE_CREATURE, QST_SONDA, Location( area, Vector( x, y, 0.0 ), 0.0 ), FALSE, "QST_sonda" );
        if( GetIsObjectValid( oSonda ) && GetArea( oSonda ) == area )
            return oSonda;
        if( GetIsObjectValid( oSonda ) )
            DestroyObject( oSonda );
    }
    return OBJECT_INVALID;
}

// Deja el area como estaba. bDestruir: borra las criaturas del encuentro que sigan vivas.
void QST_deshacerZona( object area, int bDestruir );

// Limpia el area apenas quede vacia (el sistema de spawn no tiene rutina corriendo en ella).
// Se ejecuta con OBJECT_SELF = area, para que el ciclo no muera si se va el PJ o el NPC que lo inicio.
void QST_limpiarAlVaciar( object area );
void QST_limpiarAlVaciar( object area ) {
    if( GetLocalString( area, "QSTid" ) != "" )
        return; // empezo otra mision en el area
    if( Area_isAPjInside( area ) )
        DelayCommand( 30.0, QST_limpiarAlVaciar( area ) );
    else if( GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO )
        RS_Area_clean( area );
}

void QST_deshacerZona( object area, int bDestruir );
void QST_deshacerZonaReintento( object area, string sId, int bDestruir );
void QST_deshacerZonaReintento( object area, string sId, int bDestruir ) {
    DeleteLocalInt( area, "QSTdeshacerPend" );
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, bDestruir );
}

// Deja la zona como estaba. Con PJ adentro no se toca (no se borran criaturas a la vista ni cambia el spawn):
// se reintenta cada 30 s, desde el area, hasta que quede vacia.
void QST_deshacerZona( object area, int bDestruir ) {
    if( GetLocalString( area, "QSTid" ) == "" )
        return;
    if( Area_isAPjInside( area ) ) {
        if( !GetLocalInt( area, "QSTdeshacerPend" ) ) {
            SetLocalInt( area, "QSTdeshacerPend", TRUE );
            AssignCommand( area, DelayCommand( 30.0, QST_deshacerZonaReintento( area, GetLocalString( area, "QSTid" ), bDestruir ) ) );
        }
        return;
    }
    int nCant = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < nCant; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) ) {
            if( bDestruir ) {
                SetPlotFlag( c, FALSE );
                SetImmortal( c, FALSE );
                AssignCommand( c, SetIsDestroyable( TRUE, FALSE, FALSE ) );
                DestroyObject( c, 0.2 );
            }
            else
                DeleteLocalInt( c, RS_isCleanExempt_VN ); // que la limpieza normal del area las pueda sacar
        }
        DeleteLocalObject( area, "QSTc" + IntToString( i ) );
    }
    DeleteLocalInt( area, "QSTcN" );
    SetLocalInt( area, RS_crArea_PN, GetLocalInt( area, "QSTcrOrig" ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, GetLocalInt( area, "QSTftaOrig" ) );
    DeleteLocalInt( area, "QSTftaOrig" );
    int nPmcr = GetLocalInt( area, "QSTpmcrOrig" );
    if( nPmcr == 0 )
        DeleteLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN );
    else
        SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, nPmcr );
    DeleteLocalInt( area, "QSTcrOrig" );
    DeleteLocalInt( area, "QSTpmcrOrig" );
    DeleteLocalObject( area, "QSTjefe" );
    DeleteLocalString( area, "QSTid" );
    AssignCommand( area, QST_limpiarAlVaciar( area ) );
}

// Sube el CR de la zona, le saca los refuerzos y genera el encuentro. Devuelve el jefe u OBJECT_INVALID.
object QST_prepararZona( object area, string sId, string sSge );
object QST_prepararZona( object area, string sId, string sSge ) {
    if( sSge == "" )
        return OBJECT_INVALID;
    object oSonda = QST_sondaAzar( area );
    if( !GetIsObjectValid( oSonda ) )
        return OBJECT_INVALID;

    // marcar la zona: CR efectivo (con el fta) +2 y fta en 0 mientras dura, sin refuerzos, activa (asi un PJ
    // que entre no genera el spawn inicial)
    int nCr = QST_crEfectivo( area );
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_crArea_PN, nCr + QST_SUBA_CR );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );

    // generar un encuentro forzado en la sonda y capturar las criaturas que se crean
    int nNesAntes = GetLocalInt( area, RS_numeroEncuentroSucesivo_VN );
    object oEpjAntes = GetLocalObject( area, RS_enteringPj_VN );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, -3 );
    SetLocalObject( area, RS_enteringPj_VN, oSonda );
    SetLocalFloat( area, RS_FACTOR_PREMIO_EXTRA_VN, QST_FACTOR_PREMIO );
    // Hasta QST_INTENTOS_ENCUENTRO intentos: el 70 % de las veces el SGE genera una sola criatura con el poder
    // de todo el encuentro (ver rs_sgetools); si el poder generado no es acorde (QST_FAE_MIN..QST_FAE_MAX), se
    // descarta y se vuelve a sortear entre solo y grupo. Si ningun intento sirve, no hay mision en esta zona.
    int nCapt = 0;
    int nIntento;
    int i;
    // Con grupo, el encuentro tiene que traer un lider (DVD tipo "L") o, si no, un lider natural (RSlider) o un
    // caster que sea el de mayor nivel del grupo (SGE de casters + luchadores); ese sera el jefe. Si no hay ninguno de los dos, el intento
    // falla y el siguiente sale solo.
    int bForzarSolo = FALSE;
    int bGrupo = FALSE;
    for( nIntento = 0; nIntento < QST_INTENTOS_ENCUENTRO; nIntento++ ) {
        SetLocalInt( area, "QSTcapt", TRUE );
        SetLocalInt( area, "QSTcaptN", 0 );
        SetLocalFloat( area, "QSTcaptFae", 0.0 );
        bGrupo = !bForzarSolo && Random( 100 ) >= QST_PROB_JEFE_SOLO;
        if( bGrupo )
            SetLocalInt( area, "QSTconLider", TRUE );
        else
            SetLocalInt( area, "QSTsolo", TRUE );
        ExecuteScript( sSge, area );
        int bHuboLider = GetLocalInt( area, "QSTliderHecho" );
        DeleteLocalInt( area, "QSTsolo" );
        DeleteLocalInt( area, "QSTsoloHecho" );
        DeleteLocalInt( area, "QSTconLider" );
        DeleteLocalInt( area, "QSTliderHecho" );
        DeleteLocalInt( area, "QSTcapt" );
        nCapt = GetLocalInt( area, "QSTcaptN" );
        float fFae = GetLocalFloat( area, "QSTcaptFae" );
        if( bGrupo && !bHuboLider )
            bHuboLider = QST_marcarLiderGrupo( area, nCapt );
        if( nCapt > 0 && fFae >= QST_FAE_MIN && fFae <= QST_FAE_MAX && ( !bGrupo || bHuboLider ) )
            break;
        if( bGrupo && !bHuboLider )
            bForzarSolo = TRUE;
        // no acorde: se borran las criaturas de este intento
        for( i = 0; i < nCapt; i++ ) {
            object cDesc = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
            DeleteLocalObject( area, "QSTcapt" + IntToString( i ) );
            if( GetIsObjectValid( cDesc ) ) {
                SetPlotFlag( cDesc, FALSE );
                SetImmortal( cDesc, FALSE );
                AssignCommand( cDesc, SetIsDestroyable( TRUE, FALSE, FALSE ) );
                DestroyObject( cDesc );
            }
        }
        nCapt = 0;
    }
    DeleteLocalFloat( area, "QSTcaptFae" );
    DeleteLocalFloat( area, RS_FACTOR_PREMIO_EXTRA_VN );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, nNesAntes );
    SetLocalObject( area, RS_enteringPj_VN, oEpjAntes );
    DestroyObject( oSonda );

    // registrar el encuentro y elegir al jefe: el lider (L, lider natural o caster) si lo hay; si no, el de mayor nivel (entre empatados, uno al azar)
    DeleteLocalInt( area, "QSTcaptN" );
    object oJefe = OBJECT_INVALID;
    int nNivelJefe = -1;
    int nEmpatados = 0;
    int nTimer = ( QST_PLAZO + QST_ESPERA_ATENCION ) / 6 + 30; // pulsos de 6 s fuera de combate antes de desaparecer
    int nCant = 0;
    for( i = 0; i < nCapt; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        DeleteLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( GetIsObjectValid( c ) ) {
            SetLocalObject( area, "QSTc" + IntToString( nCant ), c );
            nCant++;
            SetLocalInt( c, RS_temporizadorInactividad_LN, nTimer );
            SetLocalInt( c, RS_isCleanExempt_VN, TRUE );
            SetLocalString( c, "QSTmiembro", sId );
            SetLocalInt( c, "Boss", 1 ); // todo el encuentro con la vida completa (RS_vida_inc no la promedia)
            int nNivelC = GetHitDice( c );
            if( GetLocalInt( c, "QSTlider" ) )
                nNivelC = 1000; // con grupo, el jefe es el lider
            if( nNivelC > nNivelJefe ) {
                nNivelJefe = nNivelC;
                oJefe = c;
                nEmpatados = 1;
            }
            else if( nNivelC == nNivelJefe ) {
                nEmpatados++;
                if( Random( nEmpatados ) == 0 ) // cada empatado queda con la misma chance
                    oJefe = c;
            }
        }
    }
    SetLocalInt( area, "QSTcN", nCant );
    if( !GetIsObjectValid( oJefe ) ) {
        QST_deshacerZona( area, TRUE );
        return OBJECT_INVALID;
    }
    // jefe: vida completa (RS_vida_inc lo excluye si "Boss" esta antes de su retardo de 0,5 s), botin x5 y marca de mision
    SetLocalInt( oJefe, "Boss", 1 );
    SetLocalInt( oJefe, RS_esUltimoRefuerzo_VN, TRUE );
    SetLocalString( oJefe, "QSTid", sId );
    SetLocalObject( area, "QSTjefe", oJefe );
    return oJefe;
}

/////////////////////////////// frases ///////////////////////////////////////////

// 0: "aventurero/a", 1: nombre, 2: Lord/Lady + apellido
string QST_tratamiento( object pc, int nForma );
string QST_tratamiento( object pc, int nForma ) {
    int bMujer = GetGender( pc ) == GENDER_FEMALE;
    string sNombre = GetName( pc );
    if( nForma == 1 ) {
        int nEsp = FindSubString( sNombre, " " );
        return nEsp > 0 ? GetStringLeft( sNombre, nEsp ) : sNombre;
    }
    if( nForma == 2 ) {
        string sApellido = sNombre;
        int nEsp = FindSubString( sApellido, " " );
        while( nEsp >= 0 ) {
            sApellido = GetStringRight( sApellido, GetStringLength( sApellido ) - nEsp - 1 );
            nEsp = FindSubString( sApellido, " " );
        }
        if( sApellido == "" )
            sApellido = sNombre;
        return ( bMujer ? "Lady " : "Lord " ) + sApellido;
    }
    return bMujer ? "aventurera" : "aventurero";
}

string QST_fraseLlamado( object pc, int nForma );
string QST_fraseLlamado( object pc, int nForma ) {
    string t = QST_tratamiento( pc, nForma );
    switch( Random( 10 ) ) {
        case 0: return "¡Eh, " + t + "! ¿Tienes un momento?";
        case 1: return "¡" + t + "! Por favor, ven un segundo.";
        case 2: return "Disculpa, " + t + "... necesito tu ayuda.";
        case 3: return "¡" + t + "! ¡Por aquí!";
        case 4: return "Psst... " + t + ". Acércate, es importante.";
        case 5: return "¡" + t + ", espera! Tengo un trabajo para ti.";
        case 6: return "Perdona que te moleste, " + t + ", pero no sé a quién más recurrir.";
        case 7: return "¡Que los dioses te guíen, " + t + "! ¿Puedes escucharme?";
        case 8: return t + "... dicen que sabes manejar un arma. Tengo un problema.";
    }
    return "¡Eh, " + t + "! Hay oro de por medio, ¿te interesa?";
}

// Tirada de reconocimiento, una por mision: d20 + Saber local del NPC + nivel de fama contra 10 + Disfrazarse.
int QST_formaDeLlamar( object pc, object npc );
int QST_formaDeLlamar( object pc, object npc ) {
    int nNivelFama = QST_nivelFama( QST_getFama( pc ) );
    if( nNivelFama < QST_FAMA_NOMBRE )
        return 0;
    int nTirada = d20() + GetSkillRank( SKILL_LORE_LOCAL, npc ) + nNivelFama;
    int nCd = 10 + GetSkillRank( SKILL_DISGUISE, pc );
    if( nTirada < nCd )
        return 0;
    return nNivelFama >= QST_FAMA_TITULO ? 2 : 1;
}

/////////////////////////////// NPC que ofrece //////////////////////////////////

int QST_esNpcCandidato( object o, object pc );
int QST_esNpcCandidato( object o, object pc ) {
    return GetIsObjectValid( o )
        && !GetIsPC( o ) && !GetIsDM( o ) && !GetIsDead( o )
        && !GetIsObjectValid( GetMaster( o ) )
        && GetAssociateType( o ) == ASSOCIATE_TYPE_NONE
        && !GetLocalInt( o, "merc" )
        && GetTag( o ) != Mercenario_ES_DE_TABERNA_TAG
        && GetTag( o ) != RS_CRIATURA_TAG
        && GetLocalString( o, "QSTid" ) == ""
        && !GetIsEnemy( pc, o )
        && !IsInConversation( o )
        && GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) != "";
}

object QST_buscarNpc( object pc );
object QST_buscarNpc( object pc ) {
    int n;
    for( n = 1; n <= 8; n++ ) {
        object o = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_NOT_PC, pc, n );
        if( !GetIsObjectValid( o ) || GetDistanceBetween( o, pc ) > QST_DIST_NPC )
            break;
        if( QST_esNpcCandidato( o, pc ) )
            return o;
    }
    return OBJECT_INVALID;
}

// Devuelve el NPC a su estado normal.
// "Actividad inusual" de la caceria: mientras dura la mision, las areas del grupo generan con el CR subido
// (+1 o +2) y/o con el SGE de alguna area a hasta 2 mapas del grupo (por ejemplo, muertos vivientes si hay un
// cementerio cerca). Los valores originales del area se guardan y se restauran al terminar (QST_liberarNpc).
void QST_cazaAlterarArea( object a, int nCrMas, string sSge );
void QST_cazaAlterarArea( object a, int nCrMas, string sSge ) {
    if( !GetLocalInt( a, "QSTcazaAlt" ) ) {
        SetLocalInt( a, "QSTcazaAlt", TRUE );
        SetLocalInt( a, "QSTcazaCrOrig", GetLocalInt( a, RS_crArea_PN ) );
        SetLocalInt( a, "QSTcazaFtaOrig", GetLocalInt( a, RS_factorTransitoArea_PN ) );
        SetLocalInt( a, "QSTcazaCrEf", QST_crEfectivo( a ) );
        SetLocalString( a, "QSTcazaSgeOrig", GetLocalString( a, RS_sge_PN ) );
        // mientras dura la caceria el area genera con su CR efectivo (fta ya aplicado) y fta en 0
        SetLocalInt( a, RS_crArea_PN, GetLocalInt( a, "QSTcazaCrEf" ) );
        SetLocalInt( a, RS_factorTransitoArea_PN, 0 );
    }
    if( nCrMas > 0 )
        SetLocalInt( a, RS_crArea_PN, GetLocalInt( a, "QSTcazaCrEf" ) + nCrMas );
    if( sSge != "" )
        SetLocalString( a, RS_sge_PN, sSge );
}
void QST_cazaRestaurarArea( object a );
void QST_cazaRestaurarReintento( object a );
void QST_cazaRestaurarReintento( object a ) {
    DeleteLocalInt( a, "QSTcazaReintento" );
    QST_cazaRestaurarArea( a );
}

// Con PJ adentro no se toca: se reintenta cada 30 s hasta que el area quede vacia (corre en el area, asi no
// depende de ningun PJ ni NPC). Si mientras tanto el area vuelve a una caceria, no se restaura.
void QST_cazaRestaurarArea( object a );
void QST_cazaRestaurarArea( object a ) {
    if( !GetLocalInt( a, "QSTcazaAlt" ) || GetLocalString( a, "QSTcaza" ) != "" )
        return;
    if( Area_isAPjInside( a ) ) {
        if( !GetLocalInt( a, "QSTcazaReintento" ) ) {
            SetLocalInt( a, "QSTcazaReintento", TRUE );
            AssignCommand( a, DelayCommand( 30.0, QST_cazaRestaurarReintento( a ) ) );
        }
        return;
    }
    SetLocalInt( a, RS_crArea_PN, GetLocalInt( a, "QSTcazaCrOrig" ) );
    SetLocalInt( a, RS_factorTransitoArea_PN, GetLocalInt( a, "QSTcazaFtaOrig" ) );
    SetLocalString( a, RS_sge_PN, GetLocalString( a, "QSTcazaSgeOrig" ) );
    DeleteLocalInt( a, "QSTcazaAlt" );
    DeleteLocalInt( a, "QSTcazaCrOrig" );
    DeleteLocalInt( a, "QSTcazaFtaOrig" );
    DeleteLocalInt( a, "QSTcazaCrEf" );
    DeleteLocalString( a, "QSTcazaSgeOrig" );
}

/////////////////////////////// salvaguardas ////////////////////////////////////
// Cada ranura de mision guarda en el modulo su NPC, el tipo y las areas que toco. Si el NPC desaparece (muerto,
// destruido) sus ciclos se cortan y nada limpiaria; QST_vigilar (desde el heartbeat de cualquier PJ) detecta la
// ranura huerfana y deja las areas como estaban. Tambien limpia a los PJ que vuelven (relog) con una mision que
// ya termino mientras estaban desconectados, y las ofertas pendientes que quedaron colgadas.

void QST_slotRegistrar( int nSlot, object npc, int nTipo, object oArea, int nAreasCaza );
void QST_slotRegistrar( int nSlot, object npc, int nTipo, object oArea, int nAreasCaza ) {
    object oMod = GetModule();
    string sN = IntToString( nSlot );
    SetLocalObject( oMod, "QSTslotNpc" + sN, npc );
    SetLocalInt( oMod, "QSTslotTipo" + sN, nTipo );
    if( nTipo == 1 ) {
        SetLocalObject( oMod, "QSTslotA" + sN + "_0", oArea );
        SetLocalInt( oMod, "QSTslotAN" + sN, 1 );
    }
    else {
        int i;
        for( i = 0; i < nAreasCaza; i++ )
            SetLocalObject( oMod, "QSTslotA" + sN + "_" + IntToString( i ), GetLocalObject( npc, "QSTgrupo" + IntToString( i ) ) );
        SetLocalInt( oMod, "QSTslotAN" + sN, nAreasCaza );
    }
}

void QST_slotBorrarRegistro( int nSlot );
void QST_slotBorrarRegistro( int nSlot ) {
    object oMod = GetModule();
    string sN = IntToString( nSlot );
    int nAreas = GetLocalInt( oMod, "QSTslotAN" + sN );
    int i;
    for( i = 0; i < nAreas; i++ )
        DeleteLocalObject( oMod, "QSTslotA" + sN + "_" + IntToString( i ) );
    DeleteLocalInt( oMod, "QSTslotAN" + sN );
    DeleteLocalInt( oMod, "QSTslotTipo" + sN );
    DeleteLocalObject( oMod, "QSTslotNpc" + sN );
}

// SGE al azar de las areas a hasta QST_CAZA_DIST_SGE mapas del grupo (QSTgrupo0..n-1 en el modulo) que no use
// ninguna area del grupo. "" si no hay.
string QST_cazaSgeVecino( int nAreas );
string QST_cazaSgeVecino( int nAreas ) {
    object oMod = GetModule();
    string sRefs = "";
    string sSges = "";
    int i;
    for( i = 0; i < nAreas; i++ ) {
        object a = GetLocalObject( oMod, "QSTgrupo" + IntToString( i ) );
        string sRef = GetResRef( a );
        string sSge = GetLocalString( a, RS_sge_PN );
        if( FindSubString( sRef, "'" ) < 0 )
            sRefs += ( sRefs == "" ? "" : "," ) + "'" + sRef + "'";
        if( sSge != "" && FindSubString( sSge, "'" ) < 0 )
            sSges += ( sSges == "" ? "" : "," ) + "'" + sSge + "'";
    }
    if( sRefs == "" )
        return "";
    if( sSges == "" )
        sSges = "''";
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT ref, 0 FROM qst_area WHERE ref IN (" + sRefs + ") " +
        "UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT DISTINCT a.sge FROM r JOIN qst_area a ON a.ref = r.ref WHERE a.sge <> '' AND a.cr > 0 " +
        "AND a.sge NOT IN (" + sSges + ") ORDER BY random() LIMIT 1;" );
    SqlBindInt( q, "@max", QST_CAZA_DIST_SGE );
    if( SqlStep( q ) )
        return SqlGetString( q, 0 );
    return "";
}

void QST_liberarNpc( object npc );
void QST_liberarNpc( object npc ) {
    // caceria: las areas del grupo dejan de estar marcadas
    int nGrupo = GetLocalInt( npc, "QSTgrupoN" );
    int g;
    for( g = 0; g < nGrupo; g++ ) {
        object oG = GetLocalObject( npc, "QSTgrupo" + IntToString( g ) );
        if( GetLocalString( oG, "QSTcaza" ) == GetLocalString( npc, "QSTid" ) ) {
            DeleteLocalString( oG, "QSTcaza" );
            QST_cazaRestaurarArea( oG ); // vuelve el CR y el SGE originales
        }
        DeleteLocalObject( npc, "QSTgrupo" + IntToString( g ) );
    }
    DeleteLocalInt( npc, "QSTgrupoN" );
    DeleteLocalInt( npc, "QSTtipo" );
    DeleteLocalInt( npc, "QSTcazaN" );
    DeleteLocalInt( npc, "QSTxp" );
    DeleteLocalInt( npc, "QSTcuenta" );
    int nSlot = GetLocalInt( npc, "QSTslot" );
    if( nSlot > 0 && GetLocalString( GetModule(), "QSTslot" + IntToString( nSlot ) ) == GetLocalString( npc, "QSTid" ) ) {
        DeleteLocalString( GetModule(), "QSTslot" + IntToString( nSlot ) );
        QST_slotBorrarRegistro( nSlot );
    }
    DeleteLocalInt( npc, "QSTslot" );
    string sOrig = GetLocalString( npc, "QSTconvOrig" );
    if( GetLocalString( npc, "QSTid" ) != "" )
        SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, sOrig );
    DeleteLocalString( npc, "QSTid" );
    DeleteLocalString( npc, "QSTconvOrig" );
    DeleteLocalInt( npc, "QSTestado" );
    DeleteLocalObject( npc, "QSTpj" );
    DeleteLocalObject( npc, "QSTdueno" );
    DeleteLocalObject( npc, "QSTarea" );
    DeleteLocalObject( npc, "QSTjefe" );
    DeleteLocalInt( npc, "QSTforma" );
    DeleteLocalInt( npc, "QSTcr" );
    DeleteLocalInt( npc, "QSTinicio" );
    DeleteLocalInt( npc, "QSTfin" );
    DeleteLocalInt( npc, "QSTdist" );
    DeleteLocalString( npc, "QSTcamino" );
    DeleteLocalInt( npc, "QSTgrpN" ); // grupo de la oferta (QST_guardarGrupoOferta)
    DeleteLocalString( npc, "QSTfuente" );
}

void QST_cerrarVentanas( object pc );
void QST_cerrarVentanas( object pc ) {
    int nTok = NuiFindWindow( pc, "qst_oferta" );
    if( nTok != 0 ) NuiDestroy( pc, nTok );
    nTok = NuiFindWindow( pc, "qst_entrega" );
    if( nTok != 0 ) NuiDestroy( pc, nTok );
}

// Cancela una oferta que no se acepto. bDestruir: borra el encuentro. bOlvidalo: el NPC lo dice.
void QST_cancelarOferta( object npc, int bDestruir, int bOlvidalo );
void QST_cancelarOferta( object npc, int bDestruir, int bOlvidalo ) {
    object pc = GetLocalObject( npc, "QSTpj" );
    object area = GetLocalObject( npc, "QSTarea" );
    if( GetIsObjectValid( area ) && GetLocalString( area, "QSTid" ) == GetLocalString( npc, "QSTid" ) )
        QST_deshacerZona( area, bDestruir );
    if( GetIsObjectValid( pc ) ) {
        DeleteLocalObject( pc, "QSTnpcPend" );
        SetLocalInt( pc, "QSTenfriar", QST_ahora() + QST_ENFRIAMIENTO );
        QST_cerrarVentanas( pc );
    }
    if( bOlvidalo )
        AssignCommand( npc, SpeakString( "Olvídalo... ya no importa." ) );
    QST_liberarNpc( npc );
}

// Ciclo del NPC mientras llama (OBJECT_SELF = NPC).
void QST_cicloLlamado( string sId );
void QST_cicloLlamado( string sId ) {
    object npc = OBJECT_SELF;
    if( GetLocalString( npc, "QSTid" ) != sId )
        return;
    int nEstado = GetLocalInt( npc, "QSTestado" );
    if( nEstado != 1 && nEstado != 2 )
        return;
    object pc = GetLocalObject( npc, "QSTpj" );
    object area = GetLocalObject( npc, "QSTarea" );
    object oJefe = GetLocalObject( npc, "QSTjefe" );
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != GetArea( npc ) || GetIsDead( pc )
        || QST_ahora() - GetLocalInt( npc, "QSTinicio" ) > QST_ESPERA_ATENCION ) {
        QST_cancelarOferta( npc, TRUE, FALSE );
        return;
    }
    // con la ventana abierta, lo que pase en la zona ya no anula la oferta
    if( nEstado == 1 && GetLocalInt( npc, "QSTtipo" ) != 2 && ( Area_isAPjInside( area ) || !GetIsObjectValid( oJefe ) || GetIsDead( oJefe ) ) ) {
        QST_cancelarOferta( npc, FALSE, TRUE );
        return;
    }
    if( nEstado == 1 && !IsInConversation( npc ) ) {
        AssignCommand( npc, ClearAllActions() );
        AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
        AssignCommand( npc, SpeakString( QST_fraseLlamado( pc, GetLocalInt( npc, "QSTforma" ) ) ) );
    }
    DelayCommand( 20.0, QST_cicloLlamado( sId ) );
}

void QST_ofrecer( object pc, object npc, object area );
void QST_ofrecer( object pc, object npc, object area ) {
    int nSlot = QST_slotLibre();
    if( nSlot == 0 )
        return;
    string sId = IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    object oFuente = QST_elegirFuente( area );
    object oJefe = QST_prepararZona( area, sId, GetLocalString( oFuente, RS_sge_PN ) );
    if( !GetIsObjectValid( oJefe ) && oFuente != area ) { // si el SGE de la otra area no genero nada, el de la zona
        oFuente = area;
        oJefe = QST_prepararZona( area, sId, GetLocalString( area, RS_sge_PN ) );
    }
    if( !GetIsObjectValid( oJefe ) )
        return;
    QST_dbg( pc, "encuentro con el SGE de " + GetName( oFuente ) + " (" + GetResRef( oFuente ) + ")" );
    SetLocalInt( npc, "QSTdist", QST_camino( GetArea( npc ), area ) );
    SetLocalString( npc, "QSTcamino", GetLocalString( GetModule(), "QSTcamino" ) );
    SetLocalString( npc, "QSTfuente", oFuente == area ? "" : GetName( oFuente ) );
    SetLocalString( GetModule(), "QSTslot" + IntToString( nSlot ), sId );
    QST_slotRegistrar( nSlot, npc, 1, area, 0 );
    SetLocalInt( npc, "QSTslot", nSlot );
    SetLocalInt( npc, "QSTxp", QST_XP_MIN + Random( QST_XP_MAX - QST_XP_MIN + 1 ) );
    int nTok = QST_TOKEN_BASE + nSlot * 10;
    SetCustomToken( nTok + 1, GetName( npc ) );
    SetCustomToken( nTok + 2, GetName( oJefe ) );
    SetCustomToken( nTok + 3, GetName( area ) + QST_rutaDiario( npc ) ); // el diario dice "anda suelto por <zona> (ruta ...)"
    SetCustomToken( nTok + 4, GetName( GetArea( npc ) ) );
    SetLocalString( npc, "QSTid", sId );
    SetLocalInt( npc, "QSTestado", 1 );
    SetLocalObject( npc, "QSTpj", pc );
    QST_guardarGrupoOferta( npc, pc );
    SetLocalObject( npc, "QSTarea", area );
    SetLocalObject( npc, "QSTjefe", oJefe );
    SetLocalInt( npc, "QSTforma", QST_formaDeLlamar( pc, npc ) );
    SetLocalInt( npc, "QSTcr", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( npc, "QSTinicio", QST_ahora() );
    SetLocalString( npc, "QSTconvOrig", GetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetLocalObject( pc, "QSTnpcPend", npc );
    AssignCommand( npc, DelayCommand( 0.5, QST_cicloLlamado( sId ) ) );
}

/////////////////////////////// caceria //////////////////////////////////////////

// Busca un grupo de QST_CAZA_MIN_AREAS a QST_CAZA_MAX_AREAS areas conectadas entre si, con spawn y CR del
// nivel (+-1), a no mas de QST_DIST_AREAS de 'origen'. Las deja en las variables del modulo "QSTgrupo<i>"
// y devuelve cuantas son (0 si no hay grupo). No importa si hay jugadores en ellas.
int QST_buscarGrupoCaza( object origen, int nNivel );
int QST_buscarGrupoCaza( object origen, int nNivel ) {
    object oMod = GetModule();
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return 0;
    int nLo = nNivel; // zonas de CR nivel a nivel + 2
    if( nLo < 1 ) nLo = 1;
    // semillas al azar, lo bastante cerca para que el grupo entero quede dentro del limite
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT DISTINCT a.ref FROM r JOIN qst_area a ON a.ref = r.ref WHERE a.sge <> '' AND a.cr BETWEEN @lo AND @hi ORDER BY random() LIMIT 8;" );
    SqlBindString( q, "@o", GetResRef( origen ) );
    SqlBindInt( q, "@max", QST_DIST_AREAS - 3 );
    SqlBindInt( q, "@lo", nLo );
    SqlBindInt( q, "@hi", nNivel + 2 );
    int nSemillas = 0;
    while( SqlStep( q ) ) {
        SetLocalString( oMod, "QSTsem" + IntToString( nSemillas ), SqlGetString( q, 0 ) );
        nSemillas++;
    }
    int s;
    for( s = 0; s < nSemillas; s++ ) {
        sqlquery g = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @s, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref " +
            "JOIN qst_area a ON a.ref = v.b WHERE r.d < 3 AND a.sge <> '' AND a.cr BETWEEN @lo AND @hi) " +
            "SELECT ref FROM r GROUP BY ref ORDER BY MIN(d) LIMIT @n;" );
        SqlBindString( g, "@s", GetLocalString( oMod, "QSTsem" + IntToString( s ) ) );
        SqlBindInt( g, "@lo", nLo );
        SqlBindInt( g, "@hi", nNivel + 2 );
        SqlBindInt( g, "@n", QST_CAZA_MAX_AREAS );
        int nCant = 0;
        while( SqlStep( g ) ) {
            object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( g, 0 ) );
            if( GetIsObjectValid( a ) && GetLocalString( a, "QSTcaza" ) == "" && !GetLocalInt( a, "QSTcazaAlt" ) && GetLocalString( a, "QSTid" ) == "" ) {
                SetLocalObject( oMod, "QSTgrupo" + IntToString( nCant ), a );
                nCant++;
            }
        }
        if( nCant >= QST_CAZA_MIN_AREAS )
            return nCant;
    }
    return 0;
}

// Genera un encuentro de prueba en el area (con su SGE y su CR), cuenta las criaturas y las borra.
// Devuelve la cantidad, o -1 si no se pudo.
int QST_muestraEncuentro( object area );
int QST_muestraEncuentro( object area ) {
    string sSge = GetLocalString( area, RS_sge_PN );
    if( sSge == "" )
        return -1;
    object oSonda = QST_sondaAzar( area );
    if( !GetIsObjectValid( oSonda ) )
        return -1;
    int nNesAntes = GetLocalInt( area, RS_numeroEncuentroSucesivo_VN );
    object oEpjAntes = GetLocalObject( area, RS_enteringPj_VN );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, -3 );
    SetLocalObject( area, RS_enteringPj_VN, oSonda );
    SetLocalInt( area, "QSTcapt", TRUE );
    SetLocalInt( area, "QSTcaptN", 0 );
    ExecuteScript( sSge, area );
    DeleteLocalInt( area, "QSTcapt" );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, nNesAntes );
    SetLocalObject( area, RS_enteringPj_VN, oEpjAntes );
    DestroyObject( oSonda );
    int nCapt = GetLocalInt( area, "QSTcaptN" );
    DeleteLocalInt( area, "QSTcaptN" );
    int i;
    for( i = 0; i < nCapt; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        DeleteLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( GetIsObjectValid( c ) ) {
            SetPlotFlag( c, FALSE );
            SetImmortal( c, FALSE );
            AssignCommand( c, SetIsDestroyable( TRUE, FALSE, FALSE ) );
            DestroyObject( c );
        }
    }
    return nCapt;
}

// Ofrece una mision de caceria. Devuelve TRUE si quedo ofrecida.
int QST_ofrecerCaza( object pc, object npc, int nNivel );
int QST_ofrecerCaza( object pc, object npc, int nNivel ) {
    int nSlot = QST_slotLibre();
    if( nSlot == 0 )
        return FALSE;
    object oMod = GetModule();
    int nAreas = QST_buscarGrupoCaza( GetArea( npc ), nNivel );
    if( nAreas == 0 ) {
        QST_dbg( pc, "caceria: no hay un grupo de " + IntToString( QST_CAZA_MIN_AREAS ) + " areas conectadas de CR " + IntToString( nNivel ) + "-" + IntToString( nNivel + 2 ) );
        return FALSE;
    }
    string sId = IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );

    int i;
    // actividad inusual: CR +1/+2, SGE de un area cercana, o ambas (al azar); se aplica antes de las muestras
    int nModo = Random( 3 ); // 0 = CR, 1 = SGE vecino, 2 = ambos
    int nCrMas = nModo != 1 ? 1 + Random( QST_CAZA_CR_MAS ) : 0;
    string sSgeVecino = nModo != 0 ? QST_cazaSgeVecino( nAreas ) : "";
    if( nCrMas == 0 && sSgeVecino == "" )
        nCrMas = 1 + Random( QST_CAZA_CR_MAS );
    for( i = 0; i < nAreas; i++ )
        QST_cazaAlterarArea( GetLocalObject( oMod, "QSTgrupo" + IntToString( i ) ), nCrMas, sSgeVecino );

    // criaturas promedio por encuentro: muestras en hasta dos areas del grupo sin jugadores (para que nadie vea
    // aparecer y desaparecer criaturas); si no se puede, 4
    int nSuma = 0, nMuestras = 0;
    for( i = 0; i < nAreas && nMuestras < 2; i++ ) {
        object a = GetLocalObject( oMod, "QSTgrupo" + IntToString( i ) );
        if( !Area_isAPjInside( a ) ) {
            int n = QST_muestraEncuentro( a );
            if( n > 0 ) {
                nSuma += n;
                nMuestras++;
            }
        }
    }
    int nPromedio100 = nMuestras > 0 ? nSuma * 100 / nMuestras : 400;
    int nGrupos = QST_CAZA_GRUPOS_MIN + Random( QST_CAZA_GRUPOS_MAX - QST_CAZA_GRUPOS_MIN + 1 );
    int nObjetivo = ( nPromedio100 * nGrupos + 50 ) / 100;
    if( nObjetivo < 5 )
        nObjetivo = 5;

    // marcar las areas y guardar el grupo en el NPC
    string sNombres = "";
    for( i = 0; i < nAreas; i++ ) {
        object a = GetLocalObject( oMod, "QSTgrupo" + IntToString( i ) );
        SetLocalString( a, "QSTcaza", sId );
        SetLocalObject( npc, "QSTgrupo" + IntToString( i ), a );
        sNombres += ( i == 0 ? "" : ( i == nAreas - 1 ? " y " : ", " ) ) + GetName( a );
        DeleteLocalObject( oMod, "QSTgrupo" + IntToString( i ) );
    }
    object oPrimera = GetLocalObject( npc, "QSTgrupo0" );
    QST_dbg( pc, "caceria: actividad inusual CR+" + IntToString( nCrMas ) + ( sSgeVecino != "" ? ", sge " + sSgeVecino : "" ) );
    QST_dbg( pc, "caceria: " + IntToString( nAreas ) + " areas desde " + GetResRef( oPrimera ) + ", " + IntToString( nMuestras ) +
        " muestras, promedio " + IntToString( nPromedio100 / 100 ) + "." + IntToString( nPromedio100 % 100 ) + " x " + IntToString( nGrupos ) + " grupos = " + IntToString( nObjetivo ) );
    SetLocalInt( npc, "QSTgrupoN", nAreas );
    SetLocalString( npc, "QSTgrupoNombres", sNombres );
    SetLocalInt( npc, "QSTtipo", 2 );
    SetLocalInt( npc, "QSTxp", QST_FACTOR_XP_CAZA * ( QST_XP_MIN + Random( QST_XP_MAX - QST_XP_MIN + 1 ) ) );
    SetLocalInt( npc, "QSTcazaN", nObjetivo );
    SetLocalInt( npc, "QSTcuenta", 0 );
    SetLocalInt( npc, "QSTdist", QST_camino( GetArea( npc ), oPrimera ) );
    SetLocalString( npc, "QSTcamino", GetLocalString( oMod, "QSTcamino" ) );

    SetLocalString( oMod, "QSTslot" + IntToString( nSlot ), sId );
    QST_slotRegistrar( nSlot, npc, 2, OBJECT_INVALID, nAreas );
    SetLocalInt( npc, "QSTslot", nSlot );
    int nTok = QST_TOKEN_BASE + nSlot * 10;
    SetCustomToken( nTok + 1, GetName( npc ) );
    SetCustomToken( nTok + 2, IntToString( nObjetivo ) );
    SetCustomToken( nTok + 3, sNombres + QST_rutaDiario( npc ) ); // el diario dice "rondan por <zonas> (ruta ...)"
    SetCustomToken( nTok + 4, GetName( GetArea( npc ) ) );
    SetCustomToken( nTok + 6, "0" );
    SetLocalString( npc, "QSTid", sId );
    SetLocalInt( npc, "QSTestado", 1 );
    SetLocalObject( npc, "QSTpj", pc );
    QST_guardarGrupoOferta( npc, pc );
    SetLocalInt( npc, "QSTforma", QST_formaDeLlamar( pc, npc ) );
    SetLocalInt( npc, "QSTcr", nNivel );
    SetLocalInt( npc, "QSTinicio", QST_ahora() );
    SetLocalString( npc, "QSTconvOrig", GetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetLocalObject( pc, "QSTnpcPend", npc );
    AssignCommand( npc, DelayCommand( 0.5, QST_cicloLlamado( sId ) ) );
    return TRUE;
}

/////////////////////////////// heartbeat del PJ //////////////////////////////////

void QST_heartbeatPJ( object pc );
void QST_salirMiembro( object m, int bFallo );

// Ranuras huerfanas (el NPC ya no existe o tiene otra mision): las areas vuelven a su estado original.
void QST_vigilarSlots();
void QST_vigilarSlots() {
    object oMod = GetModule();
    int nAhora = QST_ahora();
    if( GetLocalInt( oMod, "QSTvigilado" ) > nAhora - 25 )
        return; // una vez cada 30 s para todo el modulo
    SetLocalInt( oMod, "QSTvigilado", nAhora );
    int n;
    for( n = 1; n <= QST_MAX_ACTIVAS; n++ ) {
        string sN = IntToString( n );
        string sId = GetLocalString( oMod, "QSTslot" + sN );
        if( sId == "" )
            continue;
        object npc = GetLocalObject( oMod, "QSTslotNpc" + sN );
        if( GetIsObjectValid( npc ) && GetLocalString( npc, "QSTid" ) == sId )
            continue;
        int nTipo = GetLocalInt( oMod, "QSTslotTipo" + sN );
        int nAreas = GetLocalInt( oMod, "QSTslotAN" + sN );
        int i;
        for( i = 0; i < nAreas; i++ ) {
            object a = GetLocalObject( oMod, "QSTslotA" + sN + "_" + IntToString( i ) );
            if( !GetIsObjectValid( a ) )
                continue;
            if( nTipo == 1 && GetLocalString( a, "QSTid" ) == sId )
                QST_deshacerZona( a, TRUE );
            else if( nTipo == 2 && GetLocalString( a, "QSTcaza" ) == sId ) {
                DeleteLocalString( a, "QSTcaza" );
                QST_cazaRestaurarArea( a );
            }
        }
        WriteTimestampedLogEntry( "QST: ranura " + sN + " huerfana (mision " + sId + "), areas restauradas." );
        DeleteLocalString( oMod, "QSTslot" + sN );
        QST_slotBorrarRegistro( n );
    }
}

// PJ con una mision u oferta que ya no existe (por ejemplo, termino mientras estaba desconectado).
void QST_vigilarPJ( object pc );
void QST_vigilarPJ( object pc ) {
    string sId = GetLocalString( pc, "QSTid" );
    if( sId != "" ) {
        object npc = GetLocalObject( pc, "QSTnpc" );
        if( !GetIsObjectValid( npc ) || GetLocalString( npc, "QSTid" ) != sId ) {
            int nSlot = GetLocalInt( pc, "QSTslot" );
            if( nSlot > 0 )
                RemoveJournalQuestEntry( QST_DIARIO + IntToString( nSlot ), pc, FALSE, FALSE );
            QST_salirMiembro( pc, FALSE );
            SendMessageToPC( pc, "Tu encargo ya no está vigente." );
        }
    }
    object npcPend = GetLocalObject( pc, "QSTnpcPend" );
    if( GetLocalObject( pc, "QSTnpcPend" ) != OBJECT_INVALID
        && ( !GetIsObjectValid( npcPend ) || GetLocalObject( npcPend, "QSTpj" ) != pc ) )
        DeleteLocalObject( pc, "QSTnpcPend" );
}

// Vuelve a mostrar la entrada del diario cuando cambia el minuto que se muestra, para que "Te quedan N minutos"
// avance con el reloj y no solo al matar criaturas. El texto del diario se arma al agregar la entrada, por eso
// hay que agregarla de nuevo. Se llama desde el heartbeat del PJ (cada 30 s), asi que como mucho una vez por minuto.
void QST_tokenTiempo( object npc );
void QST_refrescarDiario( object pc );
void QST_refrescarDiario( object pc ) {
    if( GetLocalString( pc, "QSTid" ) == "" )
        return;
    object npc = GetLocalObject( pc, "QSTnpc" );
    if( !GetIsObjectValid( npc ) || GetLocalString( npc, "QSTid" ) != GetLocalString( pc, "QSTid" ) || GetLocalInt( npc, "QSTestado" ) != 3 )
        return;
    int nResta = GetLocalInt( npc, "QSTfin" ) - QST_ahora();
    if( nResta < 0 )
        nResta = 0;
    int nMinutos = ( nResta + 59 ) / 60; // el mismo redondeo que muestra QST_tokenTiempo
    if( GetLocalInt( pc, "QSTdiarioMin" ) == nMinutos + 1 ) // se guarda +1: 0 significa "nunca mostrado"
        return;
    SetLocalInt( pc, "QSTdiarioMin", nMinutos + 1 );
    QST_tokenTiempo( npc );
    int nFase = GetLocalInt( pc, "QSTest" );
    if( nFase == 1 || nFase == 2 )
        QST_diarioSlot( pc, nFase );
}

void QST_heartbeatPJ( object pc ) {
    // cada 5 pulsos (30 s)
    int nTick = GetLocalInt( pc, "QSTtick" ) + 1;
    if( nTick >= 5 ) nTick = 0;
    SetLocalInt( pc, "QSTtick", nTick );
    if( nTick != 0 || GetIsDM( pc ) )
        return;
    QST_vigilarSlots();
    QST_vigilarPJ( pc );
    if( GetIsDead( pc ) )
        return;
    QST_refrescarDiario( pc );

    // el reloj corre solo sin mision activa ni oferta pendiente
    int bOcupado = GetLocalString( pc, "QSTid" ) != "" || GetIsObjectValid( GetLocalObject( pc, "QSTnpcPend" ) );
    int nReloj = QST_getReloj( pc );
    if( !bOcupado && nReloj < QST_ESPERA ) {
        nReloj += 30;
        if( nReloj > QST_ESPERA )
            nReloj = QST_ESPERA;
        int nGuardar = GetLocalInt( pc, "QSTguardarN" ) + 1; // guarda cada 10 minutos (20 chequeos)
        if( nGuardar >= 20 || nReloj >= QST_ESPERA )
            nGuardar = 0;
        SetLocalInt( pc, "QSTguardarN", nGuardar );
        QST_setReloj( pc, nReloj, nGuardar == 0 );
    }

    // solo el lider (o el PJ solo) hace los calculos
    if( bOcupado ) {
        QST_dbg( pc, "ocupado (mision u oferta pendiente)" );
        return;
    }
    if( GetFactionLeader( pc ) != pc ) {
        QST_dbg( pc, "no sos el lider del grupo; reloj " + IntToString( nReloj ) + "/" + IntToString( QST_ESPERA ) );
        return;
    }
    // modo depuracion (CD key en la tabla qst_debug): sin reloj, sin enfriamiento y sin sorteo
    int bDebug = QST_esDebug( pc );
    if( !bDebug && GetLocalInt( pc, "QSTenfriar" ) > QST_ahora() ) {
        QST_dbg( pc, "enfriamiento tras rechazar o ignorar: " + IntToString( GetLocalInt( pc, "QSTenfriar" ) - QST_ahora() ) + " s" );
        return;
    }
    object oArea = GetArea( pc );
    if( GetLocalInt( oArea, RS_crArea_PN ) != 0 ) {
        QST_dbg( pc, "area con CR " + IntToString( GetLocalInt( oArea, RS_crArea_PN ) ) + ": solo se ofrecen en areas CR 0; reloj " + IntToString( nReloj ) + "/" + IntToString( QST_ESPERA ) );
        return; // solo en ciudades y lugares seguros
    }

    // reloj del grupo = el menor de todos sus miembros; nivel = el del mas alto
    int nMin = QST_ESPERA, nCant = 0, nNivel = 0;
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) ) {
            if( GetLocalString( m, "QSTid" ) != "" )
                return; // alguien del grupo ya esta en una mision
            int nRelojM = QST_getReloj( m );
            if( nRelojM < nMin )
                nMin = nRelojM;
            nCant++;
            if( QST_nivelPj( m ) > nNivel )
                nNivel = QST_nivelPj( m );
        }
        m = GetNextFactionMember( pc, TRUE );
    }
    if( nCant == 0 || ( nMin < QST_ESPERA && !bDebug ) ) {
        QST_dbg( pc, "reloj del grupo (el menor) " + IntToString( nMin ) + "/" + IntToString( QST_ESPERA ) );
        return;
    }
    if( QST_slotLibre() == 0 ) {
        QST_dbg( pc, "elegible, pero ya hay " + IntToString( QST_MAX_ACTIVAS ) + " misiones activas en el modulo" );
        return;
    }
    // una vez ganado, el sorteo queda ganado (QSTsorteoOk) hasta que se acepte una mision; si se rechaza o se
    // ignora, solo hace falta esperar el enfriamiento
    if( !bDebug && !GetLocalInt( pc, "QSTsorteoOk" ) && Random( 100 ) >= QST_PROB_BUSCAR ) {
        QST_dbg( pc, "elegible; sorteo sin suerte (" + IntToString( QST_PROB_BUSCAR ) + "% cada 30 s)" );
        return;
    }
    SetLocalInt( pc, "QSTsorteoOk", TRUE );
    object npc = QST_buscarNpc( pc );
    if( !GetIsObjectValid( npc ) ) {
        QST_dbg( pc, "sorteo OK pero no hay NPC apto a menos de " + FloatToString( QST_DIST_NPC, 0, 0 ) + " m" );
        return;
    }
    // 30 % caceria, 70 % jefe; si la elegida no se puede, se prueba la otra
    int bCaza = Random( 100 ) < QST_PROB_CAZA;
    if( bCaza && QST_ofrecerCaza( pc, npc, nNivel ) )
        return;
    object oZona = QST_buscarZona( oArea, nNivel );
    if( !GetIsObjectValid( oZona ) && !bCaza && QST_ofrecerCaza( pc, npc, nNivel ) )
        return;
    if( !GetIsObjectValid( oZona ) ) {
        QST_dbg( pc, "NPC " + GetName( npc ) + " OK, pero no hay zona libre de CR " + IntToString( nNivel ) + "-" + IntToString( nNivel + 2 ) +
            " a " + IntToString( QST_DIST_AREAS ) + " areas o menos de " + GetResRef( oArea ) + ( GetLocalInt( GetModule(), "QSTgrafoListo" ) ? "" : " (grafo sin armar)" ) );
        return;
    }
    QST_dbg( pc, "NPC " + GetName( npc ) + ", zona " + GetName( oZona ) + " (" + GetResRef( oZona ) + ")" );
    QST_ofrecer( pc, npc, oZona );
    if( !GetIsObjectValid( GetLocalObject( pc, "QSTnpcPend" ) ) )
        QST_dbg( pc, "no se pudo generar el encuentro en la zona (sin SGE, sin lugar para la sonda o sin criaturas)" );
}

/////////////////////////////// ventanas NUI //////////////////////////////////////

json QST_retrato( object npc );
json QST_retrato( object npc ) {
    string sRetrato = GetPortraitResRef( npc );
    if( sRetrato == "" )
        sRetrato = "po_hu_m_99_";
    json jImg = NuiImage( JsonString( sRetrato + "l" ), JsonInt( NUI_ASPECT_FIT ), JsonInt( NUI_HALIGN_CENTER ), JsonInt( NUI_VALIGN_TOP ) );
    jImg = NuiWidth( jImg, 128.0 );
    return NuiHeight( jImg, 200.0 );
}

json QST_texto( string sTexto, float fAncho, float fAlto );
json QST_texto( string sTexto, float fAncho, float fAlto ) {
    json jTxt = NuiText( JsonString( sTexto ), FALSE, NUI_SCROLLBARS_AUTO ); // barra de desplazamiento solo si el texto no entra
    jTxt = NuiWidth( jTxt, fAncho );
    return NuiHeight( jTxt, fAlto );
}

json QST_boton( string sId, string sTexto, float fAncho );
json QST_boton( string sId, string sTexto, float fAncho ) {
    json jBtn = NuiId( NuiButton( JsonString( sTexto ) ), sId );
    jBtn = NuiWidth( jBtn, fAncho );
    return NuiHeight( jBtn, 34.0 );
}

string QST_minutos( int nSegundos );
string QST_minutos( int nSegundos ) {
    return IntToString( ( nSegundos + 59 ) / 60 );
}

void QST_abrirOferta( object pc, object npc );
void QST_abrirOferta( object pc, object npc ) {
    QST_cerrarVentanas( pc );
    object area = GetLocalObject( npc, "QSTarea" );
    object oJefe = GetLocalObject( npc, "QSTjefe" );
    string sTrato = QST_tratamiento( pc, GetLocalInt( npc, "QSTforma" ) );
    int nDist = GetLocalInt( npc, "QSTdist" );
    string sFuente = GetLocalString( npc, "QSTfuente" );
    string sCamino = GetLocalString( npc, "QSTcamino" );
    string sTexto =
        "Gracias por acercarte, " + sTrato + ". Necesito que alguien se encargue de " + GetName( oJefe ) +
        ", que anda suelto por " + GetName( area ) + ".";
    if( sFuente != "" )
        sTexto += " Dicen que bajó desde " + sFuente + ".";
    if( nDist > 0 ) {
        sTexto += "\n\nQueda a " + IntToString( nDist ) + ( nDist == 1 ? " zona" : " zonas" ) + " de aquí";
        if( sCamino != "" )
            sTexto += ": " + sCamino;
        sTexto += ".";
    }
    sTexto += "\n\nTienes " + QST_minutos( QST_PLAZO ) + " minutos para encargarte y volver a contármelo. " +
        "Si lo logras, sabré recompensarte como mereces.";
    if( GetLocalInt( npc, "QSTtipo" ) == 2 ) {
        sTexto =
            "Gracias por acercarte, " + sTrato + ". Hay una actividad inusual por " + GetLocalString( npc, "QSTgrupoNombres" ) +
            ". Necesito que vayas a acabar con " + IntToString( GetLocalInt( npc, "QSTcazaN" ) ) + " de los que andan por ahí.";
        if( nDist > 0 ) {
            sTexto += "\n\nQueda a " + IntToString( nDist ) + ( nDist == 1 ? " zona" : " zonas" ) + " de aquí";
            if( sCamino != "" )
                sTexto += ": " + sCamino;
            sTexto += ".";
        }
        sTexto += "\n\nTienes " + QST_minutos( QST_PLAZO_CAZA ) + " minutos para hacerlo y volver a contármelo. " +
            "Si lo logras, sabré recompensarte como mereces.";
    }

    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 440.0, 280.0 ) ) );
    json jBotones = JsonArray();
    jBotones = JsonArrayInsert( jBotones, NuiSpacer() );
    jBotones = JsonArrayInsert( jBotones, QST_boton( "qst_aceptar", "Aceptar", 120.0 ) );
    jBotones = JsonArrayInsert( jBotones, QST_boton( "qst_rechazar", "Rechazar", 120.0 ) );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jFila1 ), NuiRow( jBotones ) ) );
    json jVentana = NuiWindow( jRaiz, JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 620.0, 400.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "qst_oferta" );
    SetLocalObject( pc, "QSTnpcVentana", npc );
    SetLocalInt( npc, "QSTestado", 2 );
}

void QST_abrirEntrega( object pc, object npc );
void QST_abrirEntrega( object pc, object npc ) {
    QST_cerrarVentanas( pc );
    string sTrato = QST_tratamiento( pc, GetLocalInt( npc, "QSTforma" ) );
    int nCd = 10 + GetLocalInt( npc, "QSTcr" );
    string sTexto =
        "¡Lo lograste, " + sTrato + "! Ya corre la voz por todo el lugar.\n\n" +
        "Aquí tienes lo prometido. Te lo has ganado.";

    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, jFila1 );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_gracias",   "Gracias, ha sido un placer.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_persuadir", "[Persuadir, CD " + IntToString( nCd ) + "] Creo que merezco un poco más.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_enganar",   "[Engañar, CD " + IntToString( nCd ) + "] Esto era más difícil de lo que dijiste. Merezco una compensación.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_intimidar", "[Intimidar, CD " + IntToString( nCd ) + "] Exijo más.", 550.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "qst_entrega" );
    SetLocalObject( pc, "QSTnpcVentana", npc );
}

/////////////////////////////// aceptar, fallar, entregar //////////////////////////

void QST_cicloMision( string sId );

// Actualiza el token de los minutos que le quedan a la mision de este NPC (lo muestra el diario).
void QST_tokenTiempo( object npc );
void QST_tokenTiempo( object npc ) {
    int nSlot = GetLocalInt( npc, "QSTslot" );
    if( nSlot <= 0 )
        return;
    int nResta = GetLocalInt( npc, "QSTfin" ) - QST_ahora();
    if( nResta < 0 )
        nResta = 0;
    SetCustomToken( QST_TOKEN_BASE + nSlot * 10 + 5, IntToString( ( nResta + 59 ) / 60 ) );
}

void QST_aceptar( object pc, object npc );
void QST_aceptar( object pc, object npc ) {
    string sId = GetLocalString( npc, "QSTid" );
    if( sId == "" || GetLocalObject( npc, "QSTpj" ) != pc ) {
        SendMessageToPC( pc, "Esa oferta ya no está disponible." );
        return;
    }
    object area = GetLocalObject( npc, "QSTarea" );
    object oJefe = GetLocalObject( npc, "QSTjefe" );
    SetLocalInt( npc, "QSTestado", 3 );
    SetLocalObject( npc, "QSTdueno", pc );
    int bCaza = GetLocalInt( npc, "QSTtipo" ) == 2;
    int nPlazo = bCaza ? QST_PLAZO_CAZA : QST_PLAZO;
    SetLocalInt( npc, "QSTfin", QST_ahora() + nPlazo );
    QST_tokenTiempo( npc );
    DeleteLocalObject( pc, "QSTnpcPend" );
    string sDetalle = bCaza
        ? "Misión: acaba con " + IntToString( GetLocalInt( npc, "QSTcazaN" ) ) + " de los que rondan por " + GetLocalString( npc, "QSTgrupoNombres" ) + QST_rutaDiario( npc ) +
          " y vuelve con " + GetName( npc ) + " en menos de " + QST_minutos( nPlazo ) + " minutos."
        : "Misión: acaba con " + GetName( oJefe ) + " en " + GetName( area ) + QST_rutaDiario( npc ) +
          " y vuelve con " + GetName( npc ) + " en menos de " + QST_minutos( nPlazo ) + " minutos.";
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && !QST_estaEnGrupoOferta( npc, m ) )
            SendMessageToPC( pc, GetName( m ) + " no estaba en tu grupo cuando te ofrecieron el encargo, asi que no lo recibe." );
        else if( !GetIsDM( m ) ) {
            SetLocalString( m, "QSTid", sId );
            SetLocalInt( m, "QSTest", 1 );
            SetLocalObject( m, "QSTnpc", npc );
            SetLocalInt( m, "QSTslot", GetLocalInt( npc, "QSTslot" ) );
            SetLocalInt( m, "QSTtipo", GetLocalInt( npc, "QSTtipo" ) );
            DeleteLocalInt( m, "QSTsorteoOk" ); // al aceptar se vuelve a necesitar todo: reloj y sorteo
            QST_setReloj( m, -Random( QST_ESPERA_AZAR + 1 ), TRUE ); // proxima mision en 1 a 2 horas
            QST_diarioSlot( m, 1 );
            SetLocalInt( m, "QSTdiarioMin", ( nPlazo + 59 ) / 60 + 1 ); // el diario ya muestra el plazo completo
            SendMessageToPC( m, sDetalle );
        }
        m = GetNextFactionMember( pc, TRUE );
    }
    AssignCommand( npc, SpeakString( "¡Gracias! Te estaré esperando aquí." ) );
    AssignCommand( npc, DelayCommand( 30.0, QST_cicloMision( sId ) ) );
}

// Saca a un PJ de la mision. bFallo: diario "fallida" y pierde fama.
void QST_salirMiembro( object m, int bFallo );
void QST_salirMiembro( object m, int bFallo ) {
    if( bFallo ) {
        QST_diario( m, 3 );
        SendMessageToPC( m, "Misión fallida." );
        QST_sumarFama( m, -QST_premio( m ) );
    }
    DeleteLocalString( m, "QSTid" );
    DeleteLocalInt( m, "QSTest" );
    DeleteLocalObject( m, "QSTnpc" );
    DeleteLocalInt( m, "QSTslot" );
    DeleteLocalInt( m, "QSTtipo" );
    DeleteLocalInt( m, "QSTdiarioMin" );
}

// Termina la mision de este NPC: la zona vuelve a lo normal y el NPC queda libre.
void QST_terminar( object npc, int bDestruirEncuentro );
void QST_terminar( object npc, int bDestruirEncuentro ) {
    object area = GetLocalObject( npc, "QSTarea" );
    if( GetIsObjectValid( area ) && GetLocalString( area, "QSTid" ) == GetLocalString( npc, "QSTid" ) )
        QST_deshacerZona( area, bDestruirEncuentro );
    QST_liberarNpc( npc );
}

void QST_fallarMision( object npc, string sMotivo );
void QST_fallarMision( object npc, string sMotivo ) {
    string sId = GetLocalString( npc, "QSTid" );
    if( sId == "" )
        return;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId ) {
            SendMessageToPC( m, sMotivo );
            QST_salirMiembro( m, TRUE );
            QST_cerrarVentanas( m );
        }
        m = GetNextPC();
    }
    QST_terminar( npc, TRUE ); // el jefe desaparece si sigue vivo
}

// Ciclo del NPC durante la mision (OBJECT_SELF = NPC): vencimiento del plazo.
void QST_cicloMision( string sId ) {
    object npc = OBJECT_SELF;
    if( GetLocalString( npc, "QSTid" ) != sId || GetLocalInt( npc, "QSTestado" ) != 3 )
        return;
    if( QST_ahora() > GetLocalInt( npc, "QSTfin" ) ) {
        QST_fallarMision( npc, "Se acabó el tiempo." );
        return;
    }
    QST_tokenTiempo( npc );
    DelayCommand( 30.0, QST_cicloMision( sId ) );
}

void QST_onMuertePJ( object pc );
void QST_onMuertePJ( object pc ) {
    // oferta pendiente: se cancela
    object npcPend = GetLocalObject( pc, "QSTnpcPend" );
    if( GetIsObjectValid( npcPend ) && GetLocalObject( npcPend, "QSTpj" ) == pc )
        QST_cancelarOferta( npcPend, TRUE, FALSE );
    string sId = GetLocalString( pc, "QSTid" );
    if( sId == "" )
        return;
    object npc = GetLocalObject( pc, "QSTnpc" );
    // si muere quien acepto, falla para todos; si no, solo para el que murio
    if( GetIsObjectValid( npc ) && GetLocalObject( npc, "QSTdueno" ) == pc && GetLocalString( npc, "QSTid" ) == sId )
        QST_fallarMision( npc, "Has caído y la misión se ha perdido." );
    else {
        SendMessageToPC( pc, "Has caído y pierdes tu parte de la misión." );
        QST_salirMiembro( pc, TRUE );
    }
}

// Opcion de entrega: 0 gracias, 1 persuadir, 2 enganar, 3 intimidar.
void QST_entregar( object pc, object npc, int nOpcion );
void QST_entregar( object pc, object npc, int nOpcion ) {
    string sId = GetLocalString( npc, "QSTid" );
    if( sId == "" || GetLocalObject( npc, "QSTdueno" ) != pc || GetLocalInt( npc, "QSTestado" ) != 3 ) {
        SendMessageToPC( pc, "Esa misión ya no está activa." );
        return;
    }
    // tiene que haber al menos un PJ del grupo con el objetivo cumplido
    int bHay = FALSE;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) && !bHay ) {
        if( GetLocalString( c, "QSTid" ) == sId && GetLocalInt( c, "QSTest" ) == 2 && ( c == pc || GetFactionEqual( c, pc ) ) )
            bHay = TRUE;
        c = GetNextPC();
    }
    if( !bHay ) {
        SendMessageToPC( pc, "Todavía no has acabado con el objetivo." );
        return;
    }
    // tirada de regateo (la hace quien entrega)
    int nBonoOro = 0;
    int nDeltaFama = 0;
    int nPremioDueno = QST_premio( pc );
    string sRespuesta = "Gracias de nuevo. No lo olvidaré.";
    if( nOpcion > 0 ) {
        int nSkill = nOpcion == 1 ? SKILL_PERSUADE : ( nOpcion == 2 ? SKILL_BLUFF : SKILL_INTIMIDATE );
        int nCd = 10 + GetLocalInt( npc, "QSTcr" );
        int nDado = d20();
        int nTirada = nDado + GetSkillRank( nSkill, pc );
        int nMargen = nTirada - nCd;
        SendMessageToPC( pc, "Tirada: " + IntToString( nDado ) + " + " + IntToString( nTirada - nDado ) + " = " + IntToString( nTirada ) + " contra CD " + IntToString( nCd ) + "." );
        if( nMargen >= 0 ) {
            nBonoOro = nMargen >= 10 ? 50 : 25;
            sRespuesta = nMargen >= 10 ? "Está bien, está bien... tienes toda la razón. Toma, y algo más." : "Supongo que es justo. Toma un poco más.";
            if( nOpcion == 3 )
                nDeltaFama = -nPremioDueno / 4;
        }
        else {
            nDeltaFama = nMargen <= -10 ? -( nPremioDueno * 3 ) / 2 : -nPremioDueno;
            sRespuesta = nMargen <= -10 ? "¿Cómo te atreves? Toma lo acordado y vete. Todos sabrán de esto." : "No. Lo acordado es lo acordado.";
        }
    }
    // pagar a cada PJ del grupo que completo la mision (esten donde esten)
    int nPagados = 0;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId ) {
            if( GetLocalInt( m, "QSTest" ) == 2 && ( m == pc || GetFactionEqual( m, pc ) ) ) {
                int nXp = QST_premio( m );
                Experience_dar( m, nXp );
                int nOro = FloatToInt( IntToFloat( nXp * QST_nivelPj( m ) ) * RTG_TOKEN_VALUE_PER_CR / SPC_PREMIO_XP_NOMINAL );
                nOro += nOro * nBonoOro / 100;
                GiveGoldToCreature( m, nOro );
                SendMessageToPC( m, "Recompensa de la misión: " + IntToString( nXp ) + " de experiencia y " + IntToString( nOro ) + " de oro." );
                QST_diario( m, 2 );
                QST_sumarFama( m, nXp );
                QST_salirMiembro( m, FALSE );
                nPagados++;
            }
            else {
                SendMessageToPC( m, GetLocalInt( m, "QSTest" ) == 2
                    ? "Ya no estás en el grupo de quien entregó la misión: no recibes parte de la recompensa."
                    : "No participaste en la caza del objetivo: no recibes parte de la recompensa." );
                QST_diario( m, 3 );
                QST_salirMiembro( m, FALSE );
            }
        }
        m = GetNextPC();
    }
    // caceria: ademas un botin (como el de un ultimo refuerzo), solo para quien acepto el encargo
    if( GetLocalInt( npc, "QSTtipo" ) == 2 ) {
        RTG_determineLoot( pc, Random_generateLevel( GetLocalInt( npc, "QSTcr" ) ), QST_CAZA_TOKENS_BOTIN, OBJECT_INVALID, 0.0 );
        SendMessageToPC( pc, "Además recibes un botín por el encargo: revisa tu inventario." );
    }
    QST_sumarFama( pc, nDeltaFama );
    AssignCommand( npc, SpeakString( sRespuesta ) );
    QST_terminar( npc, FALSE );
}

// Aviso de progreso o de mision cumplida: va al chat y, un momento despues, como texto flotante sobre el PJ.
// El texto flotante se demora para que no se pierda entre los numeros de danio y XP de la muerte; el
// DelayCommand se asigna al PJ porque esto corre en el contexto de la criatura muerta, que se destruye.
void QST_avisoFlotante( object pc, string sTexto );
void QST_avisoFlotante( object pc, string sTexto ) {
    FloatingTextStringOnCreature( sTexto, pc, FALSE );
}
void QST_avisar( object pc, string sChat, string sFlotante );
void QST_avisar( object pc, string sChat, string sFlotante ) {
    SendMessageToPC( pc, sChat );
    AssignCommand( pc, DelayCommand( 1.0, QST_avisoFlotante( pc, sFlotante ) ) );
}

// Llamada (via el script qst_muerte) por el reparto de XP del sistema de premios, una vez por cada miembro
// con mision que recibe XP de la criatura. Jefe: marca "cumplida" al miembro. Caceria: cuenta la criatura una vez.
void QST_onMuerteCriatura( object criatura, object miembro );
void QST_onMuerteCriatura( object criatura, object miembro ) {
    string sId = GetLocalString( miembro, "QSTid" );
    if( sId == "" )
        return;
    // jefe de la mision
    if( GetLocalString( criatura, "QSTid" ) == sId ) {
        if( GetLocalInt( miembro, "QSTest" ) == 1 ) {
            SetLocalInt( miembro, "QSTest", 2 );
            QST_diarioSlot( miembro, 2 );
            QST_avisar( miembro, "Misión: objetivo cumplido. Vuelve con quien te lo pidió para cobrar.", "Encargo cumplido" );
        }
        return;
    }
    // caceria: criaturas del spawn en las areas de la mision, cada una cuenta una sola vez
    if( GetLocalString( GetArea( criatura ), "QSTcaza" ) != sId || GetTag( criatura ) != RS_CRIATURA_TAG || GetLocalInt( criatura, "QSTcontada" ) )
        return;
    object npc = GetLocalObject( miembro, "QSTnpc" );
    if( !GetIsObjectValid( npc ) || GetLocalString( npc, "QSTid" ) != sId || GetLocalInt( npc, "QSTestado" ) != 3 )
        return;
    SetLocalInt( criatura, "QSTcontada", TRUE );
    int nCuenta = GetLocalInt( npc, "QSTcuenta" ) + 1;
    int nObjetivo = GetLocalInt( npc, "QSTcazaN" );
    if( nCuenta > nObjetivo )
        return;
    SetLocalInt( npc, "QSTcuenta", nCuenta );
    SetCustomToken( QST_TOKEN_BASE + GetLocalInt( npc, "QSTslot" ) * 10 + 6, IntToString( nCuenta ) );
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId && GetLocalInt( m, "QSTest" ) == 1 ) {
            if( nCuenta >= nObjetivo ) {
                SetLocalInt( m, "QSTest", 2 );
                QST_diarioSlot( m, 2 );
                QST_avisar( m, "Misión: acabaste con los " + IntToString( nObjetivo ) + " que te pidieron. Vuelve con " + GetName( npc ) + " para cobrar.", "Encargo cumplido" );
            }
            else {
                QST_diarioSlot( m, 1 ); // vuelve a mostrar la entrada con el progreso
                QST_avisar( m, "Encargo: llevas " + IntToString( nCuenta ) + " de " + IntToString( nObjetivo ) + ".", "Encargo: " + IntToString( nCuenta ) + " de " + IntToString( nObjetivo ) );
            }
        }
        m = GetNextPC();
    }
}

/////////////////////////////// eventos ////////////////////////////////////////////

// Dialogo temporal del NPC marcado (script qst_onconv). OBJECT_SELF = NPC.
void QST_onConversacion();
void QST_onConversacion() {
    object npc = OBJECT_SELF;
    object oHablante = GetLastSpeaker();
    int nEstado = GetLocalInt( npc, "QSTestado" );
    if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) ) {
        if( ( nEstado == 1 || nEstado == 2 ) && oHablante == GetLocalObject( npc, "QSTpj" ) ) {
            QST_abrirOferta( oHablante, npc );
            return;
        }
        if( nEstado == 3 && oHablante == GetLocalObject( npc, "QSTdueno" ) ) {
            string sId = GetLocalString( npc, "QSTid" );
            int bListo = FALSE;
            object m = GetFirstPC();
            while( GetIsObjectValid( m ) && !bListo ) {
                if( GetLocalString( m, "QSTid" ) == sId && GetLocalInt( m, "QSTest" ) == 2 )
                    bListo = TRUE;
                m = GetNextPC();
            }
            if( bListo )
                QST_abrirEntrega( oHablante, npc );
            else if( GetLocalInt( npc, "QSTtipo" ) == 2 )
                SpeakString( "Llevas " + IntToString( GetLocalInt( npc, "QSTcuenta" ) ) + " de " + IntToString( GetLocalInt( npc, "QSTcazaN" ) ) +
                    ". Todavía te quedan " + QST_minutos( GetLocalInt( npc, "QSTfin" ) - QST_ahora() ) + " minutos." );
            else
                SpeakString( "¿Ya está hecho? Todavía te quedan " + QST_minutos( GetLocalInt( npc, "QSTfin" ) - QST_ahora() ) + " minutos." );
            return;
        }
    }
    string sOrig = GetLocalString( npc, "QSTconvOrig" );
    if( sOrig != "" )
        ExecuteScript( sOrig, npc );
}

// Evento NUI del modulo (script qst_nui).
void QST_onNui();
void QST_onNui() {
    object pc = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    string sVentana = NuiGetWindowId( pc, nTok );
    if( GetStringLeft( sVentana, 4 ) != "qst_" )
        return;
    string sTipo = NuiGetEventType();
    object npc = GetLocalObject( pc, "QSTnpcVentana" );
    if( sTipo == "close" ) {
        if( sVentana == "qst_oferta" && GetLocalInt( npc, "QSTestado" ) == 2 )
            SetLocalInt( npc, "QSTestado", 1 ); // la cerro sin elegir: sigue llamandolo
        return;
    }
    if( sTipo != "click" )
        return;
    string sElem = NuiGetEventElement();
    if( sElem == "qst_aceptar" ) {
        NuiDestroy( pc, nTok );
        QST_aceptar( pc, npc );
    }
    else if( sElem == "qst_rechazar" ) {
        NuiDestroy( pc, nTok );
        if( GetLocalObject( npc, "QSTpj" ) == pc && GetLocalInt( npc, "QSTestado" ) != 3 ) {
            AssignCommand( npc, SpeakString( "Entiendo... otra vez será." ) );
            QST_cancelarOferta( npc, TRUE, FALSE );
        }
    }
    else if( sElem == "qst_gracias" || sElem == "qst_persuadir" || sElem == "qst_enganar" || sElem == "qst_intimidar" ) {
        NuiDestroy( pc, nTok );
        int nOpcion = sElem == "qst_gracias" ? 0 : ( sElem == "qst_persuadir" ? 1 : ( sElem == "qst_enganar" ? 2 : 3 ) );
        QST_entregar( pc, npc, nOpcion );
    }
}

void QST_onModuleLoad();
void QST_onModuleLoad() {
    SetEventScript( GetModule(), EVENT_SCRIPT_MODULE_ON_NUI_EVENT, "qst_nui" );
    QST_grafoConstruir();
}
