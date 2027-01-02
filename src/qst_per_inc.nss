// qst_per_inc - El perro perdido (12/2026). Incluido al final de qst_inc.
//
// En Benzor (Midos, mercado) y Brosna (Bruno, Barrio Antiguo): con gente conectada, cada 15 min hay un 10 % de que el perro
// desaparezca (no antes de 15 min de haber alguien). Queda activo hasta que alguien lo resuelva; después, 3 días sin salir en esa
// ciudad. Cartel en el tablón; al aceptar, los NPC del área del perro cuentan qué pasó y hacia dónde fue; en cada área del camino
// (a 5-7 mapas) /huellas (CD 10, sin clima) muestra las patas hasta la salida. En el destino (sin spawn) puede estar solo, haber
// desenterrado algo, haber bandidos o un monstruo (intimidar o llamar su atención). Se le habla para que siga y se lo lleva a su
// área: 200-250 de oro por mapa y 500 de fama. Si muere en el camino, vuelve otro con nombre nuevo.
#include "rdo_huella_inc"

// Estado en la base de campaña (sobrevive reinicios). Debug: /quest 11 lo hace desaparecer ya (sub 1 solo, 2 tesoro, 3 bandidos, 4 monstruo) y los
// rumores salen sin tirada. No comparte enfriamiento con los eventos del tablón.

const int PER_CADA     = 900;
const int PER_PROB     = 10;
const int PER_ENFRIA   = 259200;
const int PER_CD       = 10;
const int PER_CD_RUMOR = 10;
const int PER_ESPERA   = 40;  // segundos para llamar la atención del monstruo
const int PER_DIST_MIN = 5;
const int PER_DIST_MAX = 7;
const int PER_FAMA     = 500;
const int PER_ORO_MIN  = 200;
const int PER_ORO_MAX  = 250;

string PER_ciudad( int c );
string PER_ciudad( int c ) {
    return c == 1 ? "BENZOR" : "BROSNA";
}

string PER_areaPerro( int c );
string PER_areaPerro( int c ) {
    return c == 1 ? "benzormercad" : "broantiguo";
}

object PER_origen( int c );
object PER_origen( int c ) {
    return GetLocalObject( GetModule(), "QSTA_" + PER_areaPerro( c ) );
}

void PER_sql( string s );
void PER_sql( string s ) {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, s ) );
}

void PER_tablas();
void PER_tablas() {
    if( GetLocalInt( GetModule(), "PERtablas" ) )
        return;
    SetLocalInt( GetModule(), "PERtablas", TRUE );
    PER_sql( "CREATE TABLE IF NOT EXISTS qst_per(ciudad INTEGER PRIMARY KEY, serie INTEGER NOT NULL, activo INTEGER NOT NULL, ruta TEXT NOT NULL, hasta INTEGER NOT NULL);" );
    PER_sql( "CREATE TABLE IF NOT EXISTS qst_per_perro(ciudad INTEGER PRIMARY KEY, muertes INTEGER NOT NULL, adj INTEGER NOT NULL);" );
    PER_sql( "CREATE TABLE IF NOT EXISTS qst_per_pj(clave TEXT, ciudad INTEGER, serie INTEGER NOT NULL, PRIMARY KEY(clave, ciudad));" );
}

// lee el estado de la ciudad a variables del módulo (PERact/PERserie/PERruta/PERhasta + c)
void PER_leer( int c );
void PER_leer( int c ) {
    PER_tablas();
    object oMod = GetModule();
    string s = IntToString( c );
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT serie, activo, ruta, hasta FROM qst_per WHERE ciudad = @c;" );
    SqlBindInt( q, "@c", c );
    int b = SqlStep( q );
    SetLocalInt( oMod, "PERserie" + s, b ? SqlGetInt( q, 0 ) : 0 );
    SetLocalInt( oMod, "PERact" + s, b ? SqlGetInt( q, 1 ) : 0 );
    SetLocalString( oMod, "PERruta" + s, b ? SqlGetString( q, 2 ) : "" );
    SetLocalInt( oMod, "PERhasta" + s, b ? SqlGetInt( q, 3 ) : 0 );
    SetLocalInt( oMod, "PERleido" + s, TRUE );
}

int PER_activo( int c );
int PER_activo( int c ) {
    if( !GetLocalInt( GetModule(), "PERleido" + IntToString( c ) ) )
        PER_leer( c );
    return GetLocalInt( GetModule(), "PERact" + IntToString( c ) );
}

void PER_guardar( int c, int nSerie, int bActivo, string sRuta, int nHasta );
void PER_guardar( int c, int nSerie, int bActivo, string sRuta, int nHasta ) {
    PER_tablas();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_per(ciudad, serie, activo, ruta, hasta) VALUES(@c, @s, @a, @r, @h);" );
    SqlBindInt( q, "@c", c );
    SqlBindInt( q, "@s", nSerie );
    SqlBindInt( q, "@a", bActivo );
    SqlBindString( q, "@r", sRuta );
    SqlBindInt( q, "@h", nHasta );
    SqlStep( q );
    PER_leer( c );
}

/////////////////////////////// nombres /////////////////////////////////////////

string PER_adjetivo( int n );
string PER_adjetivo( int n ) {
    string s = "Peludito|Valiente|Travieso|Dormilón|Glotón|Orejudo|Ladrador|Saltarín|Pulgoso|Fiel|Baboso|Rápido|Gruñón|Juguetón|Curioso|Olfateador|" +
        "Barrigón|Intrépido|Mimoso|Escurridizo|Testarudo|Noble|Embarrado|Aullador|Mordelón|Tímido|Afortunado|Inquieto|Manchado|Lanudo|" +
        "Vagabundo|Guardián|Cazahuesos|Perezoso|Audaz|Hocicudo|Risueño|Terrible|Magnífico|Paticorto";
    for( n; n > 0; n-- )
        s = GetSubString( s, FindSubString( s, "|" ) + 1, GetStringLength( s ) );
    int i = FindSubString( s, "|" );
    return i < 0 ? s : GetStringLeft( s, i );
}
const int PER_ADJETIVOS = 40;

