//:: rdo_telecirc_a
//:: OnEnter del Teleportation Circle: teletransporta a los PJ y sus asociados.
#include "rdo_tp_inc"

void main()
{
    object oEntra = GetEnteringObject();

    if (!GetIsObjectValid(oEntra) || GetIsDead(oEntra) || GetIsDM(oEntra))
        return;
    if (!GetIsPC(oEntra) && !GetIsPC(GetMaster(oEntra)))
        return;

    location lDestino = GetLocalLocation(OBJECT_SELF, RDO_TP_DESTINO_VN);
    if (GetIsObjectValid(GetAreaFromLocation(lDestino)) && RDO_TP_puede(oEntra, lDestino))
        RDO_TP_saltar(oEntra, lDestino);
}
