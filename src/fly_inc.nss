#include "Phenos_inc"
#include "rdo_aire_inc"
#include "rdo_nwnx_inc"
#include "rdo_const_feat"
#include "RdO_spell_const"
#include "Horses_inc"

const string Fly_IS_FLYING = "Fly_IS_FLYING";

// Devuelve TRUE si el personaje puede volar (tiene alas o esta bajo el efecto del conjuro)
int Fly_GetCanFly( object oPC = OBJECT_SELF );
int Fly_GetCanFly( object oPC = OBJECT_SELF )
{
    int wingModel = GetCreatureWingType(oPC);
    return (GetHasSpellEffect(SPELL_FLY, oPC) || (wingModel > 0 && wingModel < 60));
}

// (12/2026) La dote Volar ya no se da por nivel: la recibe quien tiene alas o lanza o recibe el conjuro Volar.
void Fly_otorgarDote( object oPC );
void Fly_otorgarDote( object oPC )
{
    if (!GetIsPC(oPC) || GetIsDM(oPC) || GetHasFeat(FEAT_FLY, oPC, TRUE))
        return;
    if (RDO_nwnxCreature())
        RDO_doteAgregar(oPC, FEAT_FLY);
    else
    {   // sin NWNX (pruebas en una PC): dote prestada por un efecto que no se quita al descansar
        effect eDote = TagEffect(SupernaturalEffect(EffectBonusFeat(FEAT_FLY)), "RDOvolar");
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, eDote, oPC);
    }
    if (GetHasFeat(FEAT_FLY, oPC, TRUE))
        SendMessageToPC(oPC, "Aprendiste a volar: tenes la dote Volar.");
}

// (12/2026) Conoce (o tiene memorizado) el conjuro Volar.
int Fly_tieneConjuro( object oPC );
int Fly_tieneConjuro( object oPC )
{
    int nPos, nNivel, i;
    for (nPos = 1; nPos <= 8; nPos++)
    {
        int nClase = GetClassByPosition(nPos, oPC);
        if (nClase == CLASS_TYPE_INVALID)
            continue;
        for (nNivel = 0; nNivel <= 9; nNivel++)
        {
            for (i = 0; i < GetKnownSpellCount(oPC, nClase, nNivel); i++)
                if (GetKnownSpellId(oPC, nClase, nNivel, i) == SPELL_FLY)
                    return TRUE;
            for (i = 0; i < GetMemorizedSpellCountByLevel(oPC, nClase, nNivel); i++)
                if (GetMemorizedSpellId(oPC, nClase, nNivel, i) == SPELL_FLY)
                    return TRUE;
        }
    }
    return FALSE;
}

// Las alas de una forma polimorfada o cambiada son prestadas: no ensenan a volar.
void Fly_revisarAlas( object oPC );
void Fly_revisarAlas( object oPC )
{
    if (GetHasFeat(FEAT_FLY, oPC, TRUE))
        return;
    if (Fly_tieneConjuro(oPC))
    {
        Fly_otorgarDote(oPC);
        return;
    }
    int wingModel = GetCreatureWingType(oPC);
    if (wingModel <= 0 || wingModel >= 60 || GetPersistantLocalInt(oPC, "nPCShifted"))
        return;
    effect e = GetFirstEffect(oPC);
    while (GetIsEffectValid(e))
    {
        if (GetEffectType(e) == EFFECT_TYPE_POLYMORPH)
            return;
        e = GetNextEffect(oPC);
    }
    Fly_otorgarDote(oPC);
}

// Devuelve si el personaje puede flotar (quedarse en el lugar flotando es algo que no se puede hacer con alas)
int Fly_GetCanHover( object oPC = OBJECT_SELF );
int Fly_GetCanHover( object oPC = OBJECT_SELF )
{
    return GetHasSpellEffect(SPELL_FLY, oPC);
}

// Devuelve si oPC esta flotando o no
int Fly_GetIsHovering( object oPC = OBJECT_SELF );
int Fly_GetIsHovering( object oPC = OBJECT_SELF )
{
    int phenotype = GetPhenoType(oPC);
    int phenoVolando = (GetNaturalPhenoType(oPC)==PHENOTYPE_BIG) ? PHENOTYPE_FLY_RDO_FAT : PHENOTYPE_FLY_RDO;
    return (phenotype == PHENOTYPE_FLY_RDO || phenotype == PHENOTYPE_FLY_RDO_FAT);
}

void Fly_StartHovering( object oPC = OBJECT_SELF );
void Fly_StartHovering( object oPC = OBJECT_SELF )
{
    if (!RDO_PuedeVolar(oPC)) // (12/2026)
        return;

    if (GetIsMounted(oPC))
        Horses_disMount(oPC);

    switch (GetNaturalPhenoType(oPC)) {
        case PHENOTYPE_NORMAL:          SetPhenoType(PHENOTYPE_FLY_RDO, oPC); break;
        case PHENOTYPE_BIG:             SetPhenoType(PHENOTYPE_FLY_RDO_FAT, oPC); break;
    }
}

void Fly_StopHovering( object oPC = OBJECT_SELF );
void Fly_StopHovering( object oPC = OBJECT_SELF )
{
    ReturnToNaturalPhenoType(oPC);
}

// Handler para el evento onClientEnter del conjuro volar
//
// La razon de la existencia de este handler es que la dote Volar permite volver
// a flotar siempre que se tenga el efecto del conjuro Volar activo.
// Como cuando al reloguear se mantienen los efectos de conjuro pero se pierden
// las acciones retardadas con DelayCommand() y el conjuro usa un DelayCommand()
// para quitar el fenotipo flotador, el pj podria volver a flotar y no ser
// forzado a bajar al piso cuando se acabe el conjuro.
// Por esta razon al entrar se quita el efecto del conjuro
void Fly_onClientEnter( object oPC );
void Fly_onClientEnter( object oPC )
{
    if (GetHasSpellEffect( SPELL_FLY, oPC ))
    {
        effect efectoIterado = GetFirstEffect( oPC );
        while (GetIsEffectValid( efectoIterado ))
        {
            if (GetEffectSpellId( efectoIterado ) == SPELL_FLY)
                RemoveEffect( oPC, efectoIterado );
            efectoIterado = GetNextEffect( oPC );
        }
    }
}
