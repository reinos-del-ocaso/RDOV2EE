#include "rdo_vision_inc"
// (12/2026) Imagen múltiple: cada imagen es un efecto visual sobre el lanzador (no hay criaturas).
// Un ataque con arma o de toque que iba a acertar puede pegarle a una ilusión, que desaparece.
// Quien tiene visión verdadera no se confunde y le pega al lanzador; tampoco quien ataca cuerpo a cuerpo con una
// dote de blindsense o blindsight.
// El estado son los propios efectos (etiqueta RDOimagen): disipar, descansar o expirar los quita.

// Crea nImagenes sobre el lanzador (reemplaza las que tuviera). Llamar desde el script del conjuro.
void RDO_imgCrear(object oLanzador, int nImagenes, float fDuracion);
// Cuántas imágenes le quedan
int RDO_imgContar(object oLanzador);
// Quita todas las imágenes
void RDO_imgBorrar(object oLanzador);
// TRUE si el ataque de oAtacante contra oObjetivo lo recibe una ilusión (y la deshace)
int RDO_imgAbsorbe(object oObjetivo, object oAtacante, int bDistancia = FALSE);
int RDO_toqueCuerpo(object oObjetivo, int bAviso = TRUE);
int RDO_toqueDistancia(object oObjetivo, int bAviso = TRUE);

string RDO_imgTexto(int n)
{
    return IntToString(n) + (n == 1 ? " imagen." : " imágenes.");
}

effect RDO_imgEfecto(int i)
{
    int nVisual = VFX_DUR_IOUNSTONE;
    switch (i % 4)
    {
        case 0: nVisual = VFX_DUR_IOUNSTONE_BLUE; break;
        case 1: nVisual = VFX_DUR_IOUNSTONE_RED; break;
        case 2: nVisual = VFX_DUR_IOUNSTONE_GREEN; break;
        case 3: nVisual = VFX_DUR_IOUNSTONE_YELLOW; break;
    }
    // girada y, a partir de la quinta, un poco más alta, para que no se encimen
    effect e = EffectVisualEffect(nVisual, FALSE, 1.0, Vector(0.0, 0.0, (i / 4) * 0.4), Vector(i * 45.0, 0.0, 0.0));
    return e;
}

// (12/2026) cada lanzamiento etiqueta sus imágenes con un número ("RDOimagen3"): al refrescar el conjuro, un resto del
// anterior nunca se cuenta como imagen nueva
int RDO_imgEsImagen(effect e)
{
    return GetStringLeft(GetEffectTag(e), 9) == "RDOimagen";
}

// número del último lanzamiento que sigue puesto (-1 si no hay imágenes)
int RDO_imgTanda(object oLanzador)
{
    int nMax = -1;
    effect e = GetFirstEffect(oLanzador);
    while (GetIsEffectValid(e))
    {
        if (RDO_imgEsImagen(e))
        {
            int n = StringToInt(GetStringRight(GetEffectTag(e), GetStringLength(GetEffectTag(e)) - 9));
            if (n > nMax)
                nMax = n;
        }
        e = GetNextEffect(oLanzador);
    }
    return nMax;
}

int RDO_imgContar(object oLanzador)
{
    string sTag = "RDOimagen" + IntToString(RDO_imgTanda(oLanzador));
    int n = 0;
    effect e = GetFirstEffect(oLanzador);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == sTag)
            n++;
        e = GetNextEffect(oLanzador);
    }
    return n;
}

void RDO_imgBorrar(object oLanzador)
{
    int i;
    for (i = 0; i < 4; i++) // varias pasadas: quitar mientras se recorre puede saltear efectos
    {
        effect e = GetFirstEffect(oLanzador);
        while (GetIsEffectValid(e))
        {
            if (RDO_imgEsImagen(e))
                RemoveEffect(oLanzador, e);
            e = GetNextEffect(oLanzador);
        }
    }
}

