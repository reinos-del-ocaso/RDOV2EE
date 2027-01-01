// (12/2026) Arma inteligente: en lugar del Ego compara su nivel con la fama del portador (3, 5 o 10).
// Si no llega, el arma lo menosprecia y no se deja empuñar. Sin tirada.
// Lo llama mod_onequip (OBJECT_SELF = el PJ). Deja la local RDOarmaRechaza para que no se cobre el cambio de arma.
#include "ips_property_inc"
#include "qst_inc"
#include "rdo_arma_nom_inc"

// Insiste hasta que el arma salga de la mano (el PJ puede estar ocupado o aturdido)
void ArmaIntel_soltar( object oArma, int nIntentos ) {
    object oPC = OBJECT_SELF;
    if( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC ) != oArma && GetItemInSlot( INVENTORY_SLOT_LEFTHAND, oPC ) != oArma )
        return;
    ClearAllActions();
    ActionUnequipItem( oArma );
    if( nIntentos > 0 )
        DelayCommand( 1.0, ArmaIntel_soltar( oArma, nIntentos - 1 ) );
}

void main() {
    object oPC = OBJECT_SELF;
    DeleteLocalInt( oPC, "RDOarmaRechaza" );
    object oArma = GetPCItemLastEquipped();
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) || !IPS_Item_getIsAdept( oArma ) )
        return;
    string sDesc = IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_INTELLIGENT_WEAPON, oArma );
    if( sDesc == "" )
        return;
    int nRequiere = IPS_ArmaInteligente_famaRequerida( 99 - StringToInt( GetSubString( sDesc, 2, 2 ) ) );
    if( QST_nivelFama( QST_getFama( oPC ) ) >= nRequiere ) {
        SetLocalInt( oPC, "RDOarmaIntel", TRUE ); // el latido solo revisa los poderes de quien tiene esta marca
        SetLocalObject( oPC, "RDOarmaNueva", oArma ); // la primera vez se presenta
        DelayCommand( 1.5, ExecuteScript( "rdo_arma_habla", oPC ) );
        return;
    }

    string sLinea;
    switch( Random( 7 ) ) {
        case 0: sLinea = "No, no. No pienso dejarme empuñar por alguien tan común como tú."; break;
        case 1: sLinea = "¿Tú? ¿Y quién te conoce? Suéltame ahora mismo."; break;
        case 2: sLinea = "He servido a héroes. No voy a rebajarme a esto."; break;
        case 3: sLinea = "Vuelve cuando alguien cante tus hazañas. Hasta entonces, no me toques."; break;
        case 4: sLinea = "No tienes aventuras suficientes para empuñarme."; break;
        case 5: sLinea = "Todavía no has vivido lo bastante para usarme. Vuelve cuando tengas algo que contar."; break;
        default: sLinea = "Qué atrevimiento. Aparta esas manos vulgares."; break;
    }
    sLinea = GetName( oArma ) + ": " + ArmaIntel_dirigida( oPC, sLinea );
    FloatingTextStringOnCreature( sLinea, oPC, FALSE );
    SendMessageToPC( oPC, sLinea );
    SetLocalInt( oPC, "RDOarmaRechaza", TRUE );
    DelayCommand( 0.1, ArmaIntel_soltar( oArma, 12 ) );
}
