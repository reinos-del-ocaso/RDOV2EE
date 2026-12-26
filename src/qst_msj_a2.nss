// (12/2026) Mensajero: preguntar el santo y sena. Si responde mal, aparece el destinatario verdadero (qst_msj_inc).
void main() {
    if( GetLocalInt( OBJECT_SELF, "QSTmsjFalso" ) )
        SetLocalInt( GetLocalObject( OBJECT_SELF, "QSTmsjH" ), "QSTmsjDescubierto", TRUE );
}
