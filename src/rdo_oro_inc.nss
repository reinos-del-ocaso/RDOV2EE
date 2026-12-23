// Oro tirado por jugadores con la interfaz del juego (12/2026).
// El motor, al tirar oro al suelo o meterlo en un contenedor, saca el oro del PJ (NWNX_ON_INVENTORY_REMOVE_GOLD_BEFORE) y crea
// un objeto "Gold Piece" (BASE_ITEM_GOLD). Como el evento es el mismo para comprar, el racionador, etc., aqui se detecta por su
// efecto: antes de que el motor termine se anotan los "Gold Piece" cercanos (cantidad actual) y un instante despues se busca uno nuevo
// (o una pila que crecio) con la cantidad sacada. Si aparece, se destruye y se reemplaza por una bolsa de oro del sistema POSEIDO
// (la toma entera quien la agarre, balance de intercambio dador/receptor). Si no aparece (compra, descuento del sistema) no pasa nada.
#include "cib_oro"

const float  RDO_ORO_RADIO = 8.0;    // metros alrededor del PJ donde se busca
const float  RDO_ORO_ESPERA = 0.3;   // segundos hasta mirar si aparecio el oro
const string RDO_ORO_MARCA_VN = "RDOoroV";

// (12/2026) El oro no se guarda en los baules del banco (personal ni de gremio): se devuelve en el acto. TRUE si oItem era oro.
int RDO_oroDevolverDelBaul( object oPj, object oItem );
int RDO_oroDevolverDelBaul( object oPj, object oItem ) {
    if( GetBaseItemType( oItem ) != BASE_ITEM_GOLD )
        return FALSE;
    if( !GetLocalInt( oItem, "RDOdevuelto" ) ) {
        SetLocalInt( oItem, "RDOdevuelto", TRUE );
        SetLocalInt( oItem, "PPISrech", TRUE ); // que no se guarde en el baul
        int nMonto = GetItemStackSize( oItem );
        DestroyObject( oItem );
        GiveGoldToCreature( oPj, nMonto );
        SendMessageToPC( oPj, "No se puede guardar oro en el baúl del banco. Se te devolvió." );
    }
    return TRUE;
}

// Por si el baul no aviso del cambio: mira los baules abiertos cerca (estan bajo el piso, fuera del radio de RDO_oroRecorrer).
int RDO_oroRevisarBaules( object oPj );
int RDO_oroRevisarBaules( object oPj ) {
    int bDevuelto = FALSE;
    int n = 1;
    object o = GetNearestObject( OBJECT_TYPE_PLACEABLE, oPj, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oPj ) <= 20.0 ) {
        if( GetResRef( o ) == "ppis_invis_store" ) {
            object oIt = GetFirstItemInInventory( o );
            while( GetIsObjectValid( oIt ) ) {
                if( RDO_oroDevolverDelBaul( oPj, oIt ) )
                    bDevuelto = TRUE;
                oIt = GetNextItemInInventory( o );
            }
        }
        o = GetNearestObject( OBJECT_TYPE_PLACEABLE, oPj, ++n );
    }
    return bDevuelto;
}

// Recorre los "Gold Piece" del suelo y de los contenedores cercanos. nMonto == 0 => solo anota su cantidad actual.
// Con nMonto > 0 reemplaza el primero nuevo (o el que crecio en nMonto) por una bolsa del sistema. Devuelve TRUE si reemplazo.
int RDO_oroRecorrer( object oPj, int nMonto );
int RDO_oroRecorrer( object oPj, int nMonto ) {
    object o = GetFirstObjectInShape( SHAPE_SPHERE, RDO_ORO_RADIO, GetLocation( oPj ), FALSE, OBJECT_TYPE_ITEM | OBJECT_TYPE_PLACEABLE );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_ITEM ) {
            if( GetBaseItemType( o ) == BASE_ITEM_GOLD ) {
                int nPila = GetItemStackSize( o );
                int nAntes = GetLocalInt( o, RDO_ORO_MARCA_VN );
                if( nMonto == 0 )
                    SetLocalInt( o, RDO_ORO_MARCA_VN, nPila );
                else if( nAntes == 0 && nPila == nMonto ) {
                    location lSitio = GetLocation( o );
                    DestroyObject( o );
                    CIB_Oro_generarEnSuelo( lSitio, nMonto, CIB_Oro_Estado_POSEIDO, GetName( oPj ), oPj );
                    WriteTimestampedLogEntry( "ORO-TIRADO suelo: pj=" + GetName( oPj ) + ", monto=" + IntToString( nMonto ) );
                    return TRUE;
                }
            }
        }
        else if( GetHasInventory( o ) && GetResRef( o ) != "ppis_invis_store" ) {
            object oIt = GetFirstItemInInventory( o );
            while( GetIsObjectValid( oIt ) ) {
                if( GetBaseItemType( oIt ) == BASE_ITEM_GOLD ) {
                    int nPila2 = GetItemStackSize( oIt );
                    int nAntes2 = GetLocalInt( oIt, RDO_ORO_MARCA_VN );
                    if( nMonto == 0 )
                        SetLocalInt( oIt, RDO_ORO_MARCA_VN, nPila2 );
                    else if( nAntes2 == 0 && nPila2 == nMonto ) {
                        DestroyObject( oIt );
                        CIB_Oro_generarEnContenedor( o, nMonto, FALSE, GetName( oPj ), oPj );
                        WriteTimestampedLogEntry( "ORO-TIRADO contenedor: pj=" + GetName( oPj ) + ", monto=" + IntToString( nMonto ) + ", en=" + GetTag( o ) );
                        return TRUE;
                    }
                    else if( nAntes2 > 0 && nPila2 - nAntes2 == nMonto ) { // se sumo a una pila que ya habia
                        SetItemStackSize( oIt, nAntes2 );
                        CIB_Oro_generarEnContenedor( o, nMonto, FALSE, GetName( oPj ), oPj );
                        WriteTimestampedLogEntry( "ORO-TIRADO contenedor (pila): pj=" + GetName( oPj ) + ", monto=" + IntToString( nMonto ) + ", en=" + GetTag( o ) );
                        return TRUE;
                    }
                }
                oIt = GetNextItemInInventory( o );
            }
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, RDO_ORO_RADIO, GetLocation( oPj ), FALSE, OBJECT_TYPE_ITEM | OBJECT_TYPE_PLACEABLE );
    }
    return FALSE;
}

void RDO_oroResolver( object oPj, int nMonto );
void RDO_oroResolver( object oPj, int nMonto ) {
    if( GetIsObjectValid( oPj ) && !RDO_oroRevisarBaules( oPj ) && RDO_oroRecorrer( oPj, nMonto ) )
        CIB_Oro_ajustarTrueque( oPj, -nMonto ); // (12/2026) lo tirado no cuenta como entregado en un intercambio
}