string PER_nombre( int c );
string PER_nombre( int c ) {
    string sBase = c == 1 ? "Midos" : "Bruno";
    PER_tablas();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT muertes, adj FROM qst_per_perro WHERE ciudad = @c;" );
    SqlBindInt( q, "@c", c );
    if( !SqlStep( q ) || SqlGetInt( q, 0 ) == 0 )
        return sBase;
    int k = ( SqlGetInt( q, 0 ) - 1 ) % 5;
    string sNum = k == 1 ? " II" : k == 2 ? " III" : k == 3 ? " IV" : k == 4 ? " V" : "";
    return sBase + " el " + PER_adjetivo( SqlGetInt( q, 1 ) ) + sNum;
}

// el siguiente perro: sin número, II..V, y después adjetivo nuevo (nunca el anterior)
void PER_nombreNuevo( int c );
void PER_nombreNuevo( int c ) {
    PER_tablas();
    int nMuertes = 0, nAdj = -1;
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT muertes, adj FROM qst_per_perro WHERE ciudad = @c;" );
    SqlBindInt( q, "@c", c );
    if( SqlStep( q ) ) {
        nMuertes = SqlGetInt( q, 0 );
        nAdj = SqlGetInt( q, 1 );
    }
    if( nMuertes % 5 == 0 )
        nAdj = nAdj < 0 ? Random( PER_ADJETIVOS ) : ( nAdj + 1 + Random( PER_ADJETIVOS - 1 ) ) % PER_ADJETIVOS;
    sqlquery u = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_per_perro(ciudad, muertes, adj) VALUES(@c, @m, @a);" );
    SqlBindInt( u, "@c", c );
    SqlBindInt( u, "@m", nMuertes + 1 );
    SqlBindInt( u, "@a", nAdj );
    SqlStep( u );
}

/////////////////////////////// quién lo busca //////////////////////////////////

int PER_busca( object pc, int c );
int PER_busca( object pc, int c ) {
    if( !PER_activo( c ) )
        return FALSE;
    string v = "PERb" + IntToString( c );
    int nSerie = GetLocalInt( GetModule(), "PERserie" + IntToString( c ) );
    if( !GetLocalInt( pc, v + "leido" ) ) {
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT serie FROM qst_per_pj WHERE clave = @k AND ciudad = @c;" );
        SqlBindString( q, "@k", QST_clave( pc ) );
        SqlBindInt( q, "@c", c );
        SetLocalInt( pc, v, SqlStep( q ) ? SqlGetInt( q, 0 ) : 0 );
        SetLocalInt( pc, v + "leido", TRUE );
    }
    return GetLocalInt( pc, v ) == nSerie;
}

/////////////////////////////// ruta ////////////////////////////////////////////

// ruta: "|origen|...|destino|". "" si no hay destino apto
string PER_elegirRuta( int c );
string PER_elegirRuta( int c ) {
    object oMod = GetModule();
    string sOrig = PER_areaPerro( c );
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) || !GetIsObjectValid( PER_origen( c ) ) )
        return "";
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT a.ref FROM (SELECT ref, MIN(d) AS dd FROM r GROUP BY ref) m JOIN qst_area a ON a.ref = m.ref " +
        "WHERE m.dd >= @min AND a.sge <> '' AND a.cr > 0 ORDER BY random() LIMIT 25;" );
    SqlBindString( q, "@o", sOrig );
    SqlBindInt( q, "@max", PER_DIST_MAX );
    SqlBindInt( q, "@min", PER_DIST_MIN );
    string sDest = "";
    while( sDest == "" && SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( QST_areaLibre( a, TRUE ) && !GetLocalInt( a, "QSTciudad" ) && !GetLocalInt( a, "seguro" ) && !GetIsAreaInterior( a ) )
            sDest = SqlGetString( q, 0 );
    }
    if( sDest == "" )
        return "";
    string sRuta = "|" + sOrig + "|", sCur = sOrig;
    int n;
    for( n = 0; sCur != sDest && n < 12; n++ ) {
        sqlquery p = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < 12) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( p, "@dest", sDest );
        SqlBindString( p, "@cur", sCur );
        if( !SqlStep( p ) )
            return "";
        sCur = SqlGetString( p, 0 );
        sRuta += sCur + "|";
    }
    return sCur == sDest ? sRuta : "";
}

// resref del paso i (0 = origen). "" si no hay
string PER_paso( int c, int i );
string PER_paso( int c, int i ) {
    string s = GetLocalString( GetModule(), "PERruta" + IntToString( c ) );
    s = GetSubString( s, 1, GetStringLength( s ) );
    for( i; i > 0; i-- )
        s = GetSubString( s, FindSubString( s, "|" ) + 1, GetStringLength( s ) );
    int n = FindSubString( s, "|" );
    return n <= 0 ? "" : GetStringLeft( s, n );
}

// posición del área en la ruta, o -1
int PER_enRuta( int c, object area );
int PER_enRuta( int c, object area ) {
    int i;
    for( i = 0; i < 14; i++ ) {
        string s = PER_paso( c, i );
        if( s == "" )
            break;
        if( s == GetResRef( area ) )
            return i;
    }
    return -1;
}

int PER_mapas( int c );
int PER_mapas( int c ) {
    int n = 0;
    while( PER_paso( c, n + 1 ) != "" )
        n++;
    return n;
}

object PER_destino( int c );
object PER_destino( int c ) {
    return GetLocalObject( GetModule(), "QSTA_" + PER_paso( c, PER_mapas( c ) ) );
}

/////////////////////////////// el perro de la ciudad ///////////////////////////

