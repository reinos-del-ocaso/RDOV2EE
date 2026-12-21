// NWNX_ON_CLIENT_DISCONNECT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = el PJ que se desconecta. (12/2026)
// Si tenia un objeto en la forja de objetos magicos, se cierra su sesion y el objeto vuelve a su mochila antes de guardar el personaje.
#include "forja_inc"

void main() {
    object oPJ = OBJECT_SELF;
    object oForja = GetLocalObject( oPJ, "FORJAforja" );
    if( GetIsObjectValid( oForja ) && GetLocalObject( oForja, "FORJAdueno" ) == oPJ )
        FORJA_cancelarSesion( oForja, OBJECT_INVALID, OBJECT_INVALID, -1 );
}
