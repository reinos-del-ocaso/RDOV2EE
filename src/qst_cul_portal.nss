// OnUsed del portal abierto del infierno: vuelve al lugar de donde vino (qst_cul_inc).
#include "qst_inc"
void main() {
    object pc = GetLastUsedBy();
    if( GetIsPC( pc ) && GetLocalInt( GetArea( OBJECT_SELF ), "INFabierto" ) )
        CUL_volver( pc );
}
