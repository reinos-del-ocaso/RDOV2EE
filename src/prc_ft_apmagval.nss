// (12/2026) Appraise Magic Value: identifica un objeto magico con Tasar, CD 10 + nivel del objeto (IPS).
// Un intento por objeto hasta ganar rangos de Tasar.
#include "prc_inc_spells"
#include "ips_basic_inc"

void main()
{
    object oPC = OBJECT_SELF;
    object oItem = PRCGetSpellTargetObject();
    if (GetObjectType(oItem) != OBJECT_TYPE_ITEM) return;

    if (GetIdentified(oItem))
    {
        SendMessageToPC(oPC, GetName(oItem) + " ya está identificado.");
        return;
    }
    string sVar = "RDOTasar_" + GetObjectUUID(oPC);
    int nRangos = GetSkillRank(SKILL_APPRAISE, oPC, TRUE);
    if (GetLocalInt(oItem, sVar) > nRangos)
    {
        SendMessageToPC(oPC, "Ya lo intentaste con este objeto. Necesitás más rangos de Tasar.");
        return;
    }
    int nDC = 10 + FloatToInt(IPS_Item_getLevel(oItem));
    if (GetIsSkillSuccessful(oPC, SKILL_APPRAISE, nDC))
    {
        SetIdentified(oItem, TRUE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_MAGICAL_VISION), oPC);
        SendMessageToPC(oPC, "Identificás las propiedades de " + GetName(oItem) + ".");
    }
    else
    {
        SetLocalInt(oItem, sVar, nRangos + 1);
        SendMessageToPC(oPC, "No conseguís descifrar el objeto.");
    }
}
