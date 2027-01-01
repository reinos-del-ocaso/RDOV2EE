// qst_enc_inc - (12/2026) Encargos del tablon: cargar mercancias de un sitio a otro. Se incluye al final de qst_inc.
// El pedido es compartido entre jugadores. Se retira de a un bulto y se cobra por bulto entregado. Sin XP.
// Interruptor: apagado hasta que un PJ en modo de prueba use /mercaderes (queda en la base). Ver el skill, qst.md.

#include "qst_enc_lista"

const int    ENC_TOTAL        = 14;     // cantidad de encargos definidos
const int    ENC_PARTES       = 9;      // del 9 al 14: partes de criaturas (9-11 magos, 12-14 peleteros)
const int    ENC_UNIDADES     = 40;     // puntos de CR del peletero: cada pieza vale el CR propio de la criatura
const int    ENC_UNIDADES_MAGO = 80;    // el mago pide el doble
const int    ENC_PAGO_MAGO    = 3000;   // y paga el doble
const int    ENC_CRIATURAS    = 5;      // criaturas distintas que pide cada pedido
const int    ENC_FAMA_PARTE   = 4;      // por punto de CR
const int    ENC_DURA_PARTES  = 172800; // un pedido de partes vence a los 2 dias y lo juntado se pudre
const string ENC_TAGP         = "ENCparte";
const int    ENC_HIERBAS      = 4;      // el encargo del herbolario
const int    ENC_BULTOS       = 9;      // bultos de 100 lb (unos 45 kg): unos 400 kg
const int    ENC_PLANTAS      = 30;
const int    ENC_PAGO         = 1500;   // oro por el pedido entero
const int    ENC_FAMA_BULTO   = 20;
const int    ENC_FAMA_PLANTA  = 6;
const int    ENC_FAMA_TOPE    = 3;      // desde este nivel de fama el encargo ya no da fama
const int    ENC_VENCE        = 900;    // segundos sin verse un bulto (desconectado o tirado) y vuelve al origen
const int    ENC_ENFRIA       = 86400;  // tras completarse, un dia sin pedir
const int    ENC_FUERZA       = 86400;  // y si en otro dia no salio el sorteo, se abre igual (maximo 2 dias)
const int    ENC_PROB         = 10;     // % por hora real
const string ENC_TAG          = "ENCcarga";
const string ENC_SW           = "ENC_interruptor";

/////////////////////////////// definiciones ///////////////////////////////

string ENC_ciudad( int i );
string ENC_ciudad( int i ) {
    if( i >= ENC_PARTES ) {
        int n = ( i - ENC_PARTES ) % 3;
        return n == 0 ? "BENZOR" : n == 1 ? "BROSNA" : "TOBARO";
    }
    if( i <= 4 ) return "BENZOR";
    if( i <= 6 ) return "BROSNA";
    return i == 7 ? "TROMMEL" : "TOBARO";
}

string ENC_origen( int i );
string ENC_origen( int i ) {
    if( i >= ENC_PARTES ) return "caza";
    switch( i ) {
        case 1: case 2: return "mina";
        case 3: return "granja";
        case 4: return "plantas";
        case 5: return "puerto";
        case 6: return "sholo";
    }
    return "trommel";
}

string ENC_destino( int i );
string ENC_destino( int i ) {
    if( i >= ENC_PARTES )
        return ( i < ENC_PARTES + 3 ? "mago_" : "cuero_" ) + GetStringLowerCase( ENC_ciudad( i ) );
    switch( i ) {
        case 1: return "forjador";
        case 2: return "armero";
        case 3: return "sastre";
        case 4: return "herbolario";
        case 5: return "sholo";
        case 6: return "puerto";
    }
    return "tobaro";
}

string ENC_item( int i );
string ENC_item( int i ) {
    if( i >= ENC_PARTES ) return i < ENC_PARTES + 3 ? "enc_parte" : "enc_piel";
    if( i <= 2 ) return "enc_hierro";
    if( i == 3 ) return "enc_lana";
    if( i == ENC_HIERBAS ) return "enc_hierba";
    return "enc_cajon";
}

// oro por el pedido entero
int ENC_pago( int i );
int ENC_pago( int i ) {
    return i >= ENC_PARTES && i < ENC_PARTES + 3 ? ENC_PAGO_MAGO : ENC_PAGO;
}

string ENC_titulo( int i );
string ENC_titulo( int i ) {
    if( i >= ENC_PARTES ) {
        string sC = ENC_ciudad( i );
        sC = GetStringLeft( sC, 1 ) + GetStringLowerCase( GetStringRight( sC, GetStringLength( sC ) - 1 ) );
        return i < ENC_PARTES + 3 ? "El mago de " + sC + " busca componentes" : "El peletero de " + sC + " busca pieles";
    }
    switch( i ) {
        case 1: return "El forjador de Benzor necesita hierro";
        case 2: return "El armero de Benzor necesita hierro";
        case 3: return "El sastre de Benzor necesita lana";
        case 4: return "El herbolario de Benzor busca hierbas";
        case 5: return "Cajones del puerto para Sholo";
        case 6: return "Cajones de Sholo para el puerto";
        case 7: return "Encargo de Trommel para Tobaro";
    }
    return "Traer un encargo desde Trommel";
}

