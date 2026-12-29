// qst_car_bloq - OnBlocked de la gente de la carreta y de los ladrones (qst_car_inc): se corren hacia cualquier lado y
// reintentan la orden que tenian (CARorden 1 = ir a CARdest, 2 = atacar a CARblanco).
void main() {
    int nOrden = GetLocalInt( OBJECT_SELF, "CARorden" );
    if( !nOrden || GetLocalInt( OBJECT_SELF, "CARbloq" ) || GetLocalInt( GetArea( OBJECT_SELF ), "CARfase" ) != 1 )
        return;
    SetLocalInt( OBJECT_SELF, "CARbloq", TRUE ); // no repetir mientras se corre
    DelayCommand( 2.0, DeleteLocalInt( OBJECT_SELF, "CARbloq" ) );
    int bTrabado = !GetCommandable(); // la gente de la carreta no acepta ordenes fuera del pulso
    SetCommandable( TRUE );
    ClearAllActions( TRUE );
    object oTraba = GetBlockingDoor();
    if( GetObjectType( oTraba ) == OBJECT_TYPE_DOOR && !GetLocked( oTraba ) )
        ActionOpenDoor( oTraba );
    float fAng = IntToFloat( Random( 360 ) );
    vector v = GetPosition( OBJECT_SELF ) + Vector( cos( fAng ) * 3.0, sin( fAng ) * 3.0, 0.0 );
    ActionMoveToLocation( Location( GetArea( OBJECT_SELF ), v, fAng ), TRUE );
    if( nOrden == 1 )
        ActionMoveToLocation( GetLocalLocation( OBJECT_SELF, "CARdest" ), GetLocalInt( OBJECT_SELF, "CARcorre" ) );
    else
        ActionAttack( GetLocalObject( OBJECT_SELF, "CARblanco" ) );
    if( bTrabado )
        SetCommandable( FALSE );
}