void RDO_imgCrear(object oLanzador, int nImagenes, float fDuracion)
{
    int nTanda = RDO_imgTanda(oLanzador) + 1;
    RDO_imgBorrar(oLanzador);
    int i;
    for (i = 0; i < nImagenes; i++)
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(RDO_imgEfecto(i), "RDOimagen" + IntToString(nTanda)), oLanzador, fDuracion);
    SendMessageToPC(oLanzador, "Imagen múltiple: tienes " + RDO_imgTexto(nImagenes));
}

int RDO_imgVeVerdad(object oCriatura)
{
    return RDO_veVerdad(oCriatura);
}

// (12/2026) dotes de blindsense/blindsight: 5, 10 y 60 pies (485, 486, 488), Eye of Gruumsh 5 y 10 (4605, 4606),
// Scout (3741 blindsense, 3742 blindsight) y Místico henshin (4023). Un ataque cuerpo a cuerpo siempre está al alcance.
int RDO_imgSentidoCiego(object o)
{
    return GetHasFeat(485, o) || GetHasFeat(486, o) || GetHasFeat(488, o) || GetHasFeat(4605, o) || GetHasFeat(4606, o)
        || GetHasFeat(3741, o) || GetHasFeat(3742, o) || GetHasFeat(4023, o);
}

int RDO_imgAbsorbe(object oObjetivo, object oAtacante, int bDistancia = FALSE)
{
    int n = RDO_imgContar(oObjetivo);
    if (!n || RDO_imgVeVerdad(oAtacante))
        return FALSE;
    if (!bDistancia && !GetWeaponRanged(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oAtacante)) && RDO_imgSentidoCiego(oAtacante))
        return FALSE;
    if (Random(n + 1) == 0) // el lanzador es un blanco más
        return FALSE;

    string sTag = "RDOimagen" + IntToString(RDO_imgTanda(oObjetivo));
    effect e = GetFirstEffect(oObjetivo);
    while (GetIsEffectValid(e) && GetEffectTag(e) != sTag)
        e = GetNextEffect(oObjetivo);
    RemoveEffect(oObjetivo, e);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DISPEL), oObjetivo);

    // (12/2026) al soltar una carga mantenida, tocar una imagen también la gasta
    if (GetLocalInt(oAtacante, "PRC_SPELL_EVENT") & 1)
        SetLocalInt(oAtacante, "PRC_SPELL_CHARGE_COUNT", GetLocalInt(oAtacante, "PRC_SPELL_CHARGE_COUNT") - 1);

    FloatingTextStringOnCreature("Al golpear ves que era una ilusión.", oAtacante, FALSE); // flota y queda en el chat
    SendMessageToPC(oObjetivo, "Una de tus imágenes recibió el ataque. " +
        (n == 1 ? "No te quedan imágenes." : (n == 2 ? "Te queda " : "Te quedan ") + RDO_imgTexto(n - 1)));
    if (n == 1) // (12/2026) era la última: se termina el efecto y que se vea
    {
        RDO_imgBorrar(oObjetivo);
        FloatingTextStringOnCreature("Imagen múltiple terminó.", oObjetivo, FALSE);
    }
    return TRUE;
}

int RDO_toqueCuerpo(object oObjetivo, int bAviso = TRUE)
{
    if (GetLocalInt(OBJECT_SELF, "AttackHasHit")) // conjuro soltado por un golpe que ya acertó
        return GetLocalInt(OBJECT_SELF, "AttackHasHit");
    int n = TouchAttackMelee(oObjetivo, bAviso);
    if (n && RDO_imgAbsorbe(oObjetivo, OBJECT_SELF))
        return 0;
    return n;
}

int RDO_toqueDistancia(object oObjetivo, int bAviso = TRUE)
{
    if (GetLocalInt(OBJECT_SELF, "AttackHasHit")) // conjuro soltado por un golpe que ya acertó
        return GetLocalInt(OBJECT_SELF, "AttackHasHit");
    int n = TouchAttackRanged(oObjetivo, bAviso);
    if (n && RDO_imgAbsorbe(oObjetivo, OBJECT_SELF, TRUE))
        return 0;
    return n;
}
