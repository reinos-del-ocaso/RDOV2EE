/////////////////////////
// Script by Zero
//
// Evento OnExit del area Inicio
////////////////////////

#include "entradas"
#include "druida_inc"

void main()
{
    object oPC = GetEnteringObject();
    object oSale = GetExitingObject();
    Druida_ajustarAnimales( GetIsObjectValid( oSale ) ? oSale : oPC ); // (12/2026) ver druida_inc

    // Agregado por Inquisidor BEGIN: Ver "gatein"
    Experience_onGateExit( oPC );
    // Agregado por Inquisidor END

//    DelayCommand(2.0, ajustarVida(oPC));
}