// quita, repone o renombra el perro que vive en la ciudad
void PER_perroCiudad( int c, int bYa = FALSE );
void PER_perroCiudad( int c, int bYa = FALSE ) {
    object oMod = GetModule(), area = PER_origen( c );
    if( !GetIsObjectValid( area ) )
        return;
    string s = IntToString( c );
    object dog = OBJECT_INVALID, o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) && !GetIsObjectValid( dog ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && GetResRef( o ) == "zep_doghusky" && !GetIsDead( o )
            && !GetLocalInt( o, "PERperro" ) && GetTag( o ) != "PERguia" )
            dog = o;
        o = GetNextObjectInArea( area );
    }
    if( PER_activo( c ) ) {
        if( GetIsObjectValid( dog ) ) {
            SetLocalString( oMod, "PERjson" + s, JsonDump( ObjectToJson( dog, TRUE ) ) );
            SetLocalLocation( oMod, "PERloc" + s, GetLocation( dog ) );
            SetPlotFlag( dog, FALSE );
            DestroyObject( dog );
        }
        return;
    }
    if( !GetIsObjectValid( dog ) && GetLocalString( oMod, "PERjson" + s ) != "" && ( bYa || !Area_isAPjInside( area ) ) ) {
        dog = JsonToObject( JsonParse( GetLocalString( oMod, "PERjson" + s ) ), GetLocalLocation( oMod, "PERloc" + s ), OBJECT_INVALID, TRUE );
        DeleteLocalString( oMod, "PERjson" + s );
    }
    if( GetIsObjectValid( dog ) && GetName( dog ) != PER_nombre( c ) )
        SetName( dog, PER_nombre( c ) );
}

/////////////////////////////// empezar y terminar //////////////////////////////

// el destino queda sin spawn mientras se busca (como el de una escolta)
void PER_apagar( int c );
void PER_apagar( int c ) {
    object area = PER_destino( c );
    if( !GetIsObjectValid( area ) || GetLocalString( area, "QSTid" ) != "" || GetLocalInt( area, "QSTescApag" ) )
        return;
    QST_escApagarSpawn( area );
    SetLocalInt( area, "PERapag", TRUE );
}

void PER_encender( object area );
void PER_encender( object area ) {
    if( !GetLocalInt( area, "PERapag" ) )
        return;
    DeleteLocalInt( area, "PERapag" );
    QST_escRestaurarSpawn( area );
}

int PER_iniciar( int c );
int PER_iniciar( int c ) {
    string sRuta = PER_elegirRuta( c );
    if( sRuta == "" )
        return FALSE;
    PER_guardar( c, QST_ahora(), TRUE, sRuta, 0 );
    PER_apagar( c );
    WriteTimestampedLogEntry( "QST: perro perdido en " + PER_ciudad( c ) + ": " + sRuta );
    PER_perroCiudad( c );
    return TRUE;
}

void PER_terminar( int c );
void PER_terminar( int c ) {
    object oMod = GetModule();
    PER_encender( PER_destino( c ) );
    DeleteLocalObject( oMod, "PERperro" + IntToString( c ) );
    PER_guardar( c, GetLocalInt( oMod, "PERserie" + IntToString( c ) ), FALSE, "", QST_ahora() + PER_ENFRIA );
}

// (script qst_per_muerte)
void PER_muerte( object dog );
void PER_muerte( object dog ) {
    int c = GetLocalInt( dog, "PERc" );
    if( !c || GetLocalObject( GetModule(), "PERperro" + IntToString( c ) ) != dog )
        return;
    string sNombre = GetName( dog );
    PER_nombreNuevo( c );
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( PER_busca( pc, c ) )
            SendMessageToPC( pc, sNombre + " ha muerto. La búsqueda terminó." );
        pc = GetNextPC();
    }
    PER_terminar( c );
}

/////////////////////////////// escena del destino //////////////////////////////

object PER_crearPerro( int c, location l );
object PER_crearPerro( int c, location l ) {
    object dog = CreateObject( OBJECT_TYPE_CREATURE, "zep_doghusky", l, FALSE, "PERperro" );
    AMB_sinIA( dog, "qst_onconv" );
    SetEventScript( dog, EVENT_SCRIPT_CREATURE_ON_DEATH, "qst_per_muerte" );
    ChangeToStandardFaction( dog, STANDARD_FACTION_COMMONER );
    SetName( dog, PER_nombre( c ) );
    SetPlotFlag( dog, TRUE );
    SetLocalInt( dog, "PERperro", TRUE );
    SetLocalInt( dog, "PERc", c );
    SetLocalObject( GetModule(), "PERperro" + IntToString( c ), dog );
    return dog;
}

void PER_libre( object dog );
void PER_libre( object dog ) {
    SetLocalInt( dog, "PERfase", 2 ); // ya se le puede pedir que siga
    SetPlotFlag( dog, TRUE );
}

// IA de combate apagada (mientras acorrala al perro) o devuelta. La muerte no se toca: da su XP.
void PER_ia( object m, int bOn );
void PER_ia( object m, int bOn ) {
    int i;
    for( i = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; i <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; i++ ) {
        if( i == EVENT_SCRIPT_CREATURE_ON_DIALOGUE || i == EVENT_SCRIPT_CREATURE_ON_SPAWN_IN || i == EVENT_SCRIPT_CREATURE_ON_DEATH )
            continue;
        if( bOn )
            SetEventScript( m, i, GetLocalString( m, "PERia" + IntToString( i ) ) );
        else {
            SetLocalString( m, "PERia" + IntToString( i ), GetEventScript( m, i ) );
            SetEventScript( m, i, "" );
        }
    }
}

// el monstruo o los bandidos van por el PJ y no le prestan atención al perro (como con el mercenario herido)
void PER_atacan( object area, object dog, object pc );
void PER_atacan( object area, object dog, object pc ) {
    int i;
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object m = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( m ) || GetIsDead( m ) )
            continue;
        SetPlotFlag( m, FALSE );
        ChangeToStandardFaction( m, STANDARD_FACTION_HOSTILE );
        SetIsTemporaryFriend( dog, m );
        SetIsTemporaryFriend( m, dog );
        AssignCommand( m, ClearAllActions( TRUE ) );
        RDO_pelear( m, pc );
        if( GetLocalInt( m, "PERmonstruo" ) ) {
            DeleteLocalInt( m, "PERmonstruo" );
            SetEventScript( m, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, GetLocalString( m, "PERconv" ) );
            DelayCommand( 8.0, PER_ia( m, TRUE ) ); // ya va por el PJ: recupera su IA
        }
    }
}

