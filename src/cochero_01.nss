#include "Cochero"

const int customTokensBaseIndex = 3200;

int StartingConditional()
    /* Actualiza los custom tokens y condicionales del dialogo.
    Nunca se ve.*/
{
    // (12/2026) En una parada, destino y precio se vuelven a tomar de la ruta segun donde esta el cochero: se vio
    // uno en Colina Bria ofreciendo el viaje de otra parada. Queda en el log para encontrar la causa.
    if( Cochero_getEstado( OBJECT_SELF ) == Cochero_Estado_DESCANSANDO ) {
        struct Carreta_InfoSiguienteViaje viaje = Carreta_getInfoSiguienteViaje( Cochero_getCarreta( OBJECT_SELF ), GetArea( OBJECT_SELF ) );
        if( viaje.destinoWaypoint != OBJECT_INVALID &&
            ( viaje.presio != GetLocalInt( OBJECT_SELF, Cochero_presio_FIELD ) || viaje.destinoNombre != Cochero_getDestinoViaje( OBJECT_SELF ) ) ) {
            WriteTimestampedLogEntry( "COCHERO: en " + GetTag( GetArea( OBJECT_SELF ) ) + " ofrecia " + Cochero_getDestinoViaje( OBJECT_SELF ) +
                " por " + IntToString( GetLocalInt( OBJECT_SELF, Cochero_presio_FIELD ) ) + ", corresponde " + viaje.destinoNombre + " por " + IntToString( viaje.presio ) );
            SetLocalString( OBJECT_SELF, Cochero_destinoNombre_FIELD, viaje.destinoNombre );
            SetLocalInt( OBJECT_SELF, Cochero_presio_FIELD, viaje.presio );
        }
    }
    int dineroCliente = GetGold( GetPCSpeaker() );
    int presioViaje = Cochero_getPresioViaje( OBJECT_SELF, GetPCSpeaker() );

    SetCustomToken( 0 + customTokensBaseIndex, IntToString( presioViaje ) );
    SetCustomToken( 1 + customTokensBaseIndex, Cochero_getDestinoViaje( OBJECT_SELF ) );
    SetCustomToken( 2 + customTokensBaseIndex, IntToString( dineroCliente < presioViaje ? dineroCliente : presioViaje - 1 ) );
    return FALSE;
}
