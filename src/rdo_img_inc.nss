// (12/2026) Imagen múltiple: las imágenes reciben ataques en lugar del lanzador (ataques con arma y de toque).
// El lanzador guarda RDOimgN (cuántas se crearon) y RDOimg1..8 (cada copia); cada copia tiene RDOimagen.
// Quien tiene visión verdadera no se confunde y le pega al lanzador.

// Guarda una imagen nueva del lanzador
void RDO_imgAgregar(object oLanzador, object oImagen);
// Borra todas las imágenes del lanzador
void RDO_imgBorrar(object oLanzador);
// TRUE si el ataque de oAtacante contra oObjetivo lo recibe una ilusión (y la deshace)
int RDO_imgAbsorbe(object oObjetivo, object oAtacante);
int RDO_toqueCuerpo(object oObjetivo, int bAviso = TRUE);
int RDO_toqueDistancia(object oObjetivo, int bAviso = TRUE);

void RDO_imgAgregar(object oLanzador, object oImagen)
{
    int n = GetLocalInt(oLanzador, "RDOimgN") + 1;
    SetLocalInt(oLanzador, "RDOimgN", n);
    SetLocalObject(oLanzador, "RDOimg" + IntToString(n), oImagen);
    SetLocalInt(oImagen, "RDOimagen", TRUE);
}

void RDO_imgBorrar(object oLanzador)
{
    int i;
    for (i = GetLocalInt(oLanzador, "RDOimgN"); i > 0; i--)
    {
        object oImagen = GetLocalObject(oLanzador, "RDOimg" + IntToString(i));
        if (GetIsObjectValid(oImagen))
            DestroyObject(oImagen);
        DeleteLocalObject(oLanzador, "RDOimg" + IntToString(i));
    }
    DeleteLocalInt(oLanzador, "RDOimgN");
}

void RDO_imgRomper(object oImagen)
{
    if (GetLocalInt(oImagen, "RDOrota"))
        return;
    SetLocalInt(oImagen, "RDOrota", TRUE);
    SetPlotFlag(oImagen, FALSE);
    SetImmortal(oImagen, FALSE);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DISPEL), GetLocation(oImagen));
    DestroyObject(oImagen, 0.1);
}

int RDO_imgVeVerdad(object oCriatura)
{
    effect e = GetFirstEffect(oCriatura);
    while (GetIsEffectValid(e))
    {
        if (GetEffectType(e) == EFFECT_TYPE_TRUESEEING)
            return TRUE;
        e = GetNextEffect(oCriatura);
    }
    return FALSE;
}

int RDO_imgAbsorbe(object oObjetivo, object oAtacante)
{
    if (GetLocalInt(oObjetivo, "RDOimagen"))
    {
        SendMessageToPC(oAtacante, "Le pegaste a una ilusión.");
        RDO_imgRomper(oObjetivo);
        return TRUE;
    }
    int nTotal = GetLocalInt(oObjetivo, "RDOimgN");
    if (!nTotal || RDO_imgVeVerdad(oAtacante))
        return FALSE;

    object oElegida;
    int i, nVivas = 0, nExisten = 0;
    for (i = 1; i <= nTotal; i++)
    {
        object oImagen = GetLocalObject(oObjetivo, "RDOimg" + IntToString(i));
        if (!GetIsObjectValid(oImagen) || GetIsDead(oImagen) || GetLocalInt(oImagen, "RDOrota"))
            continue;
        nExisten++;
        if (GetArea(oImagen) != GetArea(oObjetivo))
            continue;
        nVivas++;
        if (Random(nVivas) == 0) // una al azar entre las que hay
            oElegida = oImagen;
    }
    if (!nExisten)
        DeleteLocalInt(oObjetivo, "RDOimgN");
    if (!nVivas || Random(nVivas + 1) == 0) // el lanzador es un blanco más
        return FALSE;

    SendMessageToPC(oAtacante, "Le pegaste a una ilusión.");
    SendMessageToPC(oObjetivo, "Una de tus imágenes recibió el ataque.");
    RDO_imgRomper(oElegida);
    return TRUE;
}

int RDO_toqueCuerpo(object oObjetivo, int bAviso = TRUE)
{
    int n = TouchAttackMelee(oObjetivo, bAviso);
    if (n && RDO_imgAbsorbe(oObjetivo, OBJECT_SELF))
        return 0;
    return n;
}

int RDO_toqueDistancia(object oObjetivo, int bAviso = TRUE)
{
    int n = TouchAttackRanged(oObjetivo, bAviso);
    if (n && RDO_imgAbsorbe(oObjetivo, OBJECT_SELF))
        return 0;
    return n;
}
