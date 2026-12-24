#include "rdo_invoc_inc"
#include "prc_inc_spells"
//::///////////////////////////////////////////////
//:: Summon Hamatula
//:: Summon_Hama
//:://////////////////////////////////////////////
/*
    Summons a Hamatula to fight for the character
*/
//:://////////////////////////////////////////////
//:: Created By: Sir Attilla
//:: Created On: January 3 , 2004
//:://////////////////////////////////////////////
#include "prc_class_const"
#include "x2_inc_spellhook"
#include "prc_feat_const"
#include "inc_utility"
void main()
{
    //Declare major variables
    int nMetaMagic = PRCGetMetaMagicFeat();
    int nDuration = PRCGetCasterLevel(OBJECT_SELF);
    object oPC = OBJECT_SELF;
    effect eSummon = EffectSummonCreature("NW_DMVROCK");
    if(GetPRCSwitch("PRC_COMPANION_IN_USE"))
        eSummon = EffectSummonCreature("prc_hamatula");

    if (GetHasFeat(FEAT_IMP_SUMMON_HAMATULA, oPC))
    {
        eSummon = EffectSummonCreature("NW_DEMON");
        if(GetPRCSwitch("PRC_COMPANION_IN_USE"))
            eSummon = EffectSwarm(FALSE, "prc_hamatula", "prc_hamatula");
    }

    effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_GATE);
    //Make metamagic check for extend
    if (nMetaMagic & METAMAGIC_EXTEND)
    {
        nDuration = nDuration *2;   //Duration is +100%
    }
    //Apply the VFX impact and summon effect
    MultisummonPreSummon(OBJECT_SELF);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eVis, PRCGetSpellTargetLocation());
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eSummon, PRCGetSpellTargetLocation(), TurnsToSeconds(nDuration));
    RDO_ProgramarMejora(OBJECT_SELF);
}
