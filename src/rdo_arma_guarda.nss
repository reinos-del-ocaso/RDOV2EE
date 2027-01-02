// (12/2026) Al guardar el arma inteligente se van sus efectos activos. Lo llama mod_onunequip (OBJECT_SELF = el PJ).
#include "ips_property_inc"
#include "rdo_arma_q_inc"

void main() {
    object oArma = GetPCItemLastUnequipped();
    if( IPS_Item_getIsAdept( oArma ) && IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_INTELLIGENT_WEAPON, oArma ) != "" )
        ArmaIntel_quitarEfectos( OBJECT_SELF );
}