// nadie llamó su atención (o el intimidar salió muy mal): recién entonces ve al perro como enemigo
void PER_contraPerro( object area, object dog );
void PER_contraPerro( object area, object dog ) {
    object m = GetLocalObject( area, "QSTc0" );
    if( !GetIsObjectValid( m ) || GetIsDead( m ) )
        return;
    DeleteLocalInt( m, "PERmonstruo" );
    SetEventScript( m, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, GetLocalString( m, "PERconv" ) );
    SetPlotFlag( dog, FALSE );
    ChangeToStandardFaction( m, STANDARD_FACTION_HOSTILE );
    AssignCommand( m, ClearAllActions( TRUE ) );
    RDO_pelear( m, dog );
    DelayCommand( 8.0, PER_ia( m, TRUE ) );
}

// devuelve el área cuando lleva un minuto sin jugadores (si el perro seguía ahí, la escena se arma de nuevo al volver)
void PER_pulsoZona( string sId );
void PER_pulsoZona( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "PERid" ) != sId )
        return;
    if( Area_isAPjInside( area ) )
        DeleteLocalInt( area, "PERvacio" );
    else
        SetLocalInt( area, "PERvacio", GetLocalInt( area, "PERvacio" ) + 10 );
    if( GetLocalInt( area, "PERvacio" ) < 60 ) {
        DelayCommand( 10.0, PER_pulsoZona( sId ) );
        return;
    }
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetLocalInt( o, "PERperro" ) )
            ASE_borrar( o );
        o = GetNextObjectInArea( area );
    }
    DeleteLocalString( area, "PERid" );
    DeleteLocalInt( area, "PERvacio" );
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, TRUE );
}

// un encuentro del área: se queda solo con la criatura más fuerte
object PER_monstruo( object area, location l );
object PER_monstruo( object area, location l ) {
    object oSonda = QST_sondaAzar( area );
    if( !GetIsObjectValid( oSonda ) )
        return OBJECT_INVALID;
    object oAntes = GetLocalObject( area, RS_enteringPj_VN );
    int nAntes = GetLocalInt( area, RS_numeroEncuentroSucesivo_VN );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, 0 );
    SetLocalObject( area, RS_enteringPj_VN, oSonda );
    SetLocalInt( area, "QSTcapt", TRUE );
    SetLocalInt( area, "QSTcaptN", 0 );
    ExecuteScript( GetLocalString( area, RS_sge_PN ), area );
    DeleteLocalInt( area, "QSTcapt" );
    SetLocalInt( area, RS_numeroEncuentroSucesivo_VN, nAntes );
    SetLocalObject( area, RS_enteringPj_VN, oAntes );
    DestroyObject( oSonda );
    int n = GetLocalInt( area, "QSTcaptN" ), i;
    DeleteLocalInt( area, "QSTcaptN" );
    object oMejor = OBJECT_INVALID;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( GetIsObjectValid( c ) && ( !GetIsObjectValid( oMejor ) || GetHitDice( c ) > GetHitDice( oMejor ) ) )
            oMejor = c;
    }
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTcapt" + IntToString( i ) );
        DeleteLocalObject( area, "QSTcapt" + IntToString( i ) );
        if( c != oMejor )
            ASE_borrar( c );
    }
    if( GetIsObjectValid( oMejor ) ) {
        AssignCommand( oMejor, ClearAllActions( TRUE ) );
        AssignCommand( oMejor, JumpToLocation( l ) );
        SetLocalInt( oMejor, RS_temporizadorInactividad_LN, 1200 );
        SetLocalInt( oMejor, RS_isCleanExempt_VN, TRUE );
    }
    return oMejor;
}

