/************************ Eventos de tablon (tablon) ********************************
Package: Misiones de NPC
Autor: Claude para Reinos del Ocaso (12/2026).

El juego mantiene 1 evento activo (y a veces un segundo, 30 %) mientras haya jugadores conectados. Cada evento:
  - elige un tablon (tag TABLON_*) y, a 5 areas o mas de ese tablon, un area central con salida a 4 areas o mas con CR
    (las salidas a areas CR 0 o sin CR, como interiores, no cuentan) mas 4 de esas areas vecinas (la "cruz");
  - el area central tiene un solo encuentro BOSS (CR efectivo +2, vida maxima, botin de ultimo refuerzo) con el SGE de
    no-muertos, diablos, demonios u orcos; las vecinas conservan su CR efectivo y usan ESE MISMO SGE (un solo tipo de invasion por evento);
  - variante dragon (CR efectivo central 8 o mas, o sea 10 con la suba del evento; 10 %): el area central usa sgedragones y las vecinas dejan de generar
    encuentros; al entrar a una vecina se avisa;
  - dura 1 hora o hasta que muera el jefe; despues todo vuelve a lo anterior. Al morir el jefe, todos los PJ presentes en
    el area reciben un cobro pendiente (variable en el PJ) de oro = CR efectivo x 300 (+ fama 1000-1500, dragon 3000-4000)
    que se cobra en el tablon del evento, aunque el evento ya haya terminado; si cobra el lider del grupo, cobran todos
    sus miembros que tengan el cobro pendiente. Los eventos buscan, con cierta preferencia, areas para los jugadores conectados.
Journal: categorias rdo_tablon1..4 (entradas 1 en curso, 2 jefe derrotado, 3 fallida, 4 cobrada), tokens 62000 + cat*10 + 1..3.
Scripts: tab_ciclo (arranque), tab_usar (tablon), tab_hb (heartbeat del PJ), tab_onenter (aviso del dragon).
*********************************************************************************/

#include "qst_inc"

const int    TAB_MAX_EVENTOS   = 2;
const int    TAB_DURACION      = 3600;  // segundos
const int    TAB_DIST_MIN      = 5;     // areas entre el tablon y el area central
const int    TAB_DIST_MAX      = 14;
const int    TAB_PROB_SEGUNDO  = 30;    // % de que haya un segundo evento a la vez
const int    TAB_PROB_SESGO    = 65;    // % de buscar el area para un PJ conectado
const int    TAB_PROB_DRAGON   = 10;
const int    TAB_CR_MIN_SIN_SESGO = 5;  // CR efectivo minimo del area central cuando el evento no se busca para un PJ
const int    TAB_CR_DRAGON     = 10;    // CR central minimo (ya con QST_SUBA_CR) para el evento del dragon
const int    TAB_ORO_POR_CR    = 300;
const int    TAB_FAMA_MIN      = 1000;
const int    TAB_FAMA_MAX      = 1500;
const int    TAB_FAMA_DRAGON_MIN = 3000;
const int    TAB_FAMA_DRAGON_MAX = 4000;
const int    TAB_ESPERA_MIN    = 600;   // tras terminar un evento, entre 10 y 20 minutos para el proximo
const int    TAB_ESPERA_AZAR   = 600;
const int    TAB_CATS          = 4;     // categorias del diario (rdo_tablon1..4)
const int    TAB_TOKEN_BASE    = 62000;
const string TAB_DIARIO        = "rdo_tablon";
const int    TAB_TIMER_JEFE    = 700;   // pulsos de 6 s sin combate antes de que el jefe desaparezca (>1 hora)

string TAB_temaSge();
string TAB_temaSge() {
    switch( Random( 4 ) ) {
        case 0: return "sgeundeadnecro";
        case 1: return "sgediablos";
        case 2: return "sgeorcos"; // (12/2026) invasion de orcos
    }
    return "sgedemonios";
}

// Frase que describe la amenaza segun el SGE del evento (para el anuncio y el diario). (12/2026) Una sola invasion por evento.
string TAB_frasePorSge( string sSge );
string TAB_frasePorSge( string sSge ) {
    if( sSge == "sgediablos" )
        return "una invasión de diablos";
    if( sSge == "sgedemonios" )
        return "una invasión de demonios";
    if( sSge == "sgeorcos" )
        return "una invasión de orcos";
    if( sSge == "sgedragones" )
        return "el avistamiento de una criatura draconiana";
    return "una invasión de no-muertos";
}

int TAB_slotPorId( string sId );
int TAB_slotPorId( string sId ) {
    object oMod = GetModule();
    int k;
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
        if( sId != "" && GetLocalString( oMod, "TABid" + IntToString( k ) ) == sId )
            return k;
    return 0;
}

int TAB_activos();
int TAB_activos() {
    int n = 0;
    int k;
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
        if( GetLocalString( GetModule(), "TABid" + IntToString( k ) ) != "" )
            n++;
    return n;
}

int TAB_minutos( int k );
int TAB_minutos( int k ) {
    int nResta = GetLocalInt( GetModule(), "TABfin" + IntToString( k ) ) - QST_ahora();
    if( nResta < 0 )
        nResta = 0;
    return ( nResta + 59 ) / 60;
}

// Area sin nada de misiones ni otro evento encima. bVacia: ademas sin PJ adentro.
int TAB_libre( object a, int bVacia );
int TAB_libre( object a, int bVacia ) {
    return QST_areaLibre( a, bVacia ); // (12/2026) registro unico de areas ocupadas (qst_inc)
}

