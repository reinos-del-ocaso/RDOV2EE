#include "j_inc_spawnin"

void main()
{
SetSpawnInCondition(AI_FLAG_COMBAT_COUNTER_SPELL_DIVINE, AI_COMBAT_MASTER);
    SetLocalInt(OBJECT_SELF, "RDOcontra", 2); // lo lee rdo_ia_hench
}
