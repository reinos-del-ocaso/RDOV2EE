// (12/2026) Ultima ubicacion de cada personaje, a prueba de reinicios y caidas.
// Antes se escribia en la base solo al salir el jugador: si el servidor se reiniciaba sin ejecutar esa salida, o si en ese momento
// no habia un lugar valido (pantalla de carga), se perdia y el personaje quedaba en el inicio.
// Ahora se guarda cada 30 segundos si el PJ se movio, y en cada pulso (6 s) durante el ultimo minuto antes de un reinicio.
// Un lugar no valido nunca pisa al anterior. Clave: CD key + nombre. El area se guarda con resref y tag.

const string RDO_LUGAR_DB = "rdo_lugar";
const string RDO_LUGAR_VN = "locacionPC"; // variable del PJ que ya usaban mod_onleave, fugue y muerte_inc
const string RDO_LUGAR_INF = "RDOlugInf"; // (12/2026) donde está en el infierno: no se guarda, solo sirve para dejar la copia si se desconecta

string RDO_lugarClave( object pc );
string RDO_lugarClave( object pc ) {
    return GetPCPublicCDKey( pc ) + "|" + GetName( pc, TRUE );
}

void RDO_lugarTabla();
void RDO_lugarTabla() {
    if( GetLocalInt( GetModule(), "RDOlugTabla" ) )
        return;
    SetLocalInt( GetModule(), "RDOlugTabla", TRUE );
    SqlStep( SqlPrepareQueryCampaign( RDO_LUGAR_DB,
        "CREATE TABLE IF NOT EXISTS lugar(clave TEXT PRIMARY KEY, ref TEXT, tag TEXT, x REAL, y REAL, z REAL, mira REAL);" ) );
}

// Identifica este arranque del servidor: las variables del PJ viajan en su archivo y despues de un reinicio
// la ubicacion que traen puede apuntar a otra area.
int RDO_lugarArranque();
int RDO_lugarArranque() {
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOlugArranque" );
    if( n == 0 ) {
        sqlquery q = SqlPrepareQueryObject( oMod, "SELECT CAST(strftime('%s','now') AS INTEGER);" );
        n = SqlStep( q ) ? SqlGetInt( q, 0 ) : 1 + Random( 32000 );
        SetLocalInt( oMod, "RDOlugArranque", n );
    }
    return n;
}

int RDO_lugarValido( location lugar );
int RDO_lugarValido( location lugar ) {
    object area = GetAreaFromLocation( lugar );
    if( !GetIsObjectValid( area ) )
        return FALSE;
    string sTag = GetTag( area );
    // (12/2026) el infierno del ritual de los sectarios tampoco se guarda: al reconectar vuelve afuera
    return sTag != "" && sTag != "inicio" && sTag != "rdo_infierno" && GetStringLeft( sTag, 9 ) != "AreaCarpa";
}

// Al entrar al modulo: descarta la ubicacion que quedo en el personaje de un arranque anterior.
void RDO_lugarEntrar( object pc );
void RDO_lugarEntrar( object pc ) {
    if( GetLocalInt( pc, "RDOlugArr" ) != RDO_lugarArranque() )
        DeleteLocalLocation( pc, RDO_LUGAR_VN );
    SetLocalInt( pc, "RDOlugArr", RDO_lugarArranque() );
    DeleteLocalLocation( pc, RDO_LUGAR_INF );
}

void RDO_lugarGuardar( object pc, location lugar );
void RDO_lugarGuardar( object pc, location lugar ) {
    if( !RDO_lugarValido( lugar ) )
        return;
    RDO_lugarTabla();
    object area = GetAreaFromLocation( lugar );
    vector v = GetPositionFromLocation( lugar );
    sqlquery q = SqlPrepareQueryCampaign( RDO_LUGAR_DB,
        "INSERT OR REPLACE INTO lugar(clave, ref, tag, x, y, z, mira) VALUES(@k, @r, @t, @x, @y, @z, @m);" );
    SqlBindString( q, "@k", RDO_lugarClave( pc ) );
    SqlBindString( q, "@r", GetResRef( area ) );
    SqlBindString( q, "@t", GetTag( area ) );
    SqlBindFloat( q, "@x", v.x );
    SqlBindFloat( q, "@y", v.y );
    SqlBindFloat( q, "@z", v.z );
    SqlBindFloat( q, "@m", GetFacingFromLocation( lugar ) );
    SqlStep( q );
}

