// (12/2026) Partes para magos y peleteros. OBJECT_SELF = criatura muerta (lo llama spc_cre_ondeath; "ENCmatador" = lider del equipo).
#include "qst_inc"
void main() {
    object lider = GetLocalObject( GetModule(), "ENCmatador" );
    object area = GetArea( OBJECT_SELF );
    int nHay = 0;
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) { // una parte por muerte: para uno al azar de los del grupo que acepto
        if( GetArea( pc ) == area && !GetIsDM( pc ) && GetFactionLeader( pc ) == lider ) {
            int i, bQuiere = FALSE;
            for( i = ENC_PARTES; i <= ENC_TOTAL && !bQuiere; i++ )
                bQuiere = ENC_abierto( i ) && ENC_acepto( pc, i ) && FindSubString( ";" + ENC_pedidas( i ), ";" + GetName( OBJECT_SELF, TRUE ) + ";" ) >= 0;
            if( bQuiere && !Random( ++nHay ) )
                SetLocalObject( OBJECT_SELF, "ENCpara", pc );
        }
        pc = GetNextPC();
    }
    if( nHay )
        ENC_soltarParte( GetLocalObject( OBJECT_SELF, "ENCpara" ), OBJECT_SELF );
}
