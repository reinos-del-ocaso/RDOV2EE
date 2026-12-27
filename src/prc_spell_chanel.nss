#include "x2_inc_itemprop"
#include "prc_class_const"
#include "prc_alterations"
#include "x2_inc_switches"
#include "x2_inc_spellhook"
#include "rdo_canal_inc"

const int SPELL_SPELLSWORD_CHANNELSPELL = 1700;

//This function gets the Spell ID of the stored spell, the caster level of the
//spellsword the weapon that stores the spell and if there are multiple channels,
//in witch order will they be released.

void StoreSpells (int nSpell ,
int nClevel ,
object oWeapon ,
object oPC ,
string sSpellString,
int nFeat)
{

//These are the channel spell charges for the day
    int temp = GetLocalInt(oPC,"charges");

//If there are charges left for the day, we apply the temporary item property
//on hit cast spell (with a 10 hours duration) and mark the weapon with a local int
//so that we can find out if there is a spell stored on the weapon.
    string sSpellScript = Get2DAString("spells","ImpactScript",nSpell);
    itemproperty ipTest = ItemPropertyOnHitCastSpell(IP_CONST_ONHIT_CASTSPELL_ONHIT_UNIQUEPOWER,nClevel);
    IPSafeAddItemProperty(oWeapon,ipTest,36000.0);
    SetLocalInt(oWeapon,"spell",1);

//we store the script of the spell channeled and its metamagic feat on the weapon.
    SetLocalString(oWeapon,"spellscript"+sSpellString,sSpellScript);
    SetLocalInt(oWeapon,"metamagic_feat_"+sSpellString,nFeat);

}


// Se canalizan los conjuros ofensivos (HostileSetting 1) y los de disipar (disipar, breach, disyuncion)
int RDO_canalizable(int nSpell)
{
    if(Get2DAString("spells", "UserType", nSpell) != "1")
        return FALSE;
    string sLabel = Get2DAString("spells", "Label", nSpell);
    return Get2DAString("spells", "HostileSetting", nSpell) == "1"
        || FindSubString(sLabel, "Dispel") >= 0
        || FindSubString(sLabel, "Disjunction") >= 0;
}

// Corre antes de cada hechizo mientras la canalizacion esta activa (rdo_canal_inc).
// No hace falta apuntar al arma: el proximo conjuro canalizable, sea a quien sea, se guarda en ella.
void main()
{
    object oPC = OBJECT_SELF;
    int iLevel = GetLevelByClass(CLASS_TYPE_SPELLSWORD, oPC);
    if(iLevel < 4)
        return;

    // una descarga en curso o un objeto (varita, pergamino) no se canalizan
    if(GetLocalInt(oPC, "spellswd_aoe") || GetIsObjectValid(GetSpellCastItem()))
        return;

    int nSpell = PRCGetSpellId();
    if(!RDO_canalizable(nSpell))
        return; // sale normal y la canalizacion sigue activa

    if(!RDO_canalUsos(oPC))
    {
        RDO_canalApagar(oPC);
        return;
    }

    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    if(!GetIsObjectValid(oWeapon) || !IPGetIsMeleeWeapon(oWeapon))
    {
        FloatingTextStringOnCreature("Para canalizar necesitás un arma cuerpo a cuerpo: el conjuro sale normal", oPC, FALSE);
        return;
    }

    int nClevel = PRCGetCasterLevel(oPC);
    int nFeat = PRCGetMetaMagicFeat();

    // el conjuro no sale: queda en el arma
    PRCSetUserSpecificSpellScriptFinished();

    // Espacios en el arma: 1 (nivel 4), 2 (10), 3 (20), 4 (30); si estan llenos se pisa el mas viejo
    int nMax = iLevel >= 30 ? 4 : (iLevel >= 20 ? 3 : (iLevel >= 10 ? 2 : 1));
    int nPos = GetLocalInt(oWeapon, "rdoChanPos") % nMax + 1;
    SetLocalInt(oWeapon, "rdoChanPos", nPos);
    StoreSpells(nSpell, nClevel, oWeapon, oPC, IntToString(nPos), nFeat);
    SetLocalInt(oWeapon, "rdoChanId" + IntToString(nPos), nSpell);
    SetLocalInt(oWeapon, "rdoChanNivel" + IntToString(nPos), nClevel);
    SetPersistantLocalInt(oPC, "rdoChanUsados", GetPersistantLocalInt(oPC, "rdoChanUsados") + 1);
    FloatingTextStringOnCreature("Conjuro guardado en el arma", oPC, FALSE);
    RDO_canalApagar(oPC);
}
