//::///////////////////////////////////////////////
//:: FileName t_llaveposada
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 19/12/2005 02:56:05 p.m.
//:://////////////////////////////////////////////
int StartingConditional() // (12/2026) es condicion de dialogo
{
   int iResult;

   iResult = (GetGold(GetPCSpeaker()) >= 100);
   return iResult;

    // Quitar algo de oro al jugador
    TakeGoldFromCreature(20, GetPCSpeaker(), TRUE);
    // Dar los objetos al que habla
    CreateItemOnObject("llavedehabitacio", GetPCSpeaker(), 1);

}
