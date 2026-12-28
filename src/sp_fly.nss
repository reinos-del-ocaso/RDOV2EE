/**********************************
Conjuro Volar
***********************************/
#include "X0_I0_SPELLS"
#include "x2_inc_spellhook"
#include "Fly_inc"

// (12/2026) Baja al volador cuando se le va el conjuro (vence, lo disipan o descansa). Relanzarlo no corta el nuevo.
void Fly_vigilar( object oPC );
void Fly_vigilar( object oPC )
{
    if (!GetIsObjectValid(oPC))
        return;
    if (GetHasSpellEffect(SPELL_FLY, oPC))
        DelayCommand(6.0, Fly_vigilar(oPC));
    else if (Fly_GetIsHovering(oPC))
        Fly_StopHovering(oPC);
}

void main()
{
    if (!X2PreSpellCastCode())
    {
    // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell
        return;
    }

/*    if (GetPCPublicCDKey(OBJECT_SELF)!= "MLQCEL4J")
        SendMessageToPC(OBJECT_SELF, "Conjuro desactivado.");
    else
    {*/
        object oTarget = PRCGetSpellTargetObject();
        int nCasterLevel = PRCGetCasterLevel(OBJECT_SELF);
        int nMetaMagic = PRCGetMetaMagicFeat();
        int nDuration = nCasterLevel;

        if (nMetaMagic == METAMAGIC_EXTEND)
            nDuration *= 2;

        if (GetIsObjectValid(oTarget))
        {
            effect eVis = EffectVisualEffect( VFX_DUR_CESSATE_POSITIVE );
            effect eSpeed = EffectMovementSpeedIncrease( 33 );
            effect eLink = EffectLinkEffects( eVis, eSpeed );
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eLink, oTarget, TurnsToSeconds(nDuration)); // (12/2026) 1 min por nivel

            Fly_otorgarDote( OBJECT_SELF ); // (12/2026)
            Fly_otorgarDote( oTarget );
            Fly_StartHovering( oTarget );
            AssignCommand( oTarget, DelayCommand(6.0, Fly_vigilar( oTarget )) );
        }
/*    }*/
}
