// Cancelar conjuro. (12/2026) Primero se elige el objetivo: uno mismo, otra criatura o el suelo (ver rdo_cancel_inc).
#include "rdo_cancel_inc"

void main()
{
    object oPC = OBJECT_SELF;

    SetLocalString( oPC, "ONPLAYERTARGET_ACTION", "RDO_CANCEL" );
    SetEnterTargetingModeData( oPC, SPELL_TARGETING_SHAPE_SPHERE, RDO_CANCEL_RADIO, 0.0, SPELL_TARGETING_FLAGS_NONE, 0.0 );
    EnterTargetingMode( oPC, OBJECT_TYPE_CREATURE | OBJECT_TYPE_TILE, MOUSECURSOR_MAGIC );
}