// Deja las areas vecinas libres de la central en TABvtmp0..n-1 (4 al azar). Devuelve cuantas.
int TAB_vecinas( object centro );
int TAB_vecinas( object centro ) {
    object oMod = GetModule();
    sqlquery q = SqlPrepareQueryObject( oMod,
        "SELECT b.ref FROM qst_vec v JOIN qst_area b ON b.ref = v.b WHERE v.a = @c AND b.cr > 0 AND b.sge <> '' " +
        "ORDER BY (b.cr BETWEEN @lo AND @hi) DESC, random();" ); // (12/2026) primero las de CR parecido al central
    int nCrC = QST_crEfectivo( centro );
    SqlBindString( q, "@c", GetResRef( centro ) );
    SqlBindInt( q, "@lo", nCrC - 3 );
    SqlBindInt( q, "@hi", nCrC + 1 );
    int n = 0;
    while( n < 4 && SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( !TAB_libre( a, FALSE ) )
            continue;
        int nCrA = QST_crEfectivo( a );
        if( n >= 2 && ( nCrA < nCrC - 3 || nCrA > nCrC + 1 ) )
            break; // ya hay 2 de CR parecido: las demas de CR lejano no se usan
        SetLocalObject( oMod, "TABvtmp" + IntToString( n ), a );
        n++;
    }
    return n;
}

// Ruta mas corta de origen a destino por el grafo de areas: nombres de las areas (sin el origen) separados por " > ".
// Como QST_camino, pero con el alcance de los tablones (TAB_DIST_MAX). "" si no hay camino.
string TAB_ruta( object origen, object destino );
string TAB_ruta( object origen, object destino ) {
    object oMod = GetModule();
    string sDest = GetResRef( destino );
    string sCur = GetResRef( origen );
    string sCamino = "";
    int nPasos = 0;
    string sAnterior = "";
    while( sCur != sDest && nPasos < TAB_DIST_MAX + 2 ) {
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( q, "@dest", sDest );
        SqlBindString( q, "@cur", sCur );
        SqlBindInt( q, "@max", TAB_DIST_MAX + 1 );
        if( !SqlStep( q ) )
            return "";
        string sDe = sCur;
        sCur = SqlGetString( q, 0 );
        nPasos++;
        string sRumbo = QST_rumboDe( sDe, sCur );
        sCamino += ( sCamino == "" ? "" : ", " ) + QST_paso( sRumbo, sAnterior, GetName( GetLocalObject( oMod, "QSTA_" + sCur ) ) );
        sAnterior = sRumbo;
    }
    if( sCur != sDest )
        return "";
    return sCamino;
}

// (12/2026) Evento del dragon: todos los conectados ven (o, bajo techo, oyen) pasar a la bestia rumbo al area central.
void TAB_anunciarDragon( object centro );
void TAB_anunciarDragon( object centro ) {
    string sLugar = GetStringRight( GetName( centro ), 1 ) == " " ? GetStringLeft( GetName( centro ), GetStringLength( GetName( centro ) ) - 1 ) : GetName( centro );
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        object a = GetArea( pc );
        string sTexto = GetIsAreaInterior( a ) || !GetIsAreaAboveGround( a )
            ? "Un rugido lejano hace temblar las paredes y el polvo cae del techo. Algo enorme ha pasado sobre vuestras cabezas, rumbo a " + sLugar + "..."
            : "Una sombra aterradora cubre el cielo y el aire se vuelve pesado. Unas alas inmensas pasan sobre vuestras cabezas y se pierden rumbo a " + sLugar + "...";
        FloatingTextStringOnCreature( "Una sombra aterradora surca los cielos...", pc, FALSE );
        SendMessageToPC( pc, sTexto );
        pc = GetNextPC();
    }
}

