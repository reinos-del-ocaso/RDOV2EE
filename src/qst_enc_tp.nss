// Encargos del tablon: cancela el teletransporte de quien lleva la carga y va sobrecargado (rdo_spellhook). OBJECT_SELF = lanzador.
#include "qst_inc"
void main() {
    if( !ENC_sobrecargado( OBJECT_SELF ) )
        return;
    SendMessageToPC( OBJECT_SELF, "La carga es demasiado pesada: así no puedes teletransportarte." );
    SetLocalInt( GetModule(), "ENCbloqueo", TRUE );
}
