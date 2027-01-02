// (12/2026) Karak Kadrim: facciones propias (contempladores, golems y Kadrim, en Repute.fac)
// Cambia de faccion copiando la de una criatura del blueprint dado, que se borra enseguida.
void KK_faccion( object criatura, string blueprint );
void KK_faccion( object criatura, string blueprint ) {
    object modelo = CreateObject( OBJECT_TYPE_CREATURE, blueprint, GetLocation( criatura ) );
    if( !GetIsObjectValid( modelo ) )
        return;
    ChangeFaction( criatura, modelo );
    SetPlotFlag( modelo, FALSE );
    DestroyObject( modelo );
}