void PER_escena( int c, object area, object pc, int nForzada );
void PER_escena( int c, object area, object pc, int nForzada ) {
    PER_encender( area ); // la escena prepara el área con su propio CR
    if( !QST_areaLibre( area ) || !ASE_buscarLugar( area, pc ) ) {
        PER_apagar( c );
        return;
    }
    location l = GetLocalLocation( area, "ASElugar" );
    int nTipo = nForzada >= 1 && nForzada <= 4 ? nForzada : 1 + Random( 4 );
    int nNivel = QST_nivelPj( pc ) > 40 ? 40 : QST_nivelPj( pc );

    // área ocupada y sin spawn; la devuelve QST_deshacerZona (como la emboscada)
    string sId = "PER" + IntToString( QST_ahora() ) + "_" + IntToString( c );
    SetLocalString( area, "QSTid", sId );
    SetLocalString( area, "PERid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, nNivel );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );
    SetLocalInt( area, "QSTcN", 0 );

    object dog = PER_crearPerro( c, l );
    int i;
    if( nTipo == 3 ) {
        int nCant = 2 + Random( 2 );
        SetLocalInt( area, "ASEbN", nCant );
        for( i = 0; i < nCant; i++ )
            SetLocalLocation( area, "ASEb" + IntToString( i ), ASE_alrededor( l, 3.0, IntToFloat( i * 360 / nCant ) ) );
        ExecuteScript( "qst_ase_band", area );
    }
    else if( nTipo == 4 ) {
        object m = PER_monstruo( area, ASE_alrededor( l, 4.0, IntToFloat( Random( 360 ) ) ) );
        if( GetIsObjectValid( m ) ) {
            ChangeToStandardFaction( m, STANDARD_FACTION_MERCHANT );
            SetLocalInt( m, "PERmonstruo", c );
            SetLocalString( m, "PERconv", GetEventScript( m, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) );
            PER_ia( m, FALSE );
            SetEventScript( m, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
            SetLocalObject( area, "QSTc0", m );
            SetLocalInt( area, "QSTcN", 1 );
        }
        else
            nTipo = 1;
    }
    AssignCommand( area, DelayCommand( 10.0, PER_pulsoZona( sId ) ) );
    SetLocalInt( dog, "PERtipo", nTipo );
    SetLocalInt( dog, "PERfase", nTipo <= 2 ? 2 : 1 );
    SendMessageToPC( pc, nTipo == 1 ? "Oyes un gemido: " + GetName( dog ) + " está aquí cerca, temblando." :
        nTipo == 2 ? "Se oye escarbar... " + GetName( dog ) + " está aquí, y ha desenterrado algo." :
        nTipo == 3 ? "Oyes voces y ladridos: unos bandidos tienen a " + GetName( dog ) + "." :
        "Un ladrido desesperado: algo acorrala a " + GetName( dog ) + "." );
}

// latido de la escena (desde el de cualquier PJ que esté en el área)
void PER_pulsoEscena( int c, object dog, object pc );
void PER_pulsoEscena( int c, object dog, object pc ) {
    object area = GetArea( dog );
    int nTipo = GetLocalInt( dog, "PERtipo" ), nFase = GetLocalInt( dog, "PERfase" );
    if( nTipo == 2 && !GetLocalInt( dog, "PERtesoro" ) && GetDistanceBetween( pc, dog ) <= 8.0 ) {
        SetLocalInt( dog, "PERtesoro", TRUE );
        SendMessageToPC( pc, "Entre la tierra revuelta hay un pequeño tesoro." );
        RTG_determineLoot( pc, Random_generateItemCr( QST_nivelPj( pc ) ), QST_CAZA_TOKENS_BOTIN, OBJECT_INVALID, 0.0, IntToFloat( QST_nivelPj( pc ) ) );
    }
    if( nFase != 1 )
        return;
    int i, nVivos = 0, bPeleando = FALSE;
    object m1 = OBJECT_INVALID;
    for( i = 0; i < GetLocalInt( area, "QSTcN" ); i++ ) {
        object m = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( m ) || GetIsDead( m ) )
            continue;
        nVivos++;
        m1 = m;
        if( GetIsInCombat( m ) || GetCurrentHitPoints( m ) < GetMaxHitPoints( m ) )
            bPeleando = TRUE;
    }
    if( !nVivos ) {
        PER_libre( dog );
        SendMessageToPC( pc, GetName( dog ) + " está a salvo. Háblale para que te siga." );
        return;
    }
    if( GetLocalInt( dog, "PERpelea" ) )
        return;
    float fDist = GetDistanceBetween( pc, m1 );
    if( bPeleando || ( nTipo == 3 && fDist > 0.0 && fDist <= 12.0 ) ) { // bandidos, o ya los atacaron
        SetLocalInt( dog, "PERpelea", TRUE );
        PER_atacan( area, dog, pc );
    }
    else if( nTipo == 4 && fDist > 0.0 && fDist <= 18.0 ) {
        if( !GetLocalInt( dog, "PERvisto" ) ) {
            SetLocalInt( dog, "PERvisto", QST_ahora() );
            FloatingTextStringOnCreature( "Haz clic en la criatura para llamar su atención. ¡Rápido!", pc, FALSE );
        }
        else if( QST_ahora() - GetLocalInt( dog, "PERvisto" ) >= PER_ESPERA ) {
            SetLocalInt( dog, "PERpelea", TRUE );
            SendMessageToPC( pc, "La criatura se cansa de esperar y se lanza sobre el perro." );
            PER_contraPerro( area, dog );
        }
    }
}

void PER_abrirMonstruo( object pc, object m );
void PER_abrirMonstruo( object pc, object m ) {
    json jCol = JsonArrayInsert( JsonArray(), NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( m ) ),
        QST_texto( "La criatura no le quita los ojos de encima al perro. Si vas a hacer algo, es ahora.", 410.0, 120.0 ) ) ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_per_intimidar", "[Intimidar] ¡Fuera de ahí, bestia! ¡Mírame a mí!", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_per_llamar", "[Llamar su atención] ¡Eh! ¡Aquí! ¡Soy mucho más sabroso que él!", 550.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( m ) ), NuiRect( -1.0, -1.0, 580.0, 270.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_per" );
    SetLocalObject( pc, "QSTnpcVentana", m );
}

/////////////////////////////// tablón y diálogos ///////////////////////////////

void PER_abrirCartel( object pc, string sCiudad );
void PER_abrirCartel( object pc, string sCiudad ) {
    int c = sCiudad == "BENZOR" ? 1 : 2;
    if( !PER_activo( c ) )
        return;
    json jCol = JsonArrayInsert( JsonArray(), QST_texto( "SE BUSCA\n\nNuestro querido " + PER_nombre( c ) + " desapareció. Lo último que se supo de él fue en " +
        GetName( PER_origen( c ) ) + ". Preguntad por allí. Quien lo traiga de vuelta será recompensado.", 440.0, 160.0 ) );
    if( !PER_busca( pc, c ) )
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_per_aceptar" + IntToString( c ), "Lo buscaré.", 440.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Perro perdido" ), NuiRect( -1.0, -1.0, 470.0, 280.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_per" );
}

void PER_aceptar( object pc, int c );
void PER_aceptar( object pc, int c ) {
    if( !PER_activo( c ) )
        return;
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && ( m == pc || GetArea( m ) == GetArea( pc ) ) ) {
            int nSerie = GetLocalInt( GetModule(), "PERserie" + IntToString( c ) );
            sqlquery u = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_per_pj(clave, ciudad, serie) VALUES(@k, @c, @s);" );
            SqlBindString( u, "@k", QST_clave( m ) );
            SqlBindInt( u, "@c", c );
            SqlBindInt( u, "@s", nSerie );
            SqlStep( u );
            SetLocalInt( m, "PERb" + IntToString( c ), nSerie );
            SetLocalInt( m, "PERb" + IntToString( c ) + "leido", TRUE );
            DeleteLocalObject( m, "PERarea" );
            SendMessageToPC( m, "Misión: encuentra a " + PER_nombre( c ) + ". Pregunta en " + GetName( PER_origen( c ) ) + " y busca su rastro con /huellas." );
        }
        m = GetNextFactionMember( pc, TRUE );
    }
    RUTA_abrir( PER_origen( c ), PER_destino( c ), 7200 );
}

