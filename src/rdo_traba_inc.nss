// (12/2026) Puertas de paso y objetos de uso comun (tablones, carteles, sillas, forjas...): nadie los puede trabar.
// Un objeto trabado no dispara su OnUsed, asi que un jugador con Abrir Cerraduras podia dejar fuera de servicio un tablon o una tienda.
// Se llama al cargar el modulo por cada objeto de cada area (QST_grafoArea) y al crear los tablones de subasta (sub_load).
// Si igual se lo traba por otro medio que dispare el evento, rdo_notrabar lo destraba en el momento.

void RDO_noTrabar( object o );
void RDO_noTrabar( object o ) {
    int nTipo = GetObjectType( o );
    int nEvento;
    if( nTipo == OBJECT_TYPE_DOOR ) {
        if( !GetIsObjectValid( GetTransitionTarget( o ) ) )
            return; // puertas interiores (habitaciones de posada, etc.): se siguen pudiendo trabar
        nEvento = EVENT_SCRIPT_DOOR_ON_LOCK;
    }
    else if( nTipo == OBJECT_TYPE_PLACEABLE ) {
        if( !GetUseableFlag( o ) || GetEventScript( o, EVENT_SCRIPT_PLACEABLE_ON_CLOSED ) == "ctn_onclose" )
            return; // ctn_onclose: contenedores pensados para que el jugador los trabe
        nEvento = EVENT_SCRIPT_PLACEABLE_ON_LOCK;
    }
    else
        return;
    // lo que ya empieza trabado, usa llave o tiene su propio evento (mazmorras rw_*) queda como esta
    if( GetLocked( o ) || GetLockKeyTag( o ) != "" || GetEventScript( o, nEvento ) != "" )
        return;
    SetLockLockable( o, FALSE );
    SetEventScript( o, nEvento, "rdo_notrabar" );
}
