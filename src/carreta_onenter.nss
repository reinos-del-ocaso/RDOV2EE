/********************* RdO area hostil - onAreaEnter event handler **************
Autores: Inquisidor y Dragoncin
*******************************************************************************/

#include "RS_onEnter"
#include "SPC_inc"
#include "PCT_area_inc"
#include "Skills_sinergy"
#include "Horses_inc"
#include "Mod_inc"
#include "Muerte_inc"
#include "DeadMagic_inc"
#include "Nigromancia_inc"
#include "Carreta_enter_h"

// (12/2026) Dentro de la carreta la camara queda cerca; def_area_onexit la libera
const float CARRETA_CAMARA_DIST = 4.0; // metros

void Carreta_fijarCamara( object oPC ) {
    if( GetArea( oPC ) != OBJECT_SELF )
        return;
    SetCameraLimits( oPC, -1.0, -1.0, CARRETA_CAMARA_DIST, CARRETA_CAMARA_DIST );
    AssignCommand( oPC, SetCameraFacing( -1.0, CARRETA_CAMARA_DIST, -1.0 ) );
    SetLocalInt( oPC, "CarretaCamara", TRUE );
}

void main() {
    object enteringObject = GetEnteringObject();

    if( GetIsPC( enteringObject ) ) {

        Mod_onPcEntersArea( enteringObject ); // debe ser lo primero que se ejecuta cuando un Pc entra a un área.

        RS_onPcEntersArea( enteringObject );

        if( !GetIsDM( enteringObject ) ) {
            SisPremioCombate_onPjEnterArea( enteringObject );

            Muerte_onPjEntersArea( enteringObject );

            Skills_Sinergy_areaOnEnter( enteringObject );

            PerceptionSys_onPjEnterArea( enteringObject );

            if (GetLocalInt(OBJECT_SELF, "seguro") == TRUE)
                SendMessageToPC(enteringObject, "Este area es segura para desloguear");

            Nigromancia_onAreaEnter( enteringObject );

            // de entrada y repetido: el cliente puede estar cargando todavia y perder los primeros
            Carreta_fijarCamara( enteringObject );
            DelayCommand( 0.1, Carreta_fijarCamara( enteringObject ) );
            DelayCommand( 0.4, Carreta_fijarCamara( enteringObject ) );
            DelayCommand( 1.0, Carreta_fijarCamara( enteringObject ) );
            DelayCommand( 2.5, Carreta_fijarCamara( enteringObject ) );
        }

        Carreta_onPcEntersArea();
    }

    MagiaMuerta_onAreaEnter( enteringObject );

    Horses_areaOnEnter( enteringObject );
}

