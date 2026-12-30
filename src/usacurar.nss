// (12/2026) "Solo dedicate a curarnos": no ataca, se aparta y cura (rdo_ia_cura).
void main()
{
    SetLocalInt(OBJECT_SELF, "RDOhSoloCura", TRUE);
    DeleteLocalInt(OBJECT_SELF, "RDOcontra"); // deja de contrarrestar
    if (!GetLocalInt(OBJECT_SELF, "RDOhCuraCiclo"))
    {
        SetLocalInt(OBJECT_SELF, "RDOhCuraCiclo", TRUE);
        DelayCommand(1.0, ExecuteScript("rdo_ia_cura", OBJECT_SELF));
    }
    AssignCommand(OBJECT_SELF, ClearAllActions(TRUE));
}
