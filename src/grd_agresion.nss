// (12/2026) Agredir o matar a un guardia anota un incidente en su ciudad (las ofensas de guardia_inc: suben la multa y la
// dificultad de las tiradas durante un mes). No da infamia: la infamia es por matar jugadores.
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
    string sCiudad = GRD_ciudad( GetArea( OBJECT_SELF ) );
    if( !bMato ) { // una sola vez por pelea, no por cada golpe
        int nAhora = GRD_ahora();
        if( GetLocalInt( pc, "GRDagr" + sCiudad ) > nAhora )
            return;
        SetLocalInt( pc, "GRDagr" + sCiudad, nAhora + FloatToInt( GRD_ENOJO_SEG ) );
    }
    GRD_anotar( pc, sCiudad, 0 );
    SendMessageToPC( pc, "La guardia de " + sCiudad + " anota un incidente (" + IntToString( GRD_contar( pc, sCiudad, 0 ) ) + " en el último mes)." );
}