// Arma el evento k con ese tablon. nCrLo..nCrHi: rango de CR efectivo del area central. TRUE si quedo armado.
int TAB_armar( int k, object tablon, int nCrLo, int nCrHi );
int TAB_armar( int k, object tablon, int nCrLo, int nCrHi ) {
    object oMod = GetModule();
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT a.ref FROM r JOIN qst_area a ON a.ref = r.ref WHERE a.cr BETWEEN @lo AND @hi AND a.sge <> '' AND " +
        "(SELECT COUNT(*) FROM qst_vec v2 JOIN qst_area b ON b.ref = v2.b WHERE v2.a = a.ref AND b.cr > 0) >= 4 " +
        "GROUP BY a.ref HAVING MIN(r.d) >= @min ORDER BY random() LIMIT 8;" );
    SqlBindString( q, "@o", GetResRef( GetArea( tablon ) ) );
    SqlBindInt( q, "@max", TAB_DIST_MAX );
    SqlBindInt( q, "@min", TAB_DIST_MIN );
    SqlBindInt( q, "@lo", nCrLo );
    SqlBindInt( q, "@hi", nCrHi );
    int nCand = 0;
    while( nCand < 8 && SqlStep( q ) ) {
        SetLocalString( oMod, "TABcand" + IntToString( nCand ), SqlGetString( q, 0 ) );
        nCand++;
    }
    int c;
    for( c = 0; c < nCand; c++ ) {
        object centro = GetLocalObject( oMod, "QSTA_" + GetLocalString( oMod, "TABcand" + IntToString( c ) ) );
        if( !TAB_libre( centro, TRUE ) )
            continue;
        int nVec = TAB_vecinas( centro );
        if( nVec < 4 )
            continue;
        int nCrEf = QST_crEfectivo( centro ); // antes de que la zona suba
        string sForz = GetLocalString( oMod, "TABforzar" ); // (12/2026) /tablon (modo de prueba): SGE pedido
        int bDragon = nCrEf + QST_SUBA_CR >= TAB_CR_DRAGON && // (12/2026) cuenta el CR con la suba del evento
            ( sForz == "" ? Random( 100 ) < TAB_PROB_DRAGON : sForz == "sgedragones" );
        if( sForz == "sgedragones" && !bDragon )
            continue;
        // (12/2026) un solo tipo de invasion por evento: el mismo SGE en el area central y en las vecinas
        string sTema = bDragon ? "sgedragones" : sForz != "" ? sForz : TAB_temaSge();
        string sId = "T" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
        // (12/2026) el jefe puede ser una criatura sola o un grupo con lider, como en la mision de BOSS; el dragon siempre solo
        if( bDragon )
            SetLocalInt( centro, "QSTforzarSolo", TRUE );
        object oJefe = QST_prepararZona( centro, sId, sTema );
        DeleteLocalInt( centro, "QSTforzarSolo" );
        if( !GetIsObjectValid( oJefe ) )
            continue;
        // jefe del evento
        int nSeq = GetLocalInt( oMod, "TABseq" ) + 1;
        SetLocalInt( oMod, "TABseq", nSeq );
        int nCat = nSeq % TAB_CATS + 1;
        int nFama = bDragon ? TAB_FAMA_DRAGON_MIN + Random( TAB_FAMA_DRAGON_MAX - TAB_FAMA_DRAGON_MIN + 1 )
                            : TAB_FAMA_MIN + Random( TAB_FAMA_MAX - TAB_FAMA_MIN + 1 );
        SetLocalString( oJefe, "TABid", sId );
        SetLocalInt( oJefe, "TABoro", nCrEf * TAB_ORO_POR_CR );
        SetLocalInt( oJefe, "TABfama", nFama );
        SetLocalInt( oJefe, "TABcat", nCat );
        SetLocalObject( oJefe, "TABtablon", tablon );
        int nCant = GetLocalInt( centro, "QSTcN" );
        int i;
        for( i = 0; i < nCant; i++ ) {
            object cr = GetLocalObject( centro, "QSTc" + IntToString( i ) );
            if( GetIsObjectValid( cr ) )
                SetLocalInt( cr, RS_temporizadorInactividad_LN, TAB_TIMER_JEFE );
        }
        // areas vecinas: SGE cambiado (o spawn apagado en el evento del dragon)
        string sK = IntToString( k );
        for( i = 0; i < nVec; i++ ) {
            object v = GetLocalObject( oMod, "TABvtmp" + IntToString( i ) );
            DeleteLocalObject( oMod, "TABvtmp" + IntToString( i ) );
            SetLocalObject( oMod, "TABvec" + sK + "_" + IntToString( i ), v );
            SetLocalString( v, "TABid", sId );
            if( bDragon ) {
                QST_cazaAlterarArea( v, 0, "" ); // guarda CR, fta y SGE originales
                SetLocalString( v, RS_sge_PN, "" ); // como un area segura: sin SGE y CR 0
                SetLocalInt( v, RS_crArea_PN, 0 );
                SetLocalInt( v, "TABaviso", TRUE );
                SetLocalString( v, "TABenterOrig", GetEventScript( v, EVENT_SCRIPT_AREA_ON_ENTER ) );
                SetEventScript( v, EVENT_SCRIPT_AREA_ON_ENTER, "tab_onenter" );
            }
            else
                QST_cazaAlterarArea( v, 0, sTema );
        }
        SetLocalInt( oMod, "TABvecN" + sK, nVec );
        SetLocalString( oMod, "TABid" + sK, sId );
        SetLocalObject( oMod, "TABcentro" + sK, centro );
        SetLocalObject( oMod, "TABtablon" + sK, tablon );
        SetLocalObject( oMod, "TABboss" + sK, oJefe );
        SetLocalInt( oMod, "TABfin" + sK, QST_ahora() + TAB_DURACION );
        SetLocalInt( oMod, "TABcat" + sK, nCat );
        SetLocalInt( oMod, "TABdragon" + sK, bDragon );
        SetLocalInt( oMod, "TABoro" + sK, nCrEf * TAB_ORO_POR_CR );
        int nTok = TAB_TOKEN_BASE + nCat * 10;
        SetCustomToken( nTok + 1, GetName( GetArea( tablon ) ) );
        SetCustomToken( nTok + 2, IntToString( TAB_DURACION / 60 ) );
        SetCustomToken( nTok + 3, GetName( centro ) );
        SetCustomToken( nTok + 5, TAB_frasePorSge( sTema ) ); // "una invasion de diablos", etc. (diario)
        SetLocalString( oMod, "TABfrase" + sK, TAB_frasePorSge( sTema ) );
        SetLocalString( oMod, "TABtema" + sK, sTema ); // para los rumores de taberna
        // (12/2026) ruta desde el tablon hasta el area central, para el diario (token 4) y el chat al aceptar
        string sRuta = TAB_ruta( GetArea( tablon ), centro );
        SetLocalString( oMod, "TABruta" + sK, sRuta );
        SetCustomToken( nTok + 4, sRuta == "" ? "" : " Ruta desde " + GetName( GetArea( tablon ) ) + ": " + sRuta + "." );
        WriteTimestampedLogEntry( "TABLON: evento " + sId + " (tablon " + GetName( GetArea( tablon ) ) + ", centro " + GetResRef( centro ) +
            ", CR " + IntToString( nCrEf ) + ( bDragon ? ", dragon" : "" ) + ")" );
        if( bDragon )
            TAB_anunciarDragon( centro );
        return TRUE;
    }
    return FALSE;
}

