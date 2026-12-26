/********************* RdO area hostil - onAreaExit event handler **************
Autores: Inquisidor y Dragoncin
*******************************************************************************/

#include "RS_onExit"
#include "Skills_sinergy"
#include "DeadMagic_inc"
#include "Nigromancia_inc"

// si haces un cambio a este script, no olvides hacerlo tambien en el script "salida"
void main() {
    object exitingObject = GetExitingObject();

    RS_onExit( exitingObject );

    if (GetIsPC(exitingObject) && !GetIsDM(exitingObject)) {
        Skills_Sinergy_areaOnExit( exitingObject );
        Nigromancia_onAreaExit( exitingObject );
        if( GetLocalInt( exitingObject, "CarretaCamara" ) ) { // (12/2026) libera la camara de la carreta
            DeleteLocalInt( exitingObject, "CarretaCamara" );
            SetCameraLimits( exitingObject );
        }
    }

    MagiaMuerta_onAreaExit( exitingObject );
}
