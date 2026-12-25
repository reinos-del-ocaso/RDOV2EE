// NWNX_ON_SERVER_SEND_AREA_AFTER (lo suscribe rdo_ev_init). OBJECT_SELF = jugador que entra a un área. (12/2026)
// Las imágenes de Imagen múltiple pasan de área con su lanzador.
void Traer(object oLanzador)
{
    int i;
    for (i = GetLocalInt(oLanzador, "RDOimgN"); i > 0; i--)
    {
        object oImagen = GetLocalObject(oLanzador, "RDOimg" + IntToString(i));
        if (!GetIsObjectValid(oImagen))
            continue;
        AssignCommand(oImagen, ClearAllActions());
        AssignCommand(oImagen, JumpToObject(oLanzador));
        AssignCommand(oImagen, ActionForceFollowObject(oLanzador, 1.0));
    }
}

void main()
{
    if (GetLocalInt(OBJECT_SELF, "RDOimgN"))
        DelayCommand(1.0, Traer(OBJECT_SELF));
}
