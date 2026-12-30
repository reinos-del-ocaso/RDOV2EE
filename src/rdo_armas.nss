// rdo_armas - (12/2026) Al aparecer (nw_c2_default9): mira que armas lleva y con cual ataca mejor. Se calcula una sola vez.
// Local RDOarma: 1 = mejor cuerpo a cuerpo, 2 = mejor a distancia, 0 = no tiene con que disparar.
// La usa la IA (j_inc_generic_ai): el de distancia dispara mientras no tenga a nadie encima; el de cuerpo a cuerpo,
// solo si esta inmovilizado y no llega (nw_c2_defaultb lo hace reaccionar al hechizo).

#include "rdo_atq_inc"

// bonificador del arma: foco + el mayor entre mejora y ataque
int RDO_bonoArma( object oArma ) {
    int nBono = 0;
    itemproperty ip = GetFirstItemProperty( oArma );
    while( GetIsItemPropertyValid( ip ) ) {
        int nTipo = GetItemPropertyType( ip );
        if( ( nTipo == ITEM_PROPERTY_ENHANCEMENT_BONUS || nTipo == ITEM_PROPERTY_ATTACK_BONUS ) && GetItemPropertyCostTableValue( ip ) > nBono )
            nBono = GetItemPropertyCostTableValue( ip );
        ip = GetNextItemProperty( oArma );
    }
    string sFoco = Get2DAString( "baseitems", "WeaponFocusFeat", GetBaseItemType( oArma ) );
    if( sFoco != "" && GetHasFeat( StringToInt( sFoco ), OBJECT_SELF ) )
        nBono++;
    return nBono;
}

// dano medio por disparo: dados del arma, mas la fuerza que deja sumar un arco compuesto (Mighty) o la arrojadiza
int RDO_danoDisparo( object oArma ) {
    int nBase = GetBaseItemType( oArma ), nFue = GetAbilityModifier( ABILITY_STRENGTH );
    int nDano = StringToInt( Get2DAString( "baseitems", "NumDice", nBase ) ) *
                ( StringToInt( Get2DAString( "baseitems", "DieToRoll", nBase ) ) + 1 ) / 2;
    if( nBase == BASE_ITEM_DART || nBase == BASE_ITEM_SHURIKEN || nBase == BASE_ITEM_THROWINGAXE || nBase == BASE_ITEM_SLING )
        nDano += nFue;
    else {
        itemproperty ip = GetFirstItemProperty( oArma );
        while( GetIsItemPropertyValid( ip ) ) {
            if( GetItemPropertyType( ip ) == ITEM_PROPERTY_MIGHTY ) {
                int nTope = GetItemPropertyCostTableValue( ip );
                nDano += nFue < nTope ? nFue : nTope;
            }
            ip = GetNextItemProperty( oArma );
        }
    }
    return nDano < 1 ? 1 : nDano;
}

// Munición que lleva en la mochila: 1 flechas, 2 virotes, 4 balas. Se mira ANTES de recorrer las armas: el juego tiene un
// solo cursor de inventario por criatura, y recorrerlo adentro del otro recorrido lo hacía volver atrás sin fin
// (TOO MANY INSTRUCTIONS en las criaturas con arma a distancia y la munición en la mochila).
int RDO_municionMochila() {
    int nHay = 0;
    object oItem = GetFirstItemInInventory();
    while( GetIsObjectValid( oItem ) ) {
        int nTipo = GetBaseItemType( oItem );
        if( nTipo == BASE_ITEM_ARROW ) nHay = nHay | 1;
        else if( nTipo == BASE_ITEM_BOLT ) nHay = nHay | 2;
        else if( nTipo == BASE_ITEM_BULLET ) nHay = nHay | 4;
        oItem = GetNextItemInInventory();
    }
    return nHay;
}

int RDO_hayMunicion( int nBase, int nMochila ) {
    int nBit, nSlot;
    if( nBase == BASE_ITEM_LONGBOW || nBase == BASE_ITEM_SHORTBOW ) { nBit = 1; nSlot = INVENTORY_SLOT_ARROWS; }
    else if( nBase == BASE_ITEM_LIGHTCROSSBOW || nBase == BASE_ITEM_HEAVYCROSSBOW ) { nBit = 2; nSlot = INVENTORY_SLOT_BOLTS; }
    else if( nBase == BASE_ITEM_SLING ) { nBit = 4; nSlot = INVENTORY_SLOT_BULLETS; }
    else return TRUE; // arrojadizas
    return GetIsObjectValid( GetItemInSlot( nSlot ) ) || ( nMochila & nBit );
}

void main() {
    int nFue = GetAbilityModifier( ABILITY_STRENGTH ), nDes = GetAbilityModifier( ABILITY_DEXTERITY );
    int nCuerpo = GetHasFeat( FEAT_WEAPON_FINESSE ) && nDes > nFue ? nDes : nFue;
    int nBonoCuerpo = 0, nDist = -100;
    int nMochila = RDO_municionMochila();
    object oMano = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND );
    object oItem = GetIsObjectValid( oMano ) ? oMano : GetFirstItemInInventory();
    int bMano = GetIsObjectValid( oMano );
    while( GetIsObjectValid( oItem ) ) {
        int nBase = GetBaseItemType( oItem );
        // arma = tipo de dano 1..4 y dados propios (armaduras, escudos, varitas y demas tienen "0" o nada)
        if( StringToInt( Get2DAString( "baseitems", "WeaponType", nBase ) ) > 0 &&
            StringToInt( Get2DAString( "baseitems", "NumDice", nBase ) ) > 0 ) {
            if( GetWeaponRanged( oItem ) ) {
                if( RDO_hayMunicion( nBase, nMochila ) ) {
                    if( RDO_danoDisparo( oItem ) > GetLocalInt( OBJECT_SELF, "RDOdanoArco" ) )
                        SetLocalInt( OBJECT_SELF, "RDOdanoArco", RDO_danoDisparo( oItem ) );
                    int nTira = RDO_modTiro( OBJECT_SELF, oItem ) + RDO_bonoArma( oItem );
                    if( nTira > nDist )
                        nDist = nTira;
                }
            } else {
                SetLocalInt( OBJECT_SELF, "RDOmano", TRUE );
                if( RDO_bonoArma( oItem ) > nBonoCuerpo )
                    nBonoCuerpo = RDO_bonoArma( oItem );
            }
        }
        if( bMano ) {
            bMano = FALSE;
            oItem = GetFirstItemInInventory();
        } else
            oItem = GetNextItemInInventory();
    }
    if( nDist > -100 )
        SetLocalInt( OBJECT_SELF, "RDOarma", nDist > nCuerpo + nBonoCuerpo ? 2 : 1 );
}
