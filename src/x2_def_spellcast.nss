//::///////////////////////////////////////////////
//:: Default On Spell Cast At
//:: x2_def_spellcast
//:://////////////////////////////////////////////
/*
    Version del modulo (12/2026 RDO). La del juego base ejecuta siempre nw_c2_defaultb
    (la IA de Jasperre), tambien para los mercenarios contratados, que usan la IA de
    henchman de Bioware (nw_ch_ac*). Asi un mercenario atacado o hechizado pasaba a la
    otra IA e ignoraba las ordenes del dialogo. Ahora va como los otros x2_def_* del modulo.
*/
//:://////////////////////////////////////////////
void main()
{
    // GZ 2003-10-16 (original): las criaturas plot ignoran el evento
    if (GetPlotFlag(OBJECT_SELF))
        return;

    if( GetLastSpellHarmful() ) {
        SetLocalObject( OBJECT_SELF, "GRDagresor", GetLastSpellCaster() ); // incidente si es un guardia
        ExecuteScript( "grd_agresion", OBJECT_SELF );
    }

    if (GetLocalInt(OBJECT_SELF, "merc"))
        ExecuteScript("nw_ch_acb", OBJECT_SELF);
    else
        ExecuteScript("nw_c2_defaultb", OBJECT_SELF);
}
