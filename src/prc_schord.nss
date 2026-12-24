//::///////////////////////////////////////////////
//:: [Sublime Chord - Bardic Knowledge]
//:: [prc_schord.nss]
//:://////////////////////////////////////////////
#include "rdo_saber_inc"
#include "inc_item_props"
#include "prc_class_const"

void main()
{
    object oPC = OBJECT_SELF;
    object oSkin = GetPCSkin(oPC);
    int nLevel = GetLevelByClass(CLASS_TYPE_SUBLIME_CHORD, oPC);

    RDO_SaberBono(oSkin, "SChBardicKnowledge", nLevel);
}