string ENC_donde( string sPunto );
string ENC_donde( string sPunto ) {
    if( sPunto == "mago_benzor" ) return "la tienda para magos de Benzor";
    if( sPunto == "mago_brosna" ) return "la tienda para magos de Brosna";
    if( sPunto == "mago_tobaro" ) return "la tienda para magos de Tobaro";
    if( sPunto == "cuero_benzor" ) return "el vendedor de armaduras de cuero de Benzor";
    if( sPunto == "cuero_brosna" ) return "el vendedor de armaduras de cuero de Brosna";
    if( sPunto == "cuero_tobaro" ) return "el vendedor de armaduras de cuero de Tobaro";
    if( sPunto == "mina" ) return "la entrada de la mina de Benzor";
    if( sPunto == "granja" ) return "la granja de Boilín o las granjas del sur";
    if( sPunto == "plantas" ) return "los campos a las afueras de Benzor";
    if( sPunto == "forjador" ) return "el fabricante de armas de Benzor";
    if( sPunto == "armero" ) return "el fabricante de armaduras de Benzor";
    if( sPunto == "sastre" ) return "la sastrería de Benzor";
    if( sPunto == "herbolario" ) return "el herbolario de Benzor";
    if( sPunto == "puerto" ) return "el barco del Puerto Nuevo de Brosna";
    if( sPunto == "sholo" ) return "la Compañía Comercial de la aldea de Sholo";
    if( sPunto == "trommel" ) return "la Compañía Comercial de El Cruce, en Trommel";
    return "el tablón de Tobaro";
}

int ENC_cantidad( int i );
int ENC_cantidad( int i ) {
    if( i >= ENC_PARTES ) return i < ENC_PARTES + 3 ? ENC_UNIDADES_MAGO : ENC_UNIDADES;
    return i == ENC_HIERBAS ? ENC_PLANTAS : ENC_BULTOS;
}

/////////////////////////////// base ///////////////////////////////

sqlquery ENC_sql( string s );
sqlquery ENC_sql( string s ) {
    return SqlPrepareQueryCampaign( QST_DB, s );
}

void ENC_tablas();
void ENC_tablas() {
    SqlStep( ENC_sql( "CREATE TABLE IF NOT EXISTS enc_estado(id INTEGER PRIMARY KEY, abierto INTEGER, ciclo INTEGER, entregado INTEGER, libre INTEGER, tirada INTEGER);" ) );
    SqlStep( ENC_sql( "CREATE TABLE IF NOT EXISTS enc_bulto(serial TEXT PRIMARY KEY, id INTEGER, ciclo INTEGER, clave TEXT, visto INTEGER);" ) );
    SqlStep( ENC_sql( "CREATE TABLE IF NOT EXISTS enc_acepta(clave TEXT, id INTEGER, ciclo INTEGER, PRIMARY KEY(clave, id));" ) );
    SqlStep( ENC_sql( "CREATE TABLE IF NOT EXISTS enc_parte(id INTEGER PRIMARY KEY, bichos TEXT, vence INTEGER);" ) );
    SqlStep( ENC_sql( "CREATE TABLE IF NOT EXISTS enc_switch(id INTEGER PRIMARY KEY, activo INTEGER);" ) );
}

