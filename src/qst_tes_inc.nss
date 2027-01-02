// qst_tes_inc - El mapa del tesoro (12/2026). Incluido al final de qst_inc, después de qst_per_inc.
//
// 5 % al matar un humanoide: cae un mapa (mapa_tesoro). El destino (a 3-7 mapas de una ciudad al azar) se fija al primer uso,
// que solo dice (sin tirada) en qué ciudad empieza el camino; las tiradas empiezan una vez allí.
// Usarlo (una vez por área): lectura y Saber local, geografía o naturaleza (el mejor) contra el nivel del PJ menos los fallos: dice hacia dónde ir; si falla,
// duda entre dos rumbos. En el área destino elige un punto (a 10-25 m) y cada uso dice cuántos pasos faltan; a 3 m ofrece excavar:
// fundido a negro, agujero y cofre. Según los fallos: 0-1 sin bandidos; 2-3 llegan al cerrar el cofre; 4 aparecen al querer cavar;
// 5-10 ya lo desenterraron y siguen ahí (el botín lo lleva el jefe); más de 10, cofre vacío y nadie. Jefe de CR nivel+2: antes de pelear se puede hablar (clic).
// Si el tesoro lo tienes tú, lo reclaman: entregarlo, reclamarlo (pelea), intimidar, persuadir o engañar. Si lo tienen ellos,
// se lo exiges: si te lo dejan, el botín aparece en el cofre; si matas al jefe, cae de su cuerpo.
// Con el cofre vacío (más de 10 fallos), /huellas tira Buscar oculto (CD: como en /huellas, terreno, noche, nieve, lluvia y -3 por ser un grupo;
// la tormenta ya resta en Buscar. Más 1 por cada fallo por encima de 10) y da el rastro: en el mapa
// vecino están los saqueadores con el botín, como última oportunidad.
// Todo el estado va en variables del objeto. Debug: /quest 12 da un mapa (sub 1 sin bandidos, 2 al abrir, 3 al cavar, 4 ya cavado, 5 cofre vacío).
//
// Mapa y rumor comparten un enfriamiento de 3 días reales por PJ (el rumor lo gasta solo si decide averiguar).
// Rumor (sin mapa): en una taberna, con Buscar información contra 10 + medio nivel. Si el PJ quiere averiguar, se hacen todas las tiradas
// juntas de Buscar información (una por mapa del camino, hasta lograrlas; CD nivel - fallos) y la ruta queda en el diario.
// El estado va en variables del PJ (hace de "mapa"). Al llegar, los pasos se avisan solos; misma tabla de fallos.
// Debug: /quest 12 6 ofrece el rumor en cualquier taberna.

const int   TES_PROB      = 5;
const int   TES_DIST_MIN  = 3;
const int   TES_DIST_MAX  = 7;
const float TES_CERCA     = 3.0;
const float TES_PUNTO_MIN = 10.0;
const float TES_PUNTO_MAX = 25.0;
const int   TES_ENFRIA    = 259200; // 3 días reales entre un mapa o rumor y el siguiente
const float TES_GIRO      = 180.0; // el frente de un placeable es facing+180
const int   TES_TOKEN      = 61500;  // texto del diario del rumor (module.jrl "rdo_tesoro")

#include "nwnx_core"
#include "nwnx_player"
#include "rdo_huella_inc"

// ---------------------------------------------------------------- enfriamiento

int TES_enEspera( object pc );
int TES_enEspera( object pc ) {
    return GetCampaignInt( "rdo_tesoro", "espera", pc ) > QST_ahora();
}

void TES_gastar( object pc );
void TES_gastar( object pc ) {
    SetCampaignInt( "rdo_tesoro", "espera", QST_ahora() + TES_ENFRIA, pc );
}

// ---------------------------------------------------------------- destino y camino

string TES_elegirDestino();
string TES_elegirDestino() {
    object oMod = GetModule();
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return "";
    int i;
    for( i = 0; i < 8; i++ ) {
        string sTag = "", sCiudad = "";
        switch( Random( 4 ) ) {
            case 0: sTag = "TABLON_BENZOR"; sCiudad = "Benzor"; break;
            case 1: sTag = "TABLON_BROSNA"; sCiudad = "Brosna"; break;
            case 2: sTag = "TABLON_TOBARO"; sCiudad = "Tobaro"; break;
            default: sTag = "TABLON_TROMMEL"; sCiudad = "Trommel"; break;
        }
        object t = GetObjectByTag( sTag );
        if( !GetIsObjectValid( t ) )
            continue;
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
            "SELECT a.ref FROM (SELECT ref, MIN(d) AS dd FROM r GROUP BY ref) m JOIN qst_area a ON a.ref = m.ref " +
            "WHERE m.dd >= @min AND a.sge <> '' AND a.cr > 0 ORDER BY random() LIMIT 10;" );
        SqlBindString( q, "@o", GetResRef( GetArea( t ) ) );
        SqlBindInt( q, "@max", TES_DIST_MAX );
        SqlBindInt( q, "@min", TES_DIST_MIN );
        while( SqlStep( q ) ) {
            string sRef = SqlGetString( q, 0 );
            object a = GetLocalObject( oMod, "QSTA_" + sRef );
            if( GetIsObjectValid( a ) && !GetLocalInt( a, "QSTciudad" ) && !GetLocalInt( a, "seguro" ) && !GetIsAreaInterior( a ) ) {
                SetLocalString( oMod, "TESini", GetResRef( GetArea( t ) ) );
                SetLocalString( oMod, "TESciu", sCiudad );
                return sRef;
            }
        }
    }
    return "";
}

