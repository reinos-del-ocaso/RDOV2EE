// (12/2026) Tributo de los bancos sobre los depositos. Nada hasta "desde"; ahi 3%, sube parejo hasta 50% en el doble y
// queda en 50%. Cada moneda paga la tasa del tramo en el que entra, asi partir el deposito casi no cambia el total.
// Cuenta personal: desde 50.000. Cuenta de gremio: desde 1.000.000.
const int KPB_TRIBUTO_PERSONAL = 50000;
const int KPB_TRIBUTO_GREMIO   = 1000000;

// Tributo acumulado de la rampa hasta un saldo dado.
float KPB_rampa( int nSaldo, int nDesde );
float KPB_rampa( int nSaldo, int nDesde ) {
    int x = nSaldo - nDesde;
    if( x <= 0 )
        return 0.0;
    if( x > nDesde )
        x = nDesde;
    float f = IntToFloat( x );
    return 0.03 * f + 0.47 * f * f / ( 2.0 * IntToFloat( nDesde ) );
}

// Tributo por depositar nDeposito en una cuenta con nSaldo.
int KPB_tributoDe( int nSaldo, int nDeposito, int nDesde );
int KPB_tributoDe( int nSaldo, int nDeposito, int nDesde ) {
    int nDespues = nSaldo + nDeposito;
    int nHasta = 2 * nDesde;
    int nAlto = ( nDespues > nHasta ? nDespues - nHasta : 0 ) - ( nSaldo > nHasta ? nSaldo - nHasta : 0 );
    return FloatToInt( KPB_rampa( nDespues, nDesde ) - KPB_rampa( nSaldo, nDesde ) ) + nAlto / 2;
}
