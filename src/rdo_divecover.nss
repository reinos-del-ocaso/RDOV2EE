// (12/2026) Dive For Cover: prende o apaga el modo.
void main()
{
    object oPC = OBJECT_SELF;
    int bActivo = !GetLocalInt(oPC, "RDODiveCover");
    SetLocalInt(oPC, "RDODiveCover", bActivo);
    FloatingTextStringOnCreature(bActivo ? "Cuerpo a tierra: activado." : "Cuerpo a tierra: desactivado.", oPC, FALSE);
}