// primer paso del camino más corto. "" si desde aquí no se llega
string TES_siguiente( string sDe, string sA );
string TES_siguiente( string sDe, string sA ) {
    sqlquery q = SqlPrepareQueryObject( GetModule(),
        "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < 30) " +
        "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
    SqlBindString( q, "@dest", sA );
    SqlBindString( q, "@cur", sDe );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : "";
}

string TES_rumbo( string r );
string TES_rumbo( string r ) {
    if( r == "norte" || r == "sur" || r == "este" || r == "oeste" ) return "al " + r;
    if( r == "sube" ) return "subiendo";
    if( r == "baja" ) return "bajando";
    if( r == "entra" ) return "entrando";
    if( r == "sale" ) return "saliendo";
    return "por la salida más cercana";
}

// ---------------------------------------------------------------- área

// el destino queda sin spawn (como el de una escolta); si nadie cava, vuelve a los 30 minutos
void TES_encender( object area );
void TES_encender( object area ) {
    if( !GetLocalInt( area, "TESapag" ) )
        return;
    DeleteLocalInt( area, "TESapag" );
    QST_escRestaurarSpawn( area );
}

void TES_caducar( object area, int nHasta );
void TES_caducar( object area, int nHasta ) {
    if( GetLocalInt( area, "TESapag" ) == nHasta )
        TES_encender( area );
}

void TES_fin( object estado );
void TES_fin( object estado ) {
    if( !GetIsObjectValid( estado ) )
        return;
    if( !GetIsPC( estado ) ) {
        DestroyObject( estado );
        return;
    }
    DeleteLocalString( estado, "TESdest" );
    DeleteLocalString( estado, "TESpunto" );
    DeleteLocalString( estado, "TESpos" );
    DeleteLocalString( estado, "TESruta" );
    DeleteLocalInt( estado, "TESrastro" );
    DeleteLocalString( estado, "TESciudad" );
    DeleteLocalInt( estado, "TESfallos" );
    DeleteLocalInt( estado, "TESlimpio" );
    DeleteLocalInt( estado, "TESofrecido" );
    AddJournalQuestEntry( "rdo_tesoro", 2, estado, FALSE, FALSE, TRUE );
}

void TES_apagar( object area );
void TES_apagar( object area ) {
    if( !GetIsObjectValid( area ) || GetLocalString( area, "QSTid" ) != "" || ( GetLocalInt( area, "QSTescApag" ) && !GetLocalInt( area, "TESapag" ) ) )
        return;
    QST_escApagarSpawn( area );
    int nHasta = QST_ahora() + 1800;
    SetLocalInt( area, "TESapag", nHasta );
    AssignCommand( GetModule(), DelayCommand( 1801.0, TES_caducar( area, nHasta ) ) );
}

int TES_tomarZona( object area, int nNivel );
int TES_tomarZona( object area, int nNivel ) {
    TES_encender( area );
    if( !QST_areaLibre( area ) )
        return FALSE;
    string sId = "TES" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    SetLocalString( area, "QSTid", sId );
    SetLocalString( area, "TESid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, nNivel + 2 > 40 ? 40 : nNivel + 2 );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );
    SetLocalInt( area, "QSTcN", 0 );
    return TRUE;
}

location TES_punto( object item, object area );
location TES_punto( object item, object area ) {
    vector v = Vector( GetLocalFloat( item, "TESx" ), GetLocalFloat( item, "TESy" ), 0.0 );
    v.z = GetGroundHeight( Location( area, v, 0.0 ) );
    return Location( area, v, 0.0 );
}

int TES_elegirPunto( object item, object pc );
int TES_elegirPunto( object item, object pc ) {
    location lPc = GetLocation( pc );
    float fPc = GetGroundHeight( lPc );
    int i;
    for( i = 0; i < 60; i++ ) {
        float fDist = TES_PUNTO_MIN + IntToFloat( Random( FloatToInt( TES_PUNTO_MAX - TES_PUNTO_MIN ) + 1 ) );
        location l = QST_ubicCerca( lPc, fDist, IntToFloat( Random( 360 ) ) );
        if( !ASE_puntoBueno( l, fPc, 2.0 ) )
            continue;
        int k, bOk = TRUE;
        for( k = 0; k < 8 && bOk; k++ )
            bOk = ASE_puntoBueno( QST_ubicCerca( l, 3.0, IntToFloat( k * 45 ) ), GetGroundHeight( l ), AMB_DESNIVEL );
        if( !bOk || GetDistanceBetweenLocations( lPc, l ) < TES_PUNTO_MIN )
            continue;
        vector v = GetPositionFromLocation( l );
        SetLocalFloat( item, "TESx", v.x );
        SetLocalFloat( item, "TESy", v.y );
        SetLocalString( item, "TESpunto", GetResRef( GetArea( pc ) ) );
        return TRUE;
    }
    return FALSE;
}

// ---------------------------------------------------------------- escena

int TES_plan( object item, object pc );
int TES_plan( object item, object pc ) {
    QST_dbgLeer( pc );
    int nSub = GetLocalInt( pc, "QSTdbgSub" );
    if( QST_esDebug( pc ) && GetLocalInt( pc, "QSTdbgTipo" ) == 12 && nSub >= 1 && nSub <= 5 )
        return nSub;
    int f = GetLocalInt( item, "TESfallos" );
    return f <= 1 ? 1 : ( f <= 3 ? 2 : ( f == 4 ? 3 : ( f <= 10 ? 4 : 5 ) ) );
}

int TES_vivos( object area );
int TES_vivos( object area ) {
    int i, n = 0;
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object b = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( b ) && !GetIsDead( b ) )
            n++;
    }
    return n;
}

void TES_pelea( object area, object pc );
void TES_pelea( object area, object pc ) {
    if( GetLocalInt( area, "TESfase" ) == 2 )
        return;
    SetLocalInt( area, "TESfase", 2 );
    int i;
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object b = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( b ) || GetIsDead( b ) )
            continue;
        ChangeToStandardFaction( b, STANDARD_FACTION_HOSTILE );
        AssignCommand( b, ClearAllActions( TRUE ) );
        RDO_pelear( b, pc );
    }
}

// el jefe (CR nivel+2) y los suyos, alrededor de l
void TES_bandidos( object area, location l, string sFrase );
void TES_bandidos( object area, location l, string sFrase ) {
    SetLocalInt( area, "ASEbN", 3 );
    int i;
    for( i = 0; i < 3; i++ )
        SetLocalLocation( area, "ASEb" + IntToString( i ), ASE_alrededor( l, i == 0 ? 2.0 : 3.0, IntToFloat( i * 120 ) ) );
    SetLocalInt( area, "EMBcaster", TRUE ); // el último es un lanzador
    ExecuteScript( "qst_ase_band", area );
    DeleteLocalInt( area, "EMBcaster" );
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object b = GetLocalObject( area, "QSTc" + IntToString( i ) );
        SetLocalInt( b, "TESbandido", TRUE );
        SetLocalInt( b, "SPCsinBotin", TRUE ); // dan XP, pero el botín es el del cofre
        SetLocalString( b, "TESconv", GetEventScript( b, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) );
        SetEventScript( b, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    }
    object oJefe = GetLocalObject( area, "QSTc0" );
    SetName( oJefe, "Jefe de los saqueadores" );
    SetLocalInt( area, "TESfase", 1 );
    SetLocalInt( area, "TESplazo", QST_ahora() + 30 );
    DelayCommand( 1.0, AssignCommand( oJefe, SpeakString( sFrase ) ) );
}

void TES_botin( object pc, object oDestino );
void TES_botin( object pc, object oDestino ) {
    int nNivel = QST_nivelPj( pc ) + 2; // como el de un encuentro de jefe
    if( nNivel > 40 )
        nNivel = 40;
    SetLocalObject( GetModule(), "RTGdestino", oDestino );
    RTG_determineLoot( pc, Random_generateItemCr( nNivel ), QST_CAZA_TOKENS_BOTIN, OBJECT_INVALID, 0.0, IntToFloat( nNivel ) );
    DeleteLocalObject( GetModule(), "RTGdestino" );
    // se marca lo del cofre, para poder entregarlo a quien lo reclame
    object area = GetArea( pc );
    if( oDestino != GetLocalObject( area, "TEScofre" ) )
        return;
    int nOro = 0;
    object i = GetFirstItemInInventory( oDestino );
    while( GetIsObjectValid( i ) ) {
        SetLocalString( i, "TESbotin", GetLocalString( area, "TESid" ) );
        nOro += GetLocalInt( i, CIB_Oro_monto_VN );
        i = GetNextItemInInventory( oDestino );
    }
    SetLocalInt( area, "TESoro", nOro );
}

