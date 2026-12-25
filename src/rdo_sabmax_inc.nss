// (12/2026) Lore esta apagada: las pruebas usan los Saberes (filas 43 a 52 de skills.2da).

// Fila del Saber que oPC tiene mas alto.
int RDO_SaberMejor(object oPC, int bBase = FALSE);
int RDO_SaberMejor(object oPC, int bBase = FALSE)
{
    int i, nMejor = 43, nMax = GetSkillRank(43, oPC, bBase);
    for (i = 44; i <= 52; i++)
    {
        int n = GetSkillRank(i, oPC, bBase);
        if (n > nMax)
        {
            nMax = n;
            nMejor = i;
        }
    }
    return nMejor;
}

// Rango del mejor Saber (0 si no tiene ninguno).
int RDO_SaberRango(object oPC, int bBase = FALSE);
int RDO_SaberRango(object oPC, int bBase = FALSE)
{
    int n = GetSkillRank(RDO_SaberMejor(oPC, bBase), oPC, bBase);
    return n > 0 ? n : 0;
}
