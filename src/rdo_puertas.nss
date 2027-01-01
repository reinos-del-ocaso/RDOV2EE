// (12/2026) Puertas al azar: no siempre todas cerradas. Pedido del responsable.
// 1d100 = porcentaje de puertas que quedan cerradas; el resto se abren. Se sortea al cargar el mapa y de nuevo
// cada vez que se borra el spawn (RS_Area_clean). OBJECT_SELF = area.
// Solo en mapas con CR (variable de area "Cr" > 0) y 3 o mas puertas sorteables. Variable de area
// "RDOpuertasDado": N = usar 1dN aunque tenga menos puertas; -1 = no tocar nunca.
// Nunca toca pasos (transiciones y puertas "RW_", o sea la puerta para volver), puertas plot ni las que piden llave.
#include "rdo_ruta_inc"

void main()
{
    object oArea = OBJECT_SELF;
    int nDado = GetLocalInt( oArea, "RDOpuertasDado" );
    if( nDado < 0 || GetLocalInt( oArea, "RDOpuertasHechas" ) || RUTA_marcada( oArea ) // camino de mision abierto
        || GetLocalInt( oArea, "Cr" ) <= 0 ) // sin CR (0) no se toca; si una mision lo apaga, se sortea despues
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

    if( nDado == 0 )
    {
        if( n < 3 )
            return;
        nDado = 100;
    }

    int nPct = Random( nDado ) + 1;
    int nAbrir = n - ( n * nPct + 50 ) / 100;

    // sortea cuales se abren
    while( nAbrir-- > 0 && n > 0 )
    {
        int i = Random( n );
        object oPuerta = GetLocalObject( oArea, "RDOpuerta" + IntToString( i ) );
        SetLocalObject( oArea, "RDOpuerta" + IntToString( i ), GetLocalObject( oArea, "RDOpuerta" + IntToString( --n ) ) );
        if( GetLocked( oPuerta ) )
            SetLocalInt( oPuerta, "RDOtrabada", TRUE ); // para volver a trabarla si le toca cerrada
        SetLocked( oPuerta, FALSE );
        if( GetIsTrapped( oPuerta ) )
            SetTrapDisabled( oPuerta );
        AssignCommand( oPuerta, PlayAnimation( ANIMATION_DOOR_OPEN1 ) );
        SetLocalInt( oPuerta, "RDOpuertaEstado", 1 ); // los scripts de autocierre lo respetan (rdo_ruta_inc)
    }

    // las que quedan: cerradas aunque vinieran abiertas de un recorrido anterior
    while( n-- > 0 )
    {
        object oCerrada = GetLocalObject( oArea, "RDOpuerta" + IntToString( n ) );
        if( GetIsOpen( oCerrada ) )
            AssignCommand( oCerrada, PlayAnimation( ANIMATION_DOOR_CLOSE ) );
        if( GetLocalInt( oCerrada, "RDOtrabada" ) )
            SetLocked( oCerrada, TRUE );
        if( GetLocked( oCerrada ) )
            SetLocalInt( oCerrada, "RDOtrabada", TRUE ); // si la destraban, el proximo sorteo puede volver a trabarla
        SetLocalInt( oCerrada, "RDOpuertaEstado", GetLocked( oCerrada ) ? 3 : 2 );
    }
}
