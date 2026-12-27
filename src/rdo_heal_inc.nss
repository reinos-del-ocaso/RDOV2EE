// Reinos del Ocaso - Heal y Harm con reglas de mesa (3.5)

// Lo que quita Heal ademas de curar. No quita niveles negativos.
void RDO_healRestaura(object oTarget)
{
    effect e = GetFirstEffect(oTarget);
    while(GetIsEffectValid(e))
    {
        int nTipo = GetEffectType(e);
        if(nTipo == EFFECT_TYPE_ABILITY_DECREASE || nTipo == EFFECT_TYPE_BLINDNESS
        || nTipo == EFFECT_TYPE_DEAF     || nTipo == EFFECT_TYPE_DISEASE
        || nTipo == EFFECT_TYPE_POISON   || nTipo == EFFECT_TYPE_CONFUSED
        || nTipo == EFFECT_TYPE_DAZED    || nTipo == EFFECT_TYPE_STUNNED)
        {
            // No quitar efectos puestos por sistemas del modulo
            if(GetTag(GetArea(GetEffectCreator(e))) != "AreadeServicioCreadores")
                RemoveEffect(oTarget, e);
        }
        e = GetNextEffect(oTarget);
    }
}

// 10 puntos por nivel de lanzador, con tope
int RDO_healPuntos(int nNivel, int nTope)
{
    int n = 10 * nNivel;
    return n > nTope ? nTope : n;
}
