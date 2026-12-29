#include "j_inc_spawnin"

void main()
{
SetSpawnInCondition(AI_FLAG_COMBAT_COUNTER_SPELL_ARCANE, AI_COMBAT_MASTER);
    SetLocalInt(OBJECT_SELF, "RDOcontra", 1); // lo lee rdo_ia_hench
}
