//:: sp_telecircle
//:: Teleportation Circle (nivel 9): abre un circulo delante del conjurador que lleva a la
//:: ultima runa activada a quien lo pise. Dura 10 minutos por nivel de lanzador.
#include "rdo_tp_inc"
#include "prc_misc_const"

const int RDO_TP_CIRCULO_VISIBLE = 2878;

void main()
{
    if (!X2PreSpellCastCode()) return;

    object oCaster = OBJECT_SELF;
    if (GetArea(oCaster) == GetArea(GetWaypointByTag(WAYPOINT_FUGUE)))
        return;

    location lDestino = RDO_TP_destino(oCaster);
    if (!GetIsObjectValid(GetAreaFromLocation(lDestino)))
    {
        SendMessageToPC(oCaster, "No tienes ninguna runa activada: el conjuro se desvanece.");
        return;
    }
    if (!RDO_TP_puede(oCaster, lDestino))
        return;

    float fDuracion = PRCGetCasterLevel(oCaster) * 600.0;
    if (GetMetaMagicFeat() == METAMAGIC_EXTEND)
        fDuracion = fDuracion * 2;

    // El circulo queda delante del conjurador, para que no lo pise al conjurarlo
    float fAngulo = GetFacing(oCaster);
    float fDistancia = FeetToMeters(5.0) + 0.2;
    vector vPos = GetPosition(oCaster);
    vPos.x += cos(fAngulo) * fDistancia;
    vPos.y += sin(fAngulo) * fDistancia;
    location lCirculo = Location(GetArea(oCaster), vPos, fAngulo);

    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY,
        EffectAreaOfEffect(AOE_PER_TELEPORTATIONCIRCLE, "rdo_telecirc_a", "****", "****"),
        lCirculo, fDuracion);
    object oCirculo = GetNearestObjectToLocation(OBJECT_TYPE_AREA_OF_EFFECT, lCirculo);
    SetLocalLocation(oCirculo, RDO_TP_DESTINO_VN, lDestino);

    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(463), lCirculo);
    if (GetSpellId() == RDO_TP_CIRCULO_VISIBLE)
    {
        object oLuz = CreateObject(OBJECT_TYPE_PLACEABLE, "plc_magicblue", lCirculo);
        AssignCommand(GetModule(), DelayCommand(fDuracion, DestroyObject(oLuz)));
    }
}
