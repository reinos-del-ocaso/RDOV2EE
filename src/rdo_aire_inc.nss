// (12/2026) Volar, saltar y trepar comparten restricciones.
int RDO_PuedeVolar(object oPC, int bAviso = TRUE);

int RDO_PuedeVolar(object oPC, int bAviso = TRUE)
{
    object oArea = GetArea(oPC);
    if (GetIsAreaInterior(oArea) || GetLocalInt(oArea, "AreaFlyOff")
        || GetLocalInt(oArea, "AreaJumpOff") || GetLocalInt(oArea, "AreaClimbOff"))
    {
        if (bAviso)
            FloatingTextStringOnCreature("Aquí no podés volar, saltar ni trepar.", oPC, FALSE);
        return FALSE;
    }
    return TRUE;
}
