// (12/2026) Lore está apagada: lo que la subía sube los 10 Saberes (filas 43 a 52 de skills.2da).
#include "inc_item_props"

effect RDO_SaberEfecto(int nBonus);
void RDO_SaberBono(object oSkin, string sNombre, int nBonus);

effect RDO_SaberEfecto(int nBonus)
{
    effect e = EffectSkillIncrease(43, nBonus);
    int i;
    for (i = 44; i <= 52; i++)
        e = EffectLinkEffects(e, EffectSkillIncrease(i, nBonus));
    return e;
}

void RDO_SaberBono(object oSkin, string sNombre, int nBonus)
{
    int i;
    for (i = 43; i <= 52; i++)
        SetCompositeBonus(oSkin, sNombre + IntToString(i), nBonus, ITEM_PROPERTY_SKILL_BONUS, i);
}
