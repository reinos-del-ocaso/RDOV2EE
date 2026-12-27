// Reinos del Ocaso - Nube aniquiladora (Cloudkill)
// - El dano de Constitucion se acumula (tambien entre varias nubes), tope 30.
// - La nube se aleja 10 pies por asalto en linea recta desde el lanzador.
#include "prc_inc_spells"
#include "prc_add_spell_dc"
#include "prcsp_archmaginc"

const string RDO_CK_CON    = "RDOck_con";    // tag de cada punto de dano
const string RDO_CK_NIEBLA = "RDOck_niebla"; // tag del ocultamiento
const int    RDO_CK_TOPE   = 30;
const float  RDO_CK_PASO   = 3.048;          // 10 pies

int RDO_ckAhora()
{
    sqlquery q = SqlPrepareQueryObject(GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER)");
    return SqlStep(q) ? SqlGetInt(q, 0) : 0;
}

// Cada punto es un efecto suelto y sin ID de conjuro, asi el motor los suma.
// Se recupera un punto por dia de juego.
void RDO_ckDano(object oTarget, int nDam, object oCaster)
{
    if(GetIsImmune(oTarget, IMMUNITY_TYPE_ABILITY_DECREASE, oCaster))
        return;

    int nYa = 0;
    effect e = GetFirstEffect(oTarget);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == RDO_CK_CON) nYa++;
        e = GetNextEffect(oTarget);
    }

    int i;
    for(i = 1; i <= nDam && nYa + i <= RDO_CK_TOPE; i++)
    {
        effect eCon = SupernaturalEffect(EffectAbilityDecrease(ABILITY_CONSTITUTION, 1));
        eCon = SetEffectSpellId(eCon, -1);
        eCon = SetEffectCreator(eCon, oCaster);
        eCon = TagEffect(eCon, RDO_CK_CON);
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eCon, oTarget, HoursToSeconds(24) * (nYa + i));
    }

    // Con la Constitucion en 3 (el minimo del motor) la nube mata
    if(i > 1 && GetAbilityScore(oTarget, ABILITY_CONSTITUTION) <= 3)
    {
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), oTarget);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, SupernaturalEffect(EffectDeath()), oTarget);
    }
}

void RDO_ckQuitarNiebla(object oTarget)
{
    effect e = GetFirstEffect(oTarget);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == RDO_CK_NIEBLA) RemoveEffect(oTarget, e);
        e = GetNextEffect(oTarget);
    }
}

// Efecto de la nube (OBJECT_SELF) sobre una criatura, una vez por asalto y nube
void RDO_ckAfectar(object oTarget)
{
    object oCaster = GetAreaOfEffectCreator();
    if(GetIsDead(oTarget) || !spellsIsTarget(oTarget, SPELL_TARGET_STANDARDHOSTILE, oCaster))
        return;
    if(CheckMasteryOfShapes(oCaster, oTarget))
        return;

    // Ocultamiento temporal: se renueva mientras siga dentro
    RDO_ckQuitarNiebla(oTarget);
    effect eNiebla = EffectLinkEffects(EffectConcealment(20), EffectVisualEffect(VFX_DUR_GHOST_TRANSPARENT));
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(eNiebla, RDO_CK_NIEBLA), oTarget, 7.0);

    string sVar = "RDOck_" + GetLocalString(OBJECT_SELF, "RDOck_id");
    int nAhora = RDO_ckAhora();
    if(nAhora - GetLocalInt(oTarget, sVar) < 4)
        return;
    SetLocalInt(oTarget, sVar, nAhora);

    SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, SPELL_CLOUDKILL));

    // El gas no afecta a inmunes a veneno, no muertos ni constructos
    int nRaza = MyPRCGetRacialType(oTarget);
    if(GetIsImmune(oTarget, IMMUNITY_TYPE_POISON)
    || nRaza == RACIAL_TYPE_UNDEAD || nRaza == RACIAL_TYPE_CONSTRUCT)
        return;

    int nHD = GetHitDice(oTarget);
    if(nHD <= 3)
    {
        if(!GetIsImmune(oTarget, IMMUNITY_TYPE_DEATH))
        {
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), oTarget);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDeath(), oTarget);
        }
        return;
    }

    int nMeta = GetLocalInt(OBJECT_SELF, "RDOck_meta");
    int nDam = d4();
    if(nMeta & METAMAGIC_MAXIMIZE) nDam = 4;
    if(nMeta & METAMAGIC_EMPOWER) nDam += nDam / 2;

    int nTipo = nHD <= 6 ? SAVING_THROW_TYPE_DEATH : SAVING_THROW_TYPE_SPELL;
    if(PRCMySavingThrow(SAVING_THROW_FORT, oTarget, PRCGetSaveDC(oTarget, oCaster), nTipo, OBJECT_SELF))
    {
        if(GetHasMettle(oTarget, SAVING_THROW_FORT))
            return;
        // 4-6 DG: si salvan, dano completo; 7+ DG: la mitad
        if(nHD > 6) nDam = nDam > 1 ? nDam / 2 : 1;
    }
    else if(nHD <= 6 && !GetIsImmune(oTarget, IMMUNITY_TYPE_DEATH))
    {
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), oTarget);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDeath(), oTarget);
        return;
    }

    RDO_ckDano(oTarget, nDam, oCaster);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_NEGATIVE_ENERGY), oTarget);
}

