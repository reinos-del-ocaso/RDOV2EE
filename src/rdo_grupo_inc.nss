// (12/2026) Grupo de spawn: cada grupo que genera un SGE recibe un numero al azar (RS_marcarCriatura, RDOgrupo).
// Los pedidos de ayuda y los avisos solo llegan a los del mismo grupo; los invocados van con el de su amo.
int RDO_mismoGrupo( object a, object b );
int RDO_mismoGrupo( object a, object b ) {
    if( GetIsObjectValid( GetMaster( a ) ) )
        a = GetMaster( a );
    if( GetIsObjectValid( GetMaster( b ) ) )
        b = GetMaster( b );
    return GetLocalInt( a, "RDOgrupo" ) == GetLocalInt( b, "RDOgrupo" ); // 0 = puestas a mano: entre ellas
}