// columna de enc_estado del encargo i
int ENC_campo( int i, string sCol );
int ENC_campo( int i, string sCol ) {
    sqlquery q = ENC_sql( "SELECT " + sCol + " FROM enc_estado WHERE id = @i;" );
    SqlBindInt( q, "@i", i );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

void ENC_poner( int i, string sCol, int nVal );
void ENC_poner( int i, string sCol, int nVal ) {
    sqlquery q = ENC_sql( "UPDATE enc_estado SET " + sCol + " = @v WHERE id = @i;" );
    SqlBindInt( q, "@v", nVal );
    SqlBindInt( q, "@i", i );
    SqlStep( q );
}

int ENC_activado();
int ENC_activado() {
    sqlquery q = ENC_sql( "SELECT activo FROM enc_switch WHERE id = 1;" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : FALSE;
}

// Con el interruptor apagado solo los ven los PJs en modo de prueba
int ENC_ve( object pc );
int ENC_ve( object pc ) {
    return ENC_activado() || GetLocalInt( pc, "PRBactivo" );
}

int ENC_abierto( int i );
int ENC_abierto( int i ) {
    return ENC_campo( i, "abierto" );
}

string ENC_clave( object pc );
string ENC_clave( object pc ) {
    return GetPCPublicCDKey( pc ) + "|" + GetName( pc );
}

int ENC_acepto( object pc, int i );
int ENC_acepto( object pc, int i ) {
    sqlquery q = ENC_sql( "SELECT ciclo FROM enc_acepta WHERE clave = @c AND id = @i;" );
    SqlBindString( q, "@c", ENC_clave( pc ) );
    SqlBindInt( q, "@i", i );
    return SqlStep( q ) && SqlGetInt( q, 0 ) == ENC_campo( i, "ciclo" );
}

void ENC_aceptar( object pc, int i, int bAceptar );
void ENC_aceptar( object pc, int i, int bAceptar ) {
    sqlquery q = ENC_sql( bAceptar ? "INSERT OR REPLACE INTO enc_acepta(clave, id, ciclo) VALUES(@c, @i, @n);"
                                   : "DELETE FROM enc_acepta WHERE clave = @c AND id = @i;" );
    SqlBindString( q, "@c", ENC_clave( pc ) );
    SqlBindInt( q, "@i", i );
    if( bAceptar )
        SqlBindInt( q, "@n", ENC_campo( i, "ciclo" ) );
    SqlStep( q );
    if( i >= ENC_PARTES ) {
        SendMessageToPC( pc, bAceptar ? "Encargo aceptado. Lo que caiga de esas criaturas irá a tu mochila; llévalo a " + ENC_donde( ENC_destino( i ) ) + "."
                                      : "Has dejado el encargo." );
        return;
    }
    SendMessageToPC( pc, bAceptar ? "Encargo aceptado. Retira la carga en " + ENC_donde( ENC_origen( i ) ) + " y llévala a " + ENC_donde( ENC_destino( i ) ) + "."
                                  : "Has dejado el encargo." );
}

// bultos que todavia se pueden retirar
int ENC_disponibles( int i );
int ENC_disponibles( int i ) {
    sqlquery q = ENC_sql( "SELECT COUNT(*) FROM enc_bulto WHERE id = @i AND visto >= @v;" );
    SqlBindInt( q, "@i", i );
    SqlBindInt( q, "@v", QST_ahora() - ENC_VENCE );
    SqlStep( q );
    int n = ENC_cantidad( i ) - ENC_campo( i, "entregado" ) - SqlGetInt( q, 0 );
    return n < 0 ? 0 : n;
}

// criaturas pedidas por el pedido de partes, como "a;b;c;"
string ENC_pedidas( int i );
string ENC_pedidas( int i ) {
    sqlquery q = ENC_sql( "SELECT bichos FROM enc_parte WHERE id = @i;" );
    SqlBindInt( q, "@i", i );
    return SqlStep( q ) ? SqlGetString( q, 0 ) : "";
}

int ENC_vencido( int i );
int ENC_vencido( int i ) {
    sqlquery q = ENC_sql( "SELECT vence FROM enc_parte WHERE id = @i;" );
    SqlBindInt( q, "@i", i );
    return !SqlStep( q ) || QST_ahora() >= SqlGetInt( q, 0 );
}

// nombre para mostrar: sin el "D&D" de los blueprints
string ENC_limpio( string s );
string ENC_limpio( string s ) {
    int p = FindSubString( s, " D&D" );
    if( p >= 0 )
        s = GetStringLeft( s, p ) + GetStringRight( s, GetStringLength( s ) - p - 4 );
    while( GetStringRight( s, 1 ) == "_" || GetStringRight( s, 1 ) == " " )
        s = GetStringLeft( s, GetStringLength( s ) - 1 );
    return s;
}

// sortea ENC_CRIATURAS distintas de la lista del encargo
void ENC_sortearBichos( int i );
void ENC_sortearBichos( int i ) {
    string sTodos = ENC_bichos( i ), sElegidos = ";";
    int nHay = 0, p;
    for( p = FindSubString( sTodos, ";" ); p >= 0; p = FindSubString( sTodos, ";", p + 1 ) )
        nHay++;
    int nIntento, nElegidos = 0;
    for( nIntento = 0; nHay && nIntento < 60 && nElegidos < ENC_CRIATURAS; nIntento++ ) {
        int k = Random( nHay ), nIni = 0;
        while( k-- > 0 )
            nIni = FindSubString( sTodos, ";", nIni ) + 1;
        string sB = GetSubString( sTodos, nIni, FindSubString( sTodos, ";", nIni ) - nIni );
        if( sB != "" && FindSubString( sElegidos, ";" + sB + ";" ) < 0 ) {
            sElegidos += sB + ";";
            nElegidos++;
        }
    }
    sqlquery q = ENC_sql( "INSERT OR REPLACE INTO enc_parte(id, bichos, vence) VALUES(@i, @b, @v);" );
    SqlBindInt( q, "@i", i );
    SqlBindString( q, "@b", GetStringRight( sElegidos, GetStringLength( sElegidos ) - 1 ) );
    SqlBindInt( q, "@v", QST_ahora() + ENC_DURA_PARTES );
    SqlStep( q );
}

void ENC_abrir( int i );
void ENC_abrir( int i ) {
    if( i >= ENC_PARTES )
        ENC_sortearBichos( i );
    ENC_poner( i, "ciclo", ENC_campo( i, "ciclo" ) + 1 );
    ENC_poner( i, "entregado", 0 );
    ENC_poner( i, "abierto", TRUE );
}

void ENC_cerrar( int i );
void ENC_cerrar( int i ) {
    ENC_poner( i, "abierto", FALSE );
    ENC_poner( i, "libre", QST_ahora() + ENC_ENFRIA );
    sqlquery q = ENC_sql( "DELETE FROM enc_bulto WHERE id = @i;" );
    SqlBindInt( q, "@i", i );
    SqlStep( q );
}

string ENC_detalle( int i );
string ENC_detalle( int i ) {
    if( i >= ENC_PARTES ) {
        string sLista = ENC_pedidas( i ), sOut = "";
        int p;
        while( ( p = FindSubString( sLista, ";" ) ) >= 0 ) {
            sOut += "\n - " + ENC_limpio( GetStringLeft( sLista, p ) );
            sLista = GetStringRight( sLista, GetStringLength( sLista ) - p - 1 );
        }
        return ENC_titulo( i ) + ".\n\nSirve " + ( i < ENC_PARTES + 3 ? "un componente" : "la piel" ) + " de cualquiera de estas criaturas:" + sOut +
            "\n\nFaltan " + IntToString( ENC_cantidad( i ) - ENC_campo( i, "entregado" ) ) + " de " + IntToString( ENC_cantidad( i ) ) +
            " puntos de CR (cada pieza vale el CR de la criatura). Paga: " + IntToString( ENC_pago( i ) ) + " de oro por el pedido entero, según lo que entregues.\nEntregar en: " + ENC_donde( ENC_destino( i ) ) +
            ".\nCaen en tu mochila al matarlas con el encargo aceptado. Cuando el pedido vence, se pudren.";
    }
    int nFalta = ENC_cantidad( i ) - ENC_campo( i, "entregado" );
    int nPaga = ENC_PAGO / ENC_cantidad( i ); // cargas y hierbas
    return ENC_titulo( i ) + ".\n\nRetirar en: " + ENC_donde( ENC_origen( i ) ) + ".\nEntregar en: " + ENC_donde( ENC_destino( i ) ) + "." +
        "\n\nFaltan " + IntToString( nFalta ) + ( i == ENC_HIERBAS ? " manojos de hierbas" : " bultos de unos 45 kg" ) +
        " (quedan " + IntToString( ENC_disponibles( i ) ) + " por retirar).\nPaga: " + IntToString( nPaga ) + " de oro por cada uno que entregues." +
        "\nSi la carga pasa 15 minutos abandonada o sin su portador, vuelve al punto de retiro.";
}

/////////////////////////////// puntos en el mundo ///////////////////////////////

// el punto de retiro o entrega que hay en esta area ("" si no hay)
string ENC_puntoArea( object area );
string ENC_puntoArea( object area ) {
    string s = GetResRef( area );
    if( s == "benzormine001" ) return "mina";
    if( s == "area008" || s == "area015" ) return "granja";
    if( s == "area137" ) return "forjador";
    if( s == "area136" ) return "armero";
    if( s == "area138" ) return "sastre";
    if( s == "benzorherbolario" ) return "herbolario";
    if( s == "bronewdok" ) return "puerto";
    if( s == "sholociacome001" ) return "sholo";
    if( s == "tromelciacomeste" ) return "trommel";
    if( s == "tobdisttemple" ) return "tobaro";
    if( s == "area135" ) return "mago_benzor";
    if( s == "bromage" ) return "mago_brosna";
    if( s == "tobaromage001" ) return "mago_tobaro";
    if( s == "benzormercad" ) return "cuero_benzor";
    if( s == "bromerca" ) return "cuero_brosna";
    if( s == "tobdistnorthgate" ) return "cuero_tobaro";
    return "";
}

// objeto del area junto al que se pone el punto
string ENC_ancla( object area );
string ENC_ancla( object area ) {
    string s = GetResRef( area );
    if( s == "benzormine001" ) return "Manus";
    if( s == "area008" ) return "caidacarreta";
    if( s == "area015" ) return "WP_CaminodelSurN1aMuelles";
    if( s == "area137" ) return "Comerciantebenwea";
    if( s == "area136" ) return "Comerciantebenarm";
    if( s == "area138" ) return "Sastre1";
    if( s == "benzorherbolario" ) return "Comercianteherbben";
    if( s == "bronewdok" ) return "CapitandelDuendedelMarBRO";
    if( s == "sholociacome001" ) return "SholoSastre";
    if( s == "tromelciacomeste" ) return "TrommelSastre";
    if( s == "area135" ) return "Comerciantebenmag";
    if( s == "bromage" ) return "Comerciantebromag";
    if( s == "tobaromage001" ) return "ComercianteTobaromag";
    if( s == "benzormercad" ) return "Comerciantebencue";
    if( s == "bromerca" ) return "Comerciantebbrocue";
    if( s == "tobdistnorthgate" ) return "Comerciantetobacue";
    return "TABLON_TOBARO";
}

string ENC_nombreNpc( object area );
string ENC_nombreNpc( object area ) {
    string s = GetResRef( area );
    if( s == "area008" ) return "Pastor de Boilín";
    if( s == "area015" ) return "Pastora de las granjas del sur";
    if( s == "area137" ) return "Aprendiz del forjador";
    if( s == "area136" ) return "Aprendiz del armero";
    if( s == "area138" ) return "Ayudante del sastre";
    if( s == "benzorherbolario" ) return "Ayudante del herbolario";
    if( s == "bronewdok" ) return "Contramaestre del Duende del Mar";
    if( s == "tobdisttemple" ) return "Factor de Tobaro";
    if( s == "area135" || s == "bromage" || s == "tobaromage001" ) return "Aprendiz del mago";
    if( s == "benzormercad" || s == "bromerca" || s == "tobdistnorthgate" ) return "Aprendiz del peletero";
    return "Factor de la Compañía";
}

// Altura real: se crea una sonda (una criatura) y se usa donde la deja el motor, para no dejar placeables en el aire.
location ENC_apoyado( location l );
location ENC_apoyado( location l ) {
    object s = CreateObject( OBJECT_TYPE_CREATURE, QST_SONDA, l, FALSE, "QST_sonda" );
    if( !GetIsObjectValid( s ) )
        return l;
    location r = GetLocation( s );
    DestroyObject( s );
    return r;
}

// Crea (si falta) el NPC o el cajon del punto de esta area
void ENC_crearPunto( object area );
void ENC_crearPunto( object area ) {
    string sPunto = ENC_puntoArea( area );
    if( sPunto == "" || GetIsObjectValid( GetLocalObject( area, "ENCobj" ) ) )
        return;
    string sAncla = ENC_ancla( area );
    object a = GetFirstObjectInArea( area );
    while( GetIsObjectValid( a ) && GetTag( a ) != sAncla )
        a = GetNextObjectInArea( area );
    if( !GetIsObjectValid( a ) ) {
        WriteTimestampedLogEntry( "ENC: no encuentro " + sAncla + " en " + GetName( area ) );
        return;
    }
    location l = ENC_apoyado( QST_ubicCerca( GetLocation( a ), 2.0, 90.0 ) );
    object o;
    if( sPunto == "mina" ) {
        o = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_box1", l );
        SetName( o, "Cajón de mineral" );
        SetUseableFlag( o, TRUE );
        SetEventScript( o, EVENT_SCRIPT_PLACEABLE_ON_USED, "qst_enc_npc" );
    }
    else {
        o = CreateObject( OBJECT_TYPE_CREATURE, "vendedor", l );
        SetName( o, ENC_nombreNpc( area ) );
        int nEv;
        for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
            SetEventScript( o, nEv, "" );
        SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_enc_npc" );
        if( sPunto == "granja" )
            CreateObject( OBJECT_TYPE_PLACEABLE, "plc_sacks", ENC_apoyado( QST_ubicCerca( l, 1.2, 0.0 ) ) );
    }
    SetPlotFlag( o, TRUE );
    SetLocalString( o, "ENCpunto", sPunto );
    SetLocalObject( area, "ENCobj", o );
}

/////////////////////////////// spawn apagado ///////////////////////////////

// TRUE si el PJ tiene un encargo abierto que se retira en este punto
int ENC_retiraAqui( object pc, string sPunto );
int ENC_retiraAqui( object pc, string sPunto ) {
    int i;
    for( i = 1; i <= ENC_TOTAL; i++ )
        if( ENC_origen( i ) == sPunto && ENC_abierto( i ) && ENC_acepto( pc, i ) && ENC_disponibles( i ) > 0 )
            return TRUE;
    return FALSE;
}

// Entrada de un PJ (qst_nino_enter), antes del spawn: en el punto de retiro de un encargo aceptado no salen enemigos
void ENC_onEnter( object area, object pc );
void ENC_onEnter( object area, object pc ) {
    string sPunto = ENC_puntoArea( area );
    if( sPunto == "" || !GetIsPC( pc ) || GetIsDM( pc ) || !ENC_ve( pc ) || !ENC_retiraAqui( pc, sPunto ) )
        return;
    ENC_crearPunto( area );
    if( !GetLocalInt( area, "ENCapagada" ) && !GetLocalInt( area, "NINapagada" ) && GetLocalInt( area, RS_estado_VN ) == RS_Estado_PASIVO ) {
        SetLocalInt( area, "ENCapagada", TRUE );
        SetLocalInt( area, "ENCcrOrig", GetLocalInt( area, RS_crArea_PN ) );
        SetLocalInt( area, RS_crArea_PN, 0 );
    }
}

void ENC_restaurarAreas();
void ENC_restaurarAreas() {
    int j;
    object area = GetFirstArea();
    while( GetIsObjectValid( area ) ) {
        if( GetLocalInt( area, "ENCapagada" ) ) {
            object pc = GetFirstPC();
            while( GetIsObjectValid( pc ) && GetArea( pc ) != area )
                pc = GetNextPC();
            if( !GetIsObjectValid( pc ) ) {
                DeleteLocalInt( area, "ENCapagada" );
                SetLocalInt( area, RS_crArea_PN, GetLocalInt( area, "ENCcrOrig" ) );
            }
        }
        area = GetNextArea();
    }
}

/////////////////////////////// reloj del modulo ///////////////////////////////

void ENC_reloj();
void ENC_reloj() {
    int nAhora = QST_ahora();
    sqlquery q = ENC_sql( "DELETE FROM enc_bulto WHERE visto < @v;" );
    SqlBindInt( q, "@v", nAhora - ENC_VENCE );
    SqlStep( q );
    int j;
    for( j = ENC_PARTES; j <= ENC_TOTAL; j++ )
        if( ENC_abierto( j ) && ENC_vencido( j ) )
            ENC_cerrar( j );
    if( ENC_activado() ) {
        int i;
        for( i = 1; i <= ENC_TOTAL; i++ ) {
            if( ENC_abierto( i ) )
                continue;
            int nLibre = ENC_campo( i, "libre" );
            if( nAhora < nLibre )
                continue;
            if( nAhora >= nLibre + ENC_FUERZA )
                ENC_abrir( i );
            else if( nAhora >= ENC_campo( i, "tirada" ) ) {
                ENC_poner( i, "tirada", nAhora + 3600 );
                if( Random( 100 ) < ENC_PROB )
                    ENC_abrir( i );
            }
        }
    }
    ENC_restaurarAreas();
    DelayCommand( 60.0, ENC_reloj() );
}

// Prende o apaga el interruptor (comando /mercaderes). Devuelve el estado nuevo.
int ENC_interruptor();
int ENC_interruptor() {
    int bNuevo = !ENC_activado();
    sqlquery q = ENC_sql( "INSERT OR REPLACE INTO enc_switch(id, activo) VALUES(1, @a);" );
    SqlBindInt( q, "@a", bNuevo );
    SqlStep( q );
    if( bNuevo ) { // recien prendido: cada encargo cerrado queda libre desde ahora
        int i;
        for( i = 1; i <= ENC_TOTAL; i++ )
            if( !ENC_abierto( i ) ) {
                ENC_poner( i, "libre", QST_ahora() );
                ENC_poner( i, "tirada", QST_ahora() + 3600 );
            }
    }
    return bNuevo;
}

// Las areas al aire libre y naturales a 2 mapas o menos de la ciudad de Benzor: ahi crecen las hierbas
void ENC_marcarHierbas( object area, int nResta );
void ENC_marcarHierbas( object area, int nResta ) {
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        object t = GetTransitionTarget( o );
        if( GetIsObjectValid( t ) ) {
            object b = GetArea( t );
            if( GetIsObjectValid( b ) && b != area && !GetIsAreaInterior( b ) ) {
                if( GetIsAreaNatural( b ) )
                    SetLocalInt( b, "ENChierbas", TRUE );
                if( nResta > 1 )
                    DelayCommand( 0.1, ENC_marcarHierbas( b, nResta - 1 ) );
            }
        }
        o = GetNextObjectInArea( area );
    }
}

void ENC_cargar();
void ENC_cargar() {
    ENC_tablas();
    int i;
    for( i = 1; i <= ENC_TOTAL; i++ ) {
        sqlquery q = ENC_sql( "INSERT OR IGNORE INTO enc_estado(id, abierto, ciclo, entregado, libre, tirada) VALUES(@i, 0, 0, 0, 0, 0);" );
        SqlBindInt( q, "@i", i );
        SqlStep( q );
    }
    object area = GetFirstArea();
    while( GetIsObjectValid( area ) ) {
        string s = GetResRef( area );
        if( s == "bencityne1" || s == "bencityno1" || s == "bencityse1" || s == "benzormercad" )
            DelayCommand( 1.0, ENC_marcarHierbas( area, 2 ) );
        area = GetNextArea();
    }
    DelayCommand( 60.0, ENC_reloj() );
}

/////////////////////////////// hierbas ///////////////////////////////

void ENC_brotar( object area );
void ENC_brotar( object area ) {
    if( GetLocalInt( area, "ENChierbaHora" ) > QST_ahora() )
        return;
    SetLocalInt( area, "ENChierbaHora", QST_ahora() + 600 );
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetTag( o ) == "ENCplanta" )
            DestroyObject( o );
        o = GetNextObjectInArea( area );
    }
    int n = ENC_disponibles( ENC_HIERBAS );
    if( n > 4 )
        n = 4;
    int i;
    for( i = 0; i < n; i++ ) {
        object s = QST_sondaAzar( area ); // la sonda confirma un punto caminable y su altura
        if( !GetIsObjectValid( s ) )
            continue;
        location l = GetLocation( s );
        DestroyObject( s );
        object p = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_shrub", l, FALSE, "ENCplanta" );
        SetName( p, "Hierbas medicinales" );
        SetPlotFlag( p, TRUE );
        SetUseableFlag( p, TRUE );
        SetEventScript( p, EVENT_SCRIPT_PLACEABLE_ON_USED, "qst_enc_npc" );
        SetLocalString( p, "ENCpunto", "plantas" );
    }
}

