// (12/2026) Condicion de dialogo: quien habla es clerigo.
int StartingConditional()
{
    return GetLevelByClass(CLASS_TYPE_CLERIC) > 0;
}
