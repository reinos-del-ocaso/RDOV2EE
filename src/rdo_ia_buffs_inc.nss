// rdo_ia_buffs_inc - (12/2026) Potenciadores LARGOS que las criaturas se prenden al aparecer (ids de spells.2da). Primero los
// que permiten ver (ultravision, vision verdadera). Fuera a proposito: santuario y etereo (se cortan al atacar) y
// cambiar de forma.
const string RDO_BUFFS = ",365,3125,186,157,90,88,1962,799,3208,3209,417,102,3174,172,160,120,99,169,73,65,119,418,450,138,139,321,322,103,323,62,38,369,150,50,117,95,21,141,168,3113,374,525,151,189,741,9,13,49,354,356,355,3,360,3133,3134,429,546,544,545,539,537,452,453,420,3157,3184,3112,444,6,1,3119,3122,";
// los de pocos asaltos no se prenden al aparecer: uno al empezar la pelea (IA_preparar)
const string RDO_CORTOS = ",78,113,42,414,133,47,458,519,524,422,247,299,274,1968,647,3140,19615,436,3152,3163,";

int RDO_esBuff( int nSpell ) { return FindSubString( RDO_BUFFS + RDO_CORTOS, "," + IntToString( nSpell ) + "," ) >= 0; }

// invocaciones de criatura (mephit, slaad, tanarri, baatezu): se usan al empezar la pelea
int RDO_esInvocacion( int nSpell ) { return nSpell == 378 || nSpell == 303 || nSpell == 304 || nSpell == 701; }
