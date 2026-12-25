// (12/2026) Tamaño y velocidad en un solo lugar.
// El tamaño se calcula desde los efectos activos (no desde variables sueltas): vale para lanzar, expirar,
// disipar, descansar, morir y volver a entrar. Necesita NWNX (Creature y Events); sin él queda como antes.
#include "rdo_nwnx_inc"
#include "nwnx_creature"

// Velocidad por categoría de tamaño ganada o perdida (cambiar acá)
const float RDO_VEL_AGRANDADO = 1.333; // 30 pies -> 40
const float RDO_VEL_REDUCIDO  = 0.667; // 30 pies -> 20
// Razas que en mesa caminan 20 pies (enano, gnomo, mediano)
const float RDO_VEL_RAZA_LENTA = 0.667;

// Deja tamaño, aspecto y velocidad de la criatura según sus efectos de tamaño
void RDO_tamAjustar(object oCriatura);

float RDO_velRaza(object oCriatura)
{
    if (!GetIsPC(oCriatura) || GetIsDM(oCriatura))
        return 1.0; // los PNJ ya caminan según su aspecto
    int nRaza = GetRacialType(oCriatura);
    if (nRaza == RACIAL_TYPE_DWARF || nRaza == RACIAL_TYPE_GNOME || nRaza == RACIAL_TYPE_HALFLING)
        return RDO_VEL_RAZA_LENTA;
    return 1.0;
}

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

    // El modificador se mantiene aunque el juego recalcule la velocidad (efectos, carga, monje)
    float fVel = RDO_velRaza(oCriatura);
    if (nCambio > 0) fVel *= RDO_VEL_AGRANDADO;
    if (nCambio < 0) fVel *= RDO_VEL_REDUCIDO;
    if (fVel != 1.0 || nAntes)
        NWNX_Creature_SetMovementRateFactorModifier(oCriatura, fVel);
}