/////////////////////////////// retirar y entregar ///////////////////////////////

int ENC_dar( object pc, int i );
int ENC_dar( object pc, int i ) {
    object it = CreateItemOnObject( ENC_item( i ), pc, 1, ENC_TAG );
    if( !GetIsObjectValid( it ) )
        return FALSE;
    if( i != ENC_HIERBAS )
        AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyWeightIncrease( IP_CONST_WEIGHTINCREASE_100_LBS ), it );
    SetPlotFlag( it, TRUE );
    string sSerial = IntToString( QST_ahora() ) + "_" + IntToString( Random( 1000000 ) );
    SetLocalString( it, "ENCserial", sSerial );
    SetLocalInt( it, "ENCid", i );
    sqlquery q = ENC_sql( "INSERT OR REPLACE INTO enc_bulto(serial, id, ciclo, clave, visto) VALUES(@s, @i, @n, @c, @v);" );
    SqlBindString( q, "@s", sSerial );
    SqlBindInt( q, "@i", i );
    SqlBindInt( q, "@n", ENC_campo( i, "ciclo" ) );
    SqlBindString( q, "@c", ENC_clave( pc ) );
    SqlBindInt( q, "@v", QST_ahora() );
    SqlStep( q );
    return TRUE;
}

// el bulto sigue valiendo (no vencio ni cambio el pedido)
int ENC_bultoVale( object it );
int ENC_bultoVale( object it ) {
    int i = GetLocalInt( it, "ENCid" );
    if( i >= ENC_PARTES )
        return ENC_abierto( i ) && !ENC_vencido( i ) && GetLocalInt( it, "ENCciclo" ) == ENC_campo( i, "ciclo" );
    sqlquery q = ENC_sql( "SELECT ciclo FROM enc_bulto WHERE serial = @s AND visto >= @v;" );
    SqlBindString( q, "@s", GetLocalString( it, "ENCserial" ) );
    SqlBindInt( q, "@v", QST_ahora() - ENC_VENCE );
    return SqlStep( q ) && SqlGetInt( q, 0 ) == ENC_campo( i, "ciclo" ) && ENC_abierto( i );
}

