//::///////////////////////////////////////////////
//:: rdo_coste_inc
//:: Componentes materiales en oro (no se piden objetos).
//::///////////////////////////////////////////////

// Cobra nOro al lanzador. FALSE si es un PJ sin oro suficiente.
int RDO_CobrarComponentes(int nOro, object oCaster = OBJECT_SELF);

int RDO_CobrarComponentes(int nOro, object oCaster = OBJECT_SELF)
{
    if(!GetIsPC(oCaster) || GetIsDMPossessed(oCaster) || GetLocalInt(oCaster, "SpellIsSLA"))
        return TRUE;
    if(GetGold(oCaster) < nOro)
    {
        SendMessageToPC(oCaster, "Este conjuro requiere materiales por valor de " + IntToString(nOro) + " monedas de oro.");
        return FALSE;
    }
    TakeGoldFromCreature(nOro, oCaster, TRUE);
    return TRUE;
}
