// Written by: Ne0nx3r0
// for the Dot Hack Project mod,
// http://www.dothackproject.net/
// Ne0nx3r0@hotmail.com

#include "ips_examen_inc"

void main()
{
string sqname = GetLocalString(OBJECT_SELF,"current_name");
object oChest = GetNearestObjectByTag("ChestofNames",OBJECT_SELF);
object oItem  = GetFirstItemInInventory(oChest);

ActionCastFakeSpellAtObject(SPELL_VIRTUE, oChest, PROJECTILE_PATH_TYPE_DEFAULT);
// (12/2026) el nombre nuevo conserva los avisos, para que no se pueda ocultar una maldicion al pasar el objeto
string sViejo = GetName(oItem);
SetName(oItem,sqname);
int nPos = FindSubString(sViejo, " (Maldito:");
if (nPos >= 0) {
    string sAviso = GetStringRight(sViejo, GetStringLength(sViejo) - nPos);
    int nFin = FindSubString(sAviso, ")");
    if (nFin >= 0)
        sAviso = GetStringLeft(sAviso, nFin + 1);
    SetName(oItem, sqname + sAviso);
}
// identificado y maldito pero sin aviso en el nombre viejo
if (IPS_Item_getIsAdept(oItem) && IPS_Item_getIsKnown(oItem) && (IPS_Item_getFlags(oItem) & IPS_ITEM_FLAG_IS_CURSED) != 0)
    IPS_examenMarcarMaldito(oItem, IPS_examenMaldiciones(oItem, 0, 999));
if (FindSubString(sViejo, CaArma_SUFIJO) >= 0)
    CaArma_marcarNombre(oItem, TRUE);
IPS_Item_marcarCaEscudo(oItem);
SetLocked(oChest,FALSE);

DelayCommand(0.5, AssignCommand(oChest, ActionSpeakString("Exito")));

ActionSpeakString(".. Esta hecho");

}
