// NWNX_Damage, evento de ataque (lo registra rdo_ev_init). OBJECT_SELF = atacante. (12/2026)
// Imagen múltiple: si el ataque acierta y lo recibe una ilusión, se convierte en fallo.
#include "nwnx_damage"
#include "rdo_img_inc"

void main()
{
    struct NWNX_Damage_AttackEventData d = NWNX_Damage_GetAttackEventData();
    if (!RDO_imgContar(d.oTarget)) // (12/2026) las imagenes son efectos, no variables
        return;
    int r = d.iAttackResult; // 1 acierto, 3 crítico, 5 resistido, 7 automático, 10 crítico devastador
    if (r != 1 && r != 3 && r != 5 && r != 7 && r != 10)
        return;
    if (!RDO_imgAbsorbe(d.oTarget, OBJECT_SELF))
        return;
    d.iAttackResult = 4;
    d.bKillingBlow = FALSE;
    d.iSneakAttack = 0;
    d.iBludgeoning = -1; d.iPierce = -1; d.iSlash = -1; d.iMagical = -1; d.iAcid = -1; d.iCold = -1; d.iDivine = -1;
    d.iElectrical = -1; d.iFire = -1; d.iNegative = -1; d.iPositive = -1; d.iSonic = -1; d.iBase = -1;
    NWNX_Damage_SetAttackEventData(d);
}
