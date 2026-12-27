// Dote Channel Spell: igual que el boton (rdo_canal_inc), que no gasta accion.
void main()
{
    SetLocalInt(OBJECT_SELF, "rdoCanalAbrir", TRUE);
    ExecuteScript("rdo_canal", OBJECT_SELF);
    ExecuteScript("rdo_canal_tog", OBJECT_SELF);
}
