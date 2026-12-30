#include "j_inc_spawnin"

void main()
{
    DeleteLocalInt(OBJECT_SELF, "RDOhSoloCura"); // (12/2026) deja de dedicarse solo a curar
    // (12/2026 RDO) "Usa tus hechizos a todo su poder": los mercenarios contratados usan la IA de henchman de Bioware (nw_ch_ac*),
    // que no lee los flags de Jasperre de abajo. Esta variable la lee x0_inc_henai / nw_i0_generic.
    SetLocalFloat(OBJECT_SELF, "NewHenchChallenge", -4.0); // todo

SetSpawnInCondition(AI_FLAG_COMBAT_AOE_DONT_MIND_IF_THEY_SURVIVE, AI_COMBAT_MASTER);
    DeleteLocalInt(OBJECT_SELF, "RDOcontra"); // deja de contrarrestar
}