// agujero en vPozo y el cofre entre quien cava y el agujero, mirándolo
object TES_cofre( object area, object pc, vector vPozo );
object TES_cofre( object area, object pc, vector vPozo ) {
    vector vDir = vPozo - GetPosition( pc );
    vDir.z = 0.0;
    float fAng = VectorMagnitude( vDir ) > 0.5 ? VectorToAngle( vDir ) : GetFacing( pc );
    vector vCofre = vPozo - Vector( cos( fAng ), sin( fAng ), 0.0 ) * 1.4;
    vCofre.z = GetGroundHeight( Location( area, vCofre, 0.0 ) );
    vPozo.z = GetGroundHeight( Location( area, vPozo, 0.0 ) );
    object pozo = CreateObject( OBJECT_TYPE_PLACEABLE, "x2_plc_hole_b", Location( area, vPozo, fAng ), FALSE, "TESpozo" );
    // facing opuesto al de quien cava, más el giro propio de los placeables
    object cofre = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_chest1", Location( area, vCofre, fAng + 180.0 + TES_GIRO ), FALSE, "TEScofre" );
    SetPlotFlag( cofre, TRUE );
    SetUseableFlag( cofre, TRUE );
    SetName( cofre, "Cofre desenterrado" );
    SetEventScript( cofre, EVENT_SCRIPT_PLACEABLE_ON_OPEN, "qst_tes_abrir" );
    SetEventScript( cofre, EVENT_SCRIPT_PLACEABLE_ON_CLOSED, "qst_tes_cerrar" );
    SetLocalObject( area, "TEScofre", cofre );
    SetLocalObject( area, "TESpozo", pozo );
    return cofre;
}

void TES_pulso( string sId );
void TES_pulso( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "TESid" ) != sId )
        return;
    object pc = GetLocalObject( area, "TESpj" ), cofre = GetLocalObject( area, "TEScofre" );
    if( Area_isAPjInside( area ) )
        DeleteLocalInt( area, "TESvacio" );
    else
        SetLocalInt( area, "TESvacio", GetLocalInt( area, "TESvacio" ) + 2 );
    if( GetLocalInt( area, "TESvacio" ) >= 60 ) {
        ASE_borrar( cofre );
        ASE_borrar( GetLocalObject( area, "TESpozo" ) );
        DeleteLocalString( area, "TESid" );
        DeleteLocalInt( area, "TESfase" );
        DeleteLocalInt( area, "TESluego" );
        DeleteLocalInt( area, "TESbotinJefe" );
        DeleteLocalInt( area, "TESperdido" );
        DeleteLocalInt( area, "TESoro" );
        DeleteLocalInt( area, "TESvacio" );
        DeleteLocalObject( area, "TEScofre" );
        if( GetLocalString( area, "QSTid" ) == sId )
            QST_deshacerZona( area, TRUE );
        return;
    }
    int nFase = GetLocalInt( area, "TESfase" );
    if( nFase == 1 || nFase == 2 ) {
        if( !TES_vivos( area ) ) {
            SetLocalInt( area, "TESfase", 3 );
            if( GetLocalInt( area, "TESbotinJefe" ) ) // el tesoro iba con el jefe: el mapa ya no sirve
                TES_fin( GetLocalObject( area, "TESmapa" ) );
            if( GetIsObjectValid( cofre ) )
                SetUseableFlag( cofre, TRUE );
            else {
                object estado = GetLocalObject( area, "TESmapa" );
                SetLocalInt( estado, "TESlimpio", TRUE );
                DeleteLocalInt( estado, "TESofrecido" );
                DeleteLocalString( estado, "TESpos" );
                SendMessageToPC( pc, "Ya no hay quien te moleste: ahora puedes excavar." );
            }
        }
        else if( nFase == 1 ) {
            object oJefe = GetLocalObject( area, "QSTc0" );
            if( GetIsInCombat( oJefe ) || GetCurrentHitPoints( oJefe ) < GetMaxHitPoints( oJefe ) || QST_ahora() > GetLocalInt( area, "TESplazo" ) )
                TES_pelea( area, pc );
        }
    }
    DelayCommand( 2.0, TES_pulso( sId ) );
}

// deja la escena montada en el área; FALSE si el área está ocupada por otra cosa
int TES_escena( object area, object pc, object item, int bCallado = FALSE );
int TES_escena( object area, object pc, object item, int bCallado = FALSE ) {
    if( GetLocalString( area, "TESid" ) != "" || !TES_tomarZona( area, QST_nivelPj( pc ) ) ) {
        if( !bCallado )
            SendMessageToPC( pc, "No es buen momento para cavar aquí. Prueba más tarde." );
        return FALSE;
    }
    SetLocalObject( area, "TESpj", pc );
    SetLocalObject( area, "TESmapa", item );
    AssignCommand( area, DelayCommand( 2.0, TES_pulso( GetLocalString( area, "TESid" ) ) ) );
    return TRUE;
}

void TES_fundido( object area, int bNegro );
void TES_fundido( object area, int bNegro ) {
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area ) {
            if( bNegro )
                FadeToBlack( m, FADE_SPEED_FAST );
            else
                FadeFromBlack( m, FADE_SPEED_MEDIUM );
        }
        m = GetNextPC();
    }
}

void TES_cavado( object area, object pc, object item );
void TES_cavado( object area, object pc, object item ) {
    if( GetArea( pc ) == area && GetIsObjectValid( item ) ) {
        vector vDir = GetPositionFromLocation( TES_punto( item, area ) ) - GetPosition( pc );
        vDir.z = 0.0;
        float fAng = VectorMagnitude( vDir ) > 0.5 ? VectorToAngle( vDir ) : GetFacing( pc );
        TES_botin( pc, TES_cofre( area, pc, GetPosition( pc ) + Vector( cos( fAng ), sin( fAng ), 0.0 ) * 2.8 ) );
        if( GetLocalInt( item, "TESlimpio" ) == FALSE && TES_plan( item, pc ) == 2 )
            SetLocalInt( area, "TESluego", TRUE ); // llegan al abrir el cofre
    }
    TES_fundido( area, FALSE );
}

void TES_excavar( object pc );
void TES_excavar( object pc ) {
    object item = GetLocalObject( pc, "TESitem" ), area = GetArea( pc );
    if( !GetIsObjectValid( item ) || GetLocalString( item, "TESpunto" ) != GetResRef( area ) || GetIsDead( pc ) || GetIsInCombat( pc )
        || GetDistanceBetweenLocations( GetLocation( pc ), TES_punto( item, area ) ) > TES_CERCA + 1.0 )
        return;
    int bLimpio = GetLocalInt( item, "TESlimpio" );
    if( bLimpio && GetLocalString( area, "TESid" ) != "" ) {
        if( GetIsObjectValid( GetLocalObject( area, "TEScofre" ) ) || GetLocalInt( area, "TESfase" ) != 3 )
            return;
    }
    else {
        if( !TES_escena( area, pc, item ) )
            return;
        if( !bLimpio && TES_plan( item, pc ) == 3 ) { // se adelantan
            TES_bandidos( area, TES_punto( item, area ), "¡Eh! ¿Qué haces aquí? Ese sitio tiene dueño." );
            return;
        }
    }
    TES_fundido( area, TRUE );
    AssignCommand( area, DelayCommand( 1.5, TES_cavado( area, pc, item ) ) );
}

