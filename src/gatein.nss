/////////////////////////
// Script by Zero modificado por Inquisidor
//
// Evento OnEnter del area Inicio
////////////////////////
#include "entradas"
#include "Experience_inc"
#include "druida_inc"
#include "rdo_nomileg_inc"
#include "reglasdelacasa"


void main() {
    object oPC = GetEnteringObject();
    if( GetIsPC( oPC ) && !GetIsDM( oPC ) && RDO_nombreIlegal( GetName( oPC ) ) )
        return; // (12/2026) primero elige nombre (ver rdo_nomileg_inc)
    if( GetIsPC( oPC ) && !GetIsDM( oPC ) && GetLocalInt( oPC, Experience_XP_AJENA_VN ) ) {
        DelayCommand( 2.0, Experience_alBanish( oPC ) ); // (12/2026) ver mod_onenter
        return;
    }
    Druida_ajustarAnimales( oPC ); // (12/2026) un druida nuevo no debe ser hostil a los animales (ver druida_inc)
    // (12/2026) segunda pasada de la de mod_onenter, ya con el jugador dentro del área; si no quedan rangos no hace nada
    if( GetIsPC( oPC ) && !GetIsDM( oPC ) )
        DelayCommand( 2.0, RdlC_recuperarSkillsDeshabilitadas( oPC ) );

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
