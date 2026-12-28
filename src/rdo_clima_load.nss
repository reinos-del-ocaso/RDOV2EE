// (12/2026) Arranque del clima del modulo (ver rdo_clima_inc). Lo llama mod_onmoduleload.
#include "rdo_clima_inc"

void main() {
    CLI_poner( CLIMA_DESPEJADO, 0 );
    DelayCommand( HoursToSeconds( 1 ), CLI_ciclo() );
}