// (script qst_tes_abrir, OnOpen del cofre)
void TES_abrir( object cofre );
void TES_abrir( object cofre ) {
    object area = GetArea( cofre ), pc = GetLastOpenedBy();
    if( !GetIsPC( pc ) || GetLocalInt( cofre, "TESabierto" ) )
        return;
    SetLocalInt( cofre, "TESabierto", TRUE );
    if( GetLocalInt( cofre, "TESvacio" ) ) // el mapa sigue, por si busca huellas
        return;
    object item = GetLocalObject( area, "TESmapa" );
    TES_fin( item ); // el mapa (o el rumor) ya no sirve
}

// (script qst_tes_cerrar, OnClosed del cofre) con 2-3 fallos los bandidos llegan después de cerrarlo
void TES_cerrar( object cofre );
void TES_cerrar( object cofre ) {
    object area = GetArea( cofre ), pc = GetLastClosedBy();
    if( !GetIsPC( pc ) )
        return;
    if( GetLocalInt( area, "TESluego" ) ) {
        DeleteLocalInt( area, "TESluego" );
        SetLocalObject( area, "TESpj", pc );
        AssignCommand( area, DelayCommand( 10.0, TES_bandidos( area, GetLocation( pc ), "¡Eh! Creo que tienes algo que nos pertenece." ) ) );
    }
}

// ---------------------------------------------------------------- usar el mapa

void TES_ventanaCavar( object pc );
void TES_ventanaCavar( object pc ) {
    json jCol = JsonArrayInsert( JsonArray(), QST_texto( "Has llegado al lugar que marca el mapa. ¿Quieres intentar excavar?", 420.0, 80.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_si", "Sí, a cavar.", 420.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_no", "Todavía no.", 420.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Mapa del tesoro" ), NuiRect( -1.0, -1.0, 450.0, 230.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_tes" );
}

// con 5 fallos o más, al llegar otros ya lo desenterraron: monta la escena y lo explica
int TES_llegaronAntes( object pc, object item );
int TES_llegaronAntes( object pc, object item ) {
    object area = GetArea( pc );
    int bRastro = GetLocalInt( item, "TESrastro" );
    int nPlan = bRastro ? 4 : TES_plan( item, pc );
    if( GetLocalInt( item, "TESlimpio" ) || nPlan < 4 || GetLocalString( area, "TESid" ) != "" )
        return FALSE;
    if( GetLocalString( item, "TESpunto" ) != GetResRef( area ) ) {
        if( !TES_elegirPunto( item, pc ) )
            return FALSE;
        TES_apagar( area );
    }
    if( !TES_escena( area, pc, item, TRUE ) )
        return FALSE;
    location l = TES_punto( item, area );
    object cofre = TES_cofre( area, pc, GetPositionFromLocation( l ) );
    if( nPlan == 4 ) {
        SetUseableFlag( cofre, FALSE ); // hasta librarse de ellos
        TES_bandidos( area, l, "Llegas tarde: lo que había aquí ya es nuestro." );
        SetLocalInt( area, "TESbotinJefe", TRUE );
        TES_botin( pc, GetLocalObject( area, "QSTc0" ) );
    }
    object pozo = GetLocalObject( area, "TESpozo" );
    if( bRastro ) { // ya no hay pozo: son ellos, con lo que se llevaron
        ASE_borrar( pozo );
        SendMessageToPC( pc, "Ahí están los que se llevaron el tesoro. No tendrás otra oportunidad." );
        return TRUE;
    }
    if( nPlan == 5 ) { // cofre vacío: buscando huellas se puede saber hacia dónde fueron (sin avisarlo)
        SetLocalInt( cofre, "TESvacio", TRUE );
        SetLocalInt( area, "TESperdido", TRUE );
        SetLocalInt( area, "TEShuella", HUE_ahora() ); // cuándo se fueron (para la lluvia)
    }
    SendMessageToPC( pc, GetIsPC( item )
        ? "La información que recogiste estaba mal. Seguiste la pista equivocada y, mientras dabas vueltas, otro llegó primero al tesoro."
        : "Te perdiste demasiado por el camino, y al llegar ya hay un pozo abierto y huellas de botas frescas. Alguien llegó antes que tú." );
    return TRUE;
}

void TES_enArea( object pc, object item );

void TES_leer( object pc, object item );
void TES_leer( object pc, object item ) {
    if( !GetIsObjectValid( item ) || GetIsDead( pc ) )
        return;
    object area = GetArea( pc );
    string sAqui = GetResRef( area ), sDest = GetLocalString( item, "TESdest" );
    if( sDest == "" || !GetIsObjectValid( GetLocalObject( GetModule(), "QSTA_" + sDest ) ) ) {
        sDest = TES_elegirDestino();
        if( sDest == "" ) {
            SendMessageToPC( pc, "El mapa está demasiado borroso. Prueba más tarde." );
            return;
        }
        SetLocalString( item, "TESdest", sDest );
        SetLocalString( item, "TESinicio", GetLocalString( GetModule(), "TESini" ) );
        SetLocalString( item, "TESciudad", GetLocalString( GetModule(), "TESciu" ) );
        DeleteLocalString( item, "TESpunto" );
        DeleteLocalInt( item, "TESempezado" );
        DeleteLocalInt( item, "TESvisto" );
    }
    if( !GetLocalInt( item, "TESempezado" ) ) { // primero hay que ir a donde empieza el camino (sin tirada)
        string sCiudad = GetLocalString( item, "TESciudad" );
        int bAlli = sAqui == GetLocalString( item, "TESinicio" ) || FindSubString( GetName( area ), sCiudad ) == 0;
        int bVisto = GetLocalInt( item, "TESvisto" );
        SetLocalInt( item, "TESvisto", TRUE );
        if( !bAlli ) {
            SendMessageToPC( pc, "El mapa parece comenzar en " + sCiudad + " (" + GetName( GetLocalObject( GetModule(), "QSTA_" + GetLocalString( item, "TESinicio" ) ) ) + "). Deberías ir allí." );
            return;
        }
        SetLocalInt( item, "TESempezado", TRUE );
        if( !bVisto ) {
            SendMessageToPC( pc, "El mapa parece comenzar aquí, en " + sCiudad + ". Vuelve a estudiarlo para seguirlo." );
            return;
        }
    }
    if( sAqui != sDest ) {
        if( GetLocalString( item, "TESleido" ) == sAqui ) {
            SendMessageToPC( pc, "Ya estudiaste el mapa aquí. Vuelve a mirarlo cuando estés en otro lugar." );
            return;
        }
        string sSig = TES_siguiente( sAqui, sDest );
        if( sSig == "" ) {
            SendMessageToPC( pc, "Desde aquí no consigues orientarte." );
            return;
        }
        SetLocalString( item, "TESleido", sAqui );
        if( sSig == sDest )
            TES_apagar( GetLocalObject( GetModule(), "QSTA_" + sDest ) );
        string r = QST_rumboDe( sAqui, sSig );
        int nCd = QST_nivelPj( pc ) - GetLocalInt( item, "TESfallos" );
        // como el conocimiento del terreno: el mejor de Saber local, geografía y (en exteriores) naturaleza
        int d = d20(), nRango = GetSkillRank( SKILL_LORE_LOCAL, pc );
        if( GetSkillRank( SKILL_LORE_GEOGRAPHY, pc ) > nRango )
            nRango = GetSkillRank( SKILL_LORE_GEOGRAPHY, pc );
        if( !GetIsAreaInterior( area ) && GetSkillRank( SKILL_LORE_NATURE, pc ) > nRango )
            nRango = GetSkillRank( SKILL_LORE_NATURE, pc );
        // (12/2026) las tiradas son ocultas: el jugador solo ve si está seguro
        if( d + nRango >= nCd ) {
            SendMessageToPC( pc, "Estás seguro: hay que seguir " + TES_rumbo( r ) + "." );
            return;
        }
        SetLocalInt( item, "TESfallos", GetLocalInt( item, "TESfallos" ) + 1 );
        string sOtro = r;
        while( sOtro == r )
            sOtro = QST_alAzar( "norte|sur|este|oeste" );
        string a = TES_rumbo( r ), b = TES_rumbo( sOtro );
        if( Random( 2 ) ) {
            string t = a; a = b; b = t;
        }
        SendMessageToPC( pc, "No estás muy seguro: puede que " + a + ", puede que " + b + ". No queda muy claro." );
        return;
    }

    TES_enArea( pc, item );
}

// en el área del tesoro
void TES_enArea( object pc, object item ) {
    object area = GetArea( pc );
    string sAqui = GetResRef( area );
    if( GetLocalString( item, "TESpunto" ) != sAqui ) {
        if( !TES_elegirPunto( item, pc ) ) {
            SendMessageToPC( pc, "Desde aquí no reconoces nada del dibujo. Muévete un poco." );
            return;
        }
        TES_apagar( area );
    }
    location l = TES_punto( item, area );
    if( TES_llegaronAntes( pc, item ) )
        return;
    if( GetDistanceBetweenLocations( GetLocation( pc ), l ) <= TES_CERCA ) {
        if( GetIsObjectValid( GetLocalObject( area, "TEScofre" ) ) && GetLocalObject( area, "TESmapa" ) == item )
            SendMessageToPC( pc, "Este es el lugar. El cofre ya está a la vista." );
        else {
            SendMessageToPC( pc, "Este es el lugar." );
            TES_ventanaCavar( pc );
        }
        return;
    }
    vector v = GetPositionFromLocation( l ) - GetPosition( pc );
    int nY = FloatToInt( fabs( v.y ) + 0.5 ), nX = FloatToInt( fabs( v.x ) + 0.5 );
    string s = "";
    if( nY > 0 )
        s = IntToString( nY ) + ( nY == 1 ? " paso al " : " pasos al " ) + ( v.y > 0.0 ? "norte" : "sur" );
    if( nX > 0 )
        s += ( s == "" ? "" : " y " ) + IntToString( nX ) + ( nX == 1 ? " paso al " : " pasos al " ) + ( v.x > 0.0 ? "este" : "oeste" );
    SendMessageToPC( pc, ( GetIsPC( item ) ? "Según lo que averiguaste: " : "Según el mapa: " ) + s + "." );
}

// (script qst_tes_usar)
void TES_usar( object pc );
void TES_usar( object pc ) {
    object item = GetLocalObject( pc, "TESitem" );
    if( GetIsInCombat( pc ) ) {
        SendMessageToPC( pc, "No puedes estudiar un mapa en pleno combate." );
        return;
    }
    AssignCommand( pc, ClearAllActions() );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_FIREFORGET_READ ) );
    AssignCommand( GetModule(), DelayCommand( 2.0, TES_leer( pc, item ) ) );
}

