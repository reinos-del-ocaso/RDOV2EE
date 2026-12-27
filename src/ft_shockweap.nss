#include "prc_alterations"
#include "prc_feat_const"
#include "rdo_nwnx_inc"

// (12/2026) Probabilidad de que un golpe que YA PEGO sea un critico real (amenaza + confirmacion), en milesimas.
// Este script solo corre cuando el golpe pega, asi que no se puede tirar un d20 suelto: si el ataque necesitaba
// 19+ para pegar, la tirada fue 19-20 y con amenaza 18-20 eso es amenaza seguro. Se recorren los ataques de la
// ronda de esa mano (cada uno a -5) contra la CA del objetivo: cada ataque pesa segun cuantas tiradas pegan, y
// dentro de el cuenta las tiradas que pegan y amenazan, por la chance de confirmar (otra tirada con ese ataque).
// Ataque: NWNX Creature (todos los modificadores); respaldo: BAB + Fuerza.
int StormL_critPorMil(object oPC, object oObj, object oWeap, int nThreat)
{
    int bIzq = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC) == oWeap;
    int nBab = GetBaseAttackBonus(oPC);
    int nAb;
    if(RDO_nwnxCreature()) nAb = NWNX_Creature_GetAttackBonus(oPC, TRUE, FALSE, bIzq);
    else nAb = nBab + GetAbilityModifier(ABILITY_STRENGTH, oPC);

    int nAtaques;
    if(bIzq) nAtaques = 1 + GetHasFeat(FEAT_IMPROVED_TWO_WEAPON_FIGHTING, oPC);
    else
    {
        nAtaques = (nBab - 1) / 5 + 1;
        if(nAtaques > 4) nAtaques = 4;
        if(nAtaques < 1) nAtaques = 1;
    }

    int nAC = GetAC(oObj);
    int nPesoTotal = 0;   // tiradas que pegan, sumadas en todos los ataques
    int nCrit = 0;        // (tiradas que pegan y amenazan) * (tiradas que confirman), sumado
    int k;
    for(k = 0; k < nAtaques; k++)
    {
        int nMin = nAC - (nAb - 5 * k);   // tirada natural minima para pegar
        if(nMin < 2) nMin = 2;            // el 1 siempre falla
        if(nMin > 20) nMin = 20;          // el 20 siempre pega
        int nPegan = 21 - nMin;
        int nDesde = nThreat > nMin ? nThreat : nMin;
        int nAmenazan = 21 - nDesde;
        nPesoTotal += nPegan;
        nCrit += nAmenazan * nPegan;      // la confirmacion pega con las mismas nPegan de 20
    }
    if(nPesoTotal <= 0) return 0;
    return (nCrit * 1000) / (nPesoTotal * 20);
}

void main()
{
   object oWeap=GetSpellCastItem();

   if (GetBaseItemType(oWeap)!=BASE_ITEM_SHORTSPEAR ) return;

   // (12/2026) La inmunidad a criticos solo evita el critico del trueno; antes salia y tampoco aplicaba Darkfire.
   int bInmune = GetIsImmune(PRCGetSpellTargetObject(),IMMUNITY_TYPE_CRITICAL_HIT);


   int nThreat  = 20;

   if (GetItemHasItemProperty(oWeap, ITEM_PROPERTY_KEEN) == TRUE)
   {
   nThreat = nThreat - 1;
   }

   if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SPEAR) == TRUE)
   {
   nThreat = nThreat - 1;
   }

   int nCritPorMil = StormL_critPorMil(OBJECT_SELF, PRCGetSpellTargetObject(), oWeap, nThreat);

   int iDiceCritical = 2 + (GetHasFeat(FEAT_WEAPON_OF_CHOICE_SHORTSPEAR) && GetHasFeat(FEAT_INCREASE_MULTIPLIER));

     if (!bInmune && Random(1000) < nCritPorMil)
    {
      FloatingTextStringOnCreature("¡Crítico del trueno!", OBJECT_SELF, FALSE);

      if (GetHasFeat( FEAT_SHOCKING_WEAPON,OBJECT_SELF))
        ApplyEffectToObject(DURATION_TYPE_INSTANT,EffectDamage(d10(iDiceCritical),DAMAGE_TYPE_ELECTRICAL,DAMAGE_POWER_NORMAL),PRCGetSpellTargetObject());

      ApplyEffectToObject(DURATION_TYPE_INSTANT,EffectDamage(d8(iDiceCritical),DAMAGE_TYPE_SONIC,DAMAGE_POWER_NORMAL),PRCGetSpellTargetObject());

    }
    
  if (GetHasSpellEffect( SPELL_DARKFIRE,oWeap))
  {

     int nDamageType = GetLocalInt(oWeap, "X2_Wep_Dam_Type");
     int nAppearanceTypeS = VFX_IMP_FLAME_S;
     int nAppearanceTypeM = VFX_IMP_FLAME_M;

     switch(nDamageType)
     {
        case DAMAGE_TYPE_ACID: nAppearanceTypeS = VFX_IMP_ACID_S; nAppearanceTypeM = VFX_IMP_ACID_L; break;
        case DAMAGE_TYPE_COLD: nAppearanceTypeS = VFX_IMP_FROST_S; nAppearanceTypeM = VFX_IMP_FROST_L; break;
        case DAMAGE_TYPE_ELECTRICAL: nAppearanceTypeS = VFX_IMP_LIGHTNING_S; nAppearanceTypeM =VFX_IMP_LIGHTNING_M;break;
        case DAMAGE_TYPE_SONIC: nAppearanceTypeS = VFX_IMP_SONIC; nAppearanceTypeM = VFX_IMP_SONIC; break;
     }

     // Get Caster Level
     int nLevel = GetLocalInt(oWeap, "X2_Wep_Caster_Lvl");

    int nDmg = d6() + (nLevel/2);

    effect eDmg = EffectDamage(nDmg,nDamageType);
    effect eVis;
    if (nDmg<10) // if we are doing below 12 point of damage, use small flame
    {
      eVis =EffectVisualEffect(nAppearanceTypeS);
    }
    else
    {
       eVis =EffectVisualEffect(nAppearanceTypeM);
    }
    eDmg = EffectLinkEffects (eVis, eDmg);
    object oTarget = PRCGetSpellTargetObject();

    if (GetIsObjectValid(oTarget))
    {
      ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oTarget);
    }

  }
}
