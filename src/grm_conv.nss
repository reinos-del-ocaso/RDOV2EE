// Dialogo del Registrador de gremios (lo asigna grm_load): conversacion grm_registro.
#include "grm_inc"
void main() {
    if( GetListenPatternNumber() != -1 )
        return;
    object oPJ = GetLastSpeaker();
    if( !GetIsPC( oPJ ) || GetIsDM( oPJ ) )
        return;
    SetLocalObject( oPJ, "GRMnpc", OBJECT_SELF );
    int nGrm = GRM_de( oPJ );
    if( nGrm && GRM_fama( nGrm ) > 0 && QST_nivelFama( GRM_fama( nGrm ) ) >= GRM_FAMA_TRATO )
        FloatingTextStringOnCreature( "Un honor, " + GRM_txt( "SELECT titulo FROM grm WHERE id = @a;", nGrm ) + ".", oPJ, FALSE );
    BeginConversation( "grm_registro", oPJ );
}