// ---------------------------------------------------------------- el rumor de taberna

// entrada del diario (el texto es propio de cada PJ: NWNX Player, con respaldo en el token común)
void TES_diario( object pc );
void TES_diario( object pc ) {
    string s = GetLocalInt( pc, "TESrastro" ) ? "Los que se llevaron el tesoro huyeron " + GetLocalString( pc, "TESruta" ) + "." : "Escuchaste el rumor de un solo tesoro. Para empezar tienes que ir a " + GetLocalString( pc, "TESciudad" ) + ". Camino a seguir " + GetLocalString( pc, "TESruta" ) + ".";
    if( NWNX_Core_PluginExists( "NWNX_Player" ) )
        NWNX_Player_SetCustomToken( pc, TES_TOKEN, s );
    else
        SetCustomToken( TES_TOKEN, s );
    AddJournalQuestEntry( "rdo_tesoro", 1, pc, FALSE, FALSE, TRUE );
}

void TES_averiguar( object pc );
void TES_averiguar( object pc ) {
    if( GetLocalString( pc, "TESdest" ) != "" )
        return;
    string sDest = TES_elegirDestino();
    object aDest = GetLocalObject( GetModule(), "QSTA_" + sDest );
    object aIni = GetLocalObject( GetModule(), "QSTA_" + GetLocalString( GetModule(), "TESini" ) );
    int nMapas = GetIsObjectValid( aDest ) && GetIsObjectValid( aIni ) ? QST_camino( aIni, aDest, 30 ) : 0;
    if( nMapas <= 0 ) {
        SendMessageToPC( pc, "Nadie sabe nada concreto. Quizá en otra taberna." );
        return;
    }
    // todas las tiradas de una vez: un éxito por mapa; cada fallo baja la CD en 1
    int nRango = GetSkillRank( SKILL_GATHER_INF, pc ), nNivel = QST_nivelPj( pc );
    int nExitos = 0, nFallos = 0;
    while( nExitos < nMapas && nFallos < 40 ) {
        if( d20() + nRango >= nNivel - nFallos )
            nExitos++;
        else
            nFallos++;
    }
    TES_gastar( pc );
    SetLocalString( pc, "TESdest", sDest );
    SetLocalInt( pc, "TESfallos", nFallos );
    SetLocalString( pc, "TESciudad", GetLocalString( GetModule(), "TESciu" ) );
    SetLocalString( pc, "TESruta", "desde " + GetLocalString( GetModule(), "TESciu" ) + " (" + GetName( aIni ) + "): " + GetLocalString( GetModule(), "QSTcamino" ) );
    SendMessageToPC( pc, "Escuchaste el rumor de un solo tesoro. Ve a " + GetLocalString( pc, "TESciudad" ) + " para empezar. Camino " + GetLocalString( pc, "TESruta" ) + ". Queda anotado en tu diario." );
    TES_diario( pc );
}