// Cierra el evento k: el area central y las vecinas vuelven a lo que eran. Avisa a quien lo habia aceptado y no cobra.
void TAB_terminar( int k, int bDestruirJefe );
void TAB_terminar( int k, int bDestruirJefe ) {
    object oMod = GetModule();
    string sK = IntToString( k );
    string sId = GetLocalString( oMod, "TABid" + sK );
    if( sId == "" )
        return;
    int nCat = GetLocalInt( oMod, "TABcat" + sK );
    object centro = GetLocalObject( oMod, "TABcentro" + sK );
    if( GetIsObjectValid( centro ) && GetLocalString( centro, "QSTid" ) == sId )
        QST_deshacerZona( centro, bDestruirJefe );
    int nVec = GetLocalInt( oMod, "TABvecN" + sK );
    int i;
    for( i = 0; i < nVec; i++ ) {
        object v = GetLocalObject( oMod, "TABvec" + sK + "_" + IntToString( i ) );
        DeleteLocalObject( oMod, "TABvec" + sK + "_" + IntToString( i ) );
        if( !GetIsObjectValid( v ) )
            continue;
        DeleteLocalString( v, "TABid" );
        if( GetLocalInt( v, "TABaviso" ) ) {
            SetEventScript( v, EVENT_SCRIPT_AREA_ON_ENTER, GetLocalString( v, "TABenterOrig" ) );
            DeleteLocalString( v, "TABenterOrig" );
            DeleteLocalInt( v, "TABaviso" );
        }
        QST_cazaRestaurarArea( v ); // espera a que no haya PJ adentro
    }
    DeleteLocalInt( oMod, "TABvecN" + sK );
    // quien lo acepto y no lo cobro: "todo volvio a la normalidad"
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetLocalString( pc, "TABacepto" + IntToString( nCat ) ) == sId ) {
            DeleteLocalString( pc, "TABacepto" + IntToString( nCat ) );
            AddJournalQuestEntry( TAB_DIARIO + IntToString( nCat ), 3, pc, FALSE, FALSE, TRUE );
            SendMessageToPC( pc, "Parece que todo volvió a la normalidad... ¿tal vez alguien más se encargó?" );
        }
        pc = GetNextPC();
    }
    DeleteLocalString( oMod, "TABid" + sK );
    DeleteLocalObject( oMod, "TABcentro" + sK );
    DeleteLocalObject( oMod, "TABtablon" + sK );
    DeleteLocalObject( oMod, "TABboss" + sK );
    DeleteLocalInt( oMod, "TABfin" + sK );
    DeleteLocalInt( oMod, "TABcat" + sK );
    DeleteLocalInt( oMod, "TABdragon" + sK );
    DeleteLocalInt( oMod, "TABoro" + sK );
    DeleteLocalString( oMod, "TABtema" + sK );
    int nProx = QST_ahora() + TAB_ESPERA_MIN + Random( TAB_ESPERA_AZAR + 1 );
    if( nProx > GetLocalInt( oMod, "TABproximo" ) )
        SetLocalInt( oMod, "TABproximo", nProx );
    WriteTimestampedLogEntry( "TABLON: evento " + sId + " terminado." );
}

// Crea un evento si hay lugar. Con probabilidad TAB_PROB_SESGO lo busca para un PJ conectado al azar: tablon a 8 areas o
// menos de el y area central de CR efectivo entre su nivel -1 y +2. Si no sale, lo busca sin sesgo.
int TAB_crear();
int TAB_crear() {
    object oMod = GetModule();
    int nTabs = GetLocalInt( oMod, "TABn" );
    if( nTabs == 0 || !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return FALSE;
    int k;
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
        if( GetLocalString( oMod, "TABid" + IntToString( k ) ) == "" )
            break;
    if( k > TAB_MAX_EVENTOS )
        return FALSE;
    int i;
    // PJ conectado al azar (no DM)
    object oElegido = OBJECT_INVALID;
    int nOn = 0;
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( !GetIsDM( pc ) ) {
            nOn++;
            if( Random( nOn ) == 0 )
                oElegido = pc;
        }
        pc = GetNextPC();
    }
    if( nOn == 0 )
        return FALSE;
    if( Random( 100 ) < TAB_PROB_SESGO ) {
        int nNivel = QST_nivelPj( oElegido );
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < 8) " +
            "SELECT DISTINCT ref FROM r;" );
        SqlBindString( q, "@o", GetResRef( GetArea( oElegido ) ) );
        string sCerca = ",";
        while( SqlStep( q ) )
            sCerca += SqlGetString( q, 0 ) + ",";
        int nInicio = Random( nTabs );
        for( i = 0; i < nTabs; i++ ) {
            object t = GetLocalObject( oMod, "TAB" + IntToString( ( nInicio + i ) % nTabs ) );
            if( GetIsObjectValid( t ) && FindSubString( sCerca, "," + GetResRef( GetArea( t ) ) + "," ) >= 0
                && TAB_armar( k, t, nNivel - 1 > 1 ? nNivel - 1 : 1, nNivel + 2 ) ) {
                WriteTimestampedLogEntry( "TABLON: evento pensado para " + GetName( oElegido ) + " (nivel " + IntToString( nNivel ) + ")" );
                return TRUE;
            }
        }
    }
    int nInicio2 = Random( nTabs );
    for( i = 0; i < nTabs; i++ ) {
        object t = GetLocalObject( oMod, "TAB" + IntToString( ( nInicio2 + i ) % nTabs ) );
        if( GetIsObjectValid( t ) && TAB_armar( k, t, TAB_CR_MIN_SIN_SESGO, 999 ) )
            return TRUE;
    }
    return FALSE;
}

// Ciclo del modulo (cada 60 s): vence eventos, repone y decide el segundo.
void TAB_ciclo();
void TAB_ciclo() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "QSTgrafoListo" ) ) {
        int nAhora = QST_ahora();
        int k;
        for( k = 1; k <= TAB_MAX_EVENTOS; k++ ) {
            string sK = IntToString( k );
            if( GetLocalString( oMod, "TABid" + sK ) == "" )
                continue;
            object oJefe = GetLocalObject( oMod, "TABboss" + sK );
            if( nAhora > GetLocalInt( oMod, "TABfin" + sK ) || !GetIsObjectValid( oJefe ) )
                TAB_terminar( k, TRUE ); // sin tiempo o jefe desaparecido
            else if( GetIsDead( oJefe ) )
                TAB_terminar( k, FALSE ); // murio sin pasar por el reparto de premios (ya no hay a quien acreditar)
        }
        int nAct = TAB_activos();
        int bOnline = FALSE;
        object pc = GetFirstPC();
        while( GetIsObjectValid( pc ) && !bOnline ) {
            if( !GetIsDM( pc ) )
                bOnline = TRUE;
            pc = GetNextPC();
        }
        if( bOnline ) {
            if( nAct == 0 && nAhora >= GetLocalInt( oMod, "TABproximo" ) ) {
                if( TAB_crear() )
                    SetLocalInt( oMod, "TABsegundo", Random( 100 ) < TAB_PROB_SEGUNDO ? nAhora + 120 + Random( 480 ) : 0 );
            }
            else if( nAct == 1 && GetLocalInt( oMod, "TABsegundo" ) > 0 && nAhora >= GetLocalInt( oMod, "TABsegundo" ) ) {
                SetLocalInt( oMod, "TABsegundo", 0 );
                TAB_crear();
            }
        }
    }
    DelayCommand( 60.0, TAB_ciclo() );
}

