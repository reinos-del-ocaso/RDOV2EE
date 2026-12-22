// (12/2026) La CA de las armas dobles cuenta como CA de ESCUDO.
// El juego trata la propiedad de CA en un arma como desvio (no apila con el anillo). Mientras el arma
// esta equipada se le quita la propiedad y se aplica un efecto de CA de escudo; al quitarla se repone.

const string CaArma_VN  = "RdO_CAEscudo";  // local del item: CA guardada mientras esta equipado
const string CaArma_TAG = "RDO_CA_ARMA";   // tag del efecto en el PJ

int CaArma_esDoble( object oItem );
int CaArma_esDoble( object oItem ) {
    int nBase = GetBaseItemType( oItem );
    return nBase == BASE_ITEM_DOUBLEAXE || nBase == BASE_ITEM_DIREMACE || nBase == BASE_ITEM_TWOBLADEDSWORD;
}

// Pone o quita " (CA de escudo)" en el nombre de un arma doble, segun tenga CA o no.
const string CaArma_SUFIJO = " (CA de escudo)";
void CaArma_marcarNombre( object oItem, int bTieneCA );
void CaArma_marcarNombre( object oItem, int bTieneCA ) {
    if( !CaArma_esDoble( oItem ) )
        return;
    string sNombre = GetName( oItem );
    int nPos = FindSubString( sNombre, CaArma_SUFIJO );
    if( bTieneCA && nPos < 0 )
        SetName( oItem, sNombre + CaArma_SUFIJO );
    else if( !bTieneCA && nPos >= 0 )
        SetName( oItem, GetStringLeft( sNombre, nPos ) + GetStringRight( sNombre, GetStringLength( sNombre ) - nPos - GetStringLength( CaArma_SUFIJO ) ) );
}

// Saca la propiedad de CA del item (si la tiene) y recuerda su valor. Devuelve la CA del item.
int CaArma_guardar( object oItem );
int CaArma_guardar( object oItem ) {
    int nProp = 0;
    itemproperty ip = GetFirstItemProperty( oItem );
    while( GetIsItemPropertyValid( ip ) ) {
        if( GetItemPropertyType( ip ) == ITEM_PROPERTY_AC_BONUS && GetItemPropertyDurationType( ip ) == DURATION_TYPE_PERMANENT ) {
            if( GetItemPropertyCostTableValue( ip ) > nProp )
                nProp = GetItemPropertyCostTableValue( ip );
            RemoveItemProperty( oItem, ip );
        }
        ip = GetNextItemProperty( oItem );
    }
    if( nProp > 0 ) {
        SetLocalInt( oItem, CaArma_VN, nProp );
        if( GetStringLeft( GetTag( oItem ), 3 ) != "IPS" ) // las del IPS se marcan al identificarlas
            CaArma_marcarNombre( oItem, TRUE ); // armas con CA fija
    } else
        nProp = GetLocalInt( oItem, CaArma_VN );
    return nProp;
}

// Deja el efecto de escudo del PJ igual a nCA (0 = sin efecto). No hace nada si ya esta bien.
void CaArma_ponerEfecto( object oPC, int nCA );
void CaArma_ponerEfecto( object oPC, int nCA ) {
    int bEsta = FALSE;
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == CaArma_TAG ) {
            if( nCA > 0 && GetLocalInt( oPC, CaArma_TAG ) == nCA && !bEsta )
                bEsta = TRUE;
            else
                RemoveEffect( oPC, e );
        }
        e = GetNextEffect( oPC );
    }
    SetLocalInt( oPC, CaArma_TAG, nCA );
    if( nCA > 0 && !bEsta )
        ApplyEffectToObject( DURATION_TYPE_PERMANENT,
            TagEffect( SupernaturalEffect( EffectACIncrease( nCA, AC_SHIELD_ENCHANTMENT_BONUS ) ), CaArma_TAG ), oPC );
}

// OnEquip (despues del IPS) y heartbeat: ajusta segun lo que tenga en la mano.
void CaArma_sincronizar( object oPC );
void CaArma_sincronizar( object oPC ) {
    object oArma = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC );
    int nCA = 0;
    if( GetIsObjectValid( oArma ) && CaArma_esDoble( oArma ) )
        nCA = CaArma_guardar( oArma );
    CaArma_ponerEfecto( oPC, nCA );
}

// OnUnequip, ANTES del IPS (que puede ocultar las propiedades de un item sin identificar).
void CaArma_alDesequipar( object oPC, object oItem );
void CaArma_alDesequipar( object oPC, object oItem ) {
    if( !CaArma_esDoble( oItem ) )
        return;
    int nCA = GetLocalInt( oItem, CaArma_VN );
    if( nCA > 0 ) {
        if( !GetItemHasItemProperty( oItem, ITEM_PROPERTY_AC_BONUS ) )
            AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyACBonus( nCA ), oItem );
        DeleteLocalInt( oItem, CaArma_VN );
    }
    CaArma_ponerEfecto( oPC, 0 );
}
