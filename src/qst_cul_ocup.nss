// Dialogo de los clerigos de Tyr: hay alguien en el infierno (qst_cul_inc).
int StartingConditional() {
    object h = GetObjectByTag( "rdo_infierno" );
    return GetLocalString( h, "INFid" ) != "";
}
