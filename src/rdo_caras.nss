// (12/2026) Face-Changer (dote 24760): como el Kit de disfraz, con un bono a Disfrazarse igual a la mitad del nivel de
// lanzador + el nivel del mejor conjuro de glamour disponible (3 o mas). Alterna. El bono va como efecto, asi lo cuentan
// todas las tiradas de Disfrazarse (nombres, misiones y guardias).
#include "prc_inc_spells"
#include "rdo_nom_inc"

void main()
{
    object oPC = OBJECT_SELF;
    if (!GetIsPC(oPC) || GetIsDM(oPC)) return;
    if (!RDO_nomActivo())
    {
        SendMessageToPC(oPC, "No podés disfrazarte por ahora.");
        return;
    }
    if (GetLocalString(oPC, "RDOdisfTok") != "")
    {
        RDO_nomDisfrazQuitar(oPC);
        SendMessageToPC(oPC, "Volvés a mostrar tu cara. Los demás vuelven a reconocerte.");
        return;
    }
    int nGlamour = GetLocalInt(oPC, "FaceChangerBonus"); // lo mantiene prc_reservefeat
    if (nGlamour < 3)
    {
        SendMessageToPC(oPC, "Necesitás un conjuro de glamour de nivel 3 o más disponible.");
        return;
    }
    int nLanz = GetPrCAdjustedCasterLevelByType(TYPE_ARCANE, oPC);
    int nDivino = GetPrCAdjustedCasterLevelByType(TYPE_DIVINE, oPC);
    if (nDivino > nLanz) nLanz = nDivino;
    int nBono = nLanz / 2 + nGlamour;

    RDO_nomDisfrazActivar(oPC);
    effect eBono = TagEffect(SupernaturalEffect(EffectSkillIncrease(RDO_NOM_SKILL_DISFRAZ, nBono)), "RDOCaras");
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eBono, oPC);
    SendMessageToPC(oPC, "Cambiás de rostro (+" + IntToString(nBono) + " a Disfrazarse).");
}