// frase de la dirección en que se fue, sin nombrar el lugar
string PER_direccion( int c );
string PER_direccion( int c ) {
    string r = QST_rumboDe( PER_paso( c, 0 ), PER_paso( c, 1 ) );
    if( r == "norte" || r == "sur" || r == "este" || r == "oeste" ) return "hacia el " + r;
    if( r == "sube" ) return "cuesta arriba";
    if( r == "baja" ) return "hacia abajo";
    if( r == "entra" ) return "a meterse bajo techo";
    if( r == "sale" ) return "hacia afuera";
    return "por la salida más cercana";
}

// un NPC del área del perro comenta antes de su diálogo normal
void PER_comentar( object npc, object pc );
void PER_comentar( object npc, object pc ) {
    int c = GetLocalInt( npc, "PERhabla" );
    if( !PER_busca( pc, c ) || GetArea( npc ) != PER_origen( c ) )
        return;
    string n = PER_nombre( c ), d = PER_direccion( c );
    string s = QST_alAzar(
        "¿" + n + "? Volcó mi canasta entera y salió corriendo " + d + ".|" +
        "Vi a " + n + ". Algo lo asustó, un estruendo, y disparó " + d + ".|" +
        n + " me robó una salchicha, con todo el descaro. Se fue " + d + ".|" +
        "Ese " + n + " metió las patas en un charco de barro y dejó todo pintado. Iba " + d + ".|" +
        "Persiguió a un gato entre los puestos, tiró media mercancía y siguió " + d + ".|" +
        "Pobrecito " + n + "... lo vi temblando, y luego echó a correr " + d + ". Iba dejando las patas marcadas.|" +
        "¿El perro? Ladraba como loco a algo que yo no veía, y se marchó " + d + "." );
    AssignCommand( npc, SpeakString( s ) );
}

void PER_marcarNpcs( int c );
void PER_marcarNpcs( int c ) {
    object o = GetFirstObjectInArea( PER_origen( c ) );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && !GetIsPC( o ) && GetLocalString( o, "QSTid" ) == "" && GetRacialType( o ) != RACIAL_TYPE_ANIMAL ) {
            string s = GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE );
            if( s != "" && s != "qst_onconv" ) {
                SetLocalInt( o, "PERhabla", c );
                SetLocalString( o, "QSTconvOrig", s );
                SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
            }
        }
        o = GetNextObjectInArea( PER_origen( c ) );
    }
}

void PER_hablarPerro( object pc, object dog );
void PER_hablarPerro( object pc, object dog ) {
    int c = GetLocalInt( dog, "PERc" );
    if( !PER_busca( pc, c ) || GetLocalInt( dog, "PERfase" ) < 2 ) {
        AssignCommand( dog, SpeakString( "*Gime y no se deja acercar*" ) );
        return;
    }
    SetLocalInt( dog, "PERfase", 3 );
    SetLocalObject( dog, "PERdueno", pc );
    SetPlotFlag( dog, FALSE );
    AssignCommand( dog, SpeakString( "*Mueve la cola y se pega a tus talones*" ) );
}

/////////////////////////////// huellas /////////////////////////////////////////

void PER_guia( object guia, object pc, location lFin, vector vUlt, int n );
void PER_guia( object guia, object pc, location lFin, vector vUlt, int n ) {
    if( !GetIsObjectValid( guia ) )
        return;
    object area = GetArea( guia );
    vector v = GetPosition( guia );
    if( GetIsObjectValid( pc ) && GetArea( pc ) == area && VectorMagnitude( v - vUlt ) >= 1.5 ) {
        object h = CreateObject( OBJECT_TYPE_PLACEABLE, "huella2", Location( area, v, VectorToAngle( v - vUlt ) ), FALSE, "PERpie" );
        if( GetIsObjectValid( h ) ) {
            if( NWNX_Core_PluginExists( "NWNX_Visibility" ) ) {
                NWNX_Visibility_SetVisibilityOverride( OBJECT_INVALID, h, NWNX_VISIBILITY_HIDDEN );
                NWNX_Visibility_SetVisibilityOverride( pc, h, NWNX_VISIBILITY_VISIBLE );
            }
            DestroyObject( h, 90.0 );
        }
        vUlt = v;
    }
    if( n >= 75 || GetDistanceBetweenLocations( GetLocation( guia ), lFin ) <= 3.0 ) {
        ASE_borrar( guia );
        return;
    }
    if( n % 6 == 0 ) {
        AssignCommand( guia, ClearAllActions() );
        AssignCommand( guia, ActionForceMoveToLocation( lFin, TRUE, 30.0 ) );
    }
    AssignCommand( GetModule(), DelayCommand( 0.4, PER_guia( guia, pc, lFin, vUlt, n + 1 ) ) );
}

