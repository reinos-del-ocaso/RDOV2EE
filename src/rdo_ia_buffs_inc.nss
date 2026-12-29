// rdo_ia_buffs_inc - (12/2026) Potenciadores que las criaturas se prenden al aparecer (ids de spells.2da). Primero los
// que permiten ver (ultravision, vision verdadera). Fuera a proposito: santuario y etereo (se cortan al atacar) y
// cambiar de forma.
const string RDO_BUFFS = ",365,3125,186,157,90,88,458,1968,1962,799,3208,3209,417,102,3174,172,160,120,99,169,73,65,119,47,519,524,418,450,3163,138,139,321,322,103,323,62,38,369,150,50,117,95,21,141,168,3113,374,525,151,189,422,247,299,274,647,741,414,42,9,13,49,354,356,355,3,360,3133,3134,429,546,544,545,539,537,452,453,420,3157,3162,3184,3112,444,459,123,6,1,133,78,113,3119,3122,3140,3152,19615,436,";

int RDO_esBuff( int nSpell ) { return FindSubString( RDO_BUFFS, "," + IntToString( nSpell ) + "," ) >= 0; }

// invocaciones de criatura (mephit, slaad, tanarri, baatezu): se usan al empezar la pelea
int RDO_esInvocacion( int nSpell ) { return nSpell == 378 || nSpell == 303 || nSpell == 304 || nSpell == 701; }
