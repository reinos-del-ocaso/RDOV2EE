#include "rdo_saber_inc"
#include "prc_alterations"
#include "prc_class_const"

void Lore(object oPC ,object oSkin ,int iLevel)
{

   if(GetLocalInt(oSkin, "OllamLore") == iLevel) return;

    RDO_SaberBono(oSkin, "OllamLore", iLevel);
}

void main()
{

     //Declare main variables.
    object oPC = OBJECT_SELF;
    object oSkin = GetPCSkin(oPC);
    int nClass = GetLevelByClass(CLASS_TYPE_OLLAM, oPC);
    Lore(oPC, oSkin, nClass);
}
