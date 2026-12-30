// (12/2026) Cada 30 s anota en la base "rdo_servidor" cuántos jugadores (y DM) hay conectados. Lo lee el contenedor
// "actualizador" (terraform/servidor-nwn/compose.yml) para reiniciar el servidor una vez al día cuando está vacío.
// Lo llama mod_onheartbeat.
void main() {
    int nPulso = GetLocalInt( OBJECT_SELF, "RDOpresencia" );
    SetLocalInt( OBJECT_SELF, "RDOpresencia", ( nPulso + 1 ) % 5 );
    if( nPulso )
        return;

    int nHay = 0;
    object oPC = GetFirstPC();
    while( GetIsObjectValid( oPC ) ) {
        nHay++;
        oPC = GetNextPC();
    }
    sqlquery q = SqlPrepareQueryCampaign( "rdo_servidor",
        "CREATE TABLE IF NOT EXISTS jugadores(id INTEGER PRIMARY KEY, cantidad INTEGER, hora INTEGER)" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_servidor",
        "INSERT OR REPLACE INTO jugadores VALUES(1, @n, CAST(strftime('%s','now') AS INTEGER))" );
    SqlBindInt( q, "@n", nHay );
    SqlStep( q );
}
