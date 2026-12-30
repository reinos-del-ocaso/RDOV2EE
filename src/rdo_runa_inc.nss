// rdo_runa_inc - (12/2026) Runas de teletransporte. El destino queda guardado EN la runa (antes en la base de datos,
// con el nombre del personaje cortado a 10 letras y el del area a 15: areas que empezaban igual se pisaban).
// Las runas creadas antes no tienen variables propias y se siguen leyendo con la clave vieja, que ya no se escribe.

string RUNA_dueno(object oPC) { return GetPCPublicCDKey(oPC) + "|" + GetName(oPC, TRUE); }

// Marca una "Runa sin usar" con el lugar donde esta oPC.
void RUNA_grabar(object oRuna, object oPC)
{
    object oArea = GetArea(oPC);
    vector v = GetPosition(oPC);
    SetLocalString(oRuna, "RUNAdueno", RUNA_dueno(oPC));
    SetLocalString(oRuna, "RUNAarea", GetTag(oArea));
    SetLocalString(oRuna, "RUNAresref", GetResRef(oArea));
    SetLocalFloat(oRuna, "RUNAx", v.x);
    SetLocalFloat(oRuna, "RUNAy", v.y);
    SetLocalFloat(oRuna, "RUNAz", v.z);
    SetLocalFloat(oRuna, "RUNAf", GetFacing(oPC));
    SetName(oRuna, GetName(oArea));
}

object RUNA_area(string sTag, string sResRef)
{
    object oArea = GetFirstArea();
    while (GetIsObjectValid(oArea))
    {
        if (GetTag(oArea) == sTag && GetResRef(oArea) == sResRef)
            return oArea;
        oArea = GetNextArea();
    }
    return GetObjectByTag(sTag);
}

// Deja el destino de la runa como destino de teletransporte de oPC.
void RUNA_activar(object oRuna, object oPC)
{
    object oArea;
    vector v;
    float fCara;
    string sDueno = GetLocalString(oRuna, "RUNAdueno");
    if (sDueno != "")
    {
        if (sDueno != RUNA_dueno(oPC))
        {
            SendMessageToPC(oPC, "La runa no responde: la sintonizó otra persona.");
            return;
        }
        oArea = RUNA_area(GetLocalString(oRuna, "RUNAarea"), GetLocalString(oRuna, "RUNAresref"));
        v = Vector(GetLocalFloat(oRuna, "RUNAx"), GetLocalFloat(oRuna, "RUNAy"), GetLocalFloat(oRuna, "RUNAz"));
        fCara = GetLocalFloat(oRuna, "RUNAf");
    }
    else // runa anterior al cambio: misma clave recortada de siempre
    {
        string sClave = GetStringLeft(GetName(oPC), 10) + GetStringLeft(GetName(oRuna), 15);
        oArea = GetObjectByTag(GetCampaignString("Teleport", "loct" + sClave, GetModule()));
        v = GetCampaignVector("Teleport", "locv" + sClave, GetModule());
        fCara = GetCampaignFloat("Teleport", "locf" + sClave, GetModule());
    }
    if (!GetIsObjectValid(oArea))
    {
        SendMessageToPC(oPC, "La runa no responde: su destino ya no existe.");
        return;
    }
    SetCampaignLocation("Teleport", "loc", Location(oArea, v, fCara), oPC);
    SendMessageToPC(oPC, "Runa activada");
}