int ENC_esCarga( object it );
int ENC_esCarga( object it ) {
    return ( GetTag( it ) == ENC_TAG || GetTag( it ) == ENC_TAGP ) && GetLocalInt( it, "ENCid" );
}

// lo que vale una parte: el CR propio de la criatura de la que salio
int ENC_crDe( object cri );
int ENC_crDe( object cri ) {
    int n = FloatToInt( GetChallengeRating( cri ) + 0.5 );
    return n < 1 ? 1 : n;
}

// nombre de la pieza segun el tipo de criatura
string ENC_nombrePieza( object cri, int bPiel );
string ENC_nombrePieza( object cri, int bPiel ) {
    if( bPiel )
        return "Piel de ";
    switch( GetRacialType( cri ) ) {
        case RACIAL_TYPE_VERMIN: return "Vísceras de ";
        case RACIAL_TYPE_DRAGON: return "Sangre de ";
        case RACIAL_TYPE_ELEMENTAL: return "Núcleo de ";
        case RACIAL_TYPE_OUTSIDER: return "Esencia de ";
        case RACIAL_TYPE_ABERRATION: return "Ojo de ";
        case RACIAL_TYPE_FEY: return "Polvo de ";
        case RACIAL_TYPE_OOZE: return "Mucosidad de ";
    }
    return "Corazón de ";
}

