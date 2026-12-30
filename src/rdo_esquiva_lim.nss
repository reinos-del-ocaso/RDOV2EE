// (12/2026) Quita de la piel la Esquiva prodigiosa temporal que da mod_onequip al paralizar
// por equipar en combate. OBJECT_SELF = el PJ. Solo toca la propiedad temporal de esa dote.
#include "prc_ipfeat_const"

void main()
{
    object oPiel = GetItemInSlot(INVENTORY_SLOT_CARMOUR, OBJECT_SELF);
    if (!GetIsObjectValid(oPiel)) return;
    itemproperty ip = GetFirstItemProperty(oPiel);
    while (GetIsItemPropertyValid(ip)) {
        if (GetItemPropertyType(ip) == ITEM_PROPERTY_BONUS_FEAT
            && GetItemPropertySubType(ip) == IP_CONST_FEAT_UNCANNY_DODGE1
            && GetItemPropertyDurationType(ip) == DURATION_TYPE_TEMPORARY)
            RemoveItemProperty(oPiel, ip);
        ip = GetNextItemProperty(oPiel);
    }
}
