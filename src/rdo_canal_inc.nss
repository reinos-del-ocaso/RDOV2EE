// Spellsword: Canalizar conjuro (12/2026). El boton NUI lo activa y apaga sin gastar accion.
// Usos por dia: nivel/2 + 1 (se renuevan al descansar, prc_spellswd). Todas las funciones corren con OBJECT_SELF = PJ.
#include "nw_inc_nui"
#include "prc_class_const"
#include "inc_persist_loca"
#include "x2_inc_spellhook"

int RDO_canalUsos(object oPC)
{
    int n = GetLevelByClass(CLASS_TYPE_SPELLSWORD, oPC) / 2 + 1 - GetPersistantLocalInt(oPC, "rdoChanUsados");
    return n > 0 ? n : 0;
}

int RDO_canalActivo()
{
    return PRCGetUserSpecificSpellScript() == "prc_spell_chanel";
}

// Abre la ventana (si bAbrir) o solo actualiza el texto del boton
void RDO_canalVentana(object oPC, int bAbrir)
{
    int nTok = NuiFindWindow(oPC, "rdo_canal");
    if(!nTok)
    {
        if(!bAbrir) return;
        json jBoton = NuiHeight(NuiId(NuiButton(NuiBind("lbl")), "rdo_canal_btn"), 35.0);
        json jFila = JsonArrayInsert(JsonArray(), jBoton);
        json jCol = JsonArrayInsert(JsonArray(), NuiRow(jFila));
        json jVentana = NuiWindow(NuiCol(jCol), JsonString("Conjuro en el arma"), NuiRect(20.0, 220.0, 230.0, 90.0),
            JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));
        nTok = NuiCreate(oPC, jVentana, "rdo_canal");
    }
    string sTxt = (RDO_canalActivo() ? "Canalizando" : "Canalizar") + " (" + IntToString(RDO_canalUsos(oPC)) + ")";
    NuiSetBind(oPC, nTok, "lbl", JsonString(sTxt));
}

void RDO_canalApagar(object oPC)
{
    if(RDO_canalActivo())
    {
        string sPrev = GetLocalString(oPC, "ovscript");
        PRCSetUserSpecificSpellScript(sPrev == "prc_spell_chanel" ? "" : sPrev);
    }
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == "rdoCanal")
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
    RDO_canalVentana(oPC, FALSE);
}

void RDO_canalAlternar(object oPC)
{
    if(GetLevelByClass(CLASS_TYPE_SPELLSWORD, oPC) < 4)
        return;
    if(RDO_canalActivo())
    {
        RDO_canalApagar(oPC);
        FloatingTextStringOnCreature("Canalización desactivada", oPC, FALSE);
        return;
    }
    if(!RDO_canalUsos(oPC))
    {
        FloatingTextStringOnCreature("No te quedan usos de canalizar hasta descansar", oPC, FALSE);
        RDO_canalVentana(oPC, FALSE);
        return;
    }
    SetLocalString(oPC, "ovscript", PRCGetUserSpecificSpellScript());
    PRCSetUserSpecificSpellScript("prc_spell_chanel");
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
        TagEffect(ExtraordinaryEffect(EffectVisualEffect(VFX_DUR_SPELLTURNING)), "rdoCanal"), oPC);
    FloatingTextStringOnCreature("Canalización activada: tu próximo conjuro ofensivo queda en el arma", oPC, FALSE);
    RDO_canalVentana(oPC, FALSE);
}
