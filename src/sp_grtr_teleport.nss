//:: sp_grtr_teleport
//:: Greater Teleport (nivel 7): lleva a la ultima runa activada. Ver rdo_tp_inc.
#include "rdo_tp_inc"

void main()
{
    if (!X2PreSpellCastCode()) return;

    RDO_TP_conjurar(GetSpellId() == 2895);
}
