/************************************
Spell Control Weather
**************************************/

#include "x2_inc_spellhook"
#include "rdo_spell_const"
#include "rdo_clima_inc"

const string ControlWeather_IS_STORM = "ControlWeather_IS_STORM";
const int NATURE_CASTER_LEVEL = 10;

// Lanza rayos en el area al azar
void DoStorm();
void DoStorm()
{
    if (GetLocalInt(OBJECT_SELF, ControlWeather_IS_STORM)==TRUE)
    {
        int randomId = Random(40);
        int iterador = 0;
        object objetoIterado = GetFirstObjectInArea(OBJECT_SELF);
        int nDamage = d6(NATURE_CASTER_LEVEL);
        effect eVisRayo = EffectVisualEffect(VFX_IMP_LIGHTNING_M);
        while (GetIsObjectValid(objetoIterado))
        {
            if (randomId==iterador)
            {
                nDamage = GetReflexAdjustedDamage(nDamage, objetoIterado, 15, SAVING_THROW_TYPE_ELECTRICITY);
                effect eDanRayo = EffectDamage(nDamage, DAMAGE_TYPE_ELECTRICAL);
                ApplyEffectToObject(DURATION_TYPE_INSTANT, eDanRayo, objetoIterado);
                ApplyEffectToObject(DURATION_TYPE_INSTANT, eVisRayo, objetoIterado);
            }
            iterador++;
            objetoIterado = GetNextObjectInArea(OBJECT_SELF);
        }
        for (iterador=1; iterador<=d4(); iterador++)
        {
            float xRayo = IntToFloat(Random(GetAreaSize(AREA_WIDTH, OBJECT_SELF) * 30));
            float yRayo = IntToFloat(Random(GetAreaSize(AREA_HEIGHT, OBJECT_SELF) * 30));
            vector posicionRayo = Vector(xRayo, yRayo, 0.0);
            location locacionRayo = Location(OBJECT_SELF, posicionRayo, 0.0);
            ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVisRayo, locacionRayo);
        }
        DelayCommand(IntToFloat(Random(61)+30), AssignCommand(OBJECT_SELF, DoStorm()));
    }
}

void main()
{
    if (!X2PreSpellCastCode())
    {
    // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell
        return;
    }

    object oArea = GetArea(OBJECT_SELF);

    if (!GetIsAreaInterior(oArea))
    {
        int nDuration = d12(2);
        nDuration *= (GetMetaMagicFeat()==METAMAGIC_EXTEND) ? 2 : 1;
        if (nDuration > CLIMA_MAX_CONJURO) nDuration = CLIMA_MAX_CONJURO;

        // (12/2026) el clima es uno solo para todo el modulo (ver rdo_clima_inc)
        int nTipo = CLIMA_DESPEJADO;
        int spellId = GetSpellId();
        switch (spellId) {
            case SPELL_CONTROL_WEATHER_RAIN:    nTipo = CLIMA_LLUVIA;   break;
            case SPELL_CONTROL_WEATHER_STORM:   nTipo = CLIMA_TORMENTA; break;
            case SPELL_CONTROL_WEATHER_SNOW:    nTipo = CLIMA_NIEVE;    break;
        }
        AssignCommand(GetModule(), DelayCommand(TurnsToSeconds(1), CLI_conjuro(nTipo, nDuration)));

        // Si el conjurador pidio una tormenta, tirar rayos en su area
        if (spellId==SPELL_CONTROL_WEATHER_STORM)
        {
            SetLocalInt(oArea, ControlWeather_IS_STORM, TRUE);
            AssignCommand(oArea, DelayCommand(TurnsToSeconds(1), DoStorm()));
            AssignCommand(oArea, DelayCommand(HoursToSeconds(nDuration), DeleteLocalInt(oArea, ControlWeather_IS_STORM)));
        }
        else
            DeleteLocalInt(oArea, ControlWeather_IS_STORM);
    }
    else
        FloatingTextStringOnCreature("Solo puedes usar este conjuro en areas exteriores", OBJECT_SELF, FALSE);
}
