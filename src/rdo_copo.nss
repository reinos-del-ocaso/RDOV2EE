// (12/2026) Corta la Snowflake Wardance si cambia el equipo.
#include "rdo_copo_inc"

void main()
{
    object oPC = OBJECT_SELF;
    if (RDO_CopoActivo(oPC) && !RDO_CopoValido(oPC))
    {
        RDO_CopoQuitar(oPC);
        FloatingTextStringOnCreature("Se corta la danza del copo de nieve.", oPC, FALSE);
    }
}
