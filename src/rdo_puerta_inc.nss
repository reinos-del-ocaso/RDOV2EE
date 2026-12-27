// (12/2026) Puertas de una sola mano: si se llego por una transicion y la puerta de llegada esta trabada (p. ej. el faro),
// se destraba para poder volver. La llama RS_onPcEntersArea; RDOareaPrev es la ultima area en la que entro el PJ.

void RDO_puertaDestrabar( object pc, object area, object oAntes );
void RDO_puertaDestrabar( object pc, object area, object oAntes ) {
    if( GetArea( pc ) != area )
        return;
    int i;
    for( i = 1; i <= 3; i++ ) {
        object o = GetNearestObject( OBJECT_TYPE_DOOR, pc, i );
        if( !GetIsObjectValid( o ) || GetDistanceBetween( pc, o ) > 5.0 )
            return;
        object t = GetTransitionTarget( o );
        if( GetLocked( o ) && GetIsObjectValid( t ) && GetArea( t ) == oAntes ) {
            SetLocked( o, FALSE );
            return;
        }
    }
}

void RDO_puertaVuelta( object pc, object area );
void RDO_puertaVuelta( object pc, object area ) {
    object oAntes = GetLocalObject( pc, "RDOareaPrev" );
    SetLocalObject( pc, "RDOareaPrev", area );
    if( GetIsObjectValid( oAntes ) && oAntes != area )
        DelayCommand( 1.0, RDO_puertaDestrabar( pc, area, oAntes ) );
}
