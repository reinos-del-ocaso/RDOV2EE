/************************ NWNX Reveal en Reinos del Ocaso ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
Muestra de verdad a una criatura en sigilo a un jugador que la detecto (vista = SEEN, oido = HEARD), ademas del mensaje de texto
del sistema de percepcion (pct_obj_inc). Si el plugin NWNX Reveal no esta cargado no se hace nada (queda solo el mensaje).
INTERRUPTOR: RDO_REVEAL_ACTIVO. Ponerlo en FALSE si se desactiva NWNX_REVEAL en el servidor (compose.yml).
*********************************************************************************/

#include "nwnx_core"
#include "nwnx_reveal"

const int RDO_REVEAL_ACTIVO = TRUE;

// TRUE si NWNX y su plugin Reveal estan cargados. Se pregunta una vez y se guarda en el modulo.
int RDO_nwnxReveal();
int RDO_nwnxReveal() {
    if( !RDO_REVEAL_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxRev" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Reveal" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxRev", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Reveal disponible." : "RDO: NWNX Reveal NO disponible; la percepcion solo envia mensajes." );
    }
    return n == 1;
}

// Revela a oOculto (en sigilo) ante oObservador: bVisto = TRUE lo muestra (SEEN), FALSE solo lo hace oir (HEARD).
void RDO_revelar( object oOculto, object oObservador, int bVisto );
void RDO_revelar( object oOculto, object oObservador, int bVisto ) {
    if( !RDO_nwnxReveal() )
        return;
    NWNX_Reveal_RevealTo( oOculto, oObservador, bVisto ? NWNX_REVEAL_SEEN : NWNX_REVEAL_HEARD );
}
