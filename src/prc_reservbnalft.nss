//Spell script for reserve feat Borne Aloft
//prc_reservbnalft
//by ebonfowl
//Dedicated to Edgar, the real Ebonfowl

#include "prc_inc_skills"

void main()
{
    object oPC    = OBJECT_SELF;

    if (!GetLocalInt(oPC, "BorneAloftBonus"))
    {
        FloatingTextStringOnCreature("No tenés un conjuro disponible del nivel o tipo necesario.", oPC, FALSE);
        return;
    }

    // (12/2026) no con armadura pesada ni carga pesada
    int nMax = StringToInt(Get2DAString("encumbrance", "Heavy", GetAbilityScore(oPC, ABILITY_STRENGTH)));
    if (GetArmorType(GetItemInSlot(INVENTORY_SLOT_CHEST, oPC)) == ARMOR_TYPE_HEAVY
        || (nMax > 0 && GetWeight(oPC) > nMax))
    {
        FloatingTextStringOnCreature("Con armadura o carga pesada no podés elevarte.", oPC, FALSE);
        return;
    }
    if (!RDO_PuedeVolar(oPC))
        return;

    // Make the Jump skill real high temporarily
    effect eJump = EffectSkillIncrease(SKILL_JUMP, 99);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eJump, oPC, 1.0f);

    //Make the character temporarily able to fly for good measure
    SetLocalInt(oPC, "BorneAloft", TRUE);

    //Jump time
	PerformJump(oPC, PRCGetSpellTargetLocation(), FALSE);

    DelayCommand(1.0f, DeleteLocalInt(oPC, "BorneAloft"));
}