// (12/2026) Grupo de spawn: cada punto donde un SGE genera criaturas es un grupo (RS_marcarCriatura pone RDOgrupo).
// Los pedidos de ayuda y los avisos solo llegan a los del mismo grupo; los invocados van con el de su amo.
int RDO_mismoGrupo( object a, object b );
int RDO_mismoGrupo( object a, object b ) {
    if( GetIsObjectValid( GetMaster( a ) ) )
        a = GetMaster( a );
    if( GetIsObjectValid( GetMaster( b ) ) )
        b = GetMaster( b );
    return GetLocalString( a, "RDOgrupo" ) == GetLocalString( b, "RDOgrupo" ); // las puestas a mano: entre ellas
}
