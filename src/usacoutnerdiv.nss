#include "j_inc_spawnin"

void main()
{
    DeleteLocalInt(OBJECT_SELF, "RDOhSoloCura"); // (12/2026) deja de dedicarse solo a curar
SetSpawnInCondition(AI_FLAG_COMBAT_COUNTER_SPELL_DIVINE, AI_COMBAT_MASTER);
    SetLocalInt(OBJECT_SELF, "RDOcontra", 2); // lo lee rdo_ia_hench
}
