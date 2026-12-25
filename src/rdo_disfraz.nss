// Kit de disfraz (12/2026): lo ejecuta mod_onactivate con el jugador como OBJECT_SELF. Alterna: se pone el disfraz o se lo quita.
#include "rdo_nom_inc"

void main() {
    object oPJ = OBJECT_SELF;
    if( !GetIsPC( oPJ ) || GetIsDM( oPJ ) )
        return;
    // (12/2026) los kits ya entregados conservan el texto viejo ("Descubrir contra tu Enganar")
    object oKit = GetItemActivated();
    SetDescription( oKit, "Un juego de ropas, pelucas y afeites para pasar desapercibido. Al usarlo te pones el disfraz: quien no lo note (su Avistar contra tu Disfrazarse) no sabrá quién eres, y tus apodos se reinician. Úsalo de nuevo para quitártelo. Dura 30 días." );
    SetDescription( oKit, "Un juego de ropas, pelucas y afeites para pasar desapercibido. Al usarlo te pones el disfraz: quien no lo note (su Avistar contra tu Disfrazarse) no sabrá quién eres, y tus apodos se reinician. Úsalo de nuevo para quitártelo. Dura 30 días.", FALSE );
    if( !RDO_nomActivo() ) {
        SendMessageToPC( oPJ, "El kit de disfraz no hace nada por ahora." );
        return;
    }
    if( GetLocalString( oPJ, "RDOdisfTok" ) != "" ) {
        RDO_nomDisfrazQuitar( oPJ );
        SendMessageToPC( oPJ, "Te quitas el disfraz. Los demas vuelven a reconocerte." );
    }
    else {
        RDO_nomDisfrazActivar( oPJ );
        SendMessageToPC( oPJ, "Te pones el disfraz. Quien no lo descubra (su Avistar contra tu Disfrazarse) no sabra quien eres." );
    }
}
