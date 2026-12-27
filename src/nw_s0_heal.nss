//::///////////////////////////////////////////////
//:: Heal
//:: [NW_S0_Heal.nss]
//:: Copyright (c) 2000 Bioware Corp.
//:://////////////////////////////////////////////
//:: Heals the target to full unless they are undead.
//:: If undead they reduced to 1d4 HP.
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Jan 12, 2001
//:://////////////////////////////////////////////
//:: Update Pass By: Preston W, On: Aug 1, 2001

//:: modified by mr_bumpkin Dec 4, 2003 for PRC stuff

//::Added code to maximize for Faith Healing and Blast Infidel
//::Aaon Graywolf - Jan 7, 2004

#include "rdo_img_inc"
#include "rdo_heal_inc"
#include "prc_add_spell_dc"
#include "prc_sp_func"
#include "spinc_common"

#include "NW_I0_SPELLS"
#include "x2_inc_spellhook"

int DoSpell(object oTarget)
{
  int nHeal = RDO_healPuntos(PRCGetCasterLevel(OBJECT_SELF), 150);

    //Contra un no muerto actua como Harm
    if (MyPRCGetRacialType(oTarget) == RACIAL_TYPE_UNDEAD)
    {
        if(!GetIsReactionTypeFriendly(oTarget))
        {
            SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, SPELL_HEAL));
            int nTouch = RDO_toqueCuerpo(oTarget);
            if (nTouch && !MyPRCResistSpell(OBJECT_SELF, oTarget))
            {
                //Voluntad mitad; no puede bajar de 1 pg
                if (PRCMySavingThrow(SAVING_THROW_WILL, oTarget, PRCGetSaveDC(oTarget, OBJECT_SELF)))
                {
                    nHeal /= 2;
                    if (GetHasMettle(oTarget, SAVING_THROW_WILL))
                        nHeal = 0;
                }
                if (nHeal >= GetCurrentHitPoints(oTarget))
                    nHeal = GetCurrentHitPoints(oTarget) - 1;
                if (nHeal > 0)
                {
                    SPApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nHeal, DAMAGE_TYPE_POSITIVE), oTarget);
                    SPApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_SUNSTRIKE), oTarget);
                }
            }
            return nTouch;
        }
        return FALSE;
    }
    else
    {
        SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, SPELL_HEAL, FALSE));
        RDO_healRestaura(oTarget);
        SPApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEALING_X), oTarget);
        SPApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(nHeal), oTarget);

        // Code for FB to remove damage that would be caused at end of Frenzy
        SetLocalInt(oTarget, "PC_Damage", 0);
    }
    return TRUE;
}

void main()
{
    PRCSetSchool(SPELL_SCHOOL_CONJURATION);
    // If the PreSpellCastHook returns FALSE, do not run this spell
    if(!X2PreSpellCastCode()) return;

    object oCaster = OBJECT_SELF;
    object oTarget = PRCGetSpellTargetObject();
    int nEvent = GetLocalInt(oCaster, PRC_SPELL_EVENT);
    if(!nEvent) // lanzamiento normal
    {
        if(GetLocalInt(oCaster, PRC_SPELL_HOLD) && oCaster == oTarget)
        {   // mantener la carga: lanzado sobre uno mismo
            SetLocalSpellVariables(oCaster, 1);
            PRCSetSchool();
            return;
        }
        DoSpell(oTarget);
    }
    else if(nEvent & PRC_SPELL_EVENT_ATTACK)
    {   // entrega de la carga: solo se gasta si el toque acierta
        if(DoSpell(oTarget))
            DecrementSpellCharges(oCaster);
    }
    PRCSetSchool();
}