// TRUE si aquí hay un rastro que este PJ está buscando (lo usa rdo_huellas vía la local PERrastro)
void PER_huellas( object pc );
void PER_huellas( object pc ) {
    object area = GetArea( pc );
    int c = GetLocalInt( pc, "PERrastro" );
    if( !c || !PER_busca( pc, c ) || PER_enRuta( c, area ) < 0 )
        return;
    if( QST_ahora() < GetLocalInt( pc, "PERespera" ) )
        return;
    SetLocalInt( pc, "PERespera", QST_ahora() + 5 );
    AssignCommand( pc, PlayAnimation( ANIMATION_LOOPING_GET_LOW, 1.0, 2.0 ) );
    int d = d20(), r = GetSkillRank( SKILL_SURVIVAL, pc );
    SendMessageToPC( pc, "Buscar las huellas de " + PER_nombre( c ) + ": " + IntToString( d ) + " + " + IntToString( r ) + " = " + IntToString( d + r ) + " contra " + IntToString( PER_CD ) );
    if( d + r < PER_CD ) {
        FloatingTextStringOnCreature( "No distingues las patas. Prueba de nuevo.", pc, FALSE );
        return;
    }
    int i = PER_enRuta( c, area );
    location lFin;
    int bHay = FALSE;
    string sSig = PER_paso( c, i + 1 );
    if( sSig == "" ) {
        object dog = GetLocalObject( GetModule(), "PERperro" + IntToString( c ) );
        if( GetIsObjectValid( dog ) && GetArea( dog ) == area ) {
            lFin = GetLocation( dog );
            bHay = TRUE;
        }
    }
    else {
        object o = GetFirstObjectInArea( area );
        float fMejor = 100000.0;
        while( GetIsObjectValid( o ) ) {
            if( GetObjectType( o ) == OBJECT_TYPE_DOOR || GetObjectType( o ) == OBJECT_TYPE_TRIGGER ) {
                object t = GetTransitionTarget( o );
                if( GetIsObjectValid( t ) && GetResRef( GetArea( t ) ) == sSig && GetDistanceBetween( pc, o ) < fMejor ) {
                    fMejor = GetDistanceBetween( pc, o );
                    lFin = GetLocation( o );
                    bHay = TRUE;
                }
            }
            o = GetNextObjectInArea( area );
        }
    }
    if( !bHay ) {
        FloatingTextStringOnCreature( "El rastro se pierde aquí mismo: mira alrededor.", pc, FALSE );
        return;
    }
    vector v = GetPositionFromLocation( lFin ) - GetPosition( pc );
    SendMessageToPC( pc, "¡Huellas de perro! Van hacia " + HUE_rumbo( v ) + "." );
    object guia = CreateObject( OBJECT_TYPE_CREATURE, "zep_doghusky", GetLocation( pc ), FALSE, "PERguia" );
    if( !GetIsObjectValid( guia ) )
        return;
    AMB_sinIA( guia, "" );
    ChangeToStandardFaction( guia, STANDARD_FACTION_COMMONER );
    SetPlotFlag( guia, TRUE );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), guia );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), guia );
    if( NWNX_Core_PluginExists( "NWNX_Visibility" ) )
        NWNX_Visibility_SetVisibilityOverride( OBJECT_INVALID, guia, NWNX_VISIBILITY_HIDDEN );
    AssignCommand( GetModule(), DelayCommand( 0.2, PER_guia( guia, pc, lFin, GetPosition( pc ), 0 ) ) );
}

/////////////////////////////// rumores de taberna //////////////////////////////

// (desde TAB_heartbeatPJ) en las tabernas, cada TAB_RUMOR_ESPERA: d20 + Reunir información contra PER_CD_RUMOR
void PER_rumores( object pc );
void PER_rumores( object pc ) {
    if( !GetLocalInt( GetArea( pc ), MercSpawn_isActive_VN ) || GetLocalInt( pc, "PERrumorProx" ) > QST_ahora() )
        return;
    QST_dbgLeer( pc );
    int bForzado = QST_permitida( pc, 11, 11 ) && GetLocalInt( pc, "QSTdbgTipo" ) == 11;
    int c, bTiro = FALSE;
    for( c = 1; c <= 2; c++ ) {
        string v = "PERrumor" + IntToString( c );
        int nSerie = GetLocalInt( GetModule(), "PERserie" + IntToString( c ) );
        if( !PER_activo( c ) || PER_busca( pc, c ) || GetLocalInt( pc, v ) == nSerie )
            continue;
        bTiro = TRUE;
        if( !bForzado && d20() + GetSkillRank( SKILL_GATHER_INF, pc ) < PER_CD_RUMOR )
            continue;
        SetLocalInt( pc, v, nSerie );
        string sCiudad = c == 1 ? "Benzor" : "Brosna", n = PER_nombre( c );
        SendMessageToPC( pc, QST_alAzar(
            "Una tabernera suspira: «En " + sCiudad + " todos preguntan por " + n + ". El pobre perro no aparece; hay un aviso en el tablón».|" +
            "Entre jarras, alguien cuenta que " + n + ", el perro de " + sCiudad + ", se esfumó. Ofrecen recompensa en el tablón.|" +
            "Un borracho jura que sin " + n + " en " + sCiudad + " ya no hay quien le ladre al volver a casa. Han puesto un cartel en el tablón." ) );
    }
    if( bTiro )
        SetLocalInt( pc, "PERrumorProx", QST_ahora() + 60 );
}

/////////////////////////////// latido //////////////////////////////////////////

void PER_premio( int c, object dueno );
void PER_premio( int c, object dueno ) {
    int nOro = 0, i, nMiembros = 0;
    for( i = 0; i < PER_mapas( c ); i++ )
        nOro += PER_ORO_MIN + Random( PER_ORO_MAX - PER_ORO_MIN + 1 );
    object m = GetFirstFactionMember( dueno, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && GetArea( m ) == GetArea( dueno ) && PER_busca( m, c ) )
            nMiembros++;
        m = GetNextFactionMember( dueno, TRUE );
    }
    if( nMiembros < 1 )
        return;
    m = GetFirstFactionMember( dueno, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && GetArea( m ) == GetArea( dueno ) && PER_busca( m, c ) ) {
            GiveGoldToCreature( m, nOro / nMiembros );
            CIB_registrarAdquiridoFueraDeTrueque( GetName( m, TRUE ), nOro / nMiembros );
            QST_sumarFama( m, PER_FAMA );
            SendMessageToPC( m, "¡" + PER_nombre( c ) + " está en casa!" );
        }
        m = GetNextFactionMember( dueno, TRUE );
    }
}

// el perro que sigue: camina tras su dueño y entrega al llegar
void PER_seguir( int c, object dog );
void PER_seguir( int c, object dog ) {
    object pc = GetLocalObject( dog, "PERdueno" );
    if( !GetIsObjectValid( pc ) ) { // se desconectó: espera a que otro le hable
        SetLocalInt( dog, "PERfase", 2 );
        SetPlotFlag( dog, TRUE );
        return;
    }
    if( GetArea( pc ) != GetArea( dog ) ) {
        if( !GetIsDead( pc ) && GetIsObjectValid( GetArea( pc ) ) )
            AssignCommand( dog, JumpToObject( pc ) );
        return;
    }
    if( GetArea( dog ) == PER_origen( c ) ) {
        PER_premio( c, pc );
        PER_terminar( c );
        ASE_borrar( dog );
        AssignCommand( GetModule(), DelayCommand( 1.0, PER_perroCiudad( c, TRUE ) ) ); // vuelve a su sitio
        return;
    }
    if( !GetIsInCombat( dog ) && GetDistanceBetween( dog, pc ) > 3.0 ) {
        AssignCommand( dog, ClearAllActions() );
        AssignCommand( dog, ActionForceFollowObject( pc, 2.0 ) );
    }
}

