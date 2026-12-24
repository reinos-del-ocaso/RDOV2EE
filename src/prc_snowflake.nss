//::///////////////////////////////////////////////
//:: Snowflake Wardance
//:: prc_snowflake.nss
//:://////////////////////////////////////////////
/*
    By expending one of your daily uses of bardic music, 
    you may perform a deadly style of combat known as 
    the snowflake wardance. Activating a snowflake 
    wardance is a free action, and once activated, you 
    add your Charisma modifier to your attack rolls with 
    any slashing melee weapon you wield in one hand. This 
    bonus to hit stacks with any bonuses you get from a 
    high Strength score (or Dexterity score, if you are 
    using Weapon Finesse). You cannot use this feat if 
    you are carrying a shield, wearing medium or heavy 
    armor, or carrying a medium or heavy load. A snowflake 
    wardance lasts for a number of rounds equal to your 
    ranks in Perform. Performing a snowflake wardance is 
    physically tiresome – when the snowflake wardance ends, 
    you become fatigued for the next 10 minutes.
*/
//:://////////////////////////////////////////////
//:: Created By: Stratovarius
//:: Created On: Oct 30, 2018
//:://////////////////////////////////////////////
#include "prc_alterations"
#include "rdo_copo_inc"

void main()
{
    object oPC = OBJECT_SELF;

    if (PRCGetHasEffect(EFFECT_TYPE_SILENCE, oPC))
    {
        FloatingTextStrRefOnCreature(85764, oPC); // not useable when silenced
        return;
    }
    if (!GetHasFeat(FEAT_BARD_SONGS, oPC))
    {
        FloatingTextStringOnCreature("No te quedan usos de música de bardo.", oPC, FALSE);
        return;
    }
    if (RDO_CopoActivo(oPC))
    {
        FloatingTextStringOnCreature("La danza del copo de nieve ya está activa.", oPC, FALSE);
        return;
    }
    if (!RDO_CopoValido(oPC))
    {
        FloatingTextStringOnCreature("Necesitás un arma cortante de una mano, la otra mano libre, armadura ligera y carga ligera.", oPC, FALSE);
        return;
    }
    DecrementRemainingFeatUses(oPC, FEAT_BARD_SONGS);
    float fDur = RoundsToSeconds(GetSkillRank(SKILL_PERFORM, oPC, TRUE));
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(ExtraordinaryEffect(EffectAttackIncrease(GetAbilityModifier(ABILITY_CHARISMA, oPC))), RDO_COPO_TAG), oPC, fDur);
    DelayCommand(fDur, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectFatigue(), oPC, 600.0));
}
