/************************ /nombre: ponerle nombre a otro jugador (NWNX Rename) ****************************
Autor: Claude para Reinos del Ocaso (12/2026). Ver rdo_nom_inc.
Flujo: el jugador escribe /nombre (mod_onplayerchat) -> cursor para elegir a otro jugador (EnterTargetingMode) -> el evento
OnPlayerTarget del modulo (script rdo_nom_tgt) abre una ventana NUI con el campo de nombre -> RDO_nomOnNui guarda o borra.
*********************************************************************************/

#include "nw_inc_nui"
#include "rdo_nom_inc"

// Si el chat es "/nombre" abre el cursor y devuelve TRUE (el mensaje no se muestra).
int RDO_nomChat( object oPJ, string sMsg );
int RDO_nomChat( object oPJ, string sMsg ) {
    string s = GetStringLowerCase( sMsg );
    while( GetStringRight( s, 1 ) == " " )
        s = GetStringLeft( s, GetStringLength( s ) - 1 );
    if( s != "/nombre" || GetIsDM( oPJ ) || !RDO_nomActivo() )
        return FALSE;
    DeleteLocalInt( oPJ, "GRMesp" );
    SetLocalInt( oPJ, "RDOnomEsp", TRUE );
    SendMessageToPC( oPJ, "Elige con el cursor al jugador al que quieres ponerle nombre." );
    EnterTargetingMode( oPJ, OBJECT_TYPE_CREATURE );
    return TRUE;
}

// Abre la ventana para nombrar a oObj.
void RDO_nomVentana( object oPJ, object oObj );
void RDO_nomVentana( object oPJ, object oObj ) {
    int nViejo = NuiFindWindow( oPJ, "nom_ventana" );
    if( nViejo != 0 )
        NuiDestroy( oPJ, nViejo );
    SetLocalObject( oPJ, "RDOnomObj", oObj );
    string sActual = RDO_nomNombreBase( oObj, oPJ );
    json jTitulo = NuiLabel( JsonString( "Como quieres llamar a este jugador?" ), JsonInt( NUI_HALIGN_CENTER ), JsonInt( NUI_VALIGN_MIDDLE ) );
    jTitulo = NuiHeight( jTitulo, 30.0 );
    json jTxt = NuiTextEdit( JsonString( "Nombre" ), NuiBind( "nom_txt" ), 30, FALSE );
    jTxt = NuiHeight( jTxt, 34.0 );
    json jBtns = JsonArray();
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Guardar" ) ), "nom_guardar" ), 100.0 ), 34.0 ) );
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Olvidar" ) ), "nom_olvidar" ), 100.0 ), 34.0 ) );
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Cerrar" ) ), "nom_cerrar" ), 100.0 ), 34.0 ) );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArrayInsert( JsonArray(), jTitulo ), jTxt ), NuiRow( jBtns ) ) );
    // sin barra de desplazamiento: el contenido va en un grupo sin scroll y la ventana es algo mas alta que lo que mide
    jRaiz = NuiGroup( jRaiz, FALSE, NUI_SCROLLBARS_NONE );
    json jVentana = NuiWindow( jRaiz, JsonString( "Ponerle nombre" ), NuiRect( -1.0, -1.0, 400.0, 175.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    int nTok = NuiCreate( oPJ, jVentana, "nom_ventana" );
    NuiSetBind( oPJ, nTok, "nom_txt", JsonString( sActual ) );
}

// OnPlayerTarget del modulo (script rdo_nom_tgt).
void RDO_nomTarget();
void RDO_nomTarget() {
    object oPJ = GetLastPlayerToSelectTarget();
    if( !GetLocalInt( oPJ, "RDOnomEsp" ) )
        return;
    DeleteLocalInt( oPJ, "RDOnomEsp" );
    object oObj = GetTargetingModeSelectedObject();
    if( !GetIsObjectValid( oObj ) )
        return; // cancelo
    if( oObj == oPJ || !GetIsPC( oObj ) || GetIsDM( oObj ) ) {
        SendMessageToPC( oPJ, "Solo puedes ponerle nombre a otros jugadores." );
        return;
    }
    if( RDO_nomForma( oObj ) != "" && !RDO_nomSabeForma( oObj, oPJ, RDO_nomForma( oObj ) ) ) {
        SendMessageToPC( oPJ, "No puedes ponerle nombre a alguien transformado." );
        return;
    }
    if( !GetObjectSeen( oObj, oPJ ) ) {
        SendMessageToPC( oPJ, "No lo ves." );
        return;
    }
    RDO_nomVentana( oPJ, oObj );
}

// Eventos NUI de la ventana "nom_ventana" (los despacha qst_nui).
void RDO_nomOnNui();
void RDO_nomOnNui() {
    object oPJ = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( oPJ, nTok ) != "nom_ventana" || NuiGetEventType() != "click" )
        return;
    string sElem = NuiGetEventElement();
    object oObj = GetLocalObject( oPJ, "RDOnomObj" );
    if( sElem == "nom_cerrar" ) {
        NuiDestroy( oPJ, nTok );
        return;
    }
    if( sElem != "nom_guardar" && sElem != "nom_olvidar" )
        return;
    if( !GetIsObjectValid( oObj ) ) {
        NuiDestroy( oPJ, nTok );
        SendMessageToPC( oPJ, "Ese jugador ya no esta." );
        return;
    }
    string sTexto = sElem == "nom_olvidar" ? "" : JsonGetString( NuiGetBind( oPJ, nTok, "nom_txt" ) );
    if( sElem == "nom_guardar" && RDO_nomLimpiar( sTexto ) == "" ) {
        SendMessageToPC( oPJ, "El nombre debe tener entre 2 y 30 caracteres (sin < ni >)." );
        return;
    }
    if( RDO_nomForma( oObj ) != "" && !RDO_nomSabeForma( oObj, oPJ, RDO_nomForma( oObj ) ) ) { // se transformo con la ventana abierta
        NuiDestroy( oPJ, nTok );
        SendMessageToPC( oPJ, "No puedes ponerle nombre a alguien transformado." );
        return;
    }
    RDO_nomGuardar( oPJ, oObj, sTexto );
    NuiDestroy( oPJ, nTok );
    string sVe = GetLocalString( oPJ, "RDOn_" + RDO_nomId( oObj ) );
    SendMessageToPC( oPJ, sVe == "" ? "Ahora lo ves como Desconocido." : "Ahora lo ves como " + sVe + "." );
}
