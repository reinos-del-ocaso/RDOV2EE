// (12/2026) Efecto aplicado o quitado (NWNX): si es de tamaño, reajustar.
#include "rdo_tam_inc"
#include "nwnx_events"

void main()
{
    string sTag = NWNX_Events_GetEventData("CUSTOM_TAG");
    if (sTag != "PRC_SIZE_INCREASE" && sTag != "PRC_SIZE_DECREASE" && sTag != "RDO_TAM_SUBE")
        return;
    if (GetObjectType(OBJECT_SELF) == OBJECT_TYPE_CREATURE)
        DelayCommand(0.1, RDO_tamAjustar(OBJECT_SELF));
}
