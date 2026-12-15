/************************ Aviso de reinicio por actualizacion ************************
El contenedor "actualizador" escribe en la base de datos de campana "rdo_servidor"
(tabla reinicio) la hora en que va a reiniciar el servidor. Desde el heartbeat de cada
personaje se lee esa hora cada 30 segundos y se le avisa al jugador una vez por minuto.
Solo muestra mensajes: no guarda ni cambia nada.

Uso: en heartbeat_inc, dentro de heartbeat_ejecutar (heartbeat de cada PJ, cada 6 segundos):
    #include "aviso_reinicio"
    ...
    AvisoReinicio_heartbeatPJ( oPC );
*************************************************************************************/

const string AVISO_REINICIO_DB = "rdo_servidor";

void AvisoReinicio_heartbeatPJ( object oPC );
void AvisoReinicio_heartbeatPJ( object oPC ) {
    // consultar solo cada 5 heartbeats del personaje (30 segundos)
    int nTick = GetLocalInt( oPC, "AR_TICK" ) + 1;
    if( nTick >= 5 )
        nTick = 0;
    SetLocalInt( oPC, "AR_TICK", nTick );
    if( nTick != 0 )
        return;

    sqlquery q = SqlPrepareQueryCampaign( AVISO_REINICIO_DB,
        "SELECT hora - CAST(strftime('%s','now') AS INTEGER) FROM reinicio WHERE id = 1" );
    if( !SqlStep( q ) ) {
        DeleteLocalInt( oPC, "AR_MINUTO" ); // no hay reinicio pendiente
        return;
    }

    int nMinutos = ( SqlGetInt( q, 0 ) + 59 ) / 60;
    if( nMinutos < 1 )
        nMinutos = 1;
    if( nMinutos == GetLocalInt( oPC, "AR_MINUTO" ) )
        return; // a este jugador ya se le aviso este minuto
    SetLocalInt( oPC, "AR_MINUTO", nMinutos );

    string sMensaje;
    if( nMinutos <= 1 )
        sMensaje = "El servidor se reiniciará en menos de un minuto para actualizarse.";
    else
        sMensaje = "El servidor se reiniciará en " + IntToString( nMinutos ) + " minutos para actualizarse.";
    // solo texto flotante: tambien queda escrito en el chat, asi que con SendMessageToPC salia dos veces
    FloatingTextStringOnCreature( sMensaje, oPC, FALSE );
}
