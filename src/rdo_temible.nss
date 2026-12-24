// (12/2026) Nigromancia temible: el enemigo alcanzado por un conjuro de nigromancia queda estremecido 1 asalto, supere o no
// la salvacion. Se ejecuta sobre el lanzador desde la tirada de resistencia a conjuros (prcsp_engine) y SPApplyEffectToObject.
void main()
{
    object oLanz = OBJECT_SELF;
    object oObj = GetLocalObject(oLanz, "RDOTemibleObj");
    int nConjuro = GetLocalInt(oLanz, "RDOTemibleSpell");
    if (!GetIsObjectValid(oObj) || Get2DAString("spells", "School", nConjuro) != "N") return;
    if (!GetIsEnemy(oObj, oLanz) || GetIsImmune(oObj, IMMUNITY_TYPE_MIND_SPELLS) || GetIsImmune(oObj, IMMUNITY_TYPE_FEAR)) return;

    effect e = GetFirstEffect(oObj);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == "RDOTemible") return; // no se acumula
        e = GetNextEffect(oObj);
    }
    effect eEstr = EffectLinkEffects(EffectAttackDecrease(2), EffectSavingThrowDecrease(SAVING_THROW_ALL, 2));
    eEstr = EffectLinkEffects(eEstr, EffectSkillDecrease(SKILL_ALL_SKILLS, 2));
    eEstr = EffectLinkEffects(eEstr, EffectVisualEffect(VFX_DUR_MIND_AFFECTING_FEAR));
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(eEstr, "RDOTemible"), oObj, 6.0);
}