// (12/2026) Ruta del tablon dado hasta el area central del evento k. "" si no llega (a mas de TAB_DIST_MAX areas).
// El tablon con el que se armo el evento usa la ruta guardada; los demas la calculan: un evento se anuncia en todos los tablones desde
// los que se puede llegar al area afectada (a TAB_DIST_MAX areas o menos).
string TAB_rutaDesde( int k, object tablon );
string TAB_rutaDesde( int k, object tablon ) {
    object oMod = GetModule();
    string sK = IntToString( k );
    if( tablon == GetLocalObject( oMod, "TABtablon" + sK ) )
        return GetLocalString( oMod, "TABruta" + sK );
    return TAB_ruta( GetArea( tablon ), GetLocalObject( oMod, "TABcentro" + sK ) );
}

// TRUE si el evento k se anuncia en este tablon (el de origen, o uno desde el que se llega al area central).
int TAB_alcanza( int k, object tablon );
int TAB_alcanza( int k, object tablon ) {
    object oMod = GetModule();
    string sK = IntToString( k );
    if( GetLocalString( oMod, "TABid" + sK ) == "" )
        return FALSE;
    object centro = GetLocalObject( oMod, "TABcentro" + sK );
    return tablon == GetLocalObject( oMod, "TABtablon" + sK ) || GetArea( tablon ) == centro || TAB_rutaDesde( k, tablon ) != "";
}

/////////////////////////////// cobro //////////////////////////////////////////////

void TAB_pagarReclamo( object pc, int i );
void TAB_pagarReclamo( object pc, int i ) {
    string sI = IntToString( i );
    int nOro = GetLocalInt( pc, "TABc" + sI + "_oro" );
    int nFama = GetLocalInt( pc, "TABc" + sI + "_fama" );
    int nCat = GetLocalInt( pc, "TABc" + sI + "_cat" );
    DeleteLocalString( pc, "TABc" + sI + "_id" );
    GiveGoldToCreature( pc, nOro );
    SendMessageToPC( pc, "Recompensa del tablón: " + IntToString( nOro ) + " de oro." );
    // (12/2026) el tablon no computa fama (ni la de gremio) a quien cobra disfrazado
    if( GetLocalString( pc, "RDOdisfTok" ) == "" )
        QST_sumarFama( pc, nFama );
    if( nCat > 0 )
        AddJournalQuestEntry( TAB_DIARIO + IntToString( nCat ), 4, pc, FALSE, FALSE, TRUE );
}

// Cobra los reclamos de este tablon. Si quien cobra es lider de su grupo, cobran tambien los miembros con el mismo evento
// pendiente (esten donde esten); cualquiera puede cobrar solo su parte. TRUE si habia algo para cobrar.
int TAB_cobrar( object pc, object tablon );
int TAB_cobrar( object pc, object tablon ) {
    int n = GetLocalInt( pc, "TABcN" );
    int bHubo = FALSE;
    int i;
    for( i = 0; i < n; i++ ) {
        string sId = GetLocalString( pc, "TABc" + IntToString( i ) + "_id" );
        if( sId == "" ) // (12/2026) se cobra en cualquier tablon (el evento se anuncia en todos los que llegan al area)
            continue;
        bHubo = TRUE;
        TAB_pagarReclamo( pc, i );
        if( GetFactionLeader( pc ) == pc ) {
            object m = GetFirstFactionMember( pc, TRUE );
            while( GetIsObjectValid( m ) ) {
                if( m != pc && !GetIsDM( m ) ) {
                    int nM = GetLocalInt( m, "TABcN" );
                    int j;
                    for( j = 0; j < nM; j++ )
                        if( GetLocalString( m, "TABc" + IntToString( j ) + "_id" ) == sId ) {
                            SendMessageToPC( m, GetName( pc ) + " cobró en el tablón por todo el grupo." );
                            TAB_pagarReclamo( m, j );
                        }
                }
                m = GetNextFactionMember( pc, TRUE );
            }
        }
    }
    if( bHubo )
        SendMessageToPC( pc, "Has cobrado lo que te correspondía por acabar con la amenaza." );
    return bHubo;
}

// Muerte del jefe del evento (la llama qst_muerte, una vez por miembro de un party que lo ataco). Acredita a todos los PJ
// presentes en el area y cierra el evento.
void TAB_onMuerteCriatura( object criatura, object miembro );
void TAB_onMuerteCriatura( object criatura, object miembro ) {
    string sId = GetLocalString( criatura, "TABid" );
    if( sId == "" || GetLocalInt( criatura, "TABdone" ) )
        return;
    SetLocalInt( criatura, "TABdone", TRUE );
    object area = GetArea( criatura );
    int nOro = GetLocalInt( criatura, "TABoro" );
    int nFama = GetLocalInt( criatura, "TABfama" );
    int nCat = GetLocalInt( criatura, "TABcat" );
    object tablon = GetLocalObject( criatura, "TABtablon" );
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && GetArea( m ) == area && !GetIsDead( m ) ) {
            int n = GetLocalInt( m, "TABcN" );
            SetLocalString( m, "TABc" + IntToString( n ) + "_id", sId );
            SetLocalInt( m, "TABc" + IntToString( n ) + "_oro", nOro );
            SetLocalInt( m, "TABc" + IntToString( n ) + "_fama", nFama );
            SetLocalInt( m, "TABc" + IntToString( n ) + "_cat", GetLocalString( m, "TABacepto" + IntToString( nCat ) ) == sId ? nCat : 0 );
            SetLocalObject( m, "TABc" + IntToString( n ) + "_tab", tablon );
            SetLocalInt( m, "TABcN", n + 1 );
            if( GetLocalString( m, "TABacepto" + IntToString( nCat ) ) == sId ) {
                DeleteLocalString( m, "TABacepto" + IntToString( nCat ) );
                AddJournalQuestEntry( TAB_DIARIO + IntToString( nCat ), 2, m, FALSE, FALSE, TRUE );
            }
            QST_avisar( m, "Has acabado con el jefe. Vuelve al tablón de " + GetName( GetArea( tablon ) ) + " para cobrar la recompensa.", "Amenaza eliminada" );
        }
        m = GetNextPC();
    }
    TAB_terminar( TAB_slotPorId( sId ), FALSE );
}

