/************************ Misiones de NPC (qst) ***********************************
Package: Misiones de NPC
Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC".

Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje
(o al lider del grupo) y le pide matar a un jefe en una zona vacia de su CR, a no mas de
10 areas de distancia. La zona sube a CR +2 y el encuentro se genera de antemano, sin
refuerzos. Hay 30 minutos (+4 por zona a mas de 5) para matarlo y volver. Al entregar se cobran entre 1000 y 1500 de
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

#include "rdo_traba_inc"
#include "rdo_ruta_inc" // (12/2026) puertas abiertas en el camino de la mision
#include "XPW_inc"
#include "RS_inc"
#include "Area_generic"
#include "nw_inc_nui"
#include "rdo_const_skill"
#include "RTG_inc"
#include "Random_inc"
#include "rdo_nwnx_inc"
#include "infamia_inc"
#include "rdo_habla_inc" // (12/2026) gesto de hablar y silencio con la ventana abierta
#include "spc_poderrel_inc" // (12/2026) nivel de party (con fantasmas) para la carreta rota
#include "cib_registro" // (12/2026) el oro de misiones cuenta para el tope de la balanza de intercambio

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
const int    QST_JEFE_DIST_MIN      = 5;     // (12/2026) desde esta distancia (en areas) el plazo del jefe crece
const int    QST_JEFE_PLAZO_EXTRA   = 240;   // (12/2026) segundos extra por cada area por encima de QST_JEFE_DIST_MIN
const int    QST_ESPERA_ATENCION    = 210;   // segundos que el NPC llama antes de rendirse
const int    QST_ENFRIAMIENTO       = 300;   // segundos sin buscar NPC tras rechazar o ignorar
const int    QST_PROB_BUSCAR        = 10;    // % por chequeo (cada 30 s) de buscar NPC cuando el reloj llego
const float  QST_DIST_NPC           = 20.0;  // metros maximos al NPC que llama
const int    QST_DIST_AREAS         = 10;    // areas maximas de distancia a la zona de la mision
const int    QST_SUBA_CR            = 2;     // CR que sube la zona durante la mision
const int    QST_INTENTOS_ENCUENTRO = 6;     // intentos de generar un encuentro de jefe acorde (cada uno sortea de nuevo solo o grupo); (12/2026) 4 -> 6 porque tambien se descartan los jefes animal/vermin
const float  QST_FAE_MIN            = 0.8;   // poder aceptado del encuentro generado, relativo al buscado (1.0)
const float  QST_FAE_MAX            = 1.25;
const int    QST_PROB_JEFE_SOLO     = 70;    // % de las misiones de jefe en que el encuentro es una sola criatura (con el poder de todo el encuentro)
const int    QST_DIST_SGE           = 4;
// Mision de caceria: cazar N criaturas en un grupo de areas conectadas (no toca las areas).
const int    QST_PROB_CAZA          = 20;    // % de las ofertas que son de caceria
const int    QST_PROB_ESCOLTA       = 20;    // % de las ofertas que son de escolta (el resto, 60 %, de jefe)
const int    QST_PROB_MSJ          = 20;    // % de las ofertas (con fama alta) que son de mensajero; jefe 40, caceria 20, escolta 20
// Escolta (QSTtipo 3): ver la seccion "escolta".
const int    QST_PLAZO_ESCOLTA      = 900;   // segundos para llegar y resolver el encargo (15 minutos)
const int    QST_ESC_PLAZO_EXTRA    = 120;   // (12/2026) segundos extra por cada area por encima de QST_ESC_DIST_MIN
const int    QST_ESC_DIST_MIN       = 4;     // el destino esta a 4 areas o mas del punto de partida
const int    QST_ESC_PROB_A         = 70;    // % variante A (reencuentro)
const int    QST_ESC_PROB_B         = 25;    // % variante B (rescate); el resto (5 %), variante C (traicion)
const int    QST_ESC_XP_A_MIN       = 500;
const int    QST_ESC_XP_A_MAX       = 750;
const int    QST_ESC_XP_BC_MIN      = 1500;
const int    QST_ESC_XP_BC_MAX      = 2250;
const string QST_ESC_SGE            = "sgehumanbandit"; // bandidos de la emboscada
const int    QST_ESC_BANDIDOS_MIN   = 4;
const int    QST_ESC_ESPERA_ATENCION = 120;  // segundos que el plebeyo llama antes de irse (al menos 2 minutos presente)
const float  QST_LLAMADO_PULSO = 6.0;        // el NPC que llama revisa cada turno si debe acercarse al PJ
const int    QST_LLAMADO_FRASE_CADA = 3;     // y habla cada tantos pulsos
const int    QST_ESC_PLAZO_ENCUENTRO = 150;  // variante A: segundos para que se encuentren antes de llevarlos junto al PJ
const int    QST_ESC_JUNTOS         = 15;    // variante A: segundos juntos antes de llevarlos junto al PJ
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
void QST_escLimpiar( object npc );
void QST_escIniciar( object npc, object pc );
int QST_ofrecerEscolta( object pc, int nNivel );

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

// Modo depuracion: tipo y subtipo de la oferta forzados desde la tabla qst_debug_forzar(cdkey, tipo, sub) de la misma base:
// tipo 1 jefe (sub 1 solo, 2 grupo), 2 caceria, 3 escolta (sub 1 A, 2 B, 3 C). 0 o sin fila: al azar. Se lee cada 30 s.
// Deja los valores en las variables del PJ QSTdbgTipo y QSTdbgSub.
void QST_dbgLeer( object pc );
void QST_dbgLeer( object pc ) {
    int nAhora = QST_ahora();
    if( GetLocalInt( pc, "QSTdbgFHasta" ) > nAhora )
        return;
    SetLocalInt( pc, "QSTdbgFHasta", nAhora + 30 );
    DeleteLocalInt( pc, "QSTdbgTipo" );
    DeleteLocalInt( pc, "QSTdbgSub" );
    if( !QST_esDebug( pc ) )
        return;
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_debug_forzar(cdkey TEXT PRIMARY KEY, tipo INTEGER NOT NULL DEFAULT 0, sub INTEGER NOT NULL DEFAULT 0);" ) );
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT tipo, sub FROM qst_debug_forzar WHERE cdkey = @k;" );
    SqlBindString( q, "@k", GetPCPublicCDKey( pc ) );
    if( SqlStep( q ) ) {
        SetLocalInt( pc, "QSTdbgTipo", SqlGetInt( q, 0 ) );
        SetLocalInt( pc, "QSTdbgSub", SqlGetInt( q, 1 ) );
    }
}

// (12/2026) Con el modo de prueba (/prueba) encendido no se ofrece nada solo: unicamente el tipo pedido con /quest.
// nDesde..nHasta: los tipos de /quest que cubre quien pregunta.
int QST_permitida( object pc, int nDesde, int nHasta );
int QST_permitida( object pc, int nDesde, int nHasta ) {
    if( !GetLocalInt( pc, "PRBactivo" ) ) // rdo_prueba_inc
        return TRUE;
    QST_dbgLeer( pc );
    int nTipo = GetLocalInt( pc, "QSTdbgTipo" );
    return nTipo >= nDesde && nTipo <= nHasta;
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
// (12/2026) Oro de una recompensa de mision: proporcional a la XP y sin depender del nivel del PJ (como la XP).
// Pedido del responsable: oro = XP x QST_ORO_POR_XP. La apuesta de Gloin (arn_inc) y el tablon siguen escalando.
const int QST_ORO_POR_XP = 2;
// (12/2026) Plazo de la mision de jefe: base + 4 minutos por cada area por encima de QST_JEFE_DIST_MIN.
void QST_ocultarJefe( object area, object oJefe ); // (12/2026) definida junto a QST_heartbeatPJ
// (12/2026) mision del nino perdido (qst_nino_inc, incluido al final)
void NIN_hablar( object pc, object nino );
void AMB_hablar( object pc, object npc ); // (12/2026) mercader ambulante (qst_amb_inc)
void CAR_pulsoPj( object pc ); // (12/2026) carreta rota (qst_car_inc)
int CAR_crear( object area, object pc, int bForzado = FALSE );
void ENC_pulsoPj( object pc ); // (12/2026) encargos del tablon (qst_enc_inc)
void ENC_cargar();
void MER_hablar( object pc, object npc ); // qst_mer_inc
void ASE_hablar( object pc, object npc ); // (12/2026) mercenario herido (qst_ase_inc)
void PER_latido( object pc ); // (12/2026) perro perdido (qst_per_inc)
void TES_latido( object pc ); // (12/2026) mapa del tesoro (qst_tes_inc)
void CUL_latido( object pc ); // (12/2026) ritual de los sectarios (qst_cul_inc)
void TES_hablarBandido( object pc, object b );
void TES_onNui( object pc, object npc, string sElem );
void PER_comentar( object npc, object pc );
void PER_hablarPerro( object pc, object dog );
void PER_abrirMonstruo( object pc, object m );
void PER_onNui( object pc, object m, string sElem );
void QST_msjCobrar( object pc, int nOpcion ); // en qst_msj_inc
void ASE_onNui( object pc, object npc, string sElem );
// (12/2026) mercenario conocido (qst_vie_inc)
void VIE_guardar( object pc, object h );
void VIE_preguntarNombre( object h );
int VIE_grupoTieneAmigo( object pc );
int VIE_tieneAmigo( object pc );
void VIE_reencuentro( object area, object pc, int bForzado );
object VIE_unirseAlGrupo( object pc, object c );
string VIE_trato( object pc );
string VIE_salvador( object pc );
void EMB_onNui( object pc, object jefe, string sElem );
// (12/2026) comerciante dudoso (qst_ddc_inc)
int DDC_ofrecer( object pc, int bForzado );
void DDC_hablar( object pc, object npc );
void DDC_onNui( object pc, object npc, string sElem );
void VIE_hablar( object pc, object h );
void VIE_onNui( object pc, object h, string sElem, int nTok );
void VIE_despedir( object h );
void NIN_onNui( object pc, object nino, string sElem );

// (12/2026) Huida: si hay un hostil a menos de 20 m (una bola de fuego), corre en sentido contrario. Nino perdido y escolta.
int QST_huirDeHostiles( object o );
int QST_huirDeHostiles( object o ) {
    object h = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, o, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( !GetIsObjectValid( h ) || GetDistanceBetween( o, h ) > 20.0 )
        return FALSE;
    AssignCommand( o, ClearAllActions( TRUE ) );
    AssignCommand( o, ActionMoveAwayFromObject( h, TRUE, 30.0 ) );
    if( QST_ahora() - GetLocalInt( o, "QSTgrito" ) >= 6 ) { // (12/2026) grita mientras escapa (nino y escolta)
        SetLocalInt( o, "QSTgrito", QST_ahora() );
        string s = "¡No me hagas daño! ¡Socorro!";
        switch( Random( 4 ) ) {
            case 0: s = "¡AAAH! ¡Aléjate, aléjate!"; break;
            case 1: s = "¡Auxilio! ¡Que alguien me ayude!"; break;
            case 2: s = "¡Nos va a matar! ¡Corre!"; break;
        }
        AssignCommand( o, SpeakString( s ) );
    }
    return TRUE;
}
// (12/2026) Jefe oculto: mientras esta oculto, el OnEnter del area pasa a qst_jefe_enter (corre el original y lo revela
// en el acto al entrar el dueno). Esto devuelve el script original.
void QST_restaurarEnter( object area );
void QST_restaurarEnter( object area ) {
    if( GetEventScript( area, EVENT_SCRIPT_AREA_ON_ENTER ) == "qst_jefe_enter" )
        SetEventScript( area, EVENT_SCRIPT_AREA_ON_ENTER, GetLocalString( area, "QSTenterOrig" ) );
    DeleteLocalString( area, "QSTenterOrig" );
}
int QST_plazoJefe( int nDist );
int QST_plazoJefe( int nDist ) {
    int nExtra = nDist - QST_JEFE_DIST_MIN;
    return QST_PLAZO + ( nExtra > 0 ? nExtra * QST_JEFE_PLAZO_EXTRA : 0 );
}

int QST_oroDeXp( int nXp );
int QST_oroDeXp( int nXp ) {
    return nXp * QST_ORO_POR_XP;
}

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
// Entradas: 1 jefe en curso, 2 jefe cumplido, 3 caceria en curso, 4 caceria cumplida, 5 escolta en curso, 6 escolta cumplida.
void QST_diarioSlot( object pc, int nFase );
void QST_diarioSlot( object pc, int nFase ) {
    int nSlot = GetLocalInt( pc, "QSTslot" );
    if( nSlot <= 0 )
        return;
    int nTipo = GetLocalInt( pc, "QSTtipo" );
    int nEntrada = nTipo == 4 ? 7 : nFase + ( nTipo == 2 ? 2 : ( nTipo == 3 ? 4 : 0 ) ); // mensajero: entrada 7 // escolta: entradas 5 (en curso) y 6 (volver a cobrar)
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
        INF_restar( pc, nDelta ); // (12/2026) ganar fama resta infamia punto por punto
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
// ---- (12/2026) rumbo de cada paso de la ruta: norte/sur/este/oeste, sube/baja, entra/sale ----

// Piso que dice el nombre del area (0 si no dice nada). En minas y mausoleos cada nivel esta mas abajo.
int QST_ordinal( string x, string sQue );
int QST_ordinal( string x, string sQue ) {
    if( FindSubString( x, "primer " + sQue ) >= 0 || FindSubString( x, "1er " + sQue ) >= 0 || FindSubString( x, "1º " + sQue ) >= 0 ) return 1;
    if( FindSubString( x, "segundo " + sQue ) >= 0 || FindSubString( x, "2do " + sQue ) >= 0 || FindSubString( x, "2º " + sQue ) >= 0 ) return 2;
    if( FindSubString( x, "tercer " + sQue ) >= 0 || FindSubString( x, "3er " + sQue ) >= 0 || FindSubString( x, "3º " + sQue ) >= 0 ) return 3;
    if( FindSubString( x, "cuarto " + sQue ) >= 0 || FindSubString( x, "4to " + sQue ) >= 0 || FindSubString( x, "4º " + sQue ) >= 0 ) return 4;
    if( FindSubString( x, "quinto " + sQue ) >= 0 || FindSubString( x, "5to " + sQue ) >= 0 || FindSubString( x, "5º " + sQue ) >= 0 ) return 5;
    if( FindSubString( x, "sexto " + sQue ) >= 0 || FindSubString( x, "6to " + sQue ) >= 0 || FindSubString( x, "6º " + sQue ) >= 0 ) return 6;
    return 0;
}

int QST_piso( object area );
int QST_piso( object area ) {
    string x = GetStringLowerCase( GetName( area ) );
    int n;
    if( FindSubString( x, "subsuelo" ) >= 0 ) {
        n = QST_ordinal( x, "subsuelo" );
        return n ? -n : -1;
    }
    if( FindSubString( x, "sótano" ) >= 0 || FindSubString( x, "sotano" ) >= 0 || FindSubString( x, "mazmorra" ) >= 0 ) return -1;
    n = QST_ordinal( x, "nivel" );
    if( n ) return -n;
    n = QST_ordinal( x, "piso" );
    if( n ) return n;
    if( FindSubString( x, "planta alta" ) >= 0 || FindSubString( x, "piso superior" ) >= 0 ) return 1;
    if( FindSubString( x, "sanctum" ) >= 0 ) return -4;
    if( FindSubString( x, "falla up" ) >= 0 ) return 1;
    if( FindSubString( x, "falla down" ) >= 0 ) return -1;
    return 0;
}

// Rumbo del paso de "a" a "b" por la puerta o transicion "o" (que esta en "a"). "" si no se puede saber.
string QST_rumbo( object a, object o, object b );
string QST_rumbo( object a, object o, object b ) {
    int nA = QST_piso( a );
    int nB = QST_piso( b );
    if( nB > nA ) return "sube";
    if( nB < nA ) return "baja";
    string sTag = GetStringLowerCase( GetTag( o ) );
    if( FindSubString( sTag, "subir" ) >= 0 || FindSubString( sTag, "arriba" ) >= 0 ) return "sube";
    if( FindSubString( sTag, "bajar" ) >= 0 || FindSubString( sTag, "abajo" ) >= 0 || FindSubString( sTag, "trampilla" ) >= 0 ) return "baja";
    int bIntA = GetIsAreaInterior( a );
    int bIntB = GetIsAreaInterior( b );
    // bajo tierra: solo si de un lado esta el exterior (entre interiores las marcas no son confiables)
    if( !bIntA && GetIsAreaAboveGround( a ) && !GetIsAreaAboveGround( b ) ) return "baja";
    if( !bIntB && GetIsAreaAboveGround( b ) && !GetIsAreaAboveGround( a ) ) return "sube";
    if( bIntB && !bIntA ) return "entra";
    if( bIntA && !bIntB ) return "sale";
    // segun en que borde del area esta la salida (+Y norte, +X este)
    float fX = IntToFloat( GetAreaSize( AREA_WIDTH, a ) ) * 5.0; // mitad del area en metros
    float fY = IntToFloat( GetAreaSize( AREA_HEIGHT, a ) ) * 5.0;
    if( fX <= 0.0 || fY <= 0.0 ) return "";
    vector v = GetPosition( o );
    float dx = ( v.x - fX ) / fX;
    float dy = ( v.y - fY ) / fY;
    if( fabs( dx ) < 0.4 && fabs( dy ) < 0.4 ) return "";
    if( fabs( dx ) > fabs( dy ) )
        return dx > 0.0 ? "este" : "oeste";
    return dy > 0.0 ? "norte" : "sur";
}

// Frase de un paso de la ruta, del area con resref sDe a la de resref sA. sAnterior = rumbo del paso previo.
string QST_rumboDe( string sDe, string sA );
string QST_rumboDe( string sDe, string sA ) {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT r FROM qst_rumbo WHERE a = @a AND b = @b;" );
    SqlBindString( q, "@a", sDe );
    SqlBindString( q, "@b", sA );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : "";
}

string QST_paso( string sRumbo, string sAnterior, string sNombre );
string QST_paso( string sRumbo, string sAnterior, string sNombre ) {
    if( sRumbo == "norte" || sRumbo == "sur" || sRumbo == "este" || sRumbo == "oeste" )
        return ( sRumbo == sAnterior ? "sigue hasta " : "al " + sRumbo + " hasta " ) + sNombre;
    if( sRumbo == "sube" ) return "sube a " + sNombre;
    if( sRumbo == "baja" ) return "baja a " + sNombre;
    if( sRumbo == "entra" ) return "entra en " + sNombre;
    if( sRumbo == "sale" ) return "sal a " + sNombre;
    return "pasa a " + sNombre;
}

void QST_grafoArea( object a ) {
    object oMod = GetModule();
    string sRef = GetResRef( a );
    SetLocalObject( oMod, "QSTA_" + sRef, a );
    sqlquery q = SqlPrepareQueryObject( oMod, "INSERT OR REPLACE INTO qst_area(ref, cr, sge, camino) VALUES(@r, @c, @s, @k);" );
    SqlBindString( q, "@r", sRef );
    SqlBindInt( q, "@c", QST_crEfectivo( a ) ); // CR real de sus encuentros (con el fta)
    SqlBindString( q, "@s", GetLocalString( a, RS_sge_PN ) );
    SqlBindInt( q, "@k", GetLocalInt( a, "RDOcamino" ) || GetLocalInt( a, RS_crArea_PN ) <= 0 || GetTag( a ) == "Mror" ); // por donde van las patrullas
    SqlStep( q );
    object o = GetFirstObjectInArea( a );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        string sTagO = GetStringLowerCase( GetTag( o ) );
        RDO_noTrabar( o ); // puertas de paso, tablones y demas objetos de uso comun
        if( GetStringLeft( sTagO, 12 ) == "puertaciudad" || GetStringLeft( sTagO, 9 ) == "puertasur" )
            SetLocalInt( a, "QSTciudad", TRUE ); // area con ciudad: no sirve de destino de escolta
        if( nTipo == OBJECT_TYPE_PLACEABLE && GetStringLeft( sTagO, 7 ) == "tablon_" ) {
            // tablon de anuncios: se vuelve usable y lo atiende el script tab_usar (eventos de tablon)
            int nTab = GetLocalInt( oMod, "TABn" );
            SetLocalObject( oMod, "TAB" + IntToString( nTab ), o );
            SetLocalInt( oMod, "TABn", nTab + 1 );
            SetUseableFlag( o, TRUE );
            SetEventScript( o, EVENT_SCRIPT_PLACEABLE_ON_USED, "tab_usar" );
        }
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
                    sqlquery r = SqlPrepareQueryObject( oMod, "INSERT INTO qst_rumbo(a, b, r) VALUES(@a, @b, @r) ON CONFLICT(a, b) DO UPDATE SET r = excluded.r WHERE r = '';" );
                    SqlBindString( r, "@a", sRef );
                    SqlBindString( r, "@b", sRefB );
                    SqlBindString( r, "@r", QST_rumbo( a, o, b ) );
                    SqlStep( r );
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
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS qst_area(ref TEXT PRIMARY KEY, cr INTEGER, sge TEXT, camino INTEGER);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS qst_vec(a TEXT, b TEXT, PRIMARY KEY(a, b));" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS qst_rumbo(a TEXT, b TEXT, r TEXT, PRIMARY KEY(a, b));" ) );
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

// (12/2026) Registro unico de areas ocupadas: un area que ya es parte de una mision (jefe QSTid, caceria QSTcaza/QSTcazaAlt, destino de escolta
// QSTescDest/QSTescApag) o de un evento de tablon (TABid) no puede ser elegida por otra mision ni por otro evento. Todo selector de areas debe usar
// esta funcion (QST_buscarZona, QST_buscarGrupoCaza, QST_escBuscarDestino y TAB_libre). bVacia: ademas sin PJ adentro.
int QST_areaLibre( object a, int bVacia = FALSE );
int QST_areaLibre( object a, int bVacia = FALSE ) {
    return GetIsObjectValid( a )
        && GetLocalString( a, "QSTid" ) == "" && GetLocalString( a, "TABid" ) == ""
        && GetLocalString( a, "QSTcaza" ) == "" && !GetLocalInt( a, "QSTcazaAlt" )
        && GetLocalString( a, "QSTescDest" ) == "" && !GetLocalInt( a, "QSTescApag" )
        && ( !bVacia || !Area_isAPjInside( a ) );
}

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
            && QST_areaLibre( a, TRUE ) ) {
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
// en la variable local del modulo "QSTcamino" los pasos con su rumbo (ver QST_paso), separados por ", ".
// (12/2026) nMax: profundidad maxima de la busqueda (0 = QST_DIST_AREAS + 1). Mas lejos devuelve 0 pasos y camino vacio.
int QST_camino( object origen, object destino, int nMax = 0 );
int QST_camino( object origen, object destino, int nMax = 0 ) {
    if( nMax <= 0 ) nMax = QST_DIST_AREAS + 1;
    object oMod = GetModule();
    string sDest = GetResRef( destino );
    string sCur = GetResRef( origen );
    string sCamino = "";
    int nPasos = 0;
    string sAnterior = "";
    while( sCur != sDest && nPasos < nMax + 1 ) {
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( q, "@dest", sDest );
        SqlBindString( q, "@cur", sCur );
        SqlBindInt( q, "@max", nMax );
        if( !SqlStep( q ) )
            break;
        string sDe = sCur;
        sCur = SqlGetString( q, 0 );
        nPasos++;
        object a = GetLocalObject( oMod, "QSTA_" + sCur );
        string sRumbo = QST_rumboDe( sDe, sCur );
        sCamino += ( sCamino == "" ? "" : ", " ) + QST_paso( sRumbo, sAnterior, GetName( a ) );
        sAnterior = sRumbo;
    }
    SetLocalString( oMod, "QSTcamino", sCamino );
    return nPasos;
}

// Ruta hasta el objetivo para el diario y el chat: " (ruta desde <area del NPC>: al norte hasta A, baja a B)", o "" si no hay camino.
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
    if( GetLocalString( area, "QSTsgeOrig" ) != "" || GetLocalString( area, RS_sge_PN ) != "" ) {
        SetLocalString( area, RS_sge_PN, GetLocalString( area, "QSTsgeOrig" ) ); // (12/2026) vuelve el SGE propio del mapa
        DeleteLocalString( area, "QSTsgeOrig" );
    }
    DeleteLocalObject( area, "QSTjefe" );
    DeleteLocalInt( area, "QSToculto" ); // (12/2026) jefe oculto de la mision
    int nOc = GetLocalInt( area, "QSTocN" );
    for( i = 0; i < nOc; i++ )
        DeleteLocalObject( area, "QSToc" + IntToString( i ) );
    DeleteLocalInt( area, "QSTocN" );
    QST_restaurarEnter( area );
    DeleteLocalString( area, "QSTid" );
    AssignCommand( area, QST_limpiarAlVaciar( area ) );
}

// (12/2026) Grupos extra en la zona del jefe (mision de BOSS y eventos de tablon): encuentros comunes del SGE con el CR
// propio de la zona (sin el +2 del jefe), sin marca de jefe, sin refuerzo de botin y sin captura, separados del jefe y entre si.
// Se llama con el CR de la zona sin subir y los refuerzos en -100. No se usa con jefe forzado solo (dragon), escolta ni debug solo.
const int    QST_GRUPOS_EXTRA_MIN = 2;      // de 2 a 3 grupos
const int    QST_GRUPOS_EXTRA_MAX = 3;
const float  QST_GRUPOS_SEPARACION = 25.0;  // metros minimos entre encuentros (del jefe y entre si)
const int    QST_GRUPOS_INTENTOS = 4;       // si el RS deja un grupo muy cerca, se borra y se sortea de nuevo (hasta 4 veces; si no, ese grupo se omite)

void QST_gruposExtra( object area, string sSge, location lJefe );
void QST_gruposExtra( object area, string sSge, location lJefe ) {
    if( GetLocalInt( area, "QSTforzarSolo" ) || GetLocalInt( area, "QSTforzarGrupo" ) || GetLocalInt( area, "QSTdbgSolo" )
        || GetLocalInt( area, "QSTcrForzado" ) > 0 )
        return;
    float fAncho = IntToFloat( GetAreaSize( AREA_WIDTH, area ) * 10 );
    float fAlto  = IntToFloat( GetAreaSize( AREA_HEIGHT, area ) * 10 );
    int nNesAntes = GetLocalInt( area, RS_numeroEncuentroSucesivo_VN );
    object oEpjAntes = GetLocalObject( area, RS_enteringPj_VN );
    vector vPrev0 = GetPositionFromLocation( lJefe );
    vector vPrev1 = vPrev0; // puntos ya ocupados ademas del jefe (los 2 ultimos grupos)
    vector vPrev2 = vPrev0;
    int nGrupos = QST_GRUPOS_EXTRA_MIN + Random( QST_GRUPOS_EXTRA_MAX - QST_GRUPOS_EXTRA_MIN + 1 );
    int g;
    object oJefe = GetLocalObject( area, "QSTjefe" );
    location lBoss = GetIsObjectValid( oJefe ) ? GetLocation( oJefe ) : lJefe;
    for( g = 0; g < nGrupos; g++ ) {
        int nIntento;
        for( nIntento = 0; nIntento < QST_GRUPOS_INTENTOS; nIntento++ ) {
            // de 8 puntos al azar, el que mas se aleja del jefe y de los grupos ya puestos
            vector vMejor = vPrev0;
            float fMejor = -1.0;
            int c;
            int bSalida = GetLocalInt( area, "QSTmsjSalidaOk" );
            for( c = 0; c < ( bSalida ? 24 : 8 ); c++ ) {
                vector v = Vector( fAncho * ( 0.15 + 0.70 * IntToFloat( Random( 1000 ) ) / 1000.0 ),
                                   fAlto  * ( 0.15 + 0.70 * IntToFloat( Random( 1000 ) ) / 1000.0 ), 0.0 );
                float fD = GetDistanceBetweenLocations( Location( area, v, 0.0 ), lBoss );
                if( g >= 1 ) {
                    float fD1 = GetDistanceBetweenLocations( Location( area, v, 0.0 ), Location( area, vPrev1, 0.0 ) );
                    if( fD1 < fD )
                        fD = fD1;
                }
                if( g >= 2 ) {
                    float fD2 = GetDistanceBetweenLocations( Location( area, v, 0.0 ), Location( area, vPrev2, 0.0 ) );
                    if( fD2 < fD )
                        fD = fD2;
                }
                // mensajero: entre los separados, el mas cercano a la salida
                if( bSalida && fD >= QST_GRUPOS_SEPARACION )
                    fD = 100000.0 - GetDistanceBetweenLocations( Location( area, v, 0.0 ), GetLocalLocation( area, "QSTmsjSalida" ) );
                if( fD > fMejor ) {
                    fMejor = fD;
                    vMejor = v;
                }
            }
            object oSonda = CreateObject( OBJECT_TYPE_CREATURE, QST_SONDA, Location( area, vMejor, 0.0 ), FALSE, "QST_sonda" );
            if( !GetIsObjectValid( oSonda ) )
                continue;
            if( GetArea( oSonda ) != area ) {
                DestroyObject( oSonda );
                continue;
            }
            SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, -3 );
            SetLocalObject( area, RS_enteringPj_VN, oSonda );
            ExecuteScript( sSge, area ); // sin QSTcapt: criaturas comunes del RS (sin Boss, sin RS_FACTOR_PREMIO_EXTRA)
            DestroyObject( oSonda );
            // (12/2026) el RS decide donde cae el grupo: se comprueba que quede lejos del jefe y de los otros grupos; si no, se borra y se reintenta
            float fMinDist = 1000.0;
            int nNuevos = 0;
            vector vCentro = Vector( 0.0, 0.0, 0.0 );
            object o = GetFirstObjectInArea( area );
            while( GetIsObjectValid( o ) ) {
                if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && !GetIsPC( o ) && !GetIsDead( o ) && GetTag( o ) == RS_CRIATURA_TAG
                    && !GetLocalInt( o, "QSTextra" ) && GetLocalString( o, "QSTmiembro" ) == "" && !GetLocalInt( o, RS_isCleanExempt_VN ) ) {
                    SetLocalInt( o, "QSTextraNuevo", TRUE );
                    nNuevos++;
                    vector vo = GetPosition( o );
                    vCentro = Vector( vCentro.x + vo.x, vCentro.y + vo.y, 0.0 );
                    float fDb = GetDistanceBetweenLocations( GetLocation( o ), lBoss );
                    if( fDb < fMinDist )
                        fMinDist = fDb;
                    if( g >= 1 ) {
                        float fD1 = GetDistanceBetweenLocations( GetLocation( o ), Location( area, vPrev1, 0.0 ) );
                        if( fD1 < fMinDist )
                            fMinDist = fD1;
                    }
                    if( g >= 2 ) {
                        float fD2 = GetDistanceBetweenLocations( GetLocation( o ), Location( area, vPrev2, 0.0 ) );
                        if( fD2 < fMinDist )
                            fMinDist = fD2;
                    }
                }
                o = GetNextObjectInArea( area );
            }
            int bBien = nNuevos > 0 && fMinDist >= QST_GRUPOS_SEPARACION;
            o = GetFirstObjectInArea( area );
            while( GetIsObjectValid( o ) ) {
                if( GetLocalInt( o, "QSTextraNuevo" ) ) {
                    DeleteLocalInt( o, "QSTextraNuevo" );
                    if( bBien )
                        SetLocalInt( o, "QSTextra", TRUE );
                    else {
                        SetLootable( o, FALSE );
                        SetPlotFlag( o, FALSE );
                        AssignCommand( o, NPC_destruirse() );
                    }
                }
                o = GetNextObjectInArea( area );
            }
            if( bBien ) {
                vPrev2 = vPrev1;
                vPrev1 = Vector( vCentro.x / IntToFloat( nNuevos ), vCentro.y / IntToFloat( nNuevos ), 0.0 );
                break;
            }
        }
    }
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, nNesAntes );
    SetLocalObject( area, RS_enteringPj_VN, oEpjAntes );
}

// Sube el CR de la zona, le saca los refuerzos y genera el encuentro. Devuelve el jefe u OBJECT_INVALID.
object QST_prepararZona( object area, string sId, string sSge );
// (12/2026) TRUE si el jefe de las nCapt criaturas capturadas (el lider o, si no hay, la de mayor nivel) es un animal o un vermin:
// esos encuentros se descartan para que el jefe sea algo mas interesante.
int QST_jefeEsBestia( object area, int nCapt );
int QST_jefeEsBestia( object area, int nCapt ) {
    object oJ = OBJECT_INVALID;
    int nMax = -1;
    int i;
    for( i = 0; i < nCapt; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( !GetIsObjectValid( c ) )
            continue;
        int n = GetLocalInt( c, "QSTlider" ) ? 1000 : GetHitDice( c );
        if( n > nMax ) {
            nMax = n;
            oJ = c;
        }
    }
    if( !GetIsObjectValid( oJ ) )
        return FALSE;
    int nRaza = GetRacialType( oJ );
    return nRaza == RACIAL_TYPE_ANIMAL || nRaza == RACIAL_TYPE_VERMIN;
}

// (12/2026) Borra las criaturas del spawn normal que ya andan por el area (las del RandomSpawn que no son de una mision), para que
// el encuentro de la mision/evento no se sume a lo que habia. Las de otra mision o evento (exentas de limpieza) no se tocan.
void QST_limpiarSpawnPrevio( object area );
void QST_limpiarSpawnPrevio( object area ) {
    object c = GetFirstObjectInArea( area );
    while( GetIsObjectValid( c ) ) {
        if( GetObjectType( c ) == OBJECT_TYPE_CREATURE && !GetIsPC( c ) && !GetIsDead( c ) && GetTag( c ) == RS_CRIATURA_TAG
            && !GetLocalInt( c, RS_isCleanExempt_VN ) && GetLocalString( c, "QSTmiembro" ) == "" ) {
            SetLootable( c, FALSE );
            AssignCommand( c, NPC_destruirse() );
        }
        c = GetNextObjectInArea( area );
    }
}

object QST_prepararZona( object area, string sId, string sSge ) {
    if( sSge == "" )
        return OBJECT_INVALID;
    object oSonda = OBJECT_INVALID;
    location lJefeLoc = GetLocalLocation( area, "QSTjefeLoc" ); // (12/2026) opcion: el jefe aparece en ese lugar (demonio del nino perdido)
    if( GetAreaFromLocation( lJefeLoc ) == area )
        oSonda = CreateObject( OBJECT_TYPE_CREATURE, QST_SONDA, lJefeLoc, FALSE, "QST_sonda" );
    if( !GetIsObjectValid( oSonda ) && GetLocalInt( area, "QSTmsjSalidaOk" ) ) // emboscada del mensajero: el jefe espera junto a la salida
        oSonda = CreateObject( OBJECT_TYPE_CREATURE, QST_SONDA, GetLocalLocation( area, "QSTmsjSalida" ), FALSE, "QST_sonda" );
    if( !GetIsObjectValid( oSonda ) )
        oSonda = QST_sondaAzar( area );
    if( !GetIsObjectValid( oSonda ) )
        return OBJECT_INVALID;
    int bSinExtras = GetLocalInt( area, "QSTsinExtras" ); // (12/2026) opcion: sin limpiar el spawn previo ni grupos extra (demonio del nino perdido)
    if( !bSinExtras )
        QST_limpiarSpawnPrevio( area ); // (12/2026) nada del spawn anterior queda sumado al encuentro

    // marcar la zona: CR efectivo (con el fta) +2 y fta en 0 mientras dura, sin refuerzos, activa (asi un PJ
    // que entre no genera el spawn inicial)
    int nCr = QST_crEfectivo( area );
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    int nForz = GetLocalInt( area, "QSTcrForzado" ); // escolta: CR de la mision en vez de +2
    SetLocalInt( area, RS_crArea_PN, nForz > 0 ? nForz : nCr + QST_SUBA_CR );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );
    // (12/2026) mientras dura, todo lo que genere el RandomSpawn en la zona (entradas, refuerzos) sale del SGE del encuentro, no del propio del mapa
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalString( area, RS_sge_PN, sSge );
    location lSondaJefe = GetLocation( oSonda );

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
    int bForzG = GetLocalInt( area, "QSTforzarGrupo" ); // escolta: grupo de al menos QST_ESC_BANDIDOS_MIN
    int nIntentos = bForzG ? 8 : QST_INTENTOS_ENCUENTRO;
    for( nIntento = 0; nIntento < nIntentos; nIntento++ ) {
        SetLocalInt( area, "QSTcapt", TRUE );
        SetLocalInt( area, "QSTcaptN", 0 );
        SetLocalFloat( area, "QSTcaptFae", 0.0 );
        bGrupo = bForzG || GetLocalInt( area, "QSTdbgGrupo" )
            || ( !bForzarSolo && !GetLocalInt( area, "QSTforzarSolo" ) && !GetLocalInt( area, "QSTdbgSolo" ) && Random( 100 ) >= QST_PROB_JEFE_SOLO );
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
        if( nCapt > 0 && fFae >= QST_FAE_MIN && fFae <= QST_FAE_MAX && ( !bGrupo || bHuboLider || bForzG ) && ( bForzG || !QST_jefeEsBestia( area, nCapt ) )
            && ( !bForzG || nCapt >= QST_ESC_BANDIDOS_MIN || nIntento == nIntentos - 1 ) )
            break;
        if( bGrupo && !bHuboLider && !bForzG )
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
    int nPlazoZona = GetLocalInt( area, "QSTplazoZona" ); // (12/2026) plazo de la mision de jefe (con el extra por distancia)
    if( nPlazoZona <= 0 ) nPlazoZona = QST_PLAZO;
    int nTimer = ( nPlazoZona + QST_ESPERA_ATENCION ) / 6 + 30; // pulsos de 6 s fuera de combate antes de desaparecer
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
    // (12/2026) otros grupos comunes en la zona, separados del jefe: salen con el CR propio de la zona, no con el subido del jefe
    SetLocalInt( area, RS_crArea_PN, nCr );
    if( !bSinExtras )
        QST_gruposExtra( area, sSge, lSondaJefe );
    SetLocalInt( area, RS_crArea_PN, nForz > 0 ? nForz : nCr + QST_SUBA_CR ); // la zona sigue subida mientras dura la mision
    // (12/2026) opcion: marca de area QSTocultarJefe (la pone quien llama, hoy solo la mision de jefe): ver QST_ocultarJefe
    if( GetLocalInt( area, "QSTocultarJefe" ) )
        QST_ocultarJefe( area, oJefe );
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

// (12/2026) Con el Kit de disfraz puesto, TRUE si el NPC igual reconoce al PJ: d20 + Saber local del NPC + nivel de fama contra
// 10 + Disfrazarse. Se tira una sola vez por mision y por puesta de disfraz. Sin disfraz siempre TRUE.
int QST_reconoce( object pc, object npc );
int QST_reconoce( object pc, object npc ) {
    string sTok = GetLocalString( pc, "RDOdisfTok" );
    if( sTok == "" )
        return TRUE;
    string sVar = "QSTrec_" + GetLocalString( npc, "QSTid" ) + GetObjectUUID( pc ) + sTok;
    int nRes = GetLocalInt( npc, sVar );
    if( !nRes ) {
        int nTirada = d20() + GetSkillRank( SKILL_LORE_LOCAL, npc ) + QST_nivelFama( QST_getFama( pc ) );
        nRes = nTirada >= 10 + GetSkillRank( SKILL_DISGUISE, pc ) ? 1 : 2; // solo Disfrazarse (igual que los guardias)
        SetLocalInt( npc, sVar, nRes );
    }
    return nRes == 1;
}

// Fama por entregar una mision: si quien la dio no reconoce al PJ disfrazado, no se entera de quien fue (tampoco suma al gremio).
void QST_famaEntrega( object pc, object npc, int nDelta );
void QST_famaEntrega( object pc, object npc, int nDelta ) {
    if( !nDelta )
        return;
    if( QST_reconoce( pc, npc ) )
        QST_sumarFama( pc, nDelta );
    else
        SendMessageToPC( pc, "No te ha reconocido bajo el disfraz: tu fama no cambia." );
}

// Tirada de reconocimiento, una por mision. (12/2026) Si el PJ tiene el Kit de disfraz puesto (RDOdisfTok, ver rdo_nom_inc) decide
// QST_reconoce (contra Disfrazarse); sin disfraz: d20 + Saber local del NPC + nivel de fama contra 10.
int QST_formaDeLlamar( object pc, object npc );
int QST_formaDeLlamar( object pc, object npc ) {
    int nNivelFama = QST_nivelFama( QST_getFama( pc ) );
    if( nNivelFama < QST_FAMA_NOMBRE )
        return 0;
    if( GetLocalString( pc, "RDOdisfTok" ) != "" ) {
        if( !QST_reconoce( pc, npc ) )
            return 0;
    }
    else if( d20() + GetSkillRank( SKILL_LORE_LOCAL, npc ) + nNivelFama < 10 )
        return 0;
    return nNivelFama >= QST_FAMA_TITULO ? 2 : 1;
}

// (12/2026) mensajero (qst_msj_inc, incluido al final)
int QST_msjOfrecer( object pc, int nNivel );
void QST_msjAceptar( object pc, object npc );
int QST_msjPlazo( object npc );
string QST_msjTextoOferta( object npc, string sTrato );
void QST_msjSinIA( object o );
void QST_msjPulso( string sId );
void QST_msjPulsoPj( object pc );
void QST_msjResultado( object pc );
void QST_msjLimpiar( object holder );
void QST_msjConversar( object pc, object npc );
void QST_msjAvanzarEmboscada( object area, object pc );
void QST_msjCruzarEmboscada( object area, object pc );
void QST_escDespedir( object o );

/////////////////////////////// NPC que ofrece //////////////////////////////////

// (12/2026) NPC que podria dar una mision (sin mirar si ya tiene una en curso).
// (12/2026) El NPC va corriendo hacia oDest (guardias que vienen a avisar, NPC que interrumpen el descanso). Se le quitan los modos de deteccion y sigilo,
// que lo vuelven lento, y se usa un movimiento forzado para que no lo interrumpa ninguna rutina propia.
void QST_correrHacia( object oNpc, object oDest, float fDist = 2.0 );
void QST_correrHacia( object oNpc, object oDest, float fDist = 2.0 ) {
    SetActionMode( oNpc, ACTION_MODE_DETECT, FALSE );
    SetActionMode( oNpc, ACTION_MODE_STEALTH, FALSE );
    AssignCommand( oNpc, ActionForceMoveToObject( oDest, TRUE, fDist, 20.0 ) );
}

// (12/2026) Puesto original del NPC. Se anota antes de moverlo y NO se pisa hasta que haya vuelto: si lo mueven varias veces
// seguidas (intentos de dormir, reclamos de mision) sigue recordando el lugar real del que salio.
void QST_guardarCasa( object npc );
void QST_guardarCasa( object npc ) {
    // cualquier vuelta en curso queda anulada
    SetLocalInt( npc, "QSTcasaGen", GetLocalInt( npc, "QSTcasaGen" ) + 1 );
    if( GetLocalInt( npc, "QSTcasaGuardada" ) )
        return;
    SetLocalLocation( npc, "QSTcasa", GetLocation( npc ) ); // posicion y orientacion
    SetLocalInt( npc, "QSTcasaGuardada", TRUE );
}

// Camina de vuelta hasta llegar (OBJECT_SELF = NPC). nGen: la vuelta se anula si despues lo mandaron a otro lado.
void QST_volverACasa( int nGen, int nIntento = 0 );
void QST_volverACasa( int nGen, int nIntento = 0 ) {
    object npc = OBJECT_SELF;
    if( nGen != GetLocalInt( npc, "QSTcasaGen" ) || !GetLocalInt( npc, "QSTcasaGuardada" ) || GetIsDead( npc ) )
        return;
    location lCasa = GetLocalLocation( npc, "QSTcasa" );
    // mientras llama con una oferta, habla o pelea, espera
    if( ( GetLocalString( npc, "QSTid" ) != "" && GetLocalInt( npc, "QSTestado" ) == 1 ) || IsInConversation( npc ) || GetIsInCombat( npc ) ) {
        DelayCommand( 10.0, QST_volverACasa( nGen, nIntento ) );
        return;
    }
    float fDist = GetDistanceBetweenLocations( GetLocation( npc ), lCasa ); // -1 si esta en otra area
    if( fDist >= 0.0 && fDist <= 1.5 ) {
        SetFacing( GetFacingFromLocation( lCasa ) );
        DeleteLocalInt( npc, "QSTcasaGuardada" );
        DeleteLocalLocation( npc, "QSTcasa" );
        return;
    }
    ClearAllActions( TRUE );
    if( nIntento >= 6 )
        ActionJumpToLocation( lCasa ); // no encuentra camino
    else
        ActionForceMoveToLocation( lCasa, FALSE, 30.0 );
    DelayCommand( 10.0, QST_volverACasa( nGen, nIntento + 1 ) );
}

// Manda al NPC a su puesto dentro de fEspera segundos.
void QST_programarVuelta( object npc, float fEspera );
void QST_programarVuelta( object npc, float fEspera ) {
    if( !GetLocalInt( npc, "QSTcasaGuardada" ) )
        return;
    int nGen = GetLocalInt( npc, "QSTcasaGen" ) + 1;
    SetLocalInt( npc, "QSTcasaGen", nGen );
    AssignCommand( npc, DelayCommand( fEspera, QST_volverACasa( nGen ) ) );
}

// (12/2026) Quien no puede caminar no da misiones: velocidad "Immobile" (WalkRate 1) o una apariencia sin distancia al correr (Armor Stand).
int QST_puedeCaminar( object o );
int QST_puedeCaminar( object o ) {
    if( GetMovementRate( o ) == 1 )
        return FALSE;
    string sCorre = Get2DAString( "appearance", "RUNDIST", GetAppearanceType( o ) );
    return sCorre == "" || StringToFloat( sCorre ) > 0.0;
}

int QST_esNpcDador( object o, object pc );
int QST_esNpcDador( object o, object pc ) {
    // (12/2026) los animales no dan misiones (el perro Midos de Benzor ofrecio una)
    int nRaza = GetRacialType( o );
    if( nRaza == RACIAL_TYPE_ANIMAL || nRaza == RACIAL_TYPE_VERMIN || nRaza == RACIAL_TYPE_BEAST )
        return FALSE;
    return GetIsObjectValid( o )
        && !GetIsPC( o ) && !GetIsDM( o ) && !GetIsDead( o )
        && !GetIsObjectValid( GetMaster( o ) )
        && GetAssociateType( o ) == ASSOCIATE_TYPE_NONE
        && !GetLocalInt( o, "merc" )
        && GetStringLeft( GetTag( o ), 6 ) != "QSTmsj" && GetTag( o ) != "QSTmensajero" // destinatarios y mensajeros no dan misiones
        && GetTag( o ) != Mercenario_ES_DE_TABERNA_TAG
        && GetTag( o ) != RS_CRIATURA_TAG
        && !GetIsEnemy( pc, o )
        && !IsInConversation( o )
        && QST_puedeCaminar( o )
        && GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) != "";
}

int QST_esNpcCandidato( object o, object pc );
int QST_esNpcCandidato( object o, object pc ) {
    return QST_esNpcDador( o, pc ) && GetLocalString( o, "QSTid" ) == "";
}

// TRUE si el PJ va en sigilo o invisible (normal o mejorada): no aparecen NPCs que den misiones.
int QST_oculto( object pc );
int QST_oculto( object pc ) {
    if( GetStealthMode( pc ) == STEALTH_MODE_ACTIVATED )
        return TRUE;
    effect e = GetFirstEffect( pc );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_INVISIBILITY || GetEffectType( e ) == EFFECT_TYPE_IMPROVEDINVISIBILITY )
            return TRUE;
        e = GetNextEffect( pc );
    }
    return FALSE;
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
    if( GetLocalInt( npc, "QSTtipo" ) == 3 )
        QST_escLimpiar( npc ); // escolta: suelta al asociado y despide a los dos plebeyos
    int bMsj = GetLocalInt( npc, "QSTtipo" ) == 4;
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
    DeleteLocalInt( npc, "QSTpulso" );
    DeleteLocalInt( npc, "QSTpulsoRec" );
    if( GetLocalInt( npc, "VIEnpc" ) ) // (12/2026) el mercenario conocido no tiene puesto: se va
        VIE_despedir( npc );
    else if( GetLocalInt( npc, "QSTtipo" ) != 3 ) {
        AssignCommand( npc, ClearAllActions( TRUE ) ); // (12/2026) si se rechaza o se rinde, deja de perseguir al PJ
        QST_programarVuelta( npc, 0.5 ); // vuelve a su puesto
    }
    else {
        DeleteLocalInt( npc, "QSTcasaGuardada" );
        DeleteLocalLocation( npc, "QSTcasa" );
    }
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
    if( bMsj ) {
        if( GetLocalInt( npc, "QSTmsjTemporal" ) )
            QST_escDespedir( npc ); // oferta rechazada o ignorada: el mensajero se va
        else
            QST_msjLimpiar( npc ); // la placa de la mision
    }
}

void QST_cerrarVentanas( object pc );
void QST_cerrarVentanas( object pc ) {
    int nTok = NuiFindWindow( pc, "qst_oferta" );
    if( nTok != 0 ) NuiDestroy( pc, nTok );
    nTok = NuiFindWindow( pc, "qst_entrega" );
    if( nTok != 0 ) NuiDestroy( pc, nTok );
    nTok = NuiFindWindow( pc, "qst_rescate" );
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
    int nTipoLl = GetLocalInt( npc, "QSTtipo" );
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != GetArea( npc ) || GetIsDead( pc )
        || QST_ahora() - GetLocalInt( npc, "QSTinicio" ) > ( nTipoLl == 3 ? QST_ESC_ESPERA_ATENCION : QST_ESPERA_ATENCION ) ) {
        QST_cancelarOferta( npc, TRUE, FALSE );
        return;
    }
    // con la ventana abierta, lo que pase en la zona ya no anula la oferta
    if( nEstado == 1 && nTipoLl != 2 && nTipoLl != 3 && nTipoLl != 4 && ( Area_isAPjInside( area ) || !GetIsObjectValid( oJefe ) || GetIsDead( oJefe ) ) ) {
        QST_cancelarOferta( npc, FALSE, TRUE );
        return;
    }
    if( nEstado == 1 && !IsInConversation( npc ) ) {
        // (12/2026) cada turno el NPC (de cualquier tipo de mision) trata de acercarse al PJ y lo persigue mientras llama
        if( GetDistanceBetween( npc, pc ) > 4.0 ) {
            QST_guardarCasa( npc );
            AssignCommand( npc, ClearAllActions( TRUE ) );
            AssignCommand( npc, ActionMoveToObject( pc, TRUE, 3.0 ) );
        }
        else if( GetCurrentAction( npc ) == ACTION_INVALID )
            AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
        int nPulso = GetLocalInt( npc, "QSTpulso" );
        SetLocalInt( npc, "QSTpulso", nPulso + 1 );
        if( nPulso % QST_LLAMADO_FRASE_CADA == 0 )
            AssignCommand( npc, SpeakString( QST_fraseLlamado( pc, GetLocalInt( npc, "QSTforma" ) ) ) );
    }
    DelayCommand( QST_LLAMADO_PULSO, QST_cicloLlamado( sId ) );
}

void QST_ofrecer( object pc, object npc, object area );
void QST_ofrecer( object pc, object npc, object area ) {
    int nSlot = QST_slotLibre();
    if( nSlot == 0 )
        return;
    string sId = IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    object oFuente = QST_elegirFuente( area );
    // modo depuracion: jefe solo (sub 1) o grupo (sub 2)
    int nSubDbg = QST_esDebug( pc ) && GetLocalInt( pc, "QSTdbgTipo" ) == 1 ? GetLocalInt( pc, "QSTdbgSub" ) : 0;
    if( nSubDbg == 1 ) SetLocalInt( area, "QSTdbgSolo", TRUE );
    if( nSubDbg == 2 ) SetLocalInt( area, "QSTdbgGrupo", TRUE );
    int nDist = QST_camino( GetArea( npc ), area ); // (12/2026) antes de preparar: el plazo (y la vida del jefe) dependen de la distancia
    string sCamino = GetLocalString( GetModule(), "QSTcamino" );
    SetLocalInt( area, "QSTplazoZona", QST_plazoJefe( nDist ) );
    SetLocalInt( area, "QSTocultarJefe", TRUE ); // (12/2026) jefe oculto hasta que entre el dueno de la mision
    object oJefe = QST_prepararZona( area, sId, GetLocalString( oFuente, RS_sge_PN ) );
    if( !GetIsObjectValid( oJefe ) && oFuente != area ) { // si el SGE de la otra area no genero nada, el de la zona
        oFuente = area;
        oJefe = QST_prepararZona( area, sId, GetLocalString( area, RS_sge_PN ) );
    }
    DeleteLocalInt( area, "QSTdbgSolo" );
    DeleteLocalInt( area, "QSTdbgGrupo" );
    DeleteLocalInt( area, "QSTplazoZona" );
    DeleteLocalInt( area, "QSTocultarJefe" );
    if( !GetIsObjectValid( oJefe ) )
        return;
    QST_dbg( pc, "encuentro con el SGE de " + GetName( oFuente ) + " (" + GetResRef( oFuente ) + ")" );
    SetLocalInt( npc, "QSTdist", nDist );
    SetLocalString( npc, "QSTcamino", sCamino );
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
            if( QST_areaLibre( a ) ) {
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
    if( nSlot == 0 ) {
        QST_dbg( pc, "caceria: no hay ranura de mision libre" );
        return FALSE;
    }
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
// (12/2026) Reconexion y herencia de la mision.
// El NPC guarda a cada miembro (QSTm_<clave> = id de la mision, QSTm_<clave>e = estado al desconectarse) para
// sumarlo de nuevo si vuelve a entrar mientras la mision siga activa. El mensajero (tipo 4) tiene su propia persistencia.
string QST_claveMiembro( object pc );
string QST_claveMiembro( object pc ) {
    return "QSTm_" + QST_clave( pc );
}

// Le pasa la mision a otro miembro conectado (primero el lider del grupo, despues alguien del grupo, despues cualquiera).
object QST_buscarHeredero( object npc, object viejo );
object QST_buscarHeredero( object npc, object viejo ) {
    string sId = GetLocalString( npc, "QSTid" );
    object lider = GetFactionLeader( viejo );
    if( GetIsObjectValid( lider ) && lider != viejo && GetIsPC( lider ) && GetLocalString( lider, "QSTid" ) == sId )
        return lider;
    object oOtro = OBJECT_INVALID;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( c != viejo && !GetIsDM( c ) && GetLocalString( c, "QSTid" ) == sId ) {
            if( GetFactionEqual( c, viejo ) )
                return c;
            if( !GetIsObjectValid( oOtro ) )
                oOtro = c;
        }
        c = GetNextPC();
    }
    return oOtro;
}

void QST_ponerDueno( object npc, object nuevo, object viejo );
void QST_ponerDueno( object npc, object nuevo, object viejo ) {
    SetLocalObject( npc, "QSTdueno", nuevo );
    // escolta en viaje: el plebeyo pasa a seguir al nuevo responsable
    if( GetLocalInt( npc, "QSTtipo" ) == 3 && GetLocalInt( npc, "QSTescFase" ) == 1 ) {
        object oMaestro = GetMaster( npc );
        if( GetIsObjectValid( oMaestro ) && oMaestro != nuevo )
            RemoveHenchman( oMaestro, npc );
        DelayCommand( 1.0, AddHenchman( nuevo, npc ) );
    }
}

void QST_heredarDueno( object npc, object viejo );
void QST_heredarDueno( object npc, object viejo ) {
    object nuevo = QST_buscarHeredero( npc, viejo );
    if( !GetIsObjectValid( nuevo ) )
        return; // nadie mas: la mision espera a que vuelva (o vence el plazo)
    QST_ponerDueno( npc, nuevo, viejo );
    SendMessageToPC( nuevo, GetName( viejo ) + " se ha ido: ahora respondes tú ante " + GetName( npc ) + " por el encargo." );
}

// Al volver a entrar: si el NPC lo tiene anotado en una mision activa, lo suma con el estado mas avanzado entre el
// que tenia y el de los demas miembros conectados (si mataron al jefe mientras no estaba, ya figura cumplido).
void QST_reincorporar( object pc );
void QST_reincorporar( object pc ) {
    if( GetLocalInt( pc, "QSTrevisado" ) )
        return;
    SetLocalInt( pc, "QSTrevisado", TRUE );
    string sClave = QST_claveMiembro( pc );
    object oMod = GetModule();
    int n;
    for( n = 1; n <= QST_MAX_ACTIVAS; n++ ) {
        string sId = GetLocalString( oMod, "QSTslot" + IntToString( n ) );
        object npc = GetLocalObject( oMod, "QSTslotNpc" + IntToString( n ) );
        if( sId == "" || !GetIsObjectValid( npc ) || GetLocalString( npc, "QSTid" ) != sId
            || GetLocalInt( npc, "QSTestado" ) != 3 || GetLocalString( npc, sClave ) != sId )
            continue;
        int nEst = GetLocalInt( npc, sClave + "e" );
        if( nEst < 1 ) nEst = 1;
        object c = GetFirstPC();
        while( GetIsObjectValid( c ) ) {
            if( c != pc && GetLocalString( c, "QSTid" ) == sId && GetLocalInt( c, "QSTest" ) > nEst )
                nEst = GetLocalInt( c, "QSTest" );
            c = GetNextPC();
        }
        SetLocalString( pc, "QSTid", sId );
        SetLocalInt( pc, "QSTest", nEst );
        SetLocalObject( pc, "QSTnpc", npc );
        SetLocalInt( pc, "QSTslot", GetLocalInt( npc, "QSTslot" ) );
        SetLocalInt( pc, "QSTtipo", GetLocalInt( npc, "QSTtipo" ) );
        SetLocalInt( pc, "QSTreinc", TRUE ); // cobra al entregar aunque todavia no lo hayan vuelto a sumar al grupo
        QST_diarioSlot( pc, nEst );
        if( !GetIsObjectValid( GetLocalObject( npc, "QSTdueno" ) ) )
            QST_ponerDueno( npc, pc, OBJECT_INVALID );
        SendMessageToPC( pc, "Retomas el encargo de " + GetName( npc ) + ( nEst == 2 ? ": el objetivo ya está cumplido, vuelve a cobrar." : "." ) );
        return;
    }
}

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
        else if( GetLocalInt( npc, "QSTtipo" ) != 4 && GetLocalInt( npc, "QSTestado" ) == 3 && !GetIsObjectValid( GetLocalObject( npc, "QSTdueno" ) ) ) {
            QST_ponerDueno( npc, pc, OBJECT_INVALID ); // (12/2026) el responsable se fue y nadie lo heredo al salir
            SendMessageToPC( pc, "Quien aceptó el encargo ya no está: ahora respondes tú ante " + GetName( npc ) + "." );
        }
    }
    else
        QST_reincorporar( pc ); // (12/2026) volvio a entrar en medio de una mision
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

// (12/2026) Jefe oculto (opcion de QST_prepararZona con la marca de area QSTocultarJefe; hoy solo la mision de jefe):
// desde que se arma la zona hasta que entra el dueno de la mision (QSTdueno del NPC), el
// jefe queda invisible, paralizado, intangible y plot, para que nadie de afuera lo mate antes (y no se pueda abusar
// pidiendo misiones para que otros maten al jefe). Lo revela QST_revelarJefe desde el pulso del PJ (cada 6 s).
const string QST_TAG_OCULTO = "QSToculto";
void QST_ocultarJefe( object area, object oJefe );
void QST_ocultarJefe( object area, object oJefe ) {
    if( !GetIsObjectValid( oJefe ) )
        return;
    SetLocalInt( oJefe, "QSTplotOrig", GetPlotFlag( oJefe ) );
    SetPlotFlag( oJefe, TRUE );
    effect e = EffectLinkEffects( EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), EffectCutsceneParalyze() );
    e = EffectLinkEffects( e, EffectCutsceneGhost() );
    e = TagEffect( SupernaturalEffect( e ), QST_TAG_OCULTO );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, e, oJefe );
    SetLocalInt( area, QST_TAG_OCULTO, TRUE );
    // el area guarda la lista de criaturas ocultas (QSTocN / QSToc<i>): al entrar el dueno se les saca el efecto a todas
    int nOc = GetLocalInt( area, "QSTocN" );
    SetLocalObject( area, "QSToc" + IntToString( nOc ), oJefe );
    SetLocalInt( area, "QSTocN", nOc + 1 );
    if( GetEventScript( area, EVENT_SCRIPT_AREA_ON_ENTER ) != "qst_jefe_enter" ) { // aparece en el acto al entrar el dueno
        SetLocalString( area, "QSTenterOrig", GetEventScript( area, EVENT_SCRIPT_AREA_ON_ENTER ) );
        SetEventScript( area, EVENT_SCRIPT_AREA_ON_ENTER, "qst_jefe_enter" );
    }
}

void QST_revelarJefe( object pc );
void QST_revelarJefe( object pc ) {
    string sId = GetLocalString( pc, "QSTid" );
    if( sId == "" )
        return;
    object area = GetArea( pc );
    if( !GetLocalInt( area, QST_TAG_OCULTO ) || GetLocalString( area, "QSTid" ) != sId )
        return;
    if( GetLocalObject( GetLocalObject( pc, "QSTnpc" ), "QSTdueno" ) != pc )
        return; // solo el dueno de la mision lo hace aparecer
    DeleteLocalInt( area, QST_TAG_OCULTO );
    QST_restaurarEnter( area );
    int nOc = GetLocalInt( area, "QSTocN" );
    int i;
    for( i = 0; i < nOc; i++ ) {
        object oJefe = GetLocalObject( area, "QSToc" + IntToString( i ) );
        DeleteLocalObject( area, "QSToc" + IntToString( i ) );
        if( !GetIsObjectValid( oJefe ) )
            continue;
        effect e = GetFirstEffect( oJefe );
        while( GetIsEffectValid( e ) ) {
            if( GetEffectTag( e ) == QST_TAG_OCULTO )
                RemoveEffect( oJefe, e );
            e = GetNextEffect( oJefe );
        }
        SetPlotFlag( oJefe, GetLocalInt( oJefe, "QSTplotOrig" ) );
        DeleteLocalInt( oJefe, "QSTplotOrig" );
    }
    DeleteLocalInt( area, "QSTocN" );
}


void QST_heartbeatPJ( object pc ) {
    CAR_pulsoPj( pc ); // (12/2026) cobro pendiente de la carreta rota
    ENC_pulsoPj( pc ); // (12/2026) encargos: bultos, puntos de retiro y hierbas
    QST_msjPulsoPj( pc ); // mensajero: correspondencia perdida o ajena (cada 6 s)
    QST_revelarJefe( pc ); // (12/2026) respaldo de qst_jefe_enter (jefe oculto de la mision)
    PER_latido( pc ); // (12/2026) perro perdido
    TES_latido( pc ); // (12/2026) mapa del tesoro
    CUL_latido( pc ); // (12/2026) ritual de los sectarios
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
    ExecuteScript( "tab_hb", pc ); // journal de los eventos de tablon (tablon_inc)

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

    if( GetLocalInt( pc, "QSTmsjRes" ) ) { // falta la respuesta de una correspondencia: no hay otras ofertas hasta recibirla
        QST_msjResultado( pc );
        return;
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
    if( !QST_permitida( pc, 1, 4 ) && !QST_permitida( pc, 10, 10 ) )
        return; // modo de prueba sin /quest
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
    if( QST_oculto( pc ) ) {
        QST_dbg( pc, "en sigilo o invisible: no se ofrecen misiones" );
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
    // (12/2026) comerciante de aspecto dudoso: se lleva el 3 % de las ofertas en ciudad; el resto se reparte como antes
    if( bDebug )
        QST_dbgLeer( pc );
    int bDudoso = bDebug && GetLocalInt( pc, "QSTdbgTipo" ) == 10;
    if( DDC_ofrecer( pc, bDudoso ) ) {
        DeleteLocalInt( pc, "QSTsorteoOk" );
        return;
    }
    if( bDudoso )
        return;
    // 60 % jefe, 20 % caceria, 20 % escolta; si la elegida no se puede, se prueba otra (en depuracion con tipo forzado, no)
    // con fama de nivel 6 o mas: 40 % jefe, 20 % caceria, 20 % escolta, 20 % mensajero
    int nTirada = Random( 100 );
    int bFamoso = QST_nivelFama( QST_getFama( pc ) ) > QST_FAMA_NOMBRE;
    int bMensajero = bFamoso && nTirada >= 100 - QST_PROB_MSJ;
    int nResto = bFamoso ? nTirada + QST_PROB_MSJ : nTirada;
    int bEscolta = !bMensajero && nResto >= 100 - QST_PROB_ESCOLTA;
    int bCaza = !bMensajero && !bEscolta && nResto >= 100 - QST_PROB_ESCOLTA - QST_PROB_CAZA;
    int bForzado = FALSE;
    if( bDebug ) {
        QST_dbgLeer( pc );
        int nForzado = GetLocalInt( pc, "QSTdbgTipo" );
        if( nForzado >= 1 && nForzado <= 4 ) {
            bMensajero = nForzado == 4;
            bEscolta = nForzado == 3;
            bCaza = nForzado == 2;
            bForzado = TRUE;
            QST_dbg( pc, "tipo forzado " + IntToString( nForzado ) + ", subtipo " + IntToString( GetLocalInt( pc, "QSTdbgSub" ) ) );
        }
    }
    // (12/2026) la escolta solo se ofrece donde tambien podria ofrecerse otro tipo (jefe o caceria): evita que aparezca en zonas CR 0 donde no hay nada
    if( bEscolta && !bForzado && !GetIsObjectValid( QST_buscarZona( oArea, nNivel ) ) && QST_buscarGrupoCaza( GetArea( npc ), nNivel ) == 0 ) {
        QST_dbg( pc, "escolta descartada: tampoco habria zona de jefe ni grupo de caceria desde aqui" );
        bEscolta = FALSE;
    }
    if( bMensajero && QST_msjOfrecer( pc, nNivel ) )
        return;
    if( bEscolta && QST_ofrecerEscolta( pc, nNivel ) )
        return;
    if( bCaza && QST_ofrecerCaza( pc, npc, nNivel ) )
        return;
    if( bForzado && ( bEscolta || bCaza || bMensajero ) ) {
        QST_dbg( pc, "el tipo forzado " + IntToString( GetLocalInt( pc, "QSTdbgTipo" ) ) + " no se pudo ofrecer ahora en " + GetResRef( oArea ) );
        return;
    }
    object oZona = QST_buscarZona( oArea, nNivel );
    if( !GetIsObjectValid( oZona ) && !bCaza && !bEscolta && !bForzado && QST_ofrecerCaza( pc, npc, nNivel ) )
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
    // (12/2026) sin ancho fijo: el texto ocupa todo el espacio libre de la ventana (fAncho queda sin uso)
    return NuiHeight( jTxt, fAlto );
}

json QST_boton( string sId, string sTexto, float fAncho );
json QST_boton( string sId, string sTexto, float fAncho ) {
    json jBtn = NuiId( NuiButton( JsonString( sTexto ) ), sId );
    if( fAncho < 400.0 ) // (12/2026) los botones de renglón entero se estiran solos
        jBtn = NuiWidth( jBtn, fAncho );
    return NuiHeight( jBtn, 34.0 );
}

// (12/2026) Plazo de la escolta: base + 2 minutos por cada area por encima de QST_ESC_DIST_MIN.
int QST_plazoEscolta( object npc );
int QST_plazoEscolta( object npc ) {
    int nExtra = GetLocalInt( npc, "QSTdist" ) - QST_ESC_DIST_MIN;
    return QST_PLAZO_ESCOLTA + ( nExtra > 0 ? nExtra * QST_ESC_PLAZO_EXTRA : 0 );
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
    sTexto += "\n\nTienes " + QST_minutos( QST_plazoJefe( GetLocalInt( npc, "QSTdist" ) ) ) + " minutos para encargarte y volver a contármelo. " +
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

    if( GetLocalInt( npc, "QSTtipo" ) == 3 ) {
        sTexto = "Por favor, " + sTrato + ", necesito llegar a " + GetName( area ) + " y el camino no es seguro. ¿Me escoltarías? " +
            "Si me matan por el camino, no habrá trato.";
        if( nDist > 0 ) {
            sTexto += "\n\nQueda a " + IntToString( nDist ) + ( nDist == 1 ? " zona" : " zonas" ) + " de aquí";
            if( sCamino != "" )
                sTexto += ": " + sCamino;
            sTexto += ".";
        }
        sTexto += "\n\nTienes " + QST_minutos( QST_plazoEscolta( npc ) ) + " minutos para llegar. " +
            "Si me proteges, sabré recompensarte como mereces.";
    }
    if( GetLocalInt( npc, "QSTtipo" ) == 4 )
        sTexto = QST_msjTextoOferta( npc, sTrato );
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
    RDO_gestoHablar( npc, pc, "qst_oferta" );
    SetLocalInt( npc, "QSTestado", 2 );
}

// (12/2026) Una de las frases de la lista, separadas por "|": para que persuadir, enganar e intimidar no se vean siempre igual.
string QST_alAzar( string sLista );
string QST_alAzar( string sLista ) {
    int i, n = 1, nLargo = GetStringLength( sLista );
    for( i = 0; i < nLargo; i++ )
        if( GetSubString( sLista, i, 1 ) == "|" )
            n++;
    int nElegida = Random( n ), nIni = 0;
    for( i = 0; i < nElegida; i++ )
        nIni = FindSubString( sLista, "|", nIni ) + 1;
    int nFin = FindSubString( sLista, "|", nIni );
    return GetSubString( sLista, nIni, ( nFin < 0 ? nLargo : nFin ) - nIni );
}

void QST_abrirEntrega( object pc, object npc );
void QST_abrirEntrega( object pc, object npc ) {
    QST_cerrarVentanas( pc );
    string sTrato = QST_tratamiento( pc, QST_reconoce( pc, npc ) ? GetLocalInt( npc, "QSTforma" ) : 0 );
    int nCd = 10 + GetLocalInt( npc, "QSTcr" );
    string sTexto =
        "¡Lo lograste, " + sTrato + "! Ya corre la voz por todo el lugar.\n\n" +
        "Aquí tienes lo prometido. Te lo has ganado.";

    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, jFila1 );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_gracias",   "Gracias, ha sido un placer.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_persuadir", "[Persuadir, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Creo que merezco un poco más." +
        "|Con lo que hubo que pasar, podrías ser más generoso." +
        "|Entre gente razonable, un extra no estaría de más." +
        "|Cumplí mejor de lo que pedías. Que se note en la paga." +
        "|Unas monedas más y me tendrás cuando vuelvas a necesitarlo." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_enganar",   "[Engañar, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Esto era más difícil de lo que dijiste." +
        "|Tuve que gastar de mi bolsa para cumplir." +
        "|Otro me ofrecía el doble y lo dejé por ti." +
        "|Perdí buen equipo por el camino. Me lo debes." +
        "|Tu socio me prometió un extra al terminar." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_intimidar", "[Intimidar, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Exijo más." +
        "|Cuenta otra vez. Y esta vez cuenta bien." +
        "|No querrás que me vaya de aquí descontento." +
        "|Sería una pena que a tu negocio le pasara algo." +
        "|Pon más en la mesa antes de que pierda la paciencia." ), 550.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "qst_entrega" );
    SetLocalObject( pc, "QSTnpcVentana", npc );
    RDO_gestoHablar( npc, pc, "qst_entrega" );
}

/////////////////////////////// aceptar, fallar, entregar //////////////////////////

void QST_cicloMision( string sId );

// (12/2026) Con el objetivo cumplido (pc "QSTest" == 2), si el NPC de la mision ve a un PJ del grupo, lo llama y va hacia el
// (hay NPC iguales, p. ej. guardias, y a veces no se recuerda cual fue). Corre en el NPC cada QST_LLAMADO_PULSO.
const float  QST_RECLAMO_DIST = 25.0;  // metros a los que puede verlo
void QST_cicloReclamo( string sId );
void QST_cicloReclamo( string sId ) {
    object npc = OBJECT_SELF;
    if( GetLocalString( npc, "QSTid" ) != sId || GetLocalInt( npc, "QSTestado" ) != 3 )
        return;
    if( !IsInConversation( npc ) && !GetIsInCombat( npc ) && !RDO_hablando( npc ) ) {
        object oMejor = OBJECT_INVALID;
        float fMejor = 9999.0;
        object c = GetFirstPC();
        while( GetIsObjectValid( c ) ) {
            if( !GetIsDM( c ) && GetLocalString( c, "QSTid" ) == sId && GetLocalInt( c, "QSTest" ) == 2 && GetArea( c ) == GetArea( npc ) && !GetIsDead( c ) ) {
                float fD = GetDistanceBetween( npc, c );
                if( fD <= QST_RECLAMO_DIST && ( fD <= 8.0 || GetObjectSeen( c, npc ) ) && fD < fMejor ) {
                    fMejor = fD;
                    oMejor = c;
                }
            }
            c = GetNextPC();
        }
        if( GetIsObjectValid( oMejor ) ) {
            int nPulso = GetLocalInt( npc, "QSTpulsoRec" );
            SetLocalInt( npc, "QSTpulsoRec", nPulso + 1 );
            if( fMejor > 4.0 ) {
                QST_guardarCasa( npc ); // para volver a su puesto
                ClearAllActions( TRUE );
                ActionMoveToObject( oMejor, TRUE, 3.0 );
            }
            else if( GetCurrentAction( npc ) == ACTION_INVALID )
                SetFacingPoint( GetPosition( oMejor ) );
            if( nPulso % QST_LLAMADO_FRASE_CADA == 0 )
                // el reconocimiento se tiro una vez al ofrecer (QSTforma, segun la fama del que recibio la oferta): solo
                // vale para ese PJ; a los demas del grupo los trata como a desconocidos
                SpeakString( "¡" + QST_tratamiento( oMejor, oMejor == GetLocalObject( npc, "QSTdueno" ) ? GetLocalInt( npc, "QSTforma" ) : 0 ) + "! ¡Por aquí! ¿Cómo te fue con lo que te pedí?" );
        }
        else if( GetLocalInt( npc, "QSTcasaGuardada" ) && GetCurrentAction( npc ) == ACTION_INVALID )
            QST_programarVuelta( npc, 15.0 ); // ya no hay a quien reclamarle
    }
    DelayCommand( QST_LLAMADO_PULSO, QST_cicloReclamo( sId ) );
}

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
    if( GetLocalInt( npc, "QSTtipo" ) == 4 ) {
        QST_msjAceptar( pc, npc );
        return;
    }
    object area = GetLocalObject( npc, "QSTarea" );
    object oJefe = GetLocalObject( npc, "QSTjefe" );
    SetLocalInt( npc, "QSTestado", 3 );
    SetLocalObject( npc, "QSTdueno", pc );
    int bCaza = GetLocalInt( npc, "QSTtipo" ) == 2;
    int bEsc = GetLocalInt( npc, "QSTtipo" ) == 3;
    int nPlazo = bEsc ? QST_plazoEscolta( npc ) : ( bCaza ? QST_PLAZO_CAZA : QST_plazoJefe( GetLocalInt( npc, "QSTdist" ) ) );
    SetLocalInt( npc, "QSTfin", QST_ahora() + nPlazo );
    QST_tokenTiempo( npc );
    DeleteLocalObject( pc, "QSTnpcPend" );
    string sDetalle = bEsc
        ? "Misión: escolta a " + GetName( npc ) + " hasta " + GetName( area ) + QST_rutaDiario( npc ) + ". Si muere, la misión fracasa. Tienes " + QST_minutos( nPlazo ) + " minutos."
        : bCaza
        ? "Misión: acaba con " + IntToString( GetLocalInt( npc, "QSTcazaN" ) ) + " de los que rondan por " + GetLocalString( npc, "QSTgrupoNombres" ) + QST_rutaDiario( npc ) +
          " y vuelve con " + GetName( npc ) + " en menos de " + QST_minutos( nPlazo ) + " minutos."
        : "Misión: acaba con " + GetName( oJefe ) + " en " + GetName( area ) + QST_rutaDiario( npc ) +
          ( GetLocalInt( npc, "VIEnpc" ) ? " y habla con " + GetName( npc ) + ", que te acompaña, antes de " : " y vuelve con " + GetName( npc ) + " en menos de " ) + QST_minutos( nPlazo ) + " minutos.";
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && !QST_estaEnGrupoOferta( npc, m ) )
            SendMessageToPC( pc, GetName( m ) + " no estaba en tu grupo cuando te ofrecieron el encargo, asi que no lo recibe." );
        else if( !GetIsDM( m ) ) {
            SetLocalString( m, "QSTid", sId );
            SetLocalInt( m, "QSTest", 1 );
            SetLocalObject( m, "QSTnpc", npc );
            SetLocalString( npc, QST_claveMiembro( m ), sId ); // (12/2026) para reincorporarlo si se reconecta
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
    AssignCommand( npc, SpeakString( bEsc ? "¡Gracias! Vamos, no perdamos tiempo." : GetLocalInt( npc, "VIEnpc" ) ? "¡Sabía que podía contar contigo! Vamos." : "¡Gracias! Te estaré esperando aquí." ) );
    AssignCommand( npc, DelayCommand( 30.0, QST_cicloMision( sId ) ) );
    if( !bEsc && !GetLocalInt( npc, "VIEnpc" ) ) // el mercenario conocido va con el PJ: no hace falta que lo llame
        AssignCommand( npc, DelayCommand( QST_LLAMADO_PULSO, QST_cicloReclamo( sId ) ) );
    // (12/2026) puertas abiertas en el camino (con 10 minutos de margen para volver)
    if( bCaza ) {
        int i;
        for( i = 0; i < GetLocalInt( npc, "QSTgrupoN" ); i++ )
            RUTA_abrir( GetArea( npc ), GetLocalObject( npc, "QSTgrupo" + IntToString( i ) ), nPlazo + 600 );
    }
    else
        RUTA_abrir( GetArea( npc ), area, nPlazo + 600 );
    if( bEsc )
        QST_escIniciar( npc, pc );
}

// Saca a un PJ de la mision. bFallo: diario "fallida" y pierde fama.
void QST_salirMiembro( object m, int bFallo );
void QST_salirMiembro( object m, int bFallo ) {
    object npcM = GetLocalObject( m, "QSTnpc" );
    if( GetIsObjectValid( npcM ) ) { // (12/2026) ya no se lo reincorpora
        DeleteLocalString( npcM, QST_claveMiembro( m ) );
        DeleteLocalInt( npcM, QST_claveMiembro( m ) + "e" );
    }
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
    DeleteLocalInt( m, "QSTreinc" );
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
        // (12/2026) mensajero: la carta se deshace al vencer el plazo
        QST_fallarMision( npc, GetLocalInt( npc, "QSTtipo" ) == 4
            ? "Se acabó el tiempo. La carta comienza a desintegrarse ante tus ojos hasta no dejar más que polvo entre tus dedos."
            : "Se acabó el tiempo." );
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

// (12/2026) Al desconectarse (mod_onleave via qst_salida): se cancela su oferta pendiente, se guarda su estado en el NPC
// para cuando vuelva y, si era el responsable, la mision pasa a otro miembro conectado. No es un fallo: no resta fama.
void QST_onSalirPJ( object pc );
void QST_onSalirPJ( object pc ) {
    object npcPend = GetLocalObject( pc, "QSTnpcPend" );
    if( GetIsObjectValid( npcPend ) && GetLocalObject( npcPend, "QSTpj" ) == pc )
        QST_cancelarOferta( npcPend, TRUE, FALSE );
    string sId = GetLocalString( pc, "QSTid" );
    object npc = GetLocalObject( pc, "QSTnpc" );
    if( sId == "" || !GetIsObjectValid( npc ) || GetLocalString( npc, "QSTid" ) != sId || GetLocalInt( npc, "QSTtipo" ) == 4 )
        return;
    SetLocalInt( npc, QST_claveMiembro( pc ) + "e", GetLocalInt( pc, "QSTest" ) );
    if( GetLocalObject( npc, "QSTdueno" ) == pc )
        QST_heredarDueno( npc, pc );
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
        if( GetLocalString( c, "QSTid" ) == sId && GetLocalInt( c, "QSTest" ) == 2 && ( c == pc || GetFactionEqual( c, pc ) || GetLocalInt( c, "QSTreinc" ) ) )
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
            sRespuesta = nMargen >= 10 ? QST_alAzar( "Está bien, está bien... tienes toda la razón. Toma, y algo más." +
        "|No puedo discutirte eso. Te lo ganaste: aquí va un buen extra." +
        "|Me convenciste del todo. Que no se diga que soy tacaño." )
        : QST_alAzar( "Supongo que es justo. Toma un poco más." +
        "|Bueno... algo más puedo darte. Pero no te acostumbres." +
        "|Está bien, unas monedas más y quedamos en paz." );
            if( nOpcion == 3 )
                nDeltaFama = -nPremioDueno / 4;
        }
        else {
            nDeltaFama = nMargen <= -10 ? -( nPremioDueno * 3 ) / 2 : -nPremioDueno;
            sRespuesta = nMargen <= -10 ? QST_alAzar( "¿Cómo te atreves? Toma lo acordado y vete. Todos sabrán de esto." +
        "|¡Fuera de mi vista! Toma lo tuyo. Nadie por aquí volverá a fiarse de ti." +
        "|¿Así me tratas? Cobra y lárgate. Esto se va a saber." )
        : QST_alAzar( "No. Lo acordado es lo acordado." +
        "|Buen intento, pero no hay más." +
        "|Lo hablado fue eso y eso es lo que hay." );
        }
    }
    // pagar a cada PJ del grupo que completo la mision (esten donde esten)
    int nPagados = 0;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId ) {
            if( GetLocalInt( m, "QSTest" ) == 2 && ( m == pc || GetFactionEqual( m, pc ) || GetLocalInt( m, "QSTreinc" ) ) ) { // (12/2026) el que se reconecto cobra aunque no este en el grupo
                int nXp = QST_premio( m );
                Experience_dar( m, nXp );
                int nOro = QST_oroDeXp( nXp ); // (12/2026) sin escalar por nivel
                nOro += nOro * nBonoOro / 100;
                GiveGoldToCreature( m, nOro );
                CIB_registrarAdquiridoFueraDeTrueque( GetName( m, TRUE ), nOro );
                SendMessageToPC( m, "Recompensa de la misión: " + IntToString( nXp ) + " de experiencia y " + IntToString( nOro ) + " de oro." );
                QST_diario( m, 2 );
                QST_famaEntrega( m, npc, nXp );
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
        RTG_determineLoot( pc, Random_generateItemCr( GetLocalInt( npc, "QSTcr" ) ), QST_CAZA_TOKENS_BOTIN, OBJECT_INVALID, 0.0, IntToFloat( GetLocalInt( npc, "QSTcr" ) ) );
        SendMessageToPC( pc, "Además recibes un botín por el encargo: revisa tu inventario." );
    }
    QST_famaEntrega( pc, npc, nDeltaFama );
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

// Punto a fDist metros de una ubicacion, en la direccion fAng (grados), mirando hacia ella.
location QST_ubicCerca( location l, float fDist, float fAng );
location QST_ubicCerca( location l, float fDist, float fAng ) {
    vector v = GetPositionFromLocation( l );
    v.x += fDist * cos( fAng );
    v.y += fDist * sin( fAng );
    return Location( GetAreaFromLocation( l ), v, fAng + 180.0 );
}

/////////////////////////////// escolta ///////////////////////////////////////////
// (12/2026) Mision de escolta (QSTtipo 3). Un plebeyo al azar (de los que sc_onspawnmercr renombra al aparecer) se
// crea cerca del PJ, se le acerca y le pide que lo acompane a un area sin ciudad de CR efectivo = nivel maximo del grupo (+-1), a QST_ESC_DIST_MIN areas o mas.
// Pasa a ser su asociado (HP = 6 x CR). Al llegar, segun la variante (QSTvar):
//   1 (A, 70 %): aparece otro plebeyo, el primero se suelta, caminan uno hacia el otro y, al encontrarse, ambos
//                aparecen junto al PJ para cobrar. XP 500-750.
//   2 (B, 25 %): ademas hay un grupo de bandidos (sgehumanbandit, minimo 4, tipo jefe, no hostiles). El lider pide un
//                rescate: pagar, persuadir, enganar o intimidar; o matarlos. XP 1500-2250.
//   3 (C, 5 %):  igual que B, pero el lider ataca, los NPC desaparecen y salen 2 copias del bandido mas debil.
//                Al matarlos a todos se cobra directo. XP 1500-2250.
// Fases (QSTescFase en el NPC): 1 viaje, 2 A: caminando, 3 cumplida (falta cobrar), 4 B/C: el lider llama,
// 5 bandidos hostiles (al matarlos: fase 3), 7 C: bandidos hostiles (al matarlos se paga directo).

void QST_escCompletar( object npc );
void QST_escPulso( string sId );

// (12/2026) Verifica que el NPC tenga la vida pedida; si NWNX no hizo efecto, la completa con puntos de golpe temporales
// permanentes (metodo de respaldo) y lo cura del todo.
void QST_escVidaVerificar( object o, int nHp );
void QST_escVidaVerificar( object o, int nHp ) {
    if( !GetIsObjectValid( o ) || GetIsDead( o ) )
        return;
    int nExtra = nHp - GetMaxHitPoints( o );
    if( nExtra > 0 && RDO_vidaFijarMaxima( o, nHp ) ) // la vida por nivel no alcanzo: se fija la vida maxima real (NWNX Object)
        nExtra = nHp - GetMaxHitPoints( o );
    if( nExtra > 0 ) // NWNX no hizo efecto: respaldo con puntos temporales
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectTemporaryHitpoints( nExtra ) ), o );
    // (12/2026) solo se cura lo que falta (con la vida completa EffectHeal registraba "healed 0 hitpoints" en el log)
    int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
    if( nFalta > 0 )
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( nFalta ), o );
}

// (12/2026) Modelos para copiar: los plebeyos (blueprint plebeyo / plebeyo001) que ya andan vestidos por las ciudades (Benzor, Brosna, Tobaro...),
// sea cual sea su tag. Se buscan una vez recorriendo las areas y la lista queda en el modulo (QSTpleb0..N-1).
void QST_plebeyosModelo();
void QST_plebeyosModelo() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "QSTplebListo" ) )
        return;
    SetLocalInt( oMod, "QSTplebListo", TRUE );
    int n = 0;
    object oArea = GetFirstArea();
    while( GetIsObjectValid( oArea ) ) {
        object o = GetFirstObjectInArea( oArea );
        while( GetIsObjectValid( o ) ) {
            if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && !GetIsPC( o ) ) {
                string sRes = GetResRef( o );
                if( ( sRes == "plebeyo" || sRes == "plebeyo001" ) && GetIsObjectValid( GetItemInSlot( INVENTORY_SLOT_CHEST, o ) ) && n < 200 ) {
                    SetLocalObject( oMod, "QSTpleb" + IntToString( n ), o );
                    n++;
                }
            }
            o = GetNextObjectInArea( oArea );
        }
        oArea = GetNextArea();
    }
    SetLocalInt( oMod, "QSTplebN", n );
    WriteTimestampedLogEntry( "QST: " + IntToString( n ) + " plebeyos vestidos para copiar en la escolta." );
}

object QST_escCrearPlebeyo( location lUbic, int nCr );
object QST_escCrearPlebeyo( location lUbic, int nCr ) {
    // copia de un plebeyo que ya anda por el modulo (asi trae su propia cara, ropa, etc., sin un randomizador); si no hay
    // ninguno, se crea desde el blueprint. El nombre se vuelve a sortear como hace sc_onspawnmercr.
    object oModelo = OBJECT_INVALID;
    int nVistos = 0;
    int nIdx;
    QST_plebeyosModelo();
    int nModelos = GetLocalInt( GetModule(), "QSTplebN" );
    for( nIdx = 0; nIdx < nModelos; nIdx++ ) {
        object oCand = GetLocalObject( GetModule(), "QSTpleb" + IntToString( nIdx ) );
        if( !GetIsObjectValid( oCand ) )
            continue;
        if( GetObjectType( oCand ) == OBJECT_TYPE_CREATURE && !GetIsDead( oCand ) && !GetLocalInt( oCand, "QSTescNpc" )
            && GetAssociateType( oCand ) == ASSOCIATE_TYPE_NONE && GetLocalString( oCand, "QSTid" ) == ""
            && GetCurrentAction( oCand ) != ACTION_SIT ) { // (12/2026) no copiar a uno sentado: la copia aparecia sentada y no caminaba
            nVistos++;
            if( Random( nVistos ) == 0 )
                oModelo = oCand;
        }
    }
    object o = OBJECT_INVALID;
    if( GetIsObjectValid( oModelo ) )
        o = CopyObject( oModelo, lUbic, OBJECT_INVALID, "" );
    if( !GetIsObjectValid( o ) )
        o = CreateObject( OBJECT_TYPE_CREATURE, Random( 2 ) == 0 ? "plebeyo" : "plebeyo001", lUbic, FALSE );
    if( !GetIsObjectValid( o ) )
        return OBJECT_INVALID;
    // (12/2026) los blueprints plebeyo/plebeyo001 no traen ropa (y solo hay 2 plebeyos colocados para copiar): si sale desnudo, se viste
    if( !GetIsObjectValid( GetItemInSlot( INVENTORY_SLOT_CHEST, o ) ) ) {
        object oRopa = CreateItemOnObject( "nw_cloth001", o );
        if( GetIsObjectValid( oRopa ) ) {
            SetDroppableFlag( oRopa, FALSE );
            AssignCommand( o, ActionEquipItem( oRopa, INVENTORY_SLOT_CHEST ) );
        }
    }
    if( GetLocalInt( o, "TieneNombrePropio" ) == 0 ) {
        if( GetGender( o ) == GENDER_MALE )
            SetName( o, RandomName( NAME_FIRST_GENERIC_MALE ) + " " + RandomName( NAME_LAST_HUMAN ) );
        else if( GetGender( o ) == GENDER_FEMALE )
            SetName( o, RandomName( NAME_FIRST_HUMAN_FEMALE ) + " " + RandomName( NAME_LAST_HUMAN ) );
    }
    // sin IA: solo queda el script de aparicion (que ya corrio y le puso nombre); los eventos que hacen falta son propios
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_NOTICE, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DISTURBED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_END_COMBATROUND, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_RESTED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_USER_DEFINED_EVENT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DEATH, "qst_escmuerte" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "qst_escblock" );
    SetLocalInt( o, "QSTescNpc", TRUE );
    // (12/2026) por si la copia trae pose o accion de sentado/animacion: parada y sin acciones pendientes
    AssignCommand( o, ClearAllActions( TRUE ) );
    AssignCommand( o, ActionPlayAnimation( ANIMATION_LOOPING_PAUSE, 1.0, 0.1 ) );
    // vida = 6 x CR de la mision
    int nHp = 6 * nCr;
    if( nHp > 9999 )
        nHp = 9999;
    int nExtra = nHp - GetMaxHitPoints( o );
    if( nExtra > 0 ) {
        if( RDO_nwnxCreature() ) { // vida maxima real (NWNX); a los 0.3 s se comprueba y, si no hizo efecto, se usa el respaldo
            RDO_vidaCambiar( o, nExtra );
            DelayCommand( 0.3, QST_escVidaVerificar( o, nHp ) );
        }
        else // respaldo (NWNX desactivado hoy, ver rdo_nwnx_inc.nss): puntos de golpe temporales permanentes
            ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectTemporaryHitpoints( nExtra ) ), o );
    }
    return o;
}

// El NPC se va por la salida mas cercana y desaparece; si esta muerto, se borra el cuerpo.
void QST_escDespedir( object o );
void QST_escDespedir( object o ) {
    if( !GetIsObjectValid( o ) )
        return;
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DEATH, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "" );
    DeleteLocalObject( o, "QSTprincipal" );
    DeleteLocalObject( o, "QSTotro" );
    DeleteLocalInt( o, "HABtok" ); // (12/2026) corta el gesto de hablar (rdo_habla_inc): con el cuadro abierto lo frenaba cada 2 s y no se iba
    SetPlotFlag( o, FALSE );
    AssignCommand( o, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    if( GetIsDead( o ) ) {
        DestroyObject( o, 5.0 );
        return;
    }
    object oSalida = GetNearestObject( OBJECT_TYPE_DOOR, o );
    if( !GetIsObjectValid( oSalida ) )
        oSalida = GetNearestObject( OBJECT_TYPE_TRIGGER, o );
    AssignCommand( o, ClearAllActions( TRUE ) );
    if( GetIsObjectValid( oSalida ) )
        AssignCommand( o, ActionMoveToObject( oSalida, FALSE, 1.0 ) );
    DestroyObject( o, 25.0 );
}

// (12/2026) Spawn apagado en el destino de la escolta A (CR 0 = no se genera nada, ver RS_crArea_PN) mientras los dos plebeyos estan ahi.
// Se reactiva cuando termina la escolta y no queda ningun PJ en el area, o 5 minutos despues de terminarla como maximo. No se toca si el area ya esta
// alterada por una mision de jefe o de caceria.
const int QST_ESC_SPAWN_SALVA = 300;
void QST_escApagarSpawn( object area );
void QST_escApagarSpawn( object area ) {
    if( !GetIsObjectValid( area ) || GetLocalInt( area, "QSTescApag" ) || GetLocalString( area, "QSTid" ) != "" || GetLocalInt( area, "QSTcazaAlt" ) )
        return;
    SetLocalInt( area, "QSTescApag", TRUE );
    SetLocalInt( area, "QSTescCrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, 0 );
}

void QST_escRestaurarSpawn( object area );
void QST_escRestaurarSpawn( object area ) {
    if( !GetLocalInt( area, "QSTescApag" ) )
        return;
    SetLocalInt( area, RS_crArea_PN, GetLocalInt( area, "QSTescCrOrig" ) );
    DeleteLocalInt( area, "QSTescApag" );
    DeleteLocalInt( area, "QSTescCrOrig" );
    DeleteLocalInt( area, "QSTescRest" );
}

void QST_escRestaurarCiclo( object area, int nFin );
void QST_escRestaurarCiclo( object area, int nFin ) {
    if( !GetLocalInt( area, "QSTescApag" ) )
        return;
    if( !Area_isAPjInside( area ) || QST_ahora() >= nFin ) {
        QST_escRestaurarSpawn( area );
        return;
    }
    AssignCommand( area, DelayCommand( 10.0, QST_escRestaurarCiclo( area, nFin ) ) );
}

// Corta todo lo de una escolta: asociado, destino reservado y los dos NPC. Lo llama QST_liberarNpc.
void QST_escLimpiar( object npc );
void QST_escLimpiar( object npc ) {
    object oMaestro = GetMaster( npc );
    if( GetIsObjectValid( oMaestro ) )
        RemoveHenchman( oMaestro, npc );
    object area = GetLocalObject( npc, "QSTarea" );
    if( GetIsObjectValid( area ) && GetLocalString( area, "QSTescDest" ) == GetLocalString( npc, "QSTid" ) )
        DeleteLocalString( area, "QSTescDest" );
    object otro = GetLocalObject( npc, "QSTotro" );
    string sIdEsc = GetLocalString( npc, "QSTid" );
    QST_escDespedir( npc );
    QST_escDespedir( otro );
    // (12/2026) los dos plebeyos se van: ademas de la referencia, se busca en el destino y donde esta el escoltado a todo NPC marcado con esta escolta
    // (QSTescDe), por si el segundo se hubiera quedado sin referencia
    object aDest = GetLocalObject( npc, "QSTarea" );
    object aNpc = GetArea( npc );
    int nArea;
    for( nArea = 0; nArea < 2 && sIdEsc != ""; nArea++ ) {
        object oA = nArea == 0 ? aDest : aNpc;
        if( !GetIsObjectValid( oA ) || ( nArea == 1 && oA == aDest ) )
            continue;
        object oC = GetFirstObjectInArea( oA );
        while( GetIsObjectValid( oC ) ) {
            if( GetObjectType( oC ) == OBJECT_TYPE_CREATURE && oC != npc && oC != otro && GetLocalString( oC, "QSTescDe" ) == sIdEsc ) {
                DeleteLocalString( oC, "QSTescDe" );
                QST_escDespedir( oC );
            }
            oC = GetNextObjectInArea( oA );
        }
    }
    // el spawn del destino vuelve cuando no quede ningun PJ en el area (o a los 5 minutos)
    if( GetIsObjectValid( aDest ) && GetLocalInt( aDest, "QSTescApag" ) && !GetLocalInt( aDest, "QSTescRest" ) ) {
        SetLocalInt( aDest, "QSTescRest", TRUE );
        AssignCommand( aDest, DelayCommand( 2.0, QST_escRestaurarCiclo( aDest, QST_ahora() + QST_ESC_SPAWN_SALVA ) ) );
    }
    DeleteLocalInt( npc, "QSTvar" );
    DeleteLocalInt( npc, "QSTescFase" );
    DeleteLocalInt( npc, "QSTescFin" );
    DeleteLocalInt( npc, "QSTescJunto" );
    DeleteLocalInt( npc, "QSTescN" );
    DeleteLocalInt( npc, "QSTescVisto" );
    DeleteLocalInt( npc, "QSTescLejos" );
    DeleteLocalInt( npc, "QSTrescate" );
}

// Lleva a un NPC (con o sin asociado) al lado del PJ.
void QST_escJuntoA( object o, object pc );
void QST_escJuntoA( object o, object pc ) {
    if( !GetIsObjectValid( o ) || !GetIsObjectValid( pc ) )
        return;
    float fAng = IntToFloat( Random( 360 ) );
    AssignCommand( o, ClearAllActions( TRUE ) );
    AssignCommand( o, ActionJumpToLocation( QST_ubicCerca( GetLocation( pc ), 2.5, fAng ) ) );
}

// Oro que vale una XP dada (la misma cuenta que al entregar una mision; ya no depende del PJ).
int QST_escOro( object pc, int nXp );
int QST_escOro( object pc, int nXp ) {
    return QST_oroDeXp( nXp ); // (12/2026) sin escalar por nivel
}

// Destino: area exterior sin ciudad, con CR efectivo del nivel maximo del grupo (nNivel; se acepta +-1 y se prefiere el exacto),
// a QST_ESC_DIST_MIN areas o mas (y QST_DIST_AREAS o menos) de 'origen'. (12/2026) Antes era CR 0 sin SGE.
object QST_escBuscarDestino( object origen, int nNivel );
object QST_escBuscarDestino( object origen, int nNivel ) {
    object oMod = GetModule();
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return OBJECT_INVALID;
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT a.ref FROM r JOIN qst_area a ON a.ref = r.ref WHERE a.cr BETWEEN @lo AND @hi " +
        "GROUP BY a.ref HAVING MIN(r.d) >= @min ORDER BY abs(a.cr - @n), random() LIMIT 20;" );
    SqlBindString( q, "@o", GetResRef( origen ) );
    SqlBindInt( q, "@lo", nNivel - 1 > 1 ? nNivel - 1 : 1 );
    SqlBindInt( q, "@hi", nNivel + 1 );
    SqlBindInt( q, "@n", nNivel );
    SqlBindInt( q, "@max", QST_DIST_AREAS );
    SqlBindInt( q, "@min", QST_ESC_DIST_MIN );
    while( SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( a ) && !GetLocalInt( a, "QSTciudad" ) && !GetIsAreaInterior( a ) && QST_areaLibre( a, TRUE ) )
            return a;
    }
    return OBJECT_INVALID;
}

// Ofrece una escolta. Devuelve TRUE si quedo ofrecida (el plebeyo ya viene hacia el PJ).
int QST_ofrecerEscolta( object pc, int nNivel );
int QST_ofrecerEscolta( object pc, int nNivel ) {
    int nSlot = QST_slotLibre();
    if( nSlot == 0 ) {
        QST_dbg( pc, "escolta: no hay ranura de mision libre" );
        return FALSE;
    }
    object dest = QST_escBuscarDestino( GetArea( pc ), nNivel );
    if( !GetIsObjectValid( dest ) ) {
        QST_dbg( pc, "escolta: no hay un area de CR " + IntToString( nNivel ) + " (+-1) sin ciudad a " + IntToString( QST_ESC_DIST_MIN ) + " a " + IntToString( QST_DIST_AREAS ) + " areas" );
        return FALSE;
    }
    float fAng = IntToFloat( Random( 360 ) );
    object npc = QST_escCrearPlebeyo( QST_ubicCerca( GetLocation( pc ), 14.0, fAng ), nNivel );
    if( !GetIsObjectValid( npc ) ) {
        QST_dbg( pc, "escolta: no se pudo crear el plebeyo en este punto" );
        return FALSE;
    }
    string sId = IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    int nTirada = Random( 100 );
    int nVar = nTirada < QST_ESC_PROB_A ? 1 : ( nTirada < QST_ESC_PROB_A + QST_ESC_PROB_B ? 2 : 3 );
    if( QST_esDebug( pc ) && GetLocalInt( pc, "QSTdbgSub" ) >= 1 && GetLocalInt( pc, "QSTdbgSub" ) <= 3 )
        nVar = GetLocalInt( pc, "QSTdbgSub" ); // modo depuracion: variante forzada
    QST_dbg( pc, "escolta: destino " + GetName( dest ) + " (" + GetResRef( dest ) + "), variante " + IntToString( nVar ) );
    SetLocalString( dest, "QSTescDest", sId );
    QST_escApagarSpawn( dest ); // (12/2026) sin spawn desde el principio: al llegar se genera el otro plebeyo y, en B y C, la emboscada
    SetLocalInt( npc, "QSTvar", nVar );
    SetLocalInt( npc, "QSTtipo", 3 );
    SetLocalInt( npc, "QSTxp", nVar == 1 ? QST_ESC_XP_A_MIN + Random( QST_ESC_XP_A_MAX - QST_ESC_XP_A_MIN + 1 )
                                         : QST_ESC_XP_BC_MIN + Random( QST_ESC_XP_BC_MAX - QST_ESC_XP_BC_MIN + 1 ) );
    SetLocalObject( npc, "QSTarea", dest );
    SetLocalInt( npc, "QSTdist", QST_camino( GetArea( npc ), dest ) );
    SetLocalString( npc, "QSTcamino", GetLocalString( GetModule(), "QSTcamino" ) );
    SetLocalString( GetModule(), "QSTslot" + IntToString( nSlot ), sId );
    QST_slotRegistrar( nSlot, npc, 1, dest, 0 );
    SetLocalInt( npc, "QSTslot", nSlot );
    int nTok = QST_TOKEN_BASE + nSlot * 10;
    SetCustomToken( nTok + 1, GetName( npc ) );
    SetCustomToken( nTok + 2, GetName( npc ) );
    SetCustomToken( nTok + 3, GetName( dest ) + QST_rutaDiario( npc ) );
    SetCustomToken( nTok + 4, GetName( GetArea( npc ) ) );
    SetLocalString( npc, "QSTid", sId );
    SetLocalInt( npc, "QSTestado", 1 );
    SetLocalObject( npc, "QSTpj", pc );
    QST_guardarGrupoOferta( npc, pc );
    SetLocalInt( npc, "QSTforma", QST_formaDeLlamar( pc, npc ) );
    SetLocalInt( npc, "QSTcr", nNivel );
    SetLocalInt( npc, "QSTinicio", QST_ahora() );
    SetLocalObject( pc, "QSTnpcPend", npc );
    QST_guardarCasa( npc );
    AssignCommand( npc, ClearAllActions( TRUE ) ); // (12/2026) por si aparecio sentado
    AssignCommand( npc, ActionMoveToObject( pc, TRUE, 3.0 ) );
    AssignCommand( npc, DelayCommand( 0.5, QST_cicloLlamado( sId ) ) );
    return TRUE;
}

// Fallo por la muerte de uno de los dos NPC (script qst_escmuerte, OBJECT_SELF = el que murio).
void QST_escMuerte( object o );
void QST_escMuerte( object o ) {
    object npc = GetLocalObject( o, "QSTprincipal" );
    if( !GetIsObjectValid( npc ) )
        npc = o;
    if( GetLocalString( npc, "QSTid" ) == "" )
        return;
    QST_fallarMision( npc, "Quien debías proteger ha muerto: la misión ha fracasado." );
}

// Al estar bloqueado en la fase A, un paso atras (script qst_escblock, OBJECT_SELF = el NPC).
void QST_escBloqueado( object o );
void QST_escBloqueado( object o ) {
    object npc = GetLocalObject( o, "QSTprincipal" );
    if( !GetIsObjectValid( npc ) )
        npc = o;
    if( GetLocalInt( npc, "QSTescFase" ) != 2 )
        return;
    float fAtras = GetFacing( o ) + 180.0 + IntToFloat( Random( 61 ) - 30 );
    AssignCommand( o, ClearAllActions( TRUE ) );
    AssignCommand( o, ActionMoveToLocation( QST_ubicCerca( GetLocation( o ), 4.0, fAtras ) ) );
}

// Todos los que la mision toco en esta fase: los PJ con la mision en curso (QSTest 1).
void QST_escCompletar( object npc ) {
    string sId = GetLocalString( npc, "QSTid" );
    SetLocalInt( npc, "QSTescFase", 3 );
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId && GetLocalInt( m, "QSTest" ) == 1 ) {
            SetLocalInt( m, "QSTest", 2 );
            QST_diarioSlot( m, 2 );
            QST_avisar( m, "Misión: han llegado a destino. Habla con " + GetName( npc ) + " para cobrar la recompensa.", "Encargo cumplido" );
        }
        m = GetNextPC();
    }
}

// Pago directo (variante C): a los PJ con la mision que esten en el area de los bandidos, sin hablar con nadie.
void QST_escPagarDirecto( object npc );
void QST_escPagarDirecto( object npc ) {
    string sId = GetLocalString( npc, "QSTid" );
    object area = GetLocalObject( npc, "QSTarea" );
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetLocalString( m, "QSTid" ) == sId ) {
            if( GetLocalInt( m, "QSTest" ) == 1 && GetArea( m ) == area ) {
                int nXp = QST_premio( m );
                Experience_dar( m, nXp );
                int nOro = QST_escOro( m, nXp );
                GiveGoldToCreature( m, nOro );
                CIB_registrarAdquiridoFueraDeTrueque( GetName( m, TRUE ), nOro );
                SendMessageToPC( m, "Recompensa de la misión: " + IntToString( nXp ) + " de experiencia y " + IntToString( nOro ) + " de oro." );
                QST_diario( m, 2 );
                QST_famaEntrega( m, npc, nXp );
            }
            else
                QST_diario( m, 3 );
            QST_salirMiembro( m, FALSE );
        }
        m = GetNextPC();
    }
    QST_terminar( npc, FALSE );
}

int QST_escBandidosMuertos( object area );
int QST_escBandidosMuertos( object area ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) )
            return FALSE;
    }
    return TRUE;
}

// Pasa a los bandidos a hostiles. bContraNpc: atacan primero a los NPC.
void QST_escHostiles( object npc, int bContraNpc );
void QST_escHostiles( object npc, int bContraNpc ) {
    object area = GetLocalObject( npc, "QSTarea" );
    object pc = GetLocalObject( npc, "QSTdueno" );
    object otro = GetLocalObject( npc, "QSTotro" );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        ChangeToStandardFaction( c, STANDARD_FACTION_HOSTILE );
        AssignCommand( c, ClearAllActions( TRUE ) );
        object oObj = pc;
        if( bContraNpc )
            oObj = ( GetIsObjectValid( otro ) && Random( 2 ) == 0 ) ? otro : npc;
        if( GetIsObjectValid( oObj ) )
            AssignCommand( c, ActionAttack( oObj ) );
    }
    SetLocalInt( npc, "QSTescFase", GetLocalInt( npc, "QSTescFase" ) == 7 ? 7 : 5 );
}

// Los bandidos se van y se libera al rehen: el grupo de la mision ya puede cobrar.
void QST_escLiberar( object npc, object pc, int bCritico );
void QST_escLiberar( object npc, object pc, int bCritico ) {
    object area = GetLocalObject( npc, "QSTarea" );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) )
            QST_escDespedir( c );
    }
    if( bCritico ) {
        int nOro = GetLocalInt( npc, "QSTrescate" );
        GiveGoldToCreature( pc, nOro );
        CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
        SendMessageToPC( pc, "Los bandidos, intimidados, te devuelven el rescate completo: " + IntToString( nOro ) + " de oro." );
    }
    QST_escJuntoA( GetLocalObject( npc, "QSTotro" ), pc );
    QST_escCompletar( npc );
}

// Variante C: el lider ataca, los dos NPC desaparecen y salen dos copias del bandido mas debil.
void QST_escTraicion( object npc, object lider );
void QST_escTraicion( object npc, object lider ) {
    object area = GetLocalObject( npc, "QSTarea" );
    AssignCommand( lider, SpeakString( "¡Era a ustedes a quienes queríamos! ¡Acabemos con ellos!" ) );
    object oDebil = OBJECT_INVALID;
    int nMin = 1000;
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) && c != lider && GetHitDice( c ) < nMin ) {
            nMin = GetHitDice( c );
            oDebil = c;
        }
    }
    for( i = 0; i < 2 && GetIsObjectValid( oDebil ); i++ ) {
        object c2 = CopyObject( oDebil, QST_ubicCerca( GetLocation( oDebil ), 2.0, IntToFloat( Random( 360 ) ) ), OBJECT_INVALID, "" );
        if( GetIsObjectValid( c2 ) ) {
            SetLocalObject( area, "QSTc" + IntToString( GetLocalInt( area, "QSTcN" ) ), c2 );
            SetLocalInt( area, "QSTcN", GetLocalInt( area, "QSTcN" ) + 1 );
        }
    }
    // los NPC desaparecen: el rehen se borra; el otro queda oculto, solo para sostener la mision hasta el pago directo
    object otro = GetLocalObject( npc, "QSTotro" );
    if( GetIsObjectValid( otro ) ) {
        SetEventScript( otro, EVENT_SCRIPT_CREATURE_ON_DEATH, "" );
        DeleteLocalObject( npc, "QSTotro" );
        DestroyObject( otro, 0.5 );
    }
    object oMaestro = GetMaster( npc );
    if( GetIsObjectValid( oMaestro ) )
        RemoveHenchman( oMaestro, npc );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DEATH, "" );
    AssignCommand( npc, ClearAllActions( TRUE ) );
    SetPlotFlag( npc, TRUE );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), npc ); // oculto e intocable
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), npc );
    SetLocalInt( npc, "QSTescFase", 7 );
    QST_escHostiles( npc, FALSE );
}

// Resolucion del rescate. 0 pagar, 1 persuadir, 2 enganar, 3 intimidar, 4 matarlos.
void QST_resolverRescate( object pc, object lider, int nOpcion );
void QST_resolverRescate( object pc, object lider, int nOpcion ) {
    object npc = GetLocalObject( lider, "QSTprincipal" );
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "QSTescFase" ) != 4 || GetLocalObject( npc, "QSTdueno" ) == OBJECT_INVALID ) {
        SendMessageToPC( pc, "Ese trato ya no está en pie." );
        return;
    }
    int nOro = GetLocalInt( npc, "QSTrescate" );
    int nMargen = 0;
    if( nOpcion == 0 ) {
        if( GetGold( pc ) < nOro ) {
            SendMessageToPC( pc, "No llevas " + IntToString( nOro ) + " de oro." );
            return;
        }
        TakeGoldFromCreature( nOro, pc, TRUE );
        AssignCommand( lider, SpeakString( "Un placer hacer negocios. Ahí tienes a tu gente." ) );
        QST_escLiberar( npc, pc, FALSE );
        return;
    }
    if( nOpcion == 4 ) {
        AssignCommand( lider, SpeakString( "¿Quieres pelea? ¡La tendrás!" ) );
        QST_escHostiles( npc, FALSE );
        return;
    }
    int nSkill = nOpcion == 1 ? SKILL_PERSUADE : ( nOpcion == 2 ? SKILL_BLUFF : SKILL_INTIMIDATE );
    int nCd = 10 + GetLocalInt( npc, "QSTcr" );
    int nDado = d20();
    int nTirada = nDado + GetSkillRank( nSkill, pc );
    nMargen = nTirada - nCd;
    SendMessageToPC( pc, "Tirada: " + IntToString( nDado ) + " + " + IntToString( nTirada - nDado ) + " = " + IntToString( nTirada ) + " contra CD " + IntToString( nCd ) + "." );
    if( nMargen >= 0 ) {
        AssignCommand( lider, SpeakString( nMargen > 10 ? QST_alAzar( "¡Está bien, está bien! Llévatelos... y toma tu oro, no queremos problemas." +
        "|¡Ya, ya! Son tuyos, y el oro también. Nosotros no estuvimos aquí." +
        "|No buscamos líos contigo. Toma a tu gente y esta bolsa." )
        : QST_alAzar( "Bah. No vale la pena. Llévatelos." +
        "|Daban más trabajo que dinero. Fuera." +
        "|Está bien. Llévatelos antes de que me arrepienta." ) ) );
        QST_escLiberar( npc, pc, nMargen > 10 );
        return;
    }
    AssignCommand( lider, SpeakString( nMargen < -10 ? QST_alAzar( "¡Me tomas por tonto! ¡Primero acabad con los prisioneros!" +
        "|¿Te burlas de mí? ¡Matad a los prisioneros!" )
        : QST_alAzar( "Se acabó la charla. ¡A ellos!" +
        "|Basta de cuentos. ¡Acabad con ese!" +
        "|No cuela. ¡Armas en mano!" ) ) );
    QST_escHostiles( npc, nMargen < -10 );
}

json QST_retrato( object npc );
json QST_texto( string sTexto, float fAncho, float fAlto );
json QST_boton( string sId, string sTexto, float fAncho );

void QST_abrirRescate( object pc, object lider );
void QST_abrirRescate( object pc, object lider ) {
    object npc = GetLocalObject( lider, "QSTprincipal" );
    int nOro = GetLocalInt( npc, "QSTrescate" );
    int nCd = 10 + GetLocalInt( npc, "QSTcr" );
    int nTok = NuiFindWindow( pc, "qst_rescate" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    string sTexto = "Alto ahí, viajero. Tenemos prisionero a un conocido de tu amigo y no pensamos soltarlo gratis.\n\n" +
        "Queremos " + IntToString( nOro ) + " de oro. Paga, o convéncenos de que no vale la pena... o atente a las consecuencias.";
    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( lider ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, jFila1 );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_resc_pagar", "Pagar " + IntToString( nOro ) + " de oro.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_resc_persuadir", "[Persuadir, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Seguro que podemos llegar a un acuerdo." +
        "|Nadie tiene por qué salir herido hoy." +
        "|Un cautivo da problemas. Suéltalos y todos ganan." +
        "|Ya tienen suficiente botín. Déjenlos ir." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_resc_enganar", "[Engañar, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Mis amigos vienen detrás con la guardia." +
        "|Esa gente no vale nada: nadie pagará por ellos." +
        "|Vengo de parte de su jefe. Dice que los suelten." +
        "|Uno de ellos tiene la fiebre roja. ¿Quieren contagiarse?" ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_resc_intimidar", "[Intimidar, CD " + IntToString( nCd ) + "] " + QST_alAzar( "Suéltalos o lo lamentarás." +
        "|He matado a gente mejor que tú por mucho menos." +
        "|Cuento hasta tres. No llegarás a oír el tres." +
        "|Míranos bien y decide si quieres morir por esto." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_resc_matar", "Acabaré con todos vosotros.", 550.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( GetName( lider ) ), NuiRect( -1.0, -1.0, 580.0, 480.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "qst_rescate" );
    SetLocalObject( pc, "QSTnpcVentana", lider );
    RDO_gestoHablar( lider, pc, "qst_rescate" );
}

// El PJ habla con un bandido de la emboscada (script qst_onconv, OBJECT_SELF = el bandido).
void QST_escHablarBandido( object pc, object bandido );
void QST_escHablarBandido( object pc, object bandido ) {
    object npc = GetLocalObject( bandido, "QSTprincipal" );
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "QSTescFase" ) != 4 || bandido != GetLocalObject( GetLocalObject( npc, "QSTarea" ), "QSTjefe" ) )
        return;
    if( GetLocalInt( npc, "QSTvar" ) == 3 )
        QST_escTraicion( npc, bandido );
    else
        QST_abrirRescate( pc, bandido );
}

// Emboscada en el destino (variantes B y C): grupo de al menos 4 bandidos tipo jefe, sin hostilidad, con un lider.
// Devuelve el lider o OBJECT_INVALID.
object QST_escEmboscada( object npc, object area, int nVar );
object QST_escEmboscada( object npc, object area, int nVar ) {
    string sId = GetLocalString( npc, "QSTid" );
    SetLocalInt( area, "QSTcrForzado", GetLocalInt( npc, "QSTcr" ) );
    SetLocalInt( area, "QSTforzarGrupo", TRUE );
    object oLider = QST_prepararZona( area, sId, QST_ESC_SGE );
    DeleteLocalInt( area, "QSTcrForzado" );
    DeleteLocalInt( area, "QSTforzarGrupo" );
    if( !GetIsObjectValid( oLider ) )
        return OBJECT_INVALID;
    DeleteLocalString( oLider, "QSTid" ); // el jefe de mision no cuenta: se cobra al terminar con todos (o con el trato)
    // minimo 4: se completa con copias del mas debil
    object oDebil = OBJECT_INVALID;
    int nMin = 1000;
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && c != oLider && GetHitDice( c ) < nMin ) {
            nMin = GetHitDice( c );
            oDebil = c;
        }
    }
    if( !GetIsObjectValid( oDebil ) )
        oDebil = oLider;
    while( n < QST_ESC_BANDIDOS_MIN && n < 12 ) {
        object c2 = CopyObject( oDebil, QST_ubicCerca( GetLocation( oDebil ), 2.0, IntToFloat( Random( 360 ) ) ), OBJECT_INVALID, "" );
        if( !GetIsObjectValid( c2 ) )
            break;
        SetLocalObject( area, "QSTc" + IntToString( n ), c2 );
        n++;
    }
    SetLocalInt( area, "QSTcN", n );
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) )
            continue;
        SetLocalInt( c, "Boss", 1 );
        SetLocalInt( c, RS_esUltimoRefuerzo_VN, TRUE ); // botin de ultimo refuerzo
        ChangeToStandardFaction( c, STANDARD_FACTION_MERCHANT ); // no hostiles hasta que se rompa el trato
        AssignCommand( c, ClearAllActions( TRUE ) );
    }
    SetLocalObject( oLider, "QSTprincipal", npc );
    SetLocalInt( oLider, "QSTbandido", TRUE );
    SetEventScript( oLider, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    return oLider;
}

// Llegada al destino. OBJECT_SELF cualquiera; npc = el escoltado, pc = quien acepto.
void QST_escLlegada( object npc, object pc );
void QST_escLlegada( object npc, object pc ) {
    object area = GetLocalObject( npc, "QSTarea" );
    int nVar = GetLocalInt( npc, "QSTvar" );
    int nCr = GetLocalInt( npc, "QSTcr" );
    object oLider = OBJECT_INVALID;
    if( nVar != 1 ) {
        QST_escRestaurarSpawn( area ); // la emboscada prepara el area con su propio CR; si falla y pasa a A, mas abajo se vuelve a apagar
        oLider = QST_escEmboscada( npc, area, nVar );
        if( !GetIsObjectValid( oLider ) ) { // no se pudo armar: pasa a la variante A
            nVar = 1;
            SetLocalInt( npc, "QSTvar", 1 );
            SetLocalInt( npc, "QSTxp", QST_ESC_XP_A_MIN + Random( QST_ESC_XP_A_MAX - QST_ESC_XP_A_MIN + 1 ) );
        }
    }
    location lOtro;
    if( GetIsObjectValid( oLider ) )
        lOtro = QST_ubicCerca( GetLocation( oLider ), 2.5, IntToFloat( Random( 360 ) ) );
    else {
        object oSonda = QST_sondaAzar( area );
        if( GetIsObjectValid( oSonda ) ) {
            lOtro = GetLocation( oSonda );
            DestroyObject( oSonda );
        }
        else
            lOtro = QST_ubicCerca( GetLocation( pc ), 25.0, IntToFloat( Random( 360 ) ) );
    }
    object otro = QST_escCrearPlebeyo( lOtro, nCr );
    if( !GetIsObjectValid( otro ) ) {
        QST_fallarMision( npc, "Algo salió mal en el destino: la misión se cancela." );
        return;
    }
    SetLocalObject( otro, "QSTprincipal", npc );
    SetLocalString( otro, "QSTescDe", GetLocalString( npc, "QSTid" ) );
    SetLocalObject( npc, "QSTotro", otro );
    SetLocalInt( npc, "QSTescN", 0 );
    // (12/2026) aviso de llegada en las tres variantes
    AssignCommand( npc, SpeakString( "Llegamos... ahora debemos encontrar a " + GetName( otro ) + "." ) );
    SendMessageToPC( pc, GetName( npc ) + ": Llegamos... ahora debemos encontrar a " + GetName( otro ) + "." );
    if( nVar == 1 ) {
        QST_escApagarSpawn( area ); // (12/2026) por si la emboscada fallo y paso a A (ya estaba apagado desde que se reservo el destino)
        object oMaestro = GetMaster( npc );
        if( GetIsObjectValid( oMaestro ) )
            RemoveHenchman( oMaestro, npc ); // deja de estar bajo su control
        SetLocalInt( npc, "QSTescFase", 2 );
        SetLocalInt( npc, "QSTescFin", QST_ahora() + QST_ESC_PLAZO_ENCUENTRO );
        DeleteLocalInt( npc, "QSTescJunto" );
        AssignCommand( npc, ClearAllActions( TRUE ) );
    }
    else {
        SetLocalInt( npc, "QSTrescate", QST_escOro( pc, QST_ESC_XP_A_MIN + Random( QST_ESC_XP_A_MAX - QST_ESC_XP_A_MIN + 1 ) ) );
        SetLocalInt( npc, "QSTescFase", 4 );
        AssignCommand( oLider, SpeakString( "¡Alto ahí, viajeros!" ) );
        SendMessageToPC( pc, "Un grupo armado os corta el paso." );
    }
}

// Fase A: los dos plebeyos caminan uno hacia el otro; al encontrarse, o si tardan demasiado, aparecen junto al PJ.
void QST_escPulsoA( object npc, object pc, object otro );
void QST_escPulsoA( object npc, object pc, object otro ) {
    if( !GetIsObjectValid( otro ) )
        return;
    int nAhora = QST_ahora();
    if( !GetLocalInt( npc, "QSTescVisto" ) && GetArea( npc ) == GetArea( otro ) && GetDistanceBetween( npc, otro ) < 15.0 ) {
        SetLocalInt( npc, "QSTescVisto", TRUE ); // (12/2026) se ven: ahi se reconocen
        AssignCommand( npc, SpeakString( "¡Allí está! ¡Es él!" ) );
        AssignCommand( otro, SpeakString( "¡Por fin! ¡Aquí!" ) );
    }
    int bJuntos = GetArea( npc ) == GetArea( otro ) && GetDistanceBetween( npc, otro ) < 3.0;
    if( bJuntos && GetLocalInt( npc, "QSTescJunto" ) == 0 )
        SetLocalInt( npc, "QSTescJunto", nAhora );
    int nJunto = GetLocalInt( npc, "QSTescJunto" );
    object area = GetLocalObject( npc, "QSTarea" );
    if( ( nJunto > 0 && nAhora - nJunto >= QST_ESC_JUNTOS ) || nAhora > GetLocalInt( npc, "QSTescFin" ) ) {
        if( GetIsObjectValid( pc ) && GetArea( pc ) == area ) { // se llevan junto al PJ y llaman su atencion
            QST_escJuntoA( npc, pc );
            QST_escJuntoA( otro, pc );
            QST_escCompletar( npc );
        }
        return;
    }
    if( nJunto == 0 ) {
        if( GetCurrentAction( npc ) == ACTION_INVALID )
            AssignCommand( npc, ActionMoveToObject( otro, FALSE, 1.5 ) );
        if( GetCurrentAction( otro ) == ACTION_INVALID )
            AssignCommand( otro, ActionMoveToObject( npc, FALSE, 1.5 ) );
    }
}

// Ciclo del escoltado (OBJECT_SELF = NPC), cada 3 s.
void QST_escPulso( string sId ) {
    object npc = OBJECT_SELF;
    if( GetLocalString( npc, "QSTid" ) != sId )
        return;
    int nFase = GetLocalInt( npc, "QSTescFase" );
    object pc = GetLocalObject( npc, "QSTdueno" );
    object area = GetLocalObject( npc, "QSTarea" );
    int nN = GetLocalInt( npc, "QSTescN" ) + 1;
    SetLocalInt( npc, "QSTescN", nN );
    if( nFase != 4 && QST_huirDeHostiles( npc ) ) { // (12/2026) huye de lo hostil que se le acerca (salvo hablando con el lider)
        DelayCommand( 3.0, QST_escPulso( sId ) );
        return;
    }
    if( nFase == 1 && GetIsObjectValid( pc ) && !GetIsDead( pc ) ) {
        if( GetArea( pc ) != GetArea( npc ) ) {
            // los asociados sin script de IA no cruzan solos las transiciones
            int nLejos = GetLocalInt( npc, "QSTescLejos" ) + 1;
            if( nLejos >= 2 ) {
                nLejos = 0;
                QST_escJuntoA( npc, pc );
            }
            SetLocalInt( npc, "QSTescLejos", nLejos );
        }
        else {
            DeleteLocalInt( npc, "QSTescLejos" );
            if( GetDistanceBetween( npc, pc ) > 5.0 && GetCurrentAction( npc ) == ACTION_INVALID )
                AssignCommand( npc, ActionMoveToObject( pc, TRUE, 3.0 ) );
            if( GetArea( pc ) == area ) {
                QST_escLlegada( npc, pc );
                if( GetLocalString( npc, "QSTid" ) != sId )
                    return;
            }
        }
    }
    else if( nFase == 2 )
        QST_escPulsoA( npc, pc, GetLocalObject( npc, "QSTotro" ) );
    else if( nFase == 3 && nN % 6 == 0 && GetIsObjectValid( pc ) && GetArea( pc ) == GetArea( npc ) ) {
        AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
        AssignCommand( npc, SpeakString( "¡Aquí! Ven a hablar conmigo." ) );
        object otro = GetLocalObject( npc, "QSTotro" );
        if( GetIsObjectValid( otro ) )
            AssignCommand( otro, SpeakString( "¡Gracias por traerlo! Hablemos." ) );
    }
    else if( nFase == 4 && GetIsObjectValid( pc ) ) {
        object lider = GetLocalObject( area, "QSTjefe" );
        if( !GetIsObjectValid( lider ) || GetIsDead( lider ) || GetIsEnemy( pc, lider ) )
            QST_escHostiles( npc, FALSE ); // lo atacaron: el trato se rompe
        else if( GetArea( pc ) == GetArea( lider ) ) {
            if( GetDistanceBetween( lider, pc ) > 5.0 ) {
                if( GetCurrentAction( lider ) == ACTION_INVALID )
                    AssignCommand( lider, ActionMoveToObject( pc, FALSE, 3.0 ) );
            }
            else if( nN % 6 == 0 && !IsInConversation( lider ) && !RDO_hablando( lider ) ) {
                AssignCommand( lider, SetFacingPoint( GetPosition( pc ) ) );
                AssignCommand( lider, SpeakString( "¡Eh, tú! Ven aquí a hablar con nosotros." ) );
            }
        }
    }
    else if( ( nFase == 5 || nFase == 7 ) && GetIsObjectValid( area ) && QST_escBandidosMuertos( area ) ) {
        if( nFase == 5 )
            QST_escCompletar( npc );
        else {
            QST_escPagarDirecto( npc );
            return;
        }
    }
    DelayCommand( 3.0, QST_escPulso( sId ) );
}

// Empieza la escolta al aceptar: el plebeyo pasa a ser asociado del PJ.
void QST_escIniciar( object npc, object pc );
void QST_escIniciar( object npc, object pc ) {
    SetLocalInt( npc, "QSTescFase", 1 );
    AddHenchman( pc, npc );
    AssignCommand( npc, DelayCommand( 3.0, QST_escPulso( GetLocalString( npc, "QSTid" ) ) ) );
}


/////////////////////////////// eventos ////////////////////////////////////////////

// Dialogo temporal del NPC marcado (script qst_onconv). OBJECT_SELF = NPC.
void QST_onConversacion();
void QST_onConversacion() {
    object npc = OBJECT_SELF;
    object oHablante = GetLastSpeaker();
    if( GetLocalInt( npc, "PERperro" ) || GetLocalInt( npc, "PERmonstruo" ) ) { // (12/2026) perro perdido (qst_per_inc)
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) ) {
            if( GetLocalInt( npc, "PERperro" ) )
                PER_hablarPerro( oHablante, npc );
            else
                PER_abrirMonstruo( oHablante, npc );
        }
        return;
    }
    if( GetLocalInt( npc, "TESbandido" ) ) { // (12/2026) saqueadores del mapa del tesoro
        if( GetListenPatternNumber() != -1 )
            ExecuteScript( "x2_def_onconv", npc );
        else if( GetIsPC( oHablante ) )
            TES_hablarBandido( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "PERhabla" ) && GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
        PER_comentar( npc, oHablante ); // y sigue con su diálogo de siempre
    if( GetLocalInt( npc, "AMBnpc" ) ) { // (12/2026) mercader ambulante (qst_amb_inc)
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            AMB_hablar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "MERnpc" ) ) { // (12/2026) grupo de mercenarios (qst_mer_inc)
        if( GetListenPatternNumber() != -1 )
            ExecuteScript( "x2_def_onconv", npc ); // gritos de combate del grupo
        else if( GetIsPC( oHablante ) )
            MER_hablar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "VIEnpc" ) && ( GetLocalInt( npc, "VIEfase" ) != 3 || GetLocalInt( npc, "VIEfuera" ) ) ) { // (12/2026) mercenario conocido (qst_vie_inc)
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            VIE_hablar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "DDCnpc" ) ) { // (12/2026) comerciante dudoso
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            DDC_hablar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "EMBnpc" ) ) // (12/2026) emboscada: contestan desde la ventana que se abre sola
        return;
    if( GetLocalInt( npc, "ASEnpc" ) ) { // (12/2026) mercenario herido y sus bandidos (qst_ase_inc)
        if( GetListenPatternNumber() != -1 ) {
            if( npc != GetLocalObject( GetArea( npc ), "ASEherido" ) && !GetLocalInt( npc, "ASEviaje" ) )
                ExecuteScript( "x2_def_onconv", npc ); // gritos de combate de los bandidos
        }
        else if( GetIsPC( oHablante ) )
            ASE_hablar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "NINnpc" ) ) { // (12/2026) nino perdido (qst_nino_inc)
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            NIN_hablar( oHablante, npc );
        return;
    }
    if( GetIsObjectValid( GetLocalObject( npc, "QSTmsjH" ) ) ) { // destinatario de una correspondencia: dialogo normal
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            QST_msjConversar( oHablante, npc );
        return;
    }
    if( GetLocalInt( npc, "QSTbandido" ) ) { // lider de la emboscada de una escolta
        if( GetListenPatternNumber() == -1 && GetIsPC( oHablante ) )
            QST_escHablarBandido( oHablante, npc );
        return;
    }
    object oPrinc = GetLocalObject( npc, "QSTprincipal" ); // el otro plebeyo de la escolta habla en nombre del escoltado
    if( GetIsObjectValid( oPrinc ) )
        npc = oPrinc;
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
            else if( GetLocalInt( npc, "QSTtipo" ) == 3 )
                SpeakString( "Sigamos, todavía falta llegar a " + GetName( GetLocalObject( npc, "QSTarea" ) ) + ". Quedan " + QST_minutos( GetLocalInt( npc, "QSTfin" ) - QST_ahora() ) + " minutos." );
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
    if( sVentana == "qst_vie" && GetStringLeft( sElem, 8 ) == "qst_vie_" ) // (12/2026) mercenario conocido
        VIE_onNui( pc, npc, sElem, nTok );
    else if( GetStringLeft( sElem, 8 ) == "qst_emb_" ) { // (12/2026) emboscada de represalia
        NuiDestroy( pc, nTok );
        EMB_onNui( pc, npc, sElem );
    }
    else if( GetStringLeft( sElem, 8 ) == "qst_ddc_" ) { // (12/2026) comerciante dudoso
        NuiDestroy( pc, nTok );
        DDC_onNui( pc, npc, sElem );
    }
    else if( GetStringLeft( sElem, 8 ) == "qst_tes_" ) { // (12/2026) mapa del tesoro
        NuiDestroy( pc, nTok );
        TES_onNui( pc, npc, sElem );
    }
    else if( GetStringLeft( sElem, 8 ) == "qst_per_" ) { // (12/2026) perro perdido
        NuiDestroy( pc, nTok );
        PER_onNui( pc, npc, sElem );
    }
    else if( sElem == "qst_aceptar" ) {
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
    else if( sElem == "qst_msj_ok" || sElem == "qst_mer_ok" )
        NuiDestroy( pc, nTok );
    else if( GetStringLeft( sElem, 9 ) == "qst_msjp_" ) { // (12/2026) cobro del mensajero, con regateo
        NuiDestroy( pc, nTok );
        QST_msjCobrar( pc, StringToInt( GetStringRight( sElem, 1 ) ) );
    }
    else if( GetStringLeft( sElem, 8 ) == "qst_nin_" ) { // (12/2026) nino perdido
        NuiDestroy( pc, nTok );
        NIN_onNui( pc, npc, sElem );
    }
    else if( GetStringLeft( sElem, 8 ) == "qst_ase_" ) { // (12/2026) mercenario herido
        NuiDestroy( pc, nTok );
        ASE_onNui( pc, npc, sElem );
    }
    else if( GetStringLeft( sElem, 9 ) == "qst_resc_" ) {
        NuiDestroy( pc, nTok );
        int nResc = sElem == "qst_resc_pagar" ? 0 : ( sElem == "qst_resc_persuadir" ? 1 : ( sElem == "qst_resc_enganar" ? 2 : ( sElem == "qst_resc_intimidar" ? 3 : 4 ) ) );
        QST_resolverRescate( pc, npc, nResc );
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
    ExecuteScript( "tab_ciclo", GetModule() ); // eventos de tablon (tablon_inc)
    ExecuteScript( "arn_load", GetModule() ); // reto de la arena de Gloin (arn_inc)
    ExecuteScript( "grm_load", GetModule() ); // gremios de jugadores (grm_inc)
    ENC_cargar(); // (12/2026) encargos del tablon (qst_enc_inc)
}

// (12/2026) Regateo al cobrar (mensajero y carreta): las mismas opciones y reglas que QST_entregar.
json QST_botonesRegateo( json col, string sPref, int nCd );
json QST_botonesRegateo( json col, string sPref, int nCd ) {
    string sCd = IntToString( nCd );
    col = JsonArrayInsert( col, QST_boton( sPref + "0", "Gracias, ha sido un placer.", 550.0 ) );
    col = JsonArrayInsert( col, QST_boton( sPref + "1", "[Persuadir, CD " + sCd + "] " + QST_alAzar( "Creo que merezco un poco más." +
        "|Con lo que hubo que pasar, podrías ser más generoso." +
        "|Entre gente razonable, un extra no estaría de más." +
        "|Cumplí mejor de lo que pedías. Que se note en la paga." +
        "|Unas monedas más y me tendrás cuando vuelvas a necesitarlo." ), 550.0 ) );
    col = JsonArrayInsert( col, QST_boton( sPref + "2", "[Engañar, CD " + sCd + "] " + QST_alAzar( "Esto era más difícil de lo que dijiste." +
        "|Tuve que gastar de mi bolsa para cumplir." +
        "|Otro me ofrecía el doble y lo dejé por ti." +
        "|Perdí buen equipo por el camino. Me lo debes." +
        "|Tu socio me prometió un extra al terminar." ), 550.0 ) );
    return JsonArrayInsert( col, QST_boton( sPref + "3", "[Intimidar, CD " + sCd + "] " + QST_alAzar( "Exijo más." +
        "|Cuenta otra vez. Y esta vez cuenta bien." +
        "|No querrás que me vaya de aquí descontento." +
        "|Sería una pena que a tu negocio le pasara algo." +
        "|Pon más en la mesa antes de que pierda la paciencia." ), 550.0 ) );
}

// Opcion: 0 gracias, 1 persuadir, 2 enganar, 3 intimidar. Devuelve el % de oro extra; deja en el PJ la respuesta
// ("QSTregDice") y la fama a sumar o restar ("QSTregFama").
int QST_regatear( object pc, int nOpcion, int nCd, int nPremio );
int QST_regatear( object pc, int nOpcion, int nCd, int nPremio ) {
    DeleteLocalInt( pc, "QSTregFama" );
    SetLocalString( pc, "QSTregDice", "Gracias de nuevo. No lo olvidaré." );
    if( nOpcion <= 0 )
        return 0;
    int nSkill = nOpcion == 1 ? SKILL_PERSUADE : ( nOpcion == 2 ? SKILL_BLUFF : SKILL_INTIMIDATE );
    int nDado = d20();
    int nTirada = nDado + GetSkillRank( nSkill, pc );
    int nMargen = nTirada - nCd;
    SendMessageToPC( pc, "Tirada: " + IntToString( nDado ) + " + " + IntToString( nTirada - nDado ) + " = " + IntToString( nTirada ) + " contra CD " + IntToString( nCd ) + "." );
    if( nMargen >= 0 ) {
        SetLocalString( pc, "QSTregDice", nMargen >= 10 ? QST_alAzar( "Está bien, está bien... tienes toda la razón. Toma, y algo más." +
        "|No puedo discutirte eso. Te lo ganaste: aquí va un buen extra." +
        "|Me convenciste del todo. Que no se diga que soy tacaño." )
        : QST_alAzar( "Supongo que es justo. Toma un poco más." +
        "|Bueno... algo más puedo darte. Pero no te acostumbres." +
        "|Está bien, unas monedas más y quedamos en paz." ) );
        if( nOpcion == 3 )
            SetLocalInt( pc, "QSTregFama", -nPremio / 4 );
        return nMargen >= 10 ? 50 : 25;
    }
    SetLocalString( pc, "QSTregDice", nMargen <= -10 ? QST_alAzar( "¿Cómo te atreves? Toma lo acordado y vete. Todos sabrán de esto." +
        "|¡Fuera de mi vista! Toma lo tuyo. Nadie por aquí volverá a fiarse de ti." +
        "|¿Así me tratas? Cobra y lárgate. Esto se va a saber." )
        : QST_alAzar( "No. Lo acordado es lo acordado." +
        "|Buen intento, pero no hay más." +
        "|Lo hablado fue eso y eso es lo que hay." ) );
    SetLocalInt( pc, "QSTregFama", nMargen <= -10 ? -( nPremio * 3 ) / 2 : -nPremio );
    return 0;
}

#include "qst_msj_inc"
#include "qst_nino_inc" // (12/2026) mision del nino perdido
#include "qst_amb_inc" // (12/2026) mercader ambulante
#include "qst_car_inc" // (12/2026) defensa de la carreta rota
#include "qst_mer_inc" // (12/2026) grupos de mercenarios
#include "qst_ase_inc" // (12/2026) mercenario herido entre bandidos
#include "qst_vie_inc" // (12/2026) reencuentro con el mercenario salvado
#include "qst_emb_inc" // (12/2026) emboscada de represalia
#include "rdo_perg_inc" // (12/2026) listas de pergaminos, para el comerciante dudoso
#include "qst_ddc_inc" // (12/2026) comerciante de aspecto dudoso
#include "qst_enc_inc" // (12/2026) encargos del tablon: cargar mercancias
#include "qst_per_inc" // (12/2026) el perro perdido
#include "qst_tes_inc" // (12/2026) el mapa del tesoro
#include "qst_cul_inc" // (12/2026) el ritual de los sectarios