void TES_ventanaRumor( object pc );
void TES_ventanaRumor( object pc ) {
    json jCol = JsonArrayInsert( JsonArray(), QST_texto( "Entre las voces de la taberna escuchas a un par de personas hablar sobre un tesoro. ¿Quieres intentar tomar nota?", 420.0, 80.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_rsi", "Sí, voy a tomar nota.", 420.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_rno", "No me interesa.", 420.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Un rumor" ), NuiRect( -1.0, -1.0, 450.0, 230.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_tes" );
}

// cada 6 s: en la taberna puede salir el rumor; en el área del tesoro avisa los pasos al moverse
void TES_pulsoRumor( object pc, int bForzado );
void TES_pulsoRumor( object pc, int bForzado ) {
    object area = GetArea( pc );
    if( !GetIsObjectValid( area ) || GetIsDead( pc ) || GetIsInCombat( pc ) )
        return;
    string sAqui = GetResRef( area ), sDest = GetLocalString( pc, "TESdest" );
    if( sDest == "" ) {
        if( GetLocalString( pc, "TESrArea" ) == sAqui )
            return; // una oportunidad por visita
        SetLocalString( pc, "TESrArea", sAqui );
        if( GetLocalInt( area, MercSpawn_isActive_VN ) && ( bForzado
            || ( !TES_enEspera( pc ) && d20() + GetSkillRank( SKILL_GATHER_INF, pc ) >= 10 + QST_nivelPj( pc ) / 2 ) ) )
            TES_ventanaRumor( pc );
        return;
    }
    DeleteLocalString( pc, "TESrArea" );
    // una vez por sesión del servidor se vuelve a escribir el diario
    string sSes = "TESj" + GetPCPublicCDKey( pc ) + GetName( pc );
    if( !GetLocalInt( GetModule(), sSes ) ) {
        SetLocalInt( GetModule(), sSes, TRUE );
        TES_diario( pc );
    }
    if( sAqui != sDest )
        return;
    vector v = GetPosition( pc );
    string sPos = sAqui + IntToString( FloatToInt( v.x ) ) + "_" + IntToString( FloatToInt( v.y ) );
    if( GetLocalString( pc, "TESpos" ) == sPos )
        return; // quieto: no repite
    SetLocalString( pc, "TESpos", sPos );
    if( GetLocalString( area, "TESid" ) != "" && GetLocalObject( area, "TESmapa" ) == pc && GetIsObjectValid( GetLocalObject( area, "TEScofre" ) ) )
        return; // la escena ya está montada
    if( GetLocalString( pc, "TESpunto" ) == sAqui && GetDistanceBetweenLocations( GetLocation( pc ), TES_punto( pc, area ) ) <= TES_CERCA ) {
        if( GetLocalInt( pc, "TESofrecido" ) )
            return;
        SetLocalInt( pc, "TESofrecido", TRUE );
    }
    else
        DeleteLocalInt( pc, "TESofrecido" );
    SetLocalObject( pc, "TESitem", pc );
    TES_enArea( pc, pc );
}

// ---------------------------------------------------------------- bandidos y ventanas

void TES_hablarBandido( object pc, object b );
void TES_hablarBandido( object pc, object b ) {
    object area = GetArea( b );
    if( GetLocalInt( area, "TESfase" ) != 1 )
        return;
    SetLocalInt( area, "TESplazo", QST_ahora() + 60 );
    object oJefe = GetLocalObject( area, "QSTc0" );
    if( !GetIsObjectValid( oJefe ) || GetIsDead( oJefe ) )
        oJefe = b;
    string sCd = IntToString( 10 + GetHitDice( oJefe ) );
    // 1: el tesoro lo tiene el PJ; 2: lo tienen ellos; 0: todavía está enterrado
    int nCaso = GetLocalInt( area, "TESbotinJefe" ) ? 2 : ( GetLocalInt( GetLocalObject( area, "TEScofre" ), "TESabierto" ) ? 1 : 0 );
    string sDice, sPelear, sInt, sPer, sEng;
    if( nCaso == 1 ) {
        sDice   = "Creo que tienes algo que nos pertenece. Devuélvelo y nos vamos.";
        sPelear = QST_alAzar( "Esto me pertenece. Yo lo encontré.|Lo desenterré yo: a mí me pertenece.|El que lo encuentra se lo queda." );
        sInt    = QST_alAzar( "Es mío, y el que quiera tocarlo acabará en ese agujero.|Marchaos antes de que cave cuatro hoyos más.|Venid a por él, si no apreciáis vuestras manos." );
        sPer    = QST_alAzar( "Lo encontré yo con mi propio esfuerzo. No hay motivo para sangrar.|Si fuera vuestro no seguiría enterrado. Dejémoslo en paz.|Un tesoro sin desenterrar no tiene dueño, y lo sabéis." );
        sEng    = QST_alAzar( "Aquí solo había piedras y un cofre podrido. Os han engañado.|Alguien se me adelantó; yo llegué tarde, como vosotros.|Este cofre no es el que buscáis: el vuestro está más al norte." );
    }
    else if( nCaso == 2 ) {
        sDice   = "Llegas tarde: esto lo desenterramos nosotros. Date la vuelta.";
        sPelear = QST_alAzar( "Entonces os lo quitaré.|Ese botín no sale de aquí con vosotros.|Demasiadas palabras. ¡En guardia!" );
        sInt    = QST_alAzar( "Si me dejáis el botín, os perdonaré la vida.|Soltad eso y podréis seguir respirando.|El botín o la vida. Elegid deprisa." );
        sPer    = QST_alAzar( "Dejadme el botín y marchaos: nadie tiene que morir hoy.|Ese mapa era mío. Dejad lo que sacasteis y aquí no ha pasado nada.|No vale la vida de ninguno. Dejadlo y os vais enteros." );
        sEng    = QST_alAzar( "La guardia viene detrás de mí. Soltad eso y corred.|Ese tesoro está maldito. Yo sé cómo quitarlo; vosotros no.|Trabajo para el dueño de ese botín, y no está de humor." );
    }
    else {
        sDice   = "Ese sitio tiene dueño. Lárgate antes de que te arrepientas.";
        sPelear = QST_alAzar( "Yo llegué primero: es mío.|Tengo el mapa, así que me pertenece.|Pues tendréis que echarme." );
        sInt    = QST_alAzar( "Largaos mientras podáis caminar.|El último que me amenazó sigue enterrado.|Contad hasta tres y desapareced." );
        sPer    = QST_alAzar( "Nadie gana si acabamos sangrando. Marchaos.|Hay botines más fáciles que este. Dejadlo.|Aquí puede que no haya nada. No vale la pena morir por eso." );
        sEng    = QST_alAzar( "La guardia viene detrás de mí.|Ese tesoro está maldito. Todo vuestro, si os atrevéis.|Aquí solo entierro a un viejo amigo. Un poco de respeto." );
    }
    json jCol = JsonArrayInsert( JsonArray(), NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( oJefe ) ),
        QST_texto( sDice, 410.0, 120.0 ) ) ) );
    if( nCaso == 1 )
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_entregar", QST_alAzar( "Está bien, no quiero problemas: tomadlo.|Vale, es vuestro. No quiero líos.|Tomadlo. Prefiero seguir entero." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_pelear", sPelear, 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_intimidar", "[Intimidar, CD " + sCd + "] " + sInt, 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_persuadir", "[Persuadir, CD " + sCd + "] " + sPer, 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_tes_enganar", "[Engañar, CD " + sCd + "] " + sEng, 550.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( oJefe ) ), NuiRect( -1.0, -1.0, 580.0, 420.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_tes" );
    SetLocalObject( pc, "QSTnpcVentana", oJefe );
}

