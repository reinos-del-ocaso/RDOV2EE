void main()
{
    // (12/2026) Dominio Animal en nivel 9: no hay nivel superior, se da la cantidad multiple (1d4+1).
    object oPC = GetPCSpeaker();
    if(GetLocalInt(oPC, "conjuro") == 9) SetLocalInt(oPC, "cantidad", 2);
}
