// Muestra o actualiza el boton de Canalizar conjuro (lo llama prc_spellswd).
#include "rdo_canal_inc"
void main()
{
    object oPC = OBJECT_SELF;
    int bAbrir = GetLocalInt(oPC, "rdoCanalAbrir");
    DeleteLocalInt(oPC, "rdoCanalAbrir");
    RDO_canalVentana(oPC, bAbrir);
}
