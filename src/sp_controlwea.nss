/*:://////////////////////////////////////////////
//:: Spell Name Control Weather
//:: Spell FileName PHS_S_ControlWea
//:://////////////////////////////////////////////
//:: In Game Spell desctiption
//:://////////////////////////////////////////////
    Transmutation
    Level: Air 7, Clr 7, Drd 7, Sor/Wiz 7
    Components: V, S
    Casting Time: 10 minutes; see text
    Range: The current area
    Area: The current area; see text
    Duration: 4d12 hours; see text
    Saving Throw: None
    Spell Resistance: No

    You change the weather in the local area. It takes 10 minutes to cast
    the spell and then the effects manifest. You can call forth various weather,
    including changing it to Snow, Rain, or making the weather clear.

    Apart from the few spells that rely upon cirtain weather conditions, this
    spell provides purely visual effects.

    A druid casting this spell doubles the duration.
//:://////////////////////////////////////////////
//:: Spell Effects Applied / Notes
//:://////////////////////////////////////////////
    Not sure about the "10 minutes later" stuff...that is around 5 hours
    at 2 minutes/hour! :-)

    Maybe change it - it is, of course, purely cosmetic!

    Subdials:
    Rain
    Snow
    Clear
//:://////////////////////////////////////////////
//:: Created By: Jasperre
//::////////////////////////////////////////////*/

#include "prc_inc_spells"
#include "rdo_clima_inc"

// (12/2026) El clima es uno solo para todo el modulo (ver rdo_clima_inc).
void main()
{
    // Spell hook check.
    PRCSetSchool(GetSpellSchool(PRCGetSpellId()));
    if (!X2PreSpellCastCode()) return;

    object oCaster = OBJECT_SELF;
    object oArea = GetArea(oCaster);
    if(!GetIsAreaAboveGround(oArea) || GetIsAreaInterior(oArea))
    {
        SendMessageToPC(oCaster, "Solo puedes usar este conjuro en áreas exteriores.");
        PRCSetSchool();
        return;
    }

    // Duration - 4d12 hours (el doble para druidas); el maximo lo pone CLI_conjuro
    float fDuration = PRCGetMetaMagicDuration(HoursToSeconds(d12(4)));
    if(GetLastSpellCastClass() == CLASS_TYPE_DRUID)
        fDuration *= 2;

    int nTipo = CLIMA_DESPEJADO;
    switch(GetSpellId())
    {
        case SPELL_CW_RAIN: nTipo = CLIMA_LLUVIA; break;
        case SPELL_CW_SNOW: nTipo = CLIMA_NIEVE;  break;
    }
    if(nTipo == CLI_tipo())
        SendMessageToPC(oCaster, "El clima ya está así: el conjuro solo cambia cuánto dura.");
    CLI_conjuro(nTipo, FloatToInt(fDuration / HoursToSeconds(1)));
    PRCSetSchool();
}
