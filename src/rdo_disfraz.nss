// Kit de disfraz (12/2026): lo ejecuta mod_onactivate con el jugador como OBJECT_SELF. Alterna: se pone el disfraz o se lo quita.
#include "rdo_nom_inc"

void main() {
    object oPJ = OBJECT_SELF;
    if( !GetIsPC( oPJ ) || GetIsDM( oPJ ) )
        return;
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
        SendMessageToPC( oPJ, "Te pones el disfraz. Quien no lo descubra (Descubrir contra tu Disfrazarse) no sabra quien eres." );
    }
}