// La parte de una criatura muerta cae en la mochila de un PJ que acepto el pedido (qst_enc_muerte)
void ENC_soltarParte( object pc, object cri );
void ENC_soltarParte( object pc, object cri ) {
    string sNombre = GetName( cri, TRUE );
    int i;
    for( i = ENC_PARTES; i <= ENC_TOTAL; i++ ) {
        if( !ENC_abierto( i ) || !ENC_acepto( pc, i ) || ENC_vencido( i ) || FindSubString( ";" + ENC_pedidas( i ), ";" + sNombre + ";" ) < 0 )
            continue;
        int n = ENC_campo( i, "entregado" );
        object it = GetFirstItemInInventory( pc );
        while( GetIsObjectValid( it ) ) {
            if( ENC_esCarga( it ) && GetLocalInt( it, "ENCid" ) == i && ENC_bultoVale( it ) )
                n += GetLocalInt( it, "ENCcr" );
            it = GetNextItemInInventory( pc );
        }
        if( n >= ENC_cantidad( i ) )
            continue; // ya junto todo lo que faltaba: deja de caer
        object nuevo = CreateItemOnObject( ENC_item( i ), pc, 1, ENC_TAGP );
        if( !GetIsObjectValid( nuevo ) || GetItemPossessor( nuevo ) != pc ) {
            if( GetIsObjectValid( nuevo ) )
                DestroyObject( nuevo );
            SendMessageToPC( pc, "No tienes sitio en la mochila para la parte." );
            return;
        }
        string sParte = ENC_nombrePieza( cri, i >= ENC_PARTES + 3 );
        int nCr = ENC_crDe( cri );
        SetName( nuevo, sParte + ENC_limpio( sNombre ) + " (CR " + IntToString( nCr ) + ")" );
        SetLocalInt( nuevo, "ENCcr", nCr );
        SetPlotFlag( nuevo, TRUE );
        SetLocalInt( nuevo, "ENCid", i );
        SetLocalInt( nuevo, "ENCciclo", ENC_campo( i, "ciclo" ) );
        SendMessageToPC( pc, "Recoges: " + sParte + ENC_limpio( sNombre ) + " (" + IntToString( n + nCr ) + "/" + IntToString( ENC_cantidad( i ) ) + " de CR)." );
        return;
    }
}

