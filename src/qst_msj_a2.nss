// (12/2026) Mensajero: preguntar el santo y sena. Si responde mal, aparece el destinatario verdadero; si responde bien
// y el PJ no entrega a tiempo, lo matan de un flechazo (qst_msj_inc).
#include "qst_inc"
void main() {
    if( GetLocalInt( OBJECT_SELF, "QSTmsjFalso" ) )
        SetLocalInt( GetLocalObject( OBJECT_SELF, "QSTmsjH" ), "QSTmsjDescubierto", TRUE );
    else
        QST_msjEsperar( OBJECT_SELF );
}
