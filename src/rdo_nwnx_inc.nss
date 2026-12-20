/************************ NWNX en Reinos del Ocaso ***********************************
Autor: Claude para Reinos del Ocaso (12/2026).
El servidor corre nwnxee/unified con solo el plugin Creature activo (terraform/servidor-nwn/compose.yml), emulando x86-64 con FEX-Emu
(terraform/servidor-nwn/instalar.sh). Si NWNX no cargo, estas funciones lo detectan y quien las llama usa su metodo anterior
(RS_vida: Constitucion en la piel; QST: puntos de golpe temporales).
INTERRUPTOR: RDO_NWNX_ACTIVO. Ponerlo en FALSE si NWNX se apaga en el servidor (compose.yml): asi no se llama a NWNXCall.
*********************************************************************************/

#include "nwnx_core"
#include "nwnx_creature"
#include "nwnx_object"
#include "nwnx_chat"

// Interruptor general (ver arriba). TRUE = el servidor corre con NWNX Creature.
const int RDO_NWNX_ACTIVO = TRUE;

// TRUE si NWNX y su plugin Creature estan cargados. Se pregunta una vez y se guarda en el modulo.
int RDO_nwnxCreature();
int RDO_nwnxCreature() {
    if( !RDO_NWNX_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxCre" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Creature" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxCre", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Creature disponible." : "RDO: NWNX Creature NO disponible; se usan los metodos de respaldo." );
    }
    return n == 1;
}

// TRUE si esta cargado el plugin Events (sonda de oro, rdo_ev_init). Se pregunta una vez.
int RDO_nwnxEventos();
int RDO_nwnxEventos() {
    if( !RDO_NWNX_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxEv" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Events" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxEv", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Events disponible." : "RDO: NWNX Events NO disponible." );
    }
    return n == 1;
}

// TRUE si esta cargado el plugin Object (vida maxima real: NWNX_Object_SetMaxHitPoints). Se pregunta una vez. (12/2026)
int RDO_nwnxObjeto();
int RDO_nwnxObjeto() {
    if( !RDO_NWNX_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxObj" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Object" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxObj", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Object disponible." : "RDO: NWNX Object NO disponible." );
    }
    return n == 1;
}

// (12/2026) Fija la vida maxima de la criatura en nHp (NWNX Object, cambia la vida base real) y la deja con la vida completa.
// Devuelve FALSE si el plugin Object no esta; entonces quien llama usa su metodo de respaldo.
int RDO_vidaFijarMaxima( object oCriatura, int nHp );
int RDO_vidaFijarMaxima( object oCriatura, int nHp ) {
    if( !RDO_nwnxObjeto() )
        return FALSE;
    // se fija la vida base y, si el maximo que ve el juego (con bonos de Constitucion, Dureza o efectos) no coincide, se corrige una vez con la diferencia
    NWNX_Object_SetMaxHitPoints( oCriatura, nHp );
    int nDif = nHp - GetMaxHitPoints( oCriatura );
    if( nDif != 0 )
        NWNX_Object_SetMaxHitPoints( oCriatura, nHp + nDif );
    NWNX_Object_SetCurrentHitPoints( oCriatura, GetMaxHitPoints( oCriatura ) );
    return TRUE;
}

// TRUE si esta cargado el plugin Chat (radio de voz e idiomas, rdo_chat_inc). Se pregunta una vez. (12/2026)
int RDO_nwnxChat();
int RDO_nwnxChat() {
    if( !RDO_NWNX_ACTIVO )
        return FALSE;
    object oMod = GetModule();
    int n = GetLocalInt( oMod, "RDOnwnxChat" );
    if( n == 0 ) {
        n = NWNX_Core_PluginExists( "NWNX_Chat" ) ? 1 : 2;
        SetLocalInt( oMod, "RDOnwnxChat", n );
        WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Chat disponible." : "RDO: NWNX Chat NO disponible; no hay radio de voz y la traduccion de idiomas se hace al hablar." );
    }
    return n == 1;
}

// Cambia la vida maxima en nDelta (positivo o negativo) moviendo la vida de los niveles; cada nivel conserva al menos 1.
// Los aumentos van al nivel 1; las reducciones se reparten de abajo hacia arriba.
void RDO_vidaCambiar( object oCriatura, int nDelta );
void RDO_vidaCambiar( object oCriatura, int nDelta ) {
    if( nDelta > 0 ) {
        NWNX_Creature_SetMaxHitPointsByLevel( oCriatura, 1, NWNX_Creature_GetMaxHitPointsByLevel( oCriatura, 1 ) + nDelta );
        return;
    }
    int nPorQuitar = -nDelta;
    int nHD = GetHitDice( oCriatura );
    int i;
    for( i = 1; i <= nHD && nPorQuitar > 0; i++ ) {
        int nActual = NWNX_Creature_GetMaxHitPointsByLevel( oCriatura, i );
        int nQuitar = nActual - 1;
        if( nQuitar > nPorQuitar )
            nQuitar = nPorQuitar;
        if( nQuitar > 0 ) {
            NWNX_Creature_SetMaxHitPointsByLevel( oCriatura, i, nActual - nQuitar );
            nPorQuitar -= nQuitar;
        }
    }
}
