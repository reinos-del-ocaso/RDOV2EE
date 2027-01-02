//::///////////////////////////////////////////////
//:: rdo_invoc_inc
//:: Dotes que mejoran invocaciones, aplicadas a NUESTROS conjuros de invocacion.
//:://////////////////////////////////////////////

#include "prc_feat_const"

// Aplica a una criatura invocada las dotes del lanzador (una sola vez).
void RDO_MejorarCriatura(object oSummon, object oCaster);
// Para invocaciones con EffectSummonCreature (aparecen como asociados, con demora).
void RDO_ProgramarMejora(object oCaster);

void RDO_MejorarCriatura(object oSummon, object oCaster)
{
    if(!GetIsObjectValid(oSummon)) return;

    // (1/2027) marca de invocado (nuestros conjuros los controlan con dominio de cutscene): la usa la antimagia
    SetLocalInt(oSummon, "RDOinvocado", TRUE);

    // Augment Summoning: +4 Fuerza y Constitucion
    if(GetHasFeat(FEAT_AUGMENT_SUMMON, oCaster) && !GetLocalInt(oSummon, "Augmented"))
    {
        effect eLink = EffectLinkEffects(EffectAbilityIncrease(ABILITY_STRENGTH, 4),
                                         EffectAbilityIncrease(ABILITY_CONSTITUTION, 4));
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eLink), oSummon);
        SetLocalInt(oSummon, "Augmented", TRUE);
    }

    // Beckon the Frozen: subtipo frio
    if(GetHasFeat(FEAT_BECKON_THE_FROZEN, oCaster) && !GetLocalInt(oSummon, "BeckonTheFrozen"))
    {
        effect eFrio = EffectVisualEffect(865); // VFX_DUR_CHILL_SHIELD
        eFrio = EffectLinkEffects(eFrio, EffectDamageImmunityDecrease(DAMAGE_TYPE_FIRE, 50));
        eFrio = EffectLinkEffects(eFrio, EffectDamageImmunityIncrease(DAMAGE_TYPE_COLD, 100));
        eFrio = EffectLinkEffects(eFrio, EffectDamageIncrease(DAMAGE_BONUS_1d6, DAMAGE_TYPE_COLD));
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eFrio), oSummon);
        SetLocalInt(oSummon, "BeckonTheFrozen", TRUE);
    }
}

void RDO_MejorarAsociados(object oCaster)
{
    int i = 1;
    object oSummon = GetAssociate(ASSOCIATE_TYPE_SUMMONED, oCaster, i);
    while(GetIsObjectValid(oSummon))
    {
        RDO_MejorarCriatura(oSummon, oCaster);
        oSummon = GetAssociate(ASSOCIATE_TYPE_SUMMONED, oCaster, ++i);
    }
}

void RDO_ProgramarMejora(object oCaster)
{
    DelayCommand(1.0, RDO_MejorarAsociados(oCaster));
    DelayCommand(4.0, RDO_MejorarAsociados(oCaster));
    DelayCommand(8.0, RDO_MejorarAsociados(oCaster));
}
