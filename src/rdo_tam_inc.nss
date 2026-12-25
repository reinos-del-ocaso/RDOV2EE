// (12/2026) Tamaño y velocidad en un solo lugar.
// El tamaño se calcula desde los efectos activos (no desde variables sueltas): vale para lanzar, expirar,
// disipar, descansar, morir y volver a entrar. Necesita NWNX (Creature y Events); sin él queda como antes.
#include "rdo_nwnx_inc"
#include "nwnx_creature"

// Velocidad por categoría de tamaño ganada o perdida (cambiar acá)
const float RDO_VEL_AGRANDADO = 1.333; // 30 pies -> 40
const float RDO_VEL_REDUCIDO  = 0.667; // 30 pies -> 20
// Daño del arma según el tamaño (3.5): la diferencia con el dado normal, como efecto aparte
void RDO_tamArma(object oCriatura, int nCambio);
// Deja tamaño, aspecto y velocidad de la criatura según sus efectos de tamaño
void RDO_tamAjustar(object oCriatura);

// +1 agrandado, -1 reducido, 0 normal. Varios agrandamientos no se suman (3.5); uno y uno se anulan.
int RDO_tamCambio(object oCriatura)
{
    int bSube = FALSE, bBaja = FALSE;
    effect e = GetFirstEffect(oCriatura);
    while (GetIsEffectValid(e))
    {
        string sTag = GetEffectTag(e);
        if (sTag == "PRC_SIZE_INCREASE" || sTag == "RDO_TAM_SUBE")
            bSube = TRUE;
        else if (sTag == "PRC_SIZE_DECREASE")
            bBaja = TRUE;
        e = GetNextEffect(oCriatura);
    }
    return bSube - bBaja;
}

// El juego no cambia el dado del arma con el tamaño. Se calcula sobre el arma de la mano principal.
void RDO_tamArma(object oCriatura, int nCambio)
{
    effect e = GetFirstEffect(oCriatura);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == "RDO_TAM_ARMA")
            RemoveEffect(oCriatura, e);
        e = GetNextEffect(oCriatura);
    }

    object oArma = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oCriatura);
    if (!nCambio || !GetIsObjectValid(oArma))
        return;
    int nBase = GetBaseItemType(oArma);
    int nDados = StringToInt(Get2DAString("baseitems", "NumDice", nBase));
    int nCaras = StringToInt(Get2DAString("baseitems", "DieToRoll", nBase));
    if (!nDados || !nCaras)
        return;

    int nTipo = DAMAGE_TYPE_SLASHING;
    int nArma = StringToInt(Get2DAString("baseitems", "WeaponType", nBase));
    if (nArma == 1) nTipo = DAMAGE_TYPE_PIERCING;
    if (nArma == 2 || nArma == 5) nTipo = DAMAGE_TYPE_BLUDGEONING;

    int nTotal = nDados * 100 + nCaras; // 2d6 = 206
    int nBono = 0;
    if (nCambio > 0)
    {
        switch (nTotal)
        {
            case 102: case 103: case 104: case 106: nBono = DAMAGE_BONUS_1; break; // 1d6 -> 1d8
            case 204: nBono = DAMAGE_BONUS_2; break;   // 2d4 -> 2d6
            case 108: nBono = DAMAGE_BONUS_1d4; break; // 1d8 -> 2d6
            case 110: case 206: nBono = DAMAGE_BONUS_1d6; break; // 1d10 -> 2d8, 2d6 -> 3d6
            case 112: nBono = DAMAGE_BONUS_1d8; break; // 1d12 -> 3d6
        }
        if (nBono)
            e = EffectDamageIncrease(nBono, nTipo);
    }
    else
    {
        nBono = (nTotal == 204 || nTotal == 206) ? 2 : 1; // 1d8 -> 1d6, 2d6 -> 1d10
        e = EffectDamageDecrease(nBono, nTipo);
    }
    if (nBono)
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, TagEffect(SupernaturalEffect(e), "RDO_TAM_ARMA"), oCriatura);
}

void RDO_tamAjustar(object oCriatura)
{
    if (!GetIsObjectValid(oCriatura) || !RDO_nwnxCreature())
        return;

    int nAntes = GetLocalInt(oCriatura, "RDOtamCambio");
    int nCambio = RDO_tamCambio(oCriatura);

    if (nCambio || nAntes)
    {
        if (!nAntes) // guardar cómo era antes de tocarlo
        {
            SetLocalInt(oCriatura, "RDOtamBase", GetCreatureSize(oCriatura));
            float fEscala = GetLocalFloat(oCriatura, "PRC_ORIGINAL_SIZE");
            if (fEscala == 0.0)
                fEscala = GetObjectVisualTransform(oCriatura, OBJECT_VISUAL_TRANSFORM_SCALE);
            SetLocalFloat(oCriatura, "RDOtamEscala", fEscala);
        }

        int nTam = GetLocalInt(oCriatura, "RDOtamBase") + nCambio;
        if (nTam < CREATURE_SIZE_TINY) nTam = CREATURE_SIZE_TINY;
        if (nTam > CREATURE_SIZE_HUGE) nTam = CREATURE_SIZE_HUGE;
        NWNX_Creature_SetSize(oCriatura, nTam);

        float fFactor = nCambio > 0 ? 1.5 : (nCambio < 0 ? 0.5 : 1.0);
        SetObjectVisualTransform(oCriatura, OBJECT_VISUAL_TRANSFORM_SCALE,
                                 GetLocalFloat(oCriatura, "RDOtamEscala") * fFactor);
        SetLocalInt(oCriatura, "RDOtamCambio", nCambio);

        if (!nCambio)
        {
            DeleteLocalInt(oCriatura, "RDOtamBase");
            DeleteLocalFloat(oCriatura, "RDOtamEscala");
            // marcas de PRC: sin efecto no debe quedar "ya está agrandado"
            DeleteLocalInt(oCriatura, "PRC_Power_Expansion_SizeIncrease");
            DeleteLocalInt(oCriatura, "PRC_Power_Compression_SizeReduction");
        }
    }

    // El modificador se mantiene aunque el juego recalcule la velocidad (efectos, carga, monje).
    // La velocidad de raza y de armadura la pone prc_speed; esto solo suma el tamaño.
    if (nCambio || nAntes)
    {
        float fVel = 1.0;
        if (nCambio > 0) fVel = RDO_VEL_AGRANDADO;
        if (nCambio < 0) fVel = RDO_VEL_REDUCIDO;
        NWNX_Creature_SetMovementRateFactorModifier(oCriatura, fVel);
        RDO_tamArma(oCriatura, nCambio); // tambien al cambiar de arma
    }
}
