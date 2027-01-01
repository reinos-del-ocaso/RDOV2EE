// (12/2026) Un PJ (o su seguidor) destrabó una puerta autotrabable: puede cerrarse, pero no se traba hasta 10 minutos después.
#include "rdo_ruta_inc"

const int PUERTA_SIN_TRABA = 600; // segundos

void PUERTA_trabar( object oPuerta ) {
    if( RUTA_ahora() < GetLocalInt( oPuerta, "RDOsinTrabaHasta" ) )
        return; // la destrabaron de nuevo: traba el aviso más reciente
    if( RUTA_marcada( GetArea( oPuerta ) ) ) { // misión o Apertura forzada en el área
        DelayCommand( 60.0, PUERTA_trabar( oPuerta ) );
        return;
    }
    RUTA_cerrar( oPuerta, TRUE );
}

void main() {
    object oPuerta = OBJECT_SELF, o = GetLastUnlocked();
    if( GetLockKeyRequired( oPuerta ) || !( GetIsPC( o ) || GetIsPC( GetMaster( o ) ) ) )
        return;
    // (12/2026) puerta sorteada (rdo_puertas): queda destrabada hasta el proximo sorteo
    if( GetLocalInt( oPuerta, "RDOpuertaEstado" ) > 0 ) {
        SetLocalInt( oPuerta, "RDOpuertaEstado", 2 );
        return;
    }
    SetLocalInt( oPuerta, "RDOsinTrabaHasta", RUTA_ahora() + PUERTA_SIN_TRABA );
    DelayCommand( IntToFloat( PUERTA_SIN_TRABA ) + 1.0, PUERTA_trabar( oPuerta ) );
}
