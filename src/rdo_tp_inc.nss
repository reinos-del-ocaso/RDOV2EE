//:: rdo_tp_inc
//:: (12/2026) Teletransporte de Reinos del Ocaso: Teleport, Greater Teleport y Teleportation Circle.
//:: El destino es la ultima runa activada (ver mod_onactivate), no los lugares de PRC.
#include "X0_I0_SPELLS"
#include "x2_inc_spellhook"
#include "PHS_INC_SPELLS"
#include "inc_draw"
#include "SPC_inc"
#include "Muerte_inc"

const int RDO_TP_SPELL_ANCLA   = 2889; // Dimensional Anchor
const int RDO_TP_SPELL_CERROJO = 2898; // Dimensional Lock
const string RDO_TP_DESTINO_VN = "RDO_TP_Destino"; // destino guardado en un circulo

// Mismas variables y valores que PRC (no se incluye prc_inc_switch: no compila)
const string RDO_TP_VAR_CRIATURA = "PRC_DISABLE_CREATURE_TELEPORT";
const string RDO_TP_VAR_AREA     = "PRC_DISABLE_TELEPORTATION_IN_AREA";
const int RDO_TP_DESDE_AREA = 0x1;
const int RDO_TP_HACIA_AREA = 0x2;

location RDO_TP_destino(object oCaster)
{
    return GetCampaignLocation("Teleport", "loc", oCaster);
}

// TRUE si oCreature puede teletransportarse a lDestino. Si no puede, se lo avisa.
int RDO_TP_puede(object oCreature, location lDestino)
{
    if (GetIsObjectValid(GetItemPossessedBy(oCreature, "QSTcarta"))) // (12/2026) mensajero (qst_msj_inc)
    {
        SendMessageToPC(oCreature, "Al parecer algo está interfiriendo con la magia.");
        return FALSE;
    }
    if (GetLocalInt(oCreature, RDO_TP_VAR_CRIATURA) > 0 ||
        GetHasSpellEffect(RDO_TP_SPELL_ANCLA, oCreature) ||
        GetHasSpellEffect(RDO_TP_SPELL_CERROJO, oCreature))
    {
        SendMessageToPC(oCreature, "Un anclaje dimensional impide que te teletransportes.");
        return FALSE;
    }
    if (GetLocalInt(GetArea(oCreature), RDO_TP_VAR_AREA) & RDO_TP_DESDE_AREA)
    {
        SendMessageToPC(oCreature, "Algo en este lugar impide que te teletransportes.");
        return FALSE;
    }
    if (GetLocalInt(GetAreaFromLocation(lDestino), RDO_TP_VAR_AREA) & RDO_TP_HACIA_AREA)
    {
        SendMessageToPC(oCreature, "Algo en el destino impide el teletransporte.");
        return FALSE;
    }
    // Disparadores y zonas sin teletransporte (lo mismo que usa Dimension Door)
    return !PHS_CannotTeleport(oCreature, lDestino);
}

// Teletransporta a una criatura (pierde la experiencia transitoria)
void RDO_TP_saltar(object oCreature, location lDestino)
{
    SisPremioCombate_quitarPorcentajeXpTransitoria(oCreature, 100);
    DelayCommand(0.5, AssignCommand(oCreature, ActionJumpToLocation(lDestino)));
}

// Teleport y Greater Teleport: el conjurador y, si bGrupo, sus aliados cercanos
void RDO_TP_conjurar(int bGrupo)
{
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

    location lOrigen = GetLocation(oCaster);
    float fRadio = bGrupo ? FeetToMeters(10.0) : FeetToMeters(3.0);
    int nNodos = bGrupo ? 15 : 10;
    BeamPolygon(DURATION_TYPE_PERMANENT, VFX_BEAM_LIGHTNING, lOrigen, fRadio, nNodos,
        1.5f, "prc_invisobj", 1.0f, 0.0f, 0.0f, "z", 0.0f, 0.0f, -1, -1, 0.0f, 1.0f, 2.0f);
    BeamPolygon(DURATION_TYPE_PERMANENT, VFX_BEAM_LIGHTNING, lDestino, fRadio, nNodos,
        1.5f, "prc_invisobj", 1.0f, 0.0f, 0.0f, "z", 0.0f, 0.0f, -1, -1, 0.0f, 1.0f, 2.0f);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(PHS_VFX_IMP_DIMENSION_DOOR_DISS), lOrigen);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(463), lOrigen);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(PHS_VFX_IMP_DIMENSION_DOOR_APPR), lDestino);

    RDO_TP_saltar(oCaster, lDestino);
    if (!bGrupo)
        return;

    // Un aliado mediano o menor cada 3 niveles de lanzador
    int nLimite = PHS_LimitInteger(8 * PRCGetCasterLevel(oCaster) / 3);
    int nUsado = 0;
    int i = 1;
    object oAliado = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, oCaster, i);
    while (GetIsObjectValid(oAliado) && GetDistanceToObject(oAliado) < 10.0 && nUsado < nLimite)
    {
        if (oAliado != oCaster && GetFactionEqual(oAliado) && GetCurrentAction(oAliado) == ACTION_INVALID)
        {
            int nTam = 8 + PHS_GetSizeModifier(oAliado);
            if (nTam <= 0) nTam = 1;
            if (nTam + nUsado < nLimite && RDO_TP_puede(oAliado, lDestino))
            {
                AssignCommand(oAliado, ClearAllActions());
                RDO_TP_saltar(oAliado, lDestino);
                nUsado += nTam;
            }
        }
        i += 1;
        oAliado = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, oCaster, i);
    }
}