// La AoE recien creada en lLoc: la mas cercana que todavia no tiene ID
object RDO_ckBuscarNueva(location lLoc)
{
    int i = 1;
    object o = GetNearestObjectToLocation(OBJECT_TYPE_AREA_OF_EFFECT, lLoc, i);
    while(GetIsObjectValid(o))
    {
        if(GetTag(o) == "VFX_PER_FOGKILL" && GetLocalString(o, "RDOck_id") == "")
            return o;
        o = GetNearestObjectToLocation(OBJECT_TYPE_AREA_OF_EFFECT, lLoc, ++i);
    }
    return OBJECT_INVALID;
}

// Borra la nube (OBJECT_SELF) y la recrea 10 pies mas lejos del lanzador.
// El dano lo hace el OnEnter de la nube nueva (se dispara para todos los que
// quedan dentro), asi que se recrea aunque no pueda desplazarse.
void RDO_ckMover()
{
    object oCaster = GetAreaOfEffectCreator();
    object oArea = GetArea(OBJECT_SELF);
    int nAhora = RDO_ckAhora();
    int nResta = GetLocalInt(OBJECT_SELF, "RDOck_fin") - nAhora;
    if(nResta < 1 || nAhora - GetLocalInt(OBJECT_SELF, "RDOck_nacio") < 4)
        return;

    // Sin lanzador en la zona o en el borde del mapa, se queda donde esta
    vector vNube = GetPosition(OBJECT_SELF);
    if(GetArea(oCaster) == oArea)
    {
        vector vDir = vNube - GetPosition(oCaster);
        vDir.z = 0.0;
        if(VectorMagnitude(vDir) < 0.5)
            vDir = AngleToVector(GetFacing(oCaster));
        vector vNueva = vNube + VectorNormalize(vDir) * RDO_CK_PASO;

        if(vNueva.x >= 0.0 && vNueva.y >= 0.0
        && vNueva.x <= GetAreaSize(AREA_WIDTH, oArea) * 10.0
        && vNueva.y <= GetAreaSize(AREA_HEIGHT, oArea) * 10.0)
            vNube = vNueva;
    }

    location lNueva = Location(oArea, vNube, 0.0);
    int nCL = GetLocalInt(OBJECT_SELF, "X2_AoE_Caster_Level");
    effect eAOE = EffectAreaOfEffect(AOE_PER_FOGKILL);
    eAOE = SetEffectCreator(eAOE, oCaster);
    eAOE = SetEffectCasterLevel(eAOE, nCL);
    eAOE = SetEffectSpellId(eAOE, SPELL_CLOUDKILL);
    ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eAOE, lNueva, IntToFloat(nResta));

    object oNueva = RDO_ckBuscarNueva(lNueva);
    if(!GetIsObjectValid(oNueva))
        return;

    SetLocalInt(oNueva, "X2_AoE_SpellID", SPELL_CLOUDKILL);
    SetLocalInt(oNueva, "X2_AoE_BaseSaveDC", GetLocalInt(OBJECT_SELF, "X2_AoE_BaseSaveDC"));
    SetLocalInt(oNueva, "X2_AoE_Caster_Level", nCL);
    SetLocalInt(oNueva, "X2_AoE_SpecDispel", GetLocalInt(OBJECT_SELF, "X2_AoE_SpecDispel"));
    SetLocalInt(oNueva, "X2_AoE_Weave", GetLocalInt(OBJECT_SELF, "X2_AoE_Weave"));
    SetLocalString(oNueva, "RDOck_id", GetLocalString(OBJECT_SELF, "RDOck_id"));
    SetLocalInt(oNueva, "RDOck_meta", GetLocalInt(OBJECT_SELF, "RDOck_meta"));
    SetLocalInt(oNueva, "RDOck_fin", nAhora + nResta);
    SetLocalInt(oNueva, "RDOck_nacio", nAhora);
    DestroyObject(OBJECT_SELF);
}
