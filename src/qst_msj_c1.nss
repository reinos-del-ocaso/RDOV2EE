// (12/2026) Mensajero: el PJ lleva la correspondencia de este destinatario.
int StartingConditional() {
    object holder = GetLocalObject( OBJECT_SELF, "QSTmsjH" );
    object oCarta = GetLocalObject( holder, "QSTmsjCarta" );
    return GetIsObjectValid( oCarta ) && GetItemPossessor( oCarta ) == GetPCSpeaker();
}