// Entrega todo lo que el PJ lleve para este punto. Devuelve cuantos entrego.
int ENC_entregar( object pc, object npc, string sPunto );
int ENC_entregar( object pc, object npc, string sPunto ) {
    int nEnt = 0, nOro = 0, nFama = 0;
    object it = GetFirstItemInInventory( pc );
    while( GetIsObjectValid( it ) ) {
        int i = GetLocalInt( it, "ENCid" );
        if( ENC_esCarga( it ) && ENC_destino( i ) == sPunto && ENC_bultoVale( it ) && ENC_campo( i, "entregado" ) < ENC_cantidad( i ) ) {
            sqlquery q = ENC_sql( "DELETE FROM enc_bulto WHERE serial = @s;" );
            SqlBindString( q, "@s", GetLocalString( it, "ENCserial" ) );
            SqlStep( q );
            SetPlotFlag( it, FALSE );
            DeleteLocalInt( it, "ENCid" );
            DestroyObject( it );
            int nAntes = ENC_campo( i, "entregado" );
            int nVale = i >= ENC_PARTES ? GetLocalInt( it, "ENCcr" ) : 1; // las partes cuentan por su CR
            if( nVale > ENC_cantidad( i ) - nAntes )
                nVale = ENC_cantidad( i ) - nAntes;
            int nHecho = nAntes + nVale;
            ENC_poner( i, "entregado", nHecho );
            nEnt++;
            nOro += ENC_pago( i ) * nHecho / ENC_cantidad( i ) - ENC_pago( i ) * nAntes / ENC_cantidad( i ); // el total siempre da ENC_pago
            nFama += nVale * ( i >= ENC_PARTES ? ENC_FAMA_PARTE : i == ENC_HIERBAS ? ENC_FAMA_PLANTA : ENC_FAMA_BULTO );
            if( nHecho >= ENC_cantidad( i ) ) {
                ENC_cerrar( i );
                SendMessageToPC( pc, "Has completado el pedido: " + ENC_titulo( i ) + "." );
            }
        }
        it = GetNextItemInInventory( pc );
    }
    if( !nEnt )
        return 0;
    GiveGoldToCreature( pc, nOro );
    CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
    if( QST_nivelFama( QST_getFama( pc ) ) < ENC_FAMA_TOPE )
        QST_famaEntrega( pc, npc, nFama );
    return nEnt;
}