// los bandidos se van
void TES_marcharse( object area ) {
    int i;
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object b = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( b ) && !GetIsDead( b ) ) {
            ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( b ) );
            ASE_borrar( b );
        }
    }
}

// quita lo que salió del cofre (objetos y oro), esté en el cofre, en el suelo o encima de cualquiera del área
void TES_recoger( object duenio, string sId ) {
    object i = GetFirstItemInInventory( duenio );
    while( GetIsObjectValid( i ) ) {
        if( GetLocalString( i, "TESbotin" ) == sId ) {
            object area = GetArea( duenio );
            SetLocalInt( area, "TESoroQueda", GetLocalInt( area, "TESoroQueda" ) + GetLocalInt( i, CIB_Oro_monto_VN ) );
            DeleteLocalString( i, "TESbotin" );
            DestroyObject( i );
        }
        i = GetNextItemInInventory( duenio );
    }
}

void TES_entregar( object area, object pc );
void TES_entregar( object area, object pc ) {
    string sId = GetLocalString( area, "TESid" );
    DeleteLocalInt( area, "TESoroQueda" );
    TES_recoger( GetLocalObject( area, "TEScofre" ), sId );
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_ITEM && GetLocalString( o, "TESbotin" ) == sId ) {
            SetLocalInt( area, "TESoroQueda", GetLocalInt( area, "TESoroQueda" ) + GetLocalInt( o, CIB_Oro_monto_VN ) );
            DestroyObject( o );
        }
        o = GetNextObjectInArea( area );
    }
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area ) {
            TES_recoger( m, sId );
            int n;
            for( n = 0; n < NUM_INVENTORY_SLOTS; n++ ) {
                object e = GetItemInSlot( n, m );
                if( GetIsObjectValid( e ) && GetLocalString( e, "TESbotin" ) == sId )
                    DestroyObject( e );
            }
        }
        m = GetNextPC();
    }
    // el oro que ya se había repartido sale de los bolsillos del grupo
    int nOro = GetLocalInt( area, "TESoro" ) - GetLocalInt( area, "TESoroQueda" );
    int nMiembros = 0;
    for( m = GetFirstFactionMember( pc, TRUE ); GetIsObjectValid( m ); m = GetNextFactionMember( pc, TRUE ) )
        if( GetArea( m ) == area )
            nMiembros++;
    for( m = GetFirstFactionMember( pc, TRUE ); GetIsObjectValid( m ) && nOro > 0 && nMiembros > 0; m = GetNextFactionMember( pc, TRUE ) ) {
        if( GetArea( m ) != area )
            continue;
        int nParte = ( nOro + nMiembros - 1 ) / nMiembros;
        if( nParte > GetGold( m ) )
            nParte = GetGold( m );
        if( nParte > 0 )
            TakeGoldFromCreature( nParte, m, TRUE );
        nOro -= nParte;
        nMiembros--;
    }
    DeleteLocalInt( area, "TESoro" );
    DeleteLocalInt( area, "TESoroQueda" );
}

void TES_mirar( object pc );
void TES_onNui( object pc, object npc, string sElem );
void TES_onNui( object pc, object npc, string sElem ) {
    if( sElem == "qst_tes_si" ) {
        TES_excavar( pc );
        return;
    }
    if( sElem == "qst_tes_mirar" ) {
        TES_mirar( pc );
        return;
    }
    if( sElem == "qst_tes_no" || sElem == "qst_tes_rno" )
        return;
    if( sElem == "qst_tes_rsi" ) {
        TES_averiguar( pc );
        return;
    }
    object area = GetArea( pc );
    if( GetLocalInt( area, "TESfase" ) != 1 || GetArea( npc ) != area )
        return;
    if( sElem == "qst_tes_pelear" ) {
        TES_pelea( area, pc );
        return;
    }
    if( sElem == "qst_tes_entregar" ) {
        SetLocalInt( area, "TESplazo", QST_ahora() + 60 );
        TES_entregar( area, pc );
        AssignCommand( npc, SpeakString( "Así me gusta. Aquí no ha pasado nada." ) );
        DelayCommand( 2.0, TES_marcharse( area ) );
        return;
    }
    int nSkill = sElem == "qst_tes_intimidar" ? SKILL_INTIMIDATE : ( sElem == "qst_tes_persuadir" ? SKILL_PERSUADE : SKILL_BLUFF );
    int d = d20(), n = d + GetSkillRank( nSkill, pc ), nCd = 10 + GetHitDice( npc );
    SendMessageToPC( pc, "Tirada: " + IntToString( n ) + " contra CD " + IntToString( nCd ) + "." );
    if( n < nCd ) {
        AssignCommand( npc, SpeakString( "Buen intento. ¡A por él!" ) );
        TES_pelea( area, pc );
        return;
    }
    AssignCommand( npc, SpeakString( "Bah... no vale la pena. Vámonos." ) );
    if( GetLocalInt( area, "TESbotinJefe" ) ) { // se van sin el tesoro: queda en el cofre
        DeleteLocalInt( area, "TESbotinJefe" );
        TES_botin( pc, GetLocalObject( area, "TEScofre" ) );
    }
    SetLocalInt( area, "TESplazo", QST_ahora() + 60 );
    TES_marcharse( area );
}

// el mapa vecino por el que huyeron ("" si no hay ninguno que sirva)
string TES_huida( string sDe );
string TES_huida( string sDe ) {
    sqlquery q = SqlPrepareQueryObject( GetModule(),
        "SELECT v.b FROM qst_vec v JOIN qst_area a ON a.ref = v.b WHERE v.a = @cur ORDER BY ( a.sge <> '' AND a.cr > 0 ) DESC, random();" );
    SqlBindString( q, "@cur", sDe );
    while( SqlStep( q ) ) {
        string sRef = SqlGetString( q, 0 );
        object a = GetLocalObject( GetModule(), "QSTA_" + sRef );
        if( GetIsObjectValid( a ) && !GetLocalInt( a, "QSTciudad" ) && !GetLocalInt( a, "seguro" ) )
            return sRef;
    }
    return "";
}