void PER_sorteo( object pc );
void PER_sorteo( object pc ) {
    object oMod = GetModule();
    int nAhora = QST_ahora(), c;
    if( QST_permitida( pc, 11, 11 ) && GetLocalInt( pc, "QSTdbgTipo" ) == 11 ) { // forzado: sale en las dos sin enfriamiento
        for( c = 1; c <= 2; c++ )
            if( !PER_activo( c ) ) {
                if( PER_iniciar( c ) )
                    QST_dbg( pc, "perro perdido: " + PER_nombre( c ) + " desapareció, está en " + GetName( PER_destino( c ) ) + " (" + IntToString( PER_mapas( c ) ) + " mapas)" );
                else
                    QST_dbg( pc, "perro perdido: no encontré destino a " + IntToString( PER_DIST_MIN ) + "-" + IntToString( PER_DIST_MAX ) + " mapas en " + PER_ciudad( c ) );
            }
        return;
    }
    if( !QST_permitida( pc, 11, 11 ) ) // en modo de prueba de otra cosa no se sortea
        return;
    if( nAhora - GetLocalInt( oMod, "PERpulso" ) > 60 ) // no había nadie: nunca de entrada al conectarse alguien
        SetLocalInt( oMod, "PERprox", nAhora + PER_CADA );
    SetLocalInt( oMod, "PERpulso", nAhora );
    if( nAhora < GetLocalInt( oMod, "PERprox" ) )
        return;
    SetLocalInt( oMod, "PERprox", nAhora + PER_CADA );
    for( c = 1; c <= 2; c++ )
        if( !PER_activo( c ) && nAhora >= GetLocalInt( oMod, "PERhasta" + IntToString( c ) ) && Random( 100 ) < PER_PROB )
            PER_iniciar( c );
}

// cada 6 s por PJ (QST_heartbeatPJ)
void PER_latido( object pc );
void PER_latido( object pc ) {
    object oMod = GetModule(), area = GetArea( pc );
    if( GetIsDM( pc ) || !GetIsObjectValid( area ) || !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return;
    PER_sorteo( pc );
    int bNueva = GetLocalObject( pc, "PERarea" ) != area, nRastro = 0, c;
    SetLocalObject( pc, "PERarea", area );
    for( c = 1; c <= 2; c++ ) {
        if( area == PER_origen( c ) )
            PER_perroCiudad( c );
        if( !PER_busca( pc, c ) )
            continue;
        if( area == PER_origen( c ) )
            PER_marcarNpcs( c );
        object dog = GetLocalObject( oMod, "PERperro" + IntToString( c ) );
        if( GetIsObjectValid( dog ) && GetLocalInt( dog, "PERfase" ) == 3 ) {
            if( GetLocalObject( dog, "PERdueno" ) == pc || !GetIsObjectValid( GetLocalObject( dog, "PERdueno" ) ) )
                PER_seguir( c, dog );
            continue;
        }
        int i = PER_enRuta( c, area );
        if( i < 0 )
            continue;
        nRastro = c;
        PER_apagar( c ); // tras un reinicio
        if( bNueva )
            FloatingTextStringOnCreature( "Puedes usar /huellas para buscar el rastro de " + PER_nombre( c ) + ".", pc, FALSE );
        if( PER_paso( c, i + 1 ) != "" )
            continue;
        if( !GetIsObjectValid( dog ) ) {
            QST_dbgLeer( pc );
            PER_escena( c, area, pc, GetLocalInt( pc, "QSTdbgTipo" ) == 11 ? GetLocalInt( pc, "QSTdbgSub" ) : 0 );
        }
        else if( GetArea( dog ) == area )
            PER_pulsoEscena( c, dog, pc );
    }
    SetLocalInt( pc, "PERrastro", nRastro );
}

void PER_onNui( object pc, object m, string sElem );
void PER_onNui( object pc, object m, string sElem ) {
    if( GetStringLeft( sElem, 15 ) == "qst_per_aceptar" ) {
        PER_aceptar( pc, StringToInt( GetStringRight( sElem, 1 ) ) );
        return;
    }
    int c = GetLocalInt( m, "PERmonstruo" );
    object dog = GetLocalObject( GetModule(), "PERperro" + IntToString( c ) );
    if( !c || !GetIsObjectValid( dog ) || GetArea( pc ) != GetArea( m ) || GetLocalInt( dog, "PERpelea" ) )
        return;
    SetLocalInt( dog, "PERpelea", TRUE );
    if( sElem == "qst_per_intimidar" ) {
        int nDif = d20() + GetSkillRank( SKILL_INTIMIDATE, pc ) - ( 10 + GetHitDice( m ) );
        if( nDif <= -10 ) { // fallo crítico
            SendMessageToPC( pc, "Tu bravata sale fatal: la criatura se revuelve contra el perro." );
            PER_contraPerro( GetArea( m ), dog );
            return;
        }
        if( nDif >= 0 ) {
            ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectLinkEffects( EffectAttackDecrease( 2 ), EffectSavingThrowDecrease( SAVING_THROW_ALL, 2 ) ), m, 120.0 );
            SendMessageToPC( pc, "La criatura vacila, acobardada, y se vuelve contra ti." );
        }
        else
            SendMessageToPC( pc, "No la impresionas, pero ahora te mira a ti." );
    }
    else
        SendMessageToPC( pc, "La criatura olvida al perro y se lanza sobre ti." );
    PER_atacan( GetArea( m ), dog, pc );
}
