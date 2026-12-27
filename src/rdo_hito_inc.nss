// rdo_hito_inc - Hechos permanentes de un personaje (12/2026), para que los NPC los tengan en cuenta mas adelante.
// Se guardan en la base de campana "rdo_misiones", tabla rdo_hitos, por CD key publica + nombre. Un hito no se borra; si se repite
// sube "veces". Uso: RDO_hitoPoner( pc, RDO_HITO_DETUVO_ASESINATO ); if( RDO_hitoVeces( pc, RDO_HITO_DETUVO_ASESINATO ) > 0 ) ...

const string RDO_HITO_DB = "rdo_misiones";
const string RDO_HITO_DETUVO_ASESINATO = "detuvo_asesinato"; // salvo al mercenario de los bandidos y lo llevo a la ciudad (qst_ase_inc)

void RDO_hitoTabla();
void RDO_hitoTabla() {
    SqlStep( SqlPrepareQueryCampaign( RDO_HITO_DB, "CREATE TABLE IF NOT EXISTS rdo_hitos(clave TEXT NOT NULL, hito TEXT NOT NULL, " +
        "veces INTEGER NOT NULL DEFAULT 1, fecha INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(clave, hito));" ) );
}

void RDO_hitoPoner( object pc, string sHito );
void RDO_hitoPoner( object pc, string sHito ) {
    if( !GetIsPC( pc ) || GetIsDM( pc ) )
        return;
    RDO_hitoTabla();
    sqlquery q = SqlPrepareQueryCampaign( RDO_HITO_DB, "INSERT INTO rdo_hitos(clave, hito, veces, fecha) VALUES(@k, @h, 1, CAST(strftime('%s','now') AS INTEGER)) " +
        "ON CONFLICT(clave, hito) DO UPDATE SET veces = veces + 1, fecha = CAST(strftime('%s','now') AS INTEGER);" );
    SqlBindString( q, "@k", GetPCPublicCDKey( pc ) + "|" + GetName( pc ) );
    SqlBindString( q, "@h", sHito );
    SqlStep( q );
}

// Cuantas veces lo hizo (0 = nunca).
int RDO_hitoVeces( object pc, string sHito );
int RDO_hitoVeces( object pc, string sHito ) {
    RDO_hitoTabla();
    sqlquery q = SqlPrepareQueryCampaign( RDO_HITO_DB, "SELECT veces FROM rdo_hitos WHERE clave = @k AND hito = @h;" );
    SqlBindString( q, "@k", GetPCPublicCDKey( pc ) + "|" + GetName( pc ) );
    SqlBindString( q, "@h", sHito );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}
