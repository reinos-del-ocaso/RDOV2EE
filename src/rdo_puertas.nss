// (12/2026) Puertas al azar: no siempre todas cerradas. Pedido del responsable.
// Variable de area "RDOpuertasDado" (100): 1dN = porcentaje de puertas que quedan cerradas; el resto se abren.
// Una vez por carga del mapa (reinicio del modulo o recorrido nuevo de RandomWay). OBJECT_SELF = area.
// No toca pasos (transiciones y puertas "RW_"), puertas plot ni las que piden llave.
void main()
{
    object oArea = OBJECT_SELF;
    int nDado = GetLocalInt( oArea, "RDOpuertasDado" );
    if( nDado <= 0 || GetLocalInt( oArea, "RDOpuertasHechas" ) )
        return;
    SetLocalInt( oArea, "RDOpuertasHechas", TRUE );

    int n = 0;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) )
    {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR && GetStringLeft( GetTag( o ), 3 ) != "RW_"
            && !GetIsObjectValid( GetTransitionTarget( o ) ) && !GetPlotFlag( o ) && !GetLockKeyRequired( o ) )
            SetLocalObject( oArea, "RDOpuerta" + IntToString( n++ ), o );
        o = GetNextObjectInArea( oArea );
    }

    int nPct = Random( nDado ) + 1;
    int nAbrir = n - ( n * nPct + 50 ) / 100;

    // sortea cuales se abren
    while( nAbrir-- > 0 && n > 0 )
    {
        int i = Random( n );
        object oPuerta = GetLocalObject( oArea, "RDOpuerta" + IntToString( i ) );
        SetLocalObject( oArea, "RDOpuerta" + IntToString( i ), GetLocalObject( oArea, "RDOpuerta" + IntToString( --n ) ) );
        SetLocked( oPuerta, FALSE );
        if( GetIsTrapped( oPuerta ) )
            SetTrapDisabled( oPuerta );
        AssignCommand( oPuerta, PlayAnimation( ANIMATION_DOOR_OPEN1 ) );
    }

    // las que quedan: cerradas aunque vinieran abiertas de un recorrido anterior
    while( n-- > 0 )
    {
        object oCerrada = GetLocalObject( oArea, "RDOpuerta" + IntToString( n ) );
        if( GetIsOpen( oCerrada ) )
            AssignCommand( oCerrada, PlayAnimation( ANIMATION_DOOR_CLOSE ) );
    }
}