/////////////////////////////// ventana y journal ///////////////////////////////////

void TAB_abrirAnuncio( object pc, int k );
void TAB_abrirAnuncio( object pc, int k ) {
    object oMod = GetModule();
    string sK = IntToString( k );
    int nTok = NuiFindWindow( pc, "tab_anuncio" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    object centro = GetLocalObject( oMod, "TABcentro" + sK );
    int nCat = GetLocalInt( oMod, "TABcat" + sK );
    int bAceptado = GetLocalString( pc, "TABacepto" + IntToString( nCat ) ) == GetLocalString( oMod, "TABid" + sK );
    string sTexto;
    if( GetLocalInt( oMod, "TABdragon" + sK ) )
        sTexto = "Se ha avistado una criatura draconiana por " + GetName( centro ) + ", y en las zonas vecinas ya no se ve ni un alma. " +
            "Se busca gente capaz de enfrentarse a ella.";
    else
        sTexto = "Se ha detectado " + GetLocalString( oMod, "TABfrase" + sK ) + " en " + GetName( centro ) + " y sus alrededores. " +
            "Se busca gente que pueda con ellos: acabad con el jefe que los lidera.";
    object tabV = GetLocalObject( pc, "TABverTablon" );
    string sRutaK = GetIsObjectValid( tabV ) ? TAB_rutaDesde( k, tabV ) : GetLocalString( oMod, "TABruta" + sK );
    if( sRutaK != "" )
        sTexto += "\n\nRuta desde este tablón: " + sRutaK + ".";
    sTexto += "\n\nRecompensa: " + IntToString( GetLocalInt( oMod, "TABoro" + sK ) ) + " de oro para cada uno de los presentes al derrotarlo, " +
        "que se cobra aquí, en este tablón.\nTiempo restante: " + IntToString( TAB_minutos( k ) ) + " minutos.";
    json jTxt = NuiText( JsonString( sTexto ), FALSE, NUI_SCROLLBARS_AUTO );
    jTxt = NuiHeight( NuiWidth( jTxt, 470.0 ), 230.0 );
    json jBtns = JsonArray();
    jBtns = JsonArrayInsert( jBtns, NuiSpacer() );
    if( !bAceptado ) {
        json jA = NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Aceptar" ) ), "tab_aceptar" ), 120.0 ), 34.0 );
        jBtns = JsonArrayInsert( jBtns, jA );
    }
    json jC = NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Cerrar" ) ), "tab_cerrar" ), 120.0 ), 34.0 );
    jBtns = JsonArrayInsert( jBtns, jC );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jTxt ), NuiRow( jBtns ) ) );
    json jVentana = NuiWindow( jRaiz, JsonString( "Tablón de anuncios" ), NuiRect( -1.0, -1.0, 500.0, 340.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "tab_anuncio" );
    SetLocalInt( pc, "TABventanaK", k );
}

// (12/2026) Lista de anuncios: un boton por evento y por encargo de la ciudad del tablon.
json TAB_boton( json jCol, string sTexto, string sId );
json TAB_boton( json jCol, string sTexto, string sId ) {
    json jB = NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( sTexto ) ), sId ), 440.0 ), 34.0 );
    return JsonArrayInsert( jCol, NuiRow( JsonArrayInsert( JsonArray(), jB ) ) );
}

