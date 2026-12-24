// (12/2026) Expeditious Dodge (dote 5202) y Xaniqos School (5277):
// cada 6 s compara la posición del PJ con la anterior.
void Tick(int nGen)
{
    object oPC = OBJECT_SELF;
    if (!GetIsObjectValid(oPC) || GetLocalInt(oPC, "RDOesqGen") != nGen)
        return;

    location lAntes = GetLocalLocation(oPC, "RDOesqPos");
    if (GetAreaFromLocation(lAntes) == GetArea(oPC))
    {
        float fDist = GetDistanceBetweenLocations(lAntes, GetLocation(oPC));
        if (fDist >= 12.0 && GetHasFeat(5202, oPC, TRUE))
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                SupernaturalEffect(EffectACIncrease(2, AC_DODGE_BONUS)), oPC, 6.0);
        if (fDist >= 3.0 && GetHasFeat(5277, oPC, TRUE))
        {
            SetLocalInt(oPC, "XaniqosSchool", TRUE);
            DelayCommand(5.9, DeleteLocalInt(oPC, "XaniqosSchool"));
        }
    }
    SetLocalLocation(oPC, "RDOesqPos", GetLocation(oPC));
    DelayCommand(6.0, Tick(nGen));
}

void main()
{
    object oPC = OBJECT_SELF;
    if (!GetHasFeat(5202, oPC, TRUE) && !GetHasFeat(5277, oPC, TRUE))
        return;

    // Un solo bucle por PJ: el anterior se corta al cambiar la generación
    int nGen = GetLocalInt(oPC, "RDOesqGen") + 1;
    SetLocalInt(oPC, "RDOesqGen", nGen);
    SetLocalLocation(oPC, "RDOesqPos", GetLocation(oPC));
    DelayCommand(6.0, Tick(nGen));
}
