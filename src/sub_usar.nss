// Casa de subastas: OnUsed del tablon (lo crea sub_load).
#include "sub_inc"

void main()
{
    object oPJ = GetLastUsedBy();
    if (!GetIsPC(oPJ) || GetIsDM(oPJ) || GetIsDMPossessed(oPJ))
        return;
    SetLocalObject(oPJ, "SUBtablon", OBJECT_SELF);
    SetLocalString(oPJ, "SUBciudad", GetLocalString(OBJECT_SELF, "SUBciudad"));
    SUB_abrirLista(oPJ);
}
