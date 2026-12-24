int StartingConditional()
{
    // (12/2026) Dominio Animal: el configurador ofrece las criaturas de un nivel mas.
    return GetHasFeat(FEAT_ANIMAL_DOMAIN_POWER, GetPCSpeaker());
}
