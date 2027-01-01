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
#include "RegGan_inc"
#include "Seguridad_inc"
#include "rdo_clima_inc"

void main() {
    object enteringObject = GetEnteringObject();

    if( GetIsPC( enteringObject ) ) {

        Mod_onPcEntersArea( enteringObject ); // debe ser lo primero que se ejecuta cuando un Pc entra a un área.

        CLI_alDia( OBJECT_SELF ); // (12/2026) clima unico del modulo

        RS_onPcEntersArea( enteringObject );

        if( GetLocalInt( OBJECT_SELF, "RDOpuertasDado" ) > 0 ) // (12/2026) puertas al azar
            ExecuteScript( "rdo_puertas", OBJECT_SELF );

        if( !GetIsDM( enteringObject ) ) {
            SisPremioCombate_onPjEnterArea( enteringObject );

            Muerte_onPjEntersArea( enteringObject );

            RegGan_onPcEntersArea( enteringObject, OBJECT_SELF );

            Skills_Sinergy_areaOnEnter( enteringObject );

            PerceptionSys_onPjEnterArea( enteringObject );

            if (GetLocalInt(OBJECT_SELF, "seguro") == TRUE)
                SendMessageToPC(enteringObject, "Este area es segura para desloguear");

            Nigromancia_onAreaEnter( enteringObject );

            Seguridad_onAreaEnter( enteringObject );
        }
    }

    MagiaMuerta_onAreaEnter( enteringObject );

    Horses_areaOnEnter( enteringObject );
}

