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

        if( !GetIsDM( enteringObject ) ) {
            // al momento y cada 0,2 s: el cliente puede estar cargando todavia y perder los primeros; asi se fija
            // apenas puede (antes se esperaba hasta 1 o 2,5 s)
            Carreta_fijarCamara( enteringObject );
            int i;
            for( i = 1; i <= 20; i++ )
                DelayCommand( 0.2 * IntToFloat( i ), Carreta_fijarCamara( enteringObject ) );
        }

        RS_onPcEntersArea( enteringObject );

        if( !GetIsDM( enteringObject ) ) {
            SisPremioCombate_onPjEnterArea( enteringObject );

            Muerte_onPjEntersArea( enteringObject );

            Skills_Sinergy_areaOnEnter( enteringObject );

            PerceptionSys_onPjEnterArea( enteringObject );

            if (GetLocalInt(OBJECT_SELF, "seguro") == TRUE)
                SendMessageToPC(enteringObject, "Este area es segura para desloguear");

            Nigromancia_onAreaEnter( enteringObject );
        }

        Carreta_onPcEntersArea();
    }

    MagiaMuerta_onAreaEnter( enteringObject );

    Horses_areaOnEnter( enteringObject );
}

