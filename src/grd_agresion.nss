// (12/2026) Atacar a un guardia anota UN incidente en su ciudad al empezar la pelea (las ofensas de guardia_inc: suben la
// multa y la dificultad de las tiradas durante un mes); los golpes siguientes no suman. Matarlo da ademas infamia en la
// ciudad de ese guardia (no en las otras).
// Lo llaman x2_def_attacked, x2_def_spellcast y x2_def_ondeath (OBJECT_SELF = la criatura; local GRDagresor).
#include "guardia_inc"

void main() {
    object pc = GetLocalObject( OBJECT_SELF, "GRDagresor" );
    int bMato = GetLocalInt( OBJECT_SELF, "GRDmato" );
    DeleteLocalObject( OBJECT_SELF, "GRDagresor" );
    DeleteLocalInt( OBJECT_SELF, "GRDmato" );
    if( !INF_esGuardia( OBJECT_SELF ) )
        return;
    while( GetIsObjectValid( GetMaster( pc ) ) )
        pc = GetMaster( pc );
    if( !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDMPossessed( pc ) )
        return;
    if( bMato )
        INF_sumarCiudad( pc, INF_ciudadDeGuardia( OBJECT_SELF ), INF_PVP_MIN + Random( INF_PVP_VAR + 1 ) );
    string sCiudad = GRD_ciudad( GetArea( OBJECT_SELF ) );
    int nAhora = GRD_ahora();
    int bEnPelea = GetLocalInt( pc, "GRDagr" + sCiudad ) > nAhora;
    SetLocalInt( pc, "GRDagr" + sCiudad, nAhora + FloatToInt( GRD_ENOJO_SEG ) ); // sigue en rojo mientras pelea
    if( bEnPelea )
        return;
    GRD_anotar( pc, sCiudad, 0 );
    SendMessageToPC( pc, "La guardia de " + sCiudad + " anota un incidente (" + IntToString( GRD_contar( pc, sCiudad, 0 ) ) + " en el último mes)." );
}
