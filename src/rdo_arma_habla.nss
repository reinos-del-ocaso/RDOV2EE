// (12/2026) La primera vez que alguien empuña un arma inteligente que lo acepta, ella se presenta en una conversación
// (rdo_arma.dlg): su nombre, quién es y qué sabe hacer. Una vez por arma y personaje. Lo lanza rdo_arma_intel al
// equiparla (OBJECT_SELF = el PJ); si la rechaza no llega aquí y no dice su nombre. Si la forja la cambió de arma,
// primero se queja (RDOarmaCuerpo).
#include "ips_property_inc"
#include "rdo_arma_nom_inc"

void main() {
    object oPC = OBJECT_SELF;
    object oArma = GetLocalObject( oPC, "RDOarmaNueva" );
    if( !GetIsObjectValid( oArma ) || ( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC ) != oArma && GetItemInSlot( INVENTORY_SLOT_LEFTHAND, oPC ) != oArma ) || ( GetLocalString( oArma, "RDOarmaConoce" ) == GetName( oPC ) && !GetLocalInt( oArma, "RDOarmaCuerpo" ) ) )
        return;
    string sDesc = IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_INTELLIGENT_WEAPON, oArma );
    if( sDesc == "" )
        return;
    // no interrumpe un combate ni otra conversación: espera
    if( !GetIsObjectValid( GetArea( oPC ) ) || GetIsInCombat( oPC ) || IsInConversation( oPC ) || GetIsDead( oPC ) ) {
        DelayCommand( 6.0, ExecuteScript( "rdo_arma_habla", oPC ) );
        return;
    }
    int bCuerpo = GetLocalInt( oArma, "RDOarmaCuerpo" );
    int bConoce = GetLocalString( oArma, "RDOarmaConoce" ) == GetName( oPC );
    SetLocalString( oArma, "RDOarmaConoce", GetName( oPC ) );
    DeleteLocalInt( oArma, "RDOarmaCuerpo" );
    int nNivel = 99 - StringToInt( GetSubString( sDesc, 2, 2 ) );
    string sSaludo = "*Una voz surge de " + GetName( oArma ) + "*\n\n";
    if( bCuerpo )
        sSaludo += ArmaIntel_queja( oPC );
    else
        sSaludo += ArmaIntel_portador( oPC ) + "... así que eres tú. He oído hablar lo suficiente de ti como para dejarme empuñar.";
    if( !bCuerpo || !bConoce ) // a quien ya la conocía no se le vuelve a presentar
        sSaludo += "\n\nMe llamo " + ArmaIntel_nombre( oArma ) + ". " + ArmaIntel_historia( oArma );
    string sPoderes = "Te guío hacia el destino de tus misiones. Te aviso si hay no muertos o seres de los planos, de lo que se comenta en los tablones " +
        "y de quien en tu grupo piensa muy distinto a ti. Te doy luz en la oscuridad, canto cuando el rival es duro y, si agonizas, cierro tus heridas.";
    if( nNivel >= 2 )
        sPoderes += "\n\nAdemás puedo hacerte invisible si estás malherido, mostrarte lo invisible y lo escondido, desarmar trampas y librarte de la parálisis y el miedo.";
    if( nNivel >= 3 )
        sPoderes += "\n\nY aún más: invisibilidad mayor, piel pétrea, curación en masa, celeridad y reforzar tu mejor cualidad.";
    sPoderes += "\n\nCada don necesita media hora para volver, salvo mi guía.";
    SetCustomToken( 61700, sSaludo );
    SetCustomToken( 61701, sPoderes );
    AssignCommand( oPC, ActionStartConversation( oPC, "rdo_arma", TRUE, FALSE ) );
}
