/////////////////////////
// Script by Zero modificado por Inquisidor
//
// Evento OnEnter del area Inicio
////////////////////////
#include "entradas"
#include "Experience_inc"
#include "druida_inc"
#include "rdo_nomileg_inc"


void main() {
    object oPC = GetEnteringObject();
    if( GetIsPC( oPC ) && !GetIsDM( oPC ) && RDO_nombreIlegal( GetName( oPC ) ) )
        return; // (12/2026) primero elige nombre (ver rdo_nomileg_inc)
    Druida_ajustarAnimales( oPC ); // (12/2026) un druida nuevo no debe ser hostil a los animales (ver druida_inc)

    string nombrePCnosalta = GetLocalString(OBJECT_SELF, "nombrePCnosalta");  // El personaje cuyo nombre este en esta variable no salta a su posicion persistente
    if(
        !GetIsDM(oPC)
        && (
            GetStringLength( nombrePCnosalta ) == 0
            || FindSubString( GetName(oPC), nombrePCnosalta ) < 0
        )
    ) {
    // Agregado por Inquisidor BEGIN:
        if( Experience_pasaControlYAjuste( oPC ) )
    // Agregado por Inquisidor END
            DelayCommand( 1.0, Entradas_volver(oPC) );
    }
    if( GetXP( oPC ) == 0 )
        SendMessageToPC(oPC, "Bienvenido a Nordock!");
}