// como la ventana de huellas: el grupo, el rumbo y un botón para mirar hacia allí
void TES_ventanaHuellas( object pc, string sSig, string sHacia );
void TES_ventanaHuellas( object pc, string sSig, string sHacia ) {
    SetLocalString( pc, "TESmirar", sSig );
    json jFila = JsonArray();
    jFila = JsonArrayInsert( jFila, NuiWidth( NuiLabel( JsonString( "Hacia " + sHacia ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 150.0 ) );
    jFila = JsonArrayInsert( jFila, NuiLabel( JsonString( "Un grupo de humanoides." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ) );
    jFila = JsonArrayInsert( jFila, NuiWidth( NuiId( NuiButton( JsonString( "Mirar" ) ), "qst_tes_mirar" ), 80.0 ) );
    json jCol = JsonArrayInsert( JsonArray(), NuiHeight( NuiRow( jFila ), 32.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Huellas" ), NuiRect( -1.0, -1.0, 520.0, 100.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_tes" );
}

// gira al PJ hacia la transición más cercana que lleva a ese mapa (o hacia el punto cardinal)
void TES_mirar( object pc );
void TES_mirar( object pc ) {
    object area = GetArea( pc ), oMejor = OBJECT_INVALID;
    string sSig = GetLocalString( pc, "TESmirar" );
    float fMejor = 100000.0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ) {
            object destino = GetTransitionTarget( o );
            if( GetIsObjectValid( destino ) && GetResRef( GetArea( destino ) ) == sSig && GetDistanceBetween( pc, o ) < fMejor ) {
                fMejor = GetDistanceBetween( pc, o );
                oMejor = o;
            }
        }
        o = GetNextObjectInArea( area );
    }
    if( GetIsObjectValid( oMejor ) ) {
        AssignCommand( pc, SetFacingPoint( GetPosition( oMejor ) ) );
        return;
    }
    string r = QST_rumboDe( GetResRef( area ), sSig );
    if( r == "este" || r == "norte" || r == "oeste" || r == "sur" )
        AssignCommand( pc, SetFacing( r == "este" ? 0.0 : ( r == "norte" ? 90.0 : ( r == "oeste" ? 180.0 : 270.0 ) ) ) );
}

// (script qst_tes_buscar, desde rdo_huellas: /huellas) una sola tirada de Buscar, oculta
void TES_buscar( object pc );
void TES_buscar( object pc ) {
    object area = GetArea( pc ), estado = GetLocalObject( area, "TESmapa" );
    if( !GetLocalInt( area, "TESperdido" ) || pc != GetLocalObject( area, "TESpj" ) || !GetIsObjectValid( estado ) )
        return;
    DeleteLocalInt( area, "TESperdido" );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_LOOPING_GET_LOW, 1.0, 3.0 ) );
    // los mismos ajustes que al rastrear (0 = en este terreno no quedan huellas)
    int nCd = HUE_cdArea( area );
    if( nCd > 0 )
        nCd += HUE_lluvia( area, GetLocalInt( area, "TEShuella" ) ) - 3; // -3: son un grupo
    if( GetLocalInt( estado, "TESfallos" ) > 10 && nCd > 0 )
        nCd += GetLocalInt( estado, "TESfallos" ) - 10;
    string sSig = TES_huida( GetResRef( area ) );
    if( sSig == "" || nCd == 0 || d20() + GetSkillRank( SKILL_SEARCH, pc ) < nCd ) {
        SendMessageToPC( pc, "No puedes determinar a dónde se fueron." );
        TES_fin( estado );
        return;
    }
    string sHacia = TES_rumbo( QST_rumboDe( GetResRef( area ), sSig ) );
    SetLocalString( estado, "TESdest", sSig );
    SetLocalInt( estado, "TESrastro", TRUE );
    SetLocalInt( estado, "TESempezado", TRUE );
    DeleteLocalString( estado, "TESpunto" );
    DeleteLocalString( estado, "TESleido" );
    DeleteLocalString( estado, "TESpos" );
    TES_apagar( GetLocalObject( GetModule(), "QSTA_" + sSig ) );
    TES_ventanaHuellas( pc, sSig, QST_rumboDe( GetResRef( area ), sSig ) );
    SendMessageToPC( pc, "Encontraste las huellas del grupo. Estás seguro de que se fueron " + sHacia + "." );
    if( GetIsPC( estado ) ) {
        SetLocalString( pc, "TESruta", sHacia );
        TES_diario( pc );
    }
}

// (script qst_tes_drop) al morir un humanoide
void TES_caida( object muerto );
void TES_caida( object muerto ) {
    object k = GetLastKiller();
    if( !GetIsPC( k ) )
        k = GetMaster( k );
    if( !GetIsPC( k ) || GetIsDM( k ) || GetLocalInt( muerto, "RDOrevivido" ) || GetLocalInt( muerto, "RDOescapo" )
        || GetLocalInt( muerto, "SPCsinPremio" ) || GetLocalInt( muerto, "INFcivil" ) || TES_enEspera( k ) || Random( 100 ) >= TES_PROB )
        return;
    if( GetTag( muerto ) != RS_CRIATURA_TAG && !GetIsEnemy( k, muerto ) )
        return;
    switch( GetRacialType( muerto ) ) {
        case RACIAL_TYPE_DWARF: case RACIAL_TYPE_ELF: case RACIAL_TYPE_GNOME: case RACIAL_TYPE_HALFLING:
        case RACIAL_TYPE_HALFELF: case RACIAL_TYPE_HALFORC: case RACIAL_TYPE_HUMAN:
        case RACIAL_TYPE_HUMANOID_GOBLINOID: case RACIAL_TYPE_HUMANOID_MONSTROUS:
        case RACIAL_TYPE_HUMANOID_ORC: case RACIAL_TYPE_HUMANOID_REPTILIAN:
            break;
        default:
            return;
    }
    object item = CreateItemOnObject( "mapa_tesoro", muerto );
    if( !GetIsObjectValid( item ) )
        return;
    SetIdentified( item, TRUE );
    SetDroppableFlag( item, TRUE );
    CIB_distribuir( item );
    TES_gastar( k );
}

// cada 6 s (QST_heartbeatPJ): el rumor y, en modo de prueba, el mapa
void TES_latido( object pc );
void TES_latido( object pc ) {
    if( GetIsDM( pc ) )
        return;
    int bForzado = FALSE;
    if( GetLocalInt( pc, "PRBactivo" ) ) {
        QST_dbgLeer( pc );
        if( GetLocalInt( pc, "QSTdbgTipo" ) == 12 ) {
            if( GetLocalInt( pc, "QSTdbgSub" ) == 6 )
                bForzado = TRUE;
            else if( !GetIsObjectValid( GetItemPossessedBy( pc, "mapa_tesoro" ) ) )
                SetIdentified( CreateItemOnObject( "mapa_tesoro", pc ), TRUE );
        }
    }
    // al entrar al área del tesoro perdido se ve enseguida lo que pasó
    string sAqui = GetResRef( GetArea( pc ) );
    if( !GetIsDead( pc ) && !GetIsInCombat( pc ) && sAqui != "" ) {
        object mapa = GetItemPossessedBy( pc, "mapa_tesoro" );
        if( GetIsObjectValid( mapa ) && GetLocalString( mapa, "TESdest" ) == sAqui && GetLocalInt( mapa, "TESempezado" ) )
            TES_llegaronAntes( pc, mapa );
        if( GetLocalString( pc, "TESdest" ) == sAqui )
            TES_llegaronAntes( pc, pc );
    }
    TES_pulsoRumor( pc, bForzado );
}
