// (12/2026) Tras descansar (mod_onrest, meditar): vuelve a poner los usos diarios que fija PRC (ForceRest deja el tope de
// feat.2da, mas alto) y anota el maximo real de cada dote para la recuperacion gradual. OBJECT_SELF = PJ.
#include "prc_inc_function"
#include "inc_bat_dotes"
void main() {
    object oPC = OBJECT_SELF;
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) )
        return;
    FeatSpecialUsePerDay( oPC );
    DelayCommand( 1.0, BatDotesFijarMaximos( oPC ) );
}
