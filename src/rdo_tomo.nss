// (12/2026) Tomo de investigacion epica (OnUsed del colocable rdo_tomo_epico)
#include "inc_dynconv"
#include "inc_epicspells"

void main()
{
    object oPC = GetLastUsedBy();
    if (!GetIsPC(oPC))
        return;
    if (!GetIsEpicSpellcaster(oPC))
    {
        FloatingTextStringOnCreature("Las páginas no tienen sentido para vos: necesitás poder lanzar conjuros épicos.", oPC, FALSE);
        return;
    }
    SetLocalInt(oPC, "RDOTomo", TRUE);
    StartDynamicConversation("prc_switchesc", oPC, DYNCONV_EXIT_ALLOWED_SHOW_CHOICE, TRUE, FALSE, oPC);
}
