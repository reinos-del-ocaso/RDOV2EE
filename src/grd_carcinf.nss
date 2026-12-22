// Carcel por infamia (lo llama guardia_inc con ExecuteScript; OBJECT_SELF = el jugador): condena de tantos minutos como su nivel de infamia
// (el doble si se resistio antes) y baja un nivel de infamia al salir. Ver Muerte_encarcelarPorInfamia.
#include "muerte_inc"
void main() {
    int nMin = INF_nivel( INF_get( OBJECT_SELF, GetLocalString( OBJECT_SELF, "RDOcarcel" ) ) );
    if( GetLocalInt( OBJECT_SELF, "INFdoble" ) ) {
        nMin *= 2;
        DeleteLocalInt( OBJECT_SELF, "INFdoble" );
    }
    Muerte_encarcelarPorInfamia( OBJECT_SELF, nMin );
}