void TAB_abrirLista( object pc, object tablon );
void TAB_abrirLista( object pc, object tablon ) {
    object oMod = GetModule();
    string sCiudad = GetSubString( GetTag( tablon ), 7, 20 ); // TABLON_<CIUDAD>
    json jCol = JsonArray();
    int n = 0, k;
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
        if( TAB_alcanza( k, tablon ) ) {
            string sK = IntToString( k );
            jCol = TAB_boton( jCol, "Se buscan armas: " + GetName( GetLocalObject( oMod, "TABcentro" + sK ) ), "lst_ev" + sK );
            n++;
        }
    if( ( sCiudad == "BENZOR" || sCiudad == "BROSNA" ) && PER_activo( sCiudad == "BENZOR" ? 1 : 2 ) ) { // (12/2026) perro perdido
        jCol = TAB_boton( jCol, "Perro perdido: " + PER_nombre( sCiudad == "BENZOR" ? 1 : 2 ), "lst_per" );
        n++;
    }
    if( ENC_ve( pc ) )
        for( k = 1; k <= ENC_TOTAL; k++ )
            if( ENC_ciudad( k ) == sCiudad && ENC_abierto( k ) ) {
                jCol = TAB_boton( jCol, ENC_titulo( k ), "lst_enc" + IntToString( k ) );
                n++;
            }
    int nTok = NuiFindWindow( pc, "tab_lista" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    if( !n ) {
        SendMessageToPC( pc, "No hay anuncios nuevos en este tablón." );
        return;
    }
    SetLocalObject( pc, "TABverTablon", tablon );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Tablón de anuncios" ), NuiRect( -1.0, -1.0, 480.0, 60.0 + 42.0 * IntToFloat( n ) ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "tab_lista" );
}

// Uso del tablon (script tab_usar).
void TAB_usar( object pc, object tablon );
void TAB_usar( object pc, object tablon ) {
    if( !GetIsPC( pc ) || GetIsDM( pc ) )
        return;
    if( TAB_cobrar( pc, tablon ) )
        return;
    TAB_abrirLista( pc, tablon );
}

void TAB_aceptar( object pc, int k );
void TAB_aceptar( object pc, int k ) {
    object oMod = GetModule();
    string sK = IntToString( k );
    string sId = GetLocalString( oMod, "TABid" + sK );
    if( sId == "" ) {
        SendMessageToPC( pc, "Ese anuncio ya no está vigente." );
        return;
    }
    int nCat = GetLocalInt( oMod, "TABcat" + sK );
    SetLocalString( pc, "TABacepto" + IntToString( nCat ), sId );
    SetLocalInt( pc, "TABmin" + IntToString( nCat ), TAB_minutos( k ) + 1 );
    // (12/2026) el token de minutos solo valia el maximo (se fijaba al armar): ponerlo al valor actual antes de escribir el diario
    SetCustomToken( TAB_TOKEN_BASE + nCat * 10 + 2, IntToString( TAB_minutos( k ) ) );
    AddJournalQuestEntry( TAB_DIARIO + IntToString( nCat ), 1, pc, FALSE, FALSE, TRUE );
    object tabA = GetLocalObject( pc, "TABverTablon" );
    if( !GetIsObjectValid( tabA ) )
        tabA = GetLocalObject( oMod, "TABtablon" + sK );
    string sRuta = TAB_rutaDesde( k, tabA );
    RUTA_abrir( GetArea( tabA ), GetLocalObject( oMod, "TABcentro" + sK ), TAB_minutos( k ) * 60 + 600 ); // (12/2026) puertas abiertas en el camino
    // la ruta del diario depende del tablon desde el que se acepta (igual que los minutos, el token es global: vale el ultimo en aceptar)
    SetCustomToken( TAB_TOKEN_BASE + nCat * 10 + 4, sRuta == "" ? "" : " Ruta desde " + GetName( GetArea( tabA ) ) + ": " + sRuta + "." );
    SendMessageToPC( pc, "Anuncio aceptado: acaba con el jefe en " + GetName( GetLocalObject( oMod, "TABcentro" + sK ) ) + " antes de que se acabe el tiempo." +
        ( sRuta == "" ? "" : " Ruta desde " + GetName( GetArea( tabA ) ) + ": " + sRuta + "." ) );
}

// Heartbeat del PJ (script tab_hb, cada 30 s): refresca los minutos del journal.
/////////////////////////////// rumores de taberna ///////////////////////////////

const int TAB_RUMOR_ESPERA = 60;  // segundos entre tiradas de Reunir informacion por jugador

// Nombres (sin repetir, hasta 3) de las areas de los tablones donde se anuncia el evento k.
string TAB_tablonesDe( int k );
string TAB_tablonesDe( int k ) {
    object oMod = GetModule();
    int nTabs = GetLocalInt( oMod, "TABn" );
    string sLista = "";
    int nUsados = 0;
    int i;
    for( i = 0; i < nTabs && nUsados < 3; i++ ) {
        object t = GetLocalObject( oMod, "TAB" + IntToString( i ) );
        if( !GetIsObjectValid( t ) || !TAB_alcanza( k, t ) )
            continue;
        string sNom = GetName( GetArea( t ) );
        if( FindSubString( "|" + sLista + "|", "|" + sNom + "|" ) >= 0 )
            continue;
        sLista += ( sLista == "" ? "" : "|" ) + sNom;
        nUsados++;
    }
    // "A", "A y B", "A, B y C"
    int nBarra = FindSubString( sLista, "|" );
    if( nBarra < 0 )
        return sLista;
    string sPrim = GetStringLeft( sLista, nBarra );
    string sResto = GetSubString( sLista, nBarra + 1, GetStringLength( sLista ) );
    int nBarra2 = FindSubString( sResto, "|" );
    if( nBarra2 < 0 )
        return sPrim + " y " + sResto;
    return sPrim + ", " + GetStringLeft( sResto, nBarra2 ) + " y " + GetSubString( sResto, nBarra2 + 1, GetStringLength( sResto ) );
}

// Frase del rumor segun el tipo de evento. %A = epicentro, %T = tablones donde esta publicado.
string TAB_rumorTexto( string sTema, string sArea, string sTablones );
string TAB_rumorTexto( string sTema, string sArea, string sTablones ) {
    string s;
    int n = Random( 3 );
    if( sTema == "sgedragones" ) {
        if( n == 0 ) s = "Un buhonero tiembla sobre su jarra: dicen que algo con alas y fuego fue visto sobre %A, y que ya no queda un alma por los alrededores. En los tablones de %T piden gente capaz de enfrentarlo.";
        else if( n == 1 ) s = "Un cazador, con la voz rota: «Una sombra enorme cruzó el cielo hacia %A. Los rebaños huyeron». Dicen que en los tablones de %T se ofrece buen oro a quien lo derribe.";
        else s = "Un viejo soldado se persigna: «Lo de %A no es un lobo ni un trasgo; es un dragón». Los avisos están colgados en %T.";
    }
    else if( sTema == "sgediablos" ) {
        if( n == 0 ) s = "Entre risas y jarras, un viajero baja la voz: dicen que huele a azufre y que hay pactos rotos por %A. En los tablones de %T ya cuelgan avisos.";
        else if( n == 1 ) s = "Una clériga aparta su jarra: «Hay cuernos y contratos firmados con sangre en %A». Quien quiera saber más, que mire en %T.";
        else s = "Un mercader nervioso te susurra: los infernales han abierto una grieta cerca de %A. En %T se paga bien por cerrarla.";
    }
    else if( sTema == "sgedemonios" ) {
        if( n == 0 ) s = "Un mercenario escupe al suelo: «Algo del abismo anda suelto por %A; las bestias huyen de allí». Los tablones de %T piden valientes.";
        else if( n == 1 ) s = "Alguien murmura en una esquina que se oyen alaridos desde %A y que la tierra ha empezado a quemarse. Pregunta en %T si buscas trabajo.";
        else s = "Un bardo, sin ganas de cantar: «Mejor no pasar por %A esta noche. Lo que anda allí no es de este mundo». Hay avisos en %T.";
    }
    else if( sTema == "sgeorcos" ) {
        if( n == 0 ) s = "Un carretero golpea la mesa: «Orcos, decenas, bajando sobre %A. Quemaron mi carro». Los tablones de %T piden brazos armados.";
        else if( n == 1 ) s = "Una granjera cuenta en voz baja que de noche se oyen tambores de guerra por %A. En %T hay avisos ofreciendo oro.";
        else s = "Un explorador, con el brazo vendado: «No es una partida de saqueo; los orcos se están instalando en %A». Pregunta en %T.";
    }
    else {
        if( n == 0 ) s = "Un enterrador apura su copa: «Los muertos no se quedan quietos en %A». Los tablones de %T buscan a alguien que ponga fin a eso.";
        else if( n == 1 ) s = "Una viajera pálida cuenta que vio sombras con armadura oxidada vagando por %A. En %T hay avisos pidiendo ayuda.";
        else s = "Un viejo soldado, mirando su jarra: «Lo que se levanta en %A no descansa; ni los huesos ni quien los manda». Pregunta en %T.";
    }
    int p = FindSubString( s, "%A" );
    while( p >= 0 ) {
        s = GetStringLeft( s, p ) + sArea + GetSubString( s, p + 2, GetStringLength( s ) );
        p = FindSubString( s, "%A" );
    }
    p = FindSubString( s, "%T" );
    while( p >= 0 ) {
        s = GetStringLeft( s, p ) + sTablones + GetSubString( s, p + 2, GetStringLength( s ) );
        p = FindSubString( s, "%T" );
    }
    return s;
}

// En las areas donde aparecen mercenarios (tabernas): cada TAB_RUMOR_ESPERA segundos, el PJ tira d20 + Reunir informacion contra
// 5 + el CR efectivo (previo a la suba) de cada evento activo que aun no conoce; si sale, se entera del epicentro y de los tablones.
void TAB_rumores( object pc );
void TAB_rumores( object pc ) {
    if( !GetLocalInt( GetArea( pc ), MercSpawn_isActive_VN ) )
        return;
    int nAhora = QST_ahora();
    if( GetLocalInt( pc, "TABrumorProx" ) > nAhora )
        return;
    object oMod = GetModule();
    int k;
    int bTiro = FALSE;
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ ) {
        string sK = IntToString( k );
        string sId = GetLocalString( oMod, "TABid" + sK );
        if( sId == "" || GetLocalString( pc, "TABrumor" + sK ) == sId )
            continue;
        bTiro = TRUE;
        int nDc = 5 + GetLocalInt( oMod, "TABoro" + sK ) / TAB_ORO_POR_CR;
        if( d20() + GetSkillRank( SKILL_GATHER_INF, pc ) < nDc )
            continue;
        SetLocalString( pc, "TABrumor" + sK, sId );
        SendMessageToPC( pc, TAB_rumorTexto( GetLocalString( oMod, "TABtema" + sK ), GetName( GetLocalObject( oMod, "TABcentro" + sK ) ), TAB_tablonesDe( k ) ) );
    }
    if( bTiro )
        SetLocalInt( pc, "TABrumorProx", nAhora + TAB_RUMOR_ESPERA );
}