// Hablar con el NPC del punto o usar el cajon o la planta (qst_enc_npc)
void ENC_usar( object pc, object o );
void ENC_usar( object pc, object o ) {
    string sPunto = GetLocalString( o, "ENCpunto" );
    if( !GetIsPC( pc ) || GetIsDM( pc ) || sPunto == "" )
        return;
    int bNpc = GetObjectType( o ) == OBJECT_TYPE_CREATURE;
    int nEnt = ENC_entregar( pc, o, sPunto );
    if( nEnt ) {
        AssignCommand( o, SpeakString( "Perfecto, justo lo que hacía falta. Aquí tienes tu paga." ) );
        return;
    }
    int i;
    for( i = 1; ENC_ve( pc ) && i <= ENC_TOTAL; i++ ) {
        if( ENC_origen( i ) != sPunto || !ENC_abierto( i ) || !ENC_acepto( pc, i ) )
            continue;
        if( ENC_disponibles( i ) <= 0 )
            continue;
        if( !ENC_dar( pc, i ) ) {
            SendMessageToPC( pc, "No puedes cargar nada más: haz sitio en el inventario." );
            return;
        }
        SendMessageToPC( pc, "Recoges carga para: " + ENC_titulo( i ) + ". Quedan " + IntToString( ENC_disponibles( i ) ) + " por retirar." );
        if( sPunto == "plantas" )
            DestroyObject( o );
        return;
    }
    if( bNpc )
        AssignCommand( o, SpeakString( "Ahora mismo no tengo nada para ti." ) );
    else
        SendMessageToPC( pc, "Aquí no hay nada para ti." );
}

// Desde QST_heartbeatPJ (cada 6 s)
void ENC_pulsoPj( object pc );
void ENC_pulsoPj( object pc ) {
    if( GetIsDM( pc ) )
        return;
    object area = GetArea( pc );
    int nTick = GetLocalInt( pc, "ENCtick" ) + 1;
    if( nTick >= 3 ) nTick = 0;
    SetLocalInt( pc, "ENCtick", nTick );
    if( nTick || !GetIsObjectValid( area ) )
        return;
    string sPunto = ENC_puntoArea( area );
    int bEntrega = FALSE;
    int bPodrido = FALSE;
    object it = GetFirstItemInInventory( pc );
    while( GetIsObjectValid( it ) ) {
        int i = GetLocalInt( it, "ENCid" );
        if( ENC_esCarga( it ) ) {
            if( !ENC_bultoVale( it ) ) {
                if( i >= ENC_PARTES )
                    bPodrido = TRUE;
                else
                    SendMessageToPC( pc, "La carga de \"" + ENC_titulo( i ) + "\" ya no es tuya: ha vuelto al punto de retiro." );
                SetPlotFlag( it, FALSE );
                DeleteLocalInt( it, "ENCid" );
                DestroyObject( it );
            }
            else {
                sqlquery q = ENC_sql( "UPDATE enc_bulto SET visto = @v, clave = @c WHERE serial = @s;" );
                SqlBindInt( q, "@v", QST_ahora() );
                SqlBindString( q, "@c", ENC_clave( pc ) );
                SqlBindString( q, "@s", GetLocalString( it, "ENCserial" ) );
                SqlStep( q );
                if( ENC_destino( i ) == sPunto )
                    bEntrega = TRUE;
            }
        }
        it = GetNextItemInInventory( pc );
    }
    if( bPodrido )
        SendMessageToPC( pc, "Las partes que juntaste empiezan a deshacerse y se pudren." );
    if( !ENC_ve( pc ) )
        return;
    if( bEntrega || ( sPunto != "" && ENC_retiraAqui( pc, sPunto ) ) )
        ENC_crearPunto( area );
    if( GetLocalInt( area, "ENChierbas" ) && ENC_abierto( ENC_HIERBAS ) && ENC_acepto( pc, ENC_HIERBAS ) )
        ENC_brotar( area );
}

// TRUE si lleva carga de encargo y va sobrecargado (no puede teletransportarse)
int ENC_sobrecargado( object pc );
int ENC_sobrecargado( object pc ) {
    if( GetWeight( pc ) <= StringToInt( Get2DAString( "encumbrance", "Normal", GetAbilityScore( pc, ABILITY_STRENGTH ) ) ) )
        return FALSE;
    object it = GetFirstItemInInventory( pc );
    while( GetIsObjectValid( it ) ) {
        if( GetTag( it ) == ENC_TAG )
            return TRUE;
        it = GetNextItemInInventory( pc );
    }
    return FALSE;
}

/////////////////////////////// ventana del detalle ///////////////////////////////

void ENC_abrirDetalle( object pc, int i );
void ENC_abrirDetalle( object pc, int i ) {
    int nTok = NuiFindWindow( pc, "enc_detalle" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    json jTxt = NuiHeight( NuiWidth( NuiText( JsonString( ENC_detalle( i ) ), FALSE, NUI_SCROLLBARS_AUTO ), 460.0 ), 230.0 );
    json jBtns = JsonArrayInsert( JsonArray(), NuiSpacer() );
    int bYa = ENC_acepto( pc, i );
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( bYa ? "Dejar encargo" : "Aceptar" ) ),
        bYa ? "enc_dejar" : "enc_aceptar" ), 140.0 ), 34.0 ) );
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Cancelar" ) ), "enc_cerrar" ), 120.0 ), 34.0 ) );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jTxt ), NuiRow( jBtns ) ) );
    NuiCreate( pc, NuiWindow( jRaiz, JsonString( "Encargo" ), NuiRect( -1.0, -1.0, 500.0, 340.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "enc_detalle" );
    SetLocalInt( pc, "ENCver", i );
}

void ENC_onNui();
void ENC_onNui() {
    object pc = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( pc, nTok ) != "enc_detalle" || NuiGetEventType() != "click" )
        return;
    string s = NuiGetEventElement();
    int i = GetLocalInt( pc, "ENCver" );
    if( ( s == "enc_aceptar" || s == "enc_dejar" ) && ENC_abierto( i ) && ENC_ve( pc ) )
        ENC_aceptar( pc, i, s == "enc_aceptar" );
    NuiDestroy( pc, nTok );
}
