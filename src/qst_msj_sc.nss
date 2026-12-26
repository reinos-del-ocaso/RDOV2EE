// (12/2026) Mensajero: inicio del dialogo con el destinatario (qst_msj.dlg). Pone los textos; TRUE si es para quien lleva la carta.
int StartingConditional() {
    object pc = GetPCSpeaker();
    object holder = GetLocalObject( OBJECT_SELF, "QSTmsjH" );
    if( !GetIsObjectValid( holder ) || GetLocalObject( holder, "QSTdueno" ) != pc )
        return FALSE;
    SetCustomToken( 61200, GetName( OBJECT_SELF ) );
    SetCustomToken( 61201, GetLocalString( holder, GetLocalInt( OBJECT_SELF, "QSTmsjFalso" ) ? "QSTmsjFalsa" : "QSTmsjSena" ) );
    return TRUE;
}
