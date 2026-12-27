#include "prc_alterations"
#include "prc_feat_const"
#include "prc_ipfeat_const"

////    Resistance Electricity   ////

void ResElec(int iLevel)
{
    object oSkin = GetPCSkin(OBJECT_SELF);
    if(GetLocalInt(oSkin, "StormLResElec") == iLevel) return;

    RemoveSpecificProperty(oSkin, ITEM_PROPERTY_DAMAGE_RESISTANCE, IP_CONST_DAMAGETYPE_ELECTRICAL, GetLocalInt(oSkin, "StormLResElec"));
    AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyDamageResistance(IP_CONST_DAMAGETYPE_ELECTRICAL, iLevel), oSkin);
    SetLocalInt(oSkin, "StormLResElec", iLevel);
}

// (12/2026) Arma de choque / arma del trueno (Stormlord): reescrito. Antes, al equipar se agregaba el dano a un objeto
// invalido (oItem sin asignar) pero quedaba la marca STShock en la lanza; al desequipar la marca se borraba de otro objeto,
// asi que al volver a equipar la lanza ya marcada no recibia nada. Tambien cortaba la mano izquierda si la derecha ya
// estaba marcada, y las propiedades de 9999 s vencian dejando la marca. Ahora cada propiedad lleva un tag y se quita y se
// vuelve a poner en cada evaluacion (equipar, descansar, subir de nivel): es idempotente y no depende de marcas.
const string STORML_TAG_CHOQUE = "STShock";
const string STORML_TAG_TRUENO = "STThund";

void StormL_quitar(object oItem, string sTag)
{
    if(!GetIsObjectValid(oItem)) return;
    itemproperty ip = GetFirstItemProperty(oItem);
    while(GetIsItemPropertyValid(ip))
    {
        if(GetItemPropertyTag(ip) == sTag)
        {
            RemoveItemProperty(oItem, ip);
            ip = GetFirstItemProperty(oItem);
        }
        else
            ip = GetNextItemProperty(oItem);
    }
    DeleteLocalInt(oItem, sTag);
}

void StormL_poner(object oItem, string sTag, itemproperty ip)
{
    StormL_quitar(oItem, sTag);
    if(!GetIsObjectValid(oItem) || GetBaseItemType(oItem) != BASE_ITEM_SHORTSPEAR) return;
    ip = TagItemProperty(ip, sTag);
    // temporal, como espera PRC: DeletePRCLocalIntsT borra las propiedades temporales antes de cada evaluacion y esta las vuelve a poner
    AddItemProperty(DURATION_TYPE_TEMPORARY, ip, oItem, 86400.0);
    SetLocalInt(oItem, sTag, 1);
}

// iEquip: 2 al equipar, 1 al desequipar, 0 en el resto de las evaluaciones (descanso, nivel, entrada).
void StormL_armas(int iEquip, int bChoque, int bTrueno)
{
    if(iEquip == 1)
    {   // la lanza que se saca pierde lo que le dio el Stormlord
        object oSale = GetItemLastUnequipped();
        StormL_quitar(oSale, STORML_TAG_CHOQUE);
        StormL_quitar(oSale, STORML_TAG_TRUENO);
    }
    int i;
    for(i = 0; i < 2; i++)
    {
        object oItem = GetItemInSlot(i == 0 ? INVENTORY_SLOT_RIGHTHAND : INVENTORY_SLOT_LEFTHAND);
        if(iEquip == 1 && oItem == GetItemLastUnequipped())
            continue;
        if(bChoque)
            StormL_poner(oItem, STORML_TAG_CHOQUE, ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_ELECTRICAL, IP_CONST_DAMAGEBONUS_1d6));
        if(bTrueno)
            StormL_poner(oItem, STORML_TAG_TRUENO, ItemPropertyOnHitCastSpell(IP_CONST_ONHIT_CASTSPELL_ONHIT_UNIQUEPOWER, 1));
    }
}

void main()
{
    //Declare main variables.
    int bEquip = GetLocalInt(OBJECT_SELF, "ONEQUIP");

    int bResElec;
    if(GetHasFeat(FEAT_ELECTRIC_RES_30))      bResElec = IP_CONST_DAMAGERESIST_500;//immunity
    else if(GetHasFeat(FEAT_ELECTRIC_RES_20)) bResElec = IP_CONST_DAMAGERESIST_20;
    else if(GetHasFeat(FEAT_ELECTRIC_RES_15)) bResElec = IP_CONST_DAMAGERESIST_15;
    else if(GetHasFeat(FEAT_ELECTRIC_RES_10)) bResElec = IP_CONST_DAMAGERESIST_10;

    if(bResElec) ResElec(bResElec);
    StormL_armas(bEquip, GetHasFeat(FEAT_SHOCK_WEAPON), GetHasFeat(FEAT_THUNDER_WEAPON)); // (12/2026)
}