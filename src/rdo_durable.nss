// (12/2026) Durable Form: 2 PG temporales por dote aberrante al completar un descanso.
#include "prc_inc_util"
#include "prc_feat_const"

void main()
{
    object oPC = OBJECT_SELF;
    effect e = GetFirstEffect(oPC);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == "RDO_DURABLE")
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
    if (!GetHasFeat(FEAT_ABERRANT_DURABLE_FORM, oPC))
        return;
    int nPG = 2 * GetAberrantFeatCount(oPC);
    if (nPG > 0)
        ApplyEffectToObject(DURATION_TYPE_PERMANENT,
            TagEffect(SupernaturalEffect(EffectTemporaryHitpoints(nPG)), "RDO_DURABLE"), oPC);
}
