#include "Cochero"

void main()
    /* le quita al cliente tanto oro como el presio del viaje y hace memorizar al cochero
    que el cliente ya pago por este viaje. Notar que solo lo memoriza si no lleva
    casco. */
{
    // (12/2026) con la carta del mensajero no hay viaje ni cobro (ver cochero_carta)
    if( GetIsObjectValid( GetItemPossessedBy( GetPCSpeaker(), "QSTcarta" ) ) )
        return;

    TakeGoldFromCreature(
        Cochero_getPresioViaje( OBJECT_SELF, GetPCSpeaker() ),
        GetPCSpeaker(),
        TRUE
    );

    Cochero_memorizarRostro( OBJECT_SELF, GetPCSpeaker() );
}