void TAB_heartbeatPJ( object pc );
void TAB_heartbeatPJ( object pc ) {
    TAB_rumores( pc );
    PER_rumores( pc ); // (12/2026) perro perdido
    int nCat;
    for( nCat = 1; nCat <= TAB_CATS; nCat++ ) {
        string sId = GetLocalString( pc, "TABacepto" + IntToString( nCat ) );
        if( sId == "" )
            continue;
        int k = TAB_slotPorId( sId );
        if( k == 0 )
            continue;
        int nMin = TAB_minutos( k );
        if( GetLocalInt( pc, "TABmin" + IntToString( nCat ) ) == nMin + 1 )
            continue;
        SetLocalInt( pc, "TABmin" + IntToString( nCat ), nMin + 1 );
        SetCustomToken( TAB_TOKEN_BASE + nCat * 10 + 2, IntToString( nMin ) );
        AddJournalQuestEntry( TAB_DIARIO + IntToString( nCat ), 1, pc, FALSE, FALSE, TRUE );
    }
}

void TAB_avisoEntrada( object pc );
void TAB_avisoEntrada( object pc ) {
    SendMessageToPC( pc, "Sientes la presencia de algo terrible no lejos de aquí, tal vez sea buena idea regresar." );
    FloatingTextStringOnCreature( "Sientes la presencia de algo terrible no lejos de aquí, tal vez sea buena idea regresar.", pc, FALSE );
}

// Eventos NUI de las ventanas "tab_*" (los despacha qst_nui).
void TAB_onNui();
void TAB_onNui() {
    object pc = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    string sVentana = NuiGetWindowId( pc, nTok );
    if( GetStringLeft( sVentana, 4 ) != "tab_" || NuiGetEventType() != "click" )
        return;
    string sElem = NuiGetEventElement();
    if( sElem == "tab_aceptar" ) {
        NuiDestroy( pc, nTok );
        TAB_aceptar( pc, GetLocalInt( pc, "TABventanaK" ) );
    }
    else if( sElem == "tab_cerrar" )
        NuiDestroy( pc, nTok );
    else if( GetStringLeft( sElem, 6 ) == "lst_ev" ) {
        NuiDestroy( pc, nTok );
        int k = StringToInt( GetSubString( sElem, 6, 2 ) );
        if( GetLocalString( GetModule(), "TABid" + IntToString( k ) ) != "" )
            TAB_abrirAnuncio( pc, k );
    }
    else if( sElem == "lst_per" ) { // (12/2026) perro perdido (qst_per_inc)
        NuiDestroy( pc, nTok );
        PER_abrirCartel( pc, GetSubString( GetTag( GetLocalObject( pc, "TABverTablon" ) ), 7, 20 ) );
    }
    else if( GetStringLeft( sElem, 7 ) == "lst_enc" ) {
        NuiDestroy( pc, nTok );
        ENC_abrirDetalle( pc, StringToInt( GetSubString( sElem, 7, 2 ) ) );
    }
}
