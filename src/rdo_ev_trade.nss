// Oro en la ventana de intercambio entre jugadores (12/2026). NWNX_ON_BARTER_START_AFTER y NWNX_ON_BARTER_END_AFTER (ver rdo_ev_init).
// OBJECT_SELF = el PJ que inicio el intercambio. El oro ofrecido pasaba como oro nativo, sin bolsa ni balanza de intercambio.
// Al empezar se anota el oro de cada uno; al cerrarse el trueque, lo que un PJ entrego se le da al otro en una bolsa del sistema
// a nombre del dador (CIB_Oro_adquirir la convierte en oro y ajusta las balanzas, igual que al recoger una bolsa).
#include "nwnx_events"
#include "cib_oro"

const string RDO_TRADE_ORO_VN = "RDOtradeOro"; // oro al empezar + 1 (0 = sin anotar)
const float RDO_TRADE_ESPERA = 0.5;            // para que el motor termine de mover el oro

// Cuanto oro menos tiene oPj que al empezar el intercambio.
int RDO_tradeEntregado( object oPj );
int RDO_tradeEntregado( object oPj ) {
    int nAntes = GetLocalInt( oPj, RDO_TRADE_ORO_VN ) - 1;
    int n = nAntes - GetGold( oPj );
    return ( nAntes >= 0 && n > 0 ) ? n : 0;
}

// Entrega a oReceptor, en una bolsa a nombre de oDador, el monto que este le paso.
void RDO_tradeEntregar( object oDador, object oReceptor, int nMonto );
void RDO_tradeEntregar( object oDador, object oReceptor, int nMonto ) {
    if( nMonto <= 0 )
        return;
    // si el motor llego a darle el oro nativo al receptor, se le retira para no duplicarlo
    int nSobra = GetGold( oReceptor ) - ( GetLocalInt( oReceptor, RDO_TRADE_ORO_VN ) - 1 );
    if( nSobra > nMonto )
        nSobra = nMonto;
    if( nSobra > 0 )
        AssignCommand( oReceptor, TakeGoldFromCreature( nSobra, oReceptor, TRUE ) );
    CIB_Oro_generarEnContenedor( oReceptor, nMonto, FALSE, GetName( oDador, TRUE ), oDador );
    WriteTimestampedLogEntry( "ORO-TRUEQUE: de=" + GetName( oDador, TRUE ) + ", a=" + GetName( oReceptor, TRUE ) + ", monto=" + IntToString( nMonto ) );
}

void RDO_tradeCerrar( object oUno, object oOtro );
void RDO_tradeCerrar( object oUno, object oOtro ) {
    if( GetIsObjectValid( oUno ) && GetIsObjectValid( oOtro ) ) {
        // se calculan los dos montos antes de entregar ninguno
        int nDeUno = RDO_tradeEntregado( oUno );
        int nDeOtro = RDO_tradeEntregado( oOtro );
        RDO_tradeEntregar( oUno, oOtro, nDeUno );
        RDO_tradeEntregar( oOtro, oUno, nDeOtro );
    }
    DeleteLocalInt( oUno, RDO_TRADE_ORO_VN );
    DeleteLocalInt( oOtro, RDO_TRADE_ORO_VN );
}

// (12/2026) Al cancelar, el oro ofrecido puede terminar en el piso (suelto o hecho bolsa por rdo_ev_oro): se le devuelve a su
// dueño. Solo mueve oro que encuentra ahi y que coincide con lo que le falta, asi no puede duplicar.
void RDO_tradeRecuperar( object oPj, int nAntes );
void RDO_tradeRecuperar( object oPj, int nAntes ) {
    if( !GetIsObjectValid( oPj ) )
        return;
    int nFalta = nAntes - GetGold( oPj );
    if( nAntes < 0 || nFalta <= 0 )
        return;
    int n = 1;
    object o = GetNearestObject( OBJECT_TYPE_ITEM, oPj, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oPj ) <= 10.0 ) {
        int nHay = 0;
        if( GetBaseItemType( o ) == BASE_ITEM_GOLD )
            nHay = GetItemStackSize( o );
        else if( GetResRef( o ) == CIB_Oro_item_RR && GetLocalString( o, CIB_Oro_nombrePropietario_VN ) == GetName( oPj ) )
            nHay = GetLocalInt( o, CIB_Oro_monto_VN );
        if( nHay == nFalta && !GetLocalInt( o, "RDOdevuelto" ) ) {
            SetLocalInt( o, "RDOdevuelto", TRUE );
            DestroyObject( o );
            GiveGoldToCreature( oPj, nFalta );
            WriteTimestampedLogEntry( "ORO-TRUEQUE cancelado: devuelto a " + GetName( oPj, TRUE ) + ", monto=" + IntToString( nFalta ) );
            return;
        }
        o = GetNearestObject( OBJECT_TYPE_ITEM, oPj, ++n );
    }
    // no esta en el piso: el motor lo devolvio al inventario y CIB_onAcquire lo saco por nativo
    int nQuitado = GetLocalInt( oPj, "RDOoroQuitado" );
    if( nQuitado > 0 ) {
        DeleteLocalInt( oPj, "RDOoroQuitado" );
        GiveGoldToCreature( oPj, nQuitado < nFalta ? nQuitado : nFalta ); // el dado por script no pasa por OnAcquire
        WriteTimestampedLogEntry( "ORO-TRUEQUE cancelado: repuesto a " + GetName( oPj, TRUE ) + ", monto=" + IntToString( nQuitado < nFalta ? nQuitado : nFalta ) );
        return;
    }
    WriteTimestampedLogEntry( "ORO-TRUEQUE cancelado: a " + GetName( oPj, TRUE ) + " le faltan " + IntToString( nFalta ) + " y no hay oro en el piso" );
}

void main() {
    object oUno = OBJECT_SELF;
    object oOtro = StringToObject( NWNX_Events_GetEventData( "BARTER_TARGET" ) );
    if( !GetIsPC( oUno ) || !GetIsPC( oOtro ) || GetIsDM( oUno ) || GetIsDM( oOtro ) )
        return;
    if( NWNX_Events_GetCurrentEvent() == "NWNX_ON_BARTER_START_AFTER" ) {
        SetLocalInt( oUno, RDO_TRADE_ORO_VN, GetGold( oUno ) + 1 );
        SetLocalInt( oOtro, RDO_TRADE_ORO_VN, GetGold( oOtro ) + 1 );
        SetLocalInt( oUno, "RDOtradeIni", GetGold( oUno ) + 1 ); // este no se ajusta con lo tirado
        SetLocalInt( oOtro, "RDOtradeIni", GetGold( oOtro ) + 1 );
        DeleteLocalInt( oUno, "RDOoroQuitado" );
        DeleteLocalInt( oOtro, "RDOoroQuitado" );
    }
    else if( StringToInt( NWNX_Events_GetEventData( "BARTER_COMPLETE" ) ) )
        DelayCommand( RDO_TRADE_ESPERA, RDO_tradeCerrar( oUno, oOtro ) );
    else {
        // el motor tarda un instante en devolver (o tirar) lo ofrecido
        DelayCommand( 1.0, RDO_tradeRecuperar( oUno, GetLocalInt( oUno, "RDOtradeIni" ) - 1 ) );
        DelayCommand( 1.0, RDO_tradeRecuperar( oOtro, GetLocalInt( oOtro, "RDOtradeIni" ) - 1 ) );
        DeleteLocalInt( oUno, RDO_TRADE_ORO_VN );
        DeleteLocalInt( oOtro, RDO_TRADE_ORO_VN );
    }
}
