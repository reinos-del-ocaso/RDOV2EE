// Respaldo de rdo_ia_cura: cura al amo igual que la orden manual "curame" (conjuros, pociones,
// equipo de curar). Si no puede, avisa una vez por minuto.
#include "x0_inc_henai"

void main() {
    if( TalentHeal( TRUE, GetMaster() ) )
        return;
    if( GetLocalInt( OBJECT_SELF, "RDOhSinCuras" ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOhSinCuras", TRUE );
    DelayCommand( 60.0, DeleteLocalInt( OBJECT_SELF, "RDOhSinCuras" ) );
    SpeakString( "No me quedan curaciones." );
}