void RDO_lugarBorrar( object pc );
void RDO_lugarBorrar( object pc ) {
    RDO_lugarTabla();
    sqlquery q = SqlPrepareQueryCampaign( RDO_LUGAR_DB, "DELETE FROM lugar WHERE clave = @k;" );
    SqlBindString( q, "@k", RDO_lugarClave( pc ) );
    SqlStep( q );
}

// El area con ese tag (y resref, si se conoce). No alcanza con GetObjectByTag: hay criaturas y puertas con el mismo tag que
// un area (p. ej. las tiendas El Pony del Sur) y areas con el tag repetido.
object RDO_lugarArea( string sTag, string sRef = "" );
object RDO_lugarArea( string sTag, string sRef = "" ) {
    object oTag = OBJECT_INVALID;
    object a = GetFirstArea();
    while( GetIsObjectValid( a ) ) {
        if( GetTag( a ) == sTag ) {
            if( sRef == "" || GetResRef( a ) == sRef )
                return a;
            if( !GetIsObjectValid( oTag ) )
                oTag = a;
        }
        a = GetNextArea();
    }
    return oTag;
}

// Pulso del PJ (cada 6 s)
void RDO_lugarPulso( object pc );
void RDO_lugarPulso( object pc ) {
    location lugar = GetLocation( pc );
    if( !RDO_lugarValido( lugar ) ) {
        if( GetTag( GetAreaFromLocation( lugar ) ) == "rdo_infierno" )
            SetLocalLocation( pc, RDO_LUGAR_INF, lugar );
        return; // cargando un area, en el inicio o en una carpa: queda el ultimo lugar bueno
    }
    DeleteLocalLocation( pc, RDO_LUGAR_INF );
    SetLocalLocation( pc, RDO_LUGAR_VN, lugar );
    int nPulso = GetLocalInt( pc, "RDOlugPulso" ) + 1;
    if( nPulso < 5 && GetLocalInt( pc, "AR_MINUTO" ) != 1 ) { // AR_MINUTO: aviso_reinicio
        SetLocalInt( pc, "RDOlugPulso", nPulso );
        return;
    }
    DeleteLocalInt( pc, "RDOlugPulso" );
    location lGuardado = GetLocalLocation( pc, "RDOlugUltimo" );
    if( GetAreaFromLocation( lGuardado ) == GetArea( pc ) && GetDistanceBetweenLocations( lGuardado, lugar ) < 1.0
        && GetLocalInt( pc, "RDOlugUltArr" ) == RDO_lugarArranque() )
        return; // no se movio
    SetLocalLocation( pc, "RDOlugUltimo", lugar );
    SetLocalInt( pc, "RDOlugUltArr", RDO_lugarArranque() );
    RDO_lugarGuardar( pc, lugar );
}

// Donde debe aparecer el PJ. Si no hay nada en la tabla nueva usa lo que guardaba el sistema anterior.
location RDO_lugarLeer( object pc );
location RDO_lugarLeer( object pc ) {
    RDO_lugarTabla();
    sqlquery q = SqlPrepareQueryCampaign( RDO_LUGAR_DB, "SELECT ref, tag, x, y, z, mira FROM lugar WHERE clave = @k;" );
    SqlBindString( q, "@k", RDO_lugarClave( pc ) );
    if( SqlStep( q ) ) {
        object area = RDO_lugarArea( SqlGetString( q, 1 ), SqlGetString( q, 0 ) );
        if( GetIsObjectValid( area ) )
            return Location( area, Vector( SqlGetFloat( q, 2 ), SqlGetFloat( q, 3 ), SqlGetFloat( q, 4 ) ), SqlGetFloat( q, 5 ) );
        WriteTimestampedLogEntry( "LUGAR: no existe el area " + SqlGetString( q, 1 ) + " donde quedo " + GetName( pc ) );
    }
    string sID = GetStringLeft( GetName( pc ), 25 );
    string sTag = GetCampaignString( "Lugares", "area" + sID );
    location lNada;
    if( sTag == "" )
        return lNada;
    return Location( RDO_lugarArea( sTag ), GetCampaignVector( "Lugares", "vector" + sID ), GetCampaignFloat( "Lugares", "mirando" + sID ) );
}
