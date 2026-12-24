// (12/2026) Snowflake Wardance: condiciones para mantenerla.
#include "inc_utility"
#include "inc_item_props"

const string RDO_COPO_TAG = "RDO_COPO";

int RDO_CopoValido(object oPC);
int RDO_CopoActivo(object oPC);
void RDO_CopoQuitar(object oPC);

int RDO_CopoValido(object oPC)
{
    object oArma = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    int nTipo = GetBaseItemType(oArma);
    int bArma = nTipo == BASE_ITEM_LONGSWORD || nTipo == BASE_ITEM_BATTLEAXE || nTipo == BASE_ITEM_HANDAXE
        || nTipo == BASE_ITEM_KAMA || nTipo == BASE_ITEM_KUKRI || nTipo == BASE_ITEM_SCIMITAR
        || nTipo == BASE_ITEM_BASTARDSWORD || nTipo == BASE_ITEM_SICKLE || nTipo == BASE_ITEM_KATANA
        || nTipo == BASE_ITEM_WHIP || nTipo == BASE_ITEM_EAGLE_CLAW || nTipo == BASE_ITEM_DWARVENWARAXE;
    if (!bArma || GetIsObjectValid(GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC)))
        return FALSE;
    if (GetBaseAC(GetItemInSlot(INVENTORY_SLOT_CHEST, oPC)) >= 4) // armadura media o pesada
        return FALSE;
    int nMax = StringToInt(Get2DAString("encumbrance", "Normal", GetAbilityScore(oPC, ABILITY_STRENGTH)));
    return nMax <= 0 || GetWeight(oPC) <= nMax; // sin carga media ni pesada
}

int RDO_CopoActivo(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == RDO_COPO_TAG)
            return TRUE;
        e = GetNextEffect(oPC);
    }
    return FALSE;
}

void RDO_CopoQuitar(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == RDO_COPO_TAG)
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
}
