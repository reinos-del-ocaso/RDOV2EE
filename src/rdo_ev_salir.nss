// NWNX_ON_CLIENT_DISCONNECT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = el PJ que se desconecta. (12/2026)
// Si tenia un objeto en la forja de objetos magicos, se respalda en SQLite y se rompe el de la forja; vuelve a su mochila al reentrar (forja_entra).
#include "forja_inc"

void main() {
    object oPJ = OBJECT_SELF;
    object oForja = GetLocalObject( oPJ, "FORJAforja" );
    if( GetIsObjectValid( oForja ) )
        FORJA_salir( oPJ, oForja );
}
