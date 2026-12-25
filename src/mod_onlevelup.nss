///////////////////////
//
// EVENTO OnPlayerLevelUp
//
///////////////////////

#include "deity_eventonlvl"
#include "reglasdelacasa"
#include "dmfi_voice_inc"
#include "RdO_Clases_inc"

void main()
{
    object oPC = GetPCLevellingUp();

    ExecuteScript("prc_levelup", oPC);
    DelayCommand( 2.0, Competencias_onEnter( oPC ) ); // (12/2026) arma racial y competencias (PRC limpia la piel)
    DelayCommand( 2.0, ExecuteScript( "rdo_arcana", oPC ) ); // (12/2026) High Arcana
    DelayCommand( 4.0, ExecuteScript( "rdo_alas", oPC ) ); // (12/2026) alas -> Volar
    DelayCommand( 3.0, ExecuteScript( "rdo_esquiva", oPC ) ); // (12/2026)
    RdlC_quitarRadialEstilos( oPC ); // (12/2026) la clase puede haber vuelto a dar la dote
    RdlC_cambiarEsconderse( oPC ); // (12/2026) Esconderse a simple vista propio

    // Nota por dragoncin:
    // La idea de poner cada control dentro de un if se debe a que estos controles abren conversaciones con el PJ
    // Entonces, para evitar que se abra más de una, se ejecuta un control solo si el otro fue superado
    if (deity_eventOnLevelUp( oPC ))
    {
        if (RdlC_controlarReglasDeLaCasa( oPC ))
        {
            RdO_Classes_onLevelUp( oPC );
            Idiomas_aprenderNuevosIdiomas( oPC );
        }
    }
}
