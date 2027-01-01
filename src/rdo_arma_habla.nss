// (12/2026) Al conseguir un arma inteligente, ella se presenta en una conversación (rdo_arma.dlg): su nombre, si se
// deja empuñar y qué sabe hacer. Una vez por arma y personaje. Lo lanza mod_onacquire (OBJECT_SELF = el PJ).
#include "ips_property_inc"
#include "qst_inc"
#include "rdo_arma_nom_inc"

void main() {
    object oPC = OBJECT_SELF;
    object oArma = GetLocalObject( oPC, "RDOarmaNueva" );
    if( !GetIsObjectValid( oArma ) || GetItemPossessor( oArma ) != oPC || GetLocalString( oArma, "RDOarmaConoce" ) == GetName( oPC ) )
        return;
    string sDesc = IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_INTELLIGENT_WEAPON, oArma );
    if( sDesc == "" )
        return;
    // no interrumpe un combate ni otra conversación: espera
    if( !GetIsObjectValid( GetArea( oPC ) ) || GetIsInCombat( oPC ) || IsInConversation( oPC ) || GetIsDead( oPC ) ) {
        DelayCommand( 6.0, ExecuteScript( "rdo_arma_habla", oPC ) );
        return;
    }
    SetLocalString( oArma, "RDOarmaConoce", GetName( oPC ) );
    int nNivel = 99 - StringToInt( GetSubString( sDesc, 2, 2 ) );
    string sSaludo = "*Una voz surge de " + GetName( oArma ) + "*\n\nMe llamo " + ArmaIntel_nombre( oArma ) + ". ";
    if( QST_nivelFama( QST_getFama( oPC ) ) >= IPS_ArmaInteligente_famaRequerida( nNivel ) )
        sSaludo += "He oído hablar de ti lo suficiente: puedes empuñarme.";
    else
        sSaludo += "No te conozco lo suficiente, y no voy a dejar que me empuñes. Vuelve cuando tu fama esté a mi altura.";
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
