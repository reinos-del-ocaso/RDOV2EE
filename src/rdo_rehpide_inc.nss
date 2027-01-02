// (12/2026) Pedir a un jugador que rehaga su personaje (modo de prueba, ver rdo_prueba_inc).
// Con el modo de prueba encendido, /rehacer abre la lista de personajes conectados. Al elegido le sale una ventana
// para aceptar o rechazar; solo si acepta se guardan sus objetos, oro y XP, se borra y se los recupera al crear otro con el mismo nombre
// (el mismo mecanismo de rdo_rehacer_inc).
#include "nw_inc_nui"
#include "rdo_rehacer_inc"
#include "rdo_prueba_inc"

const string RHP_LISTA  = "rdo_rhp_lista";
const string RHP_PEDIDO = "rdo_rhp_pedido";
const string RHP_QUIEN  = "RHPquien"; // [local PJ] quien le pidio rehacerse

void RHP_lista( object oPide );
void RHP_lista( object oPide ) {
    if( !PRB_activo( oPide ) )
        return;
    if( !RDO_rehacerActivo() ) {
        SendMessageToPC( oPide, "No se puede rehacer: falta el plugin NWNX Administration." );
        return;
    }
    int nVieja = NuiFindWindow( oPide, RHP_LISTA );
    if( nVieja != 0 )
        NuiDestroy( oPide, nVieja );
    json jCol = JsonArray();
    int n = 0;
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( !GetIsDM( pc ) && !GetIsDMPossessed( pc ) ) {
            SetLocalObject( oPide, "RHPobj" + IntToString( n ), pc );
            jCol = JsonArrayInsert( jCol, NuiHeight( NuiId( NuiButton( JsonString( GetName( pc ) + " (" + GetPCPlayerName( pc ) + ")" ) ),
                "rhp_pj_" + IntToString( n ) ), 34.0 ) );
            n++;
        }
        pc = GetNextPC();
    }
    json jRaiz = JsonArray();
    jRaiz = JsonArrayInsert( jRaiz, NuiHeight( NuiLabel( JsonString( "Elige a quién pedirle que rehaga su personaje:" ),
        JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 30.0 ) );
    jRaiz = JsonArrayInsert( jRaiz, NuiGroup( NuiCol( jCol ), TRUE, NUI_SCROLLBARS_AUTO ) );
    NuiCreate( oPide, NuiWindow( NuiCol( jRaiz ), JsonString( "Rehacer personaje" ), NuiRect( -1.0, -1.0, 440.0, 420.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) ), RHP_LISTA );
}

void RHP_pedir( object oPide, object oPC );
void RHP_pedir( object oPide, object oPC ) {
    if( !GetIsObjectValid( oPC ) ) {
        SendMessageToPC( oPide, "Ese personaje ya no está conectado." );
        return;
    }
    if( GetLocalInt( oPC, RDO_REHACER_VIEJO ) ) {
        SendMessageToPC( oPide, GetName( oPC ) + " ya tiene que rehacerse." );
        return;
    }
    SetLocalObject( oPC, RHP_QUIEN, oPide );
    int nVieja = NuiFindWindow( oPC, RHP_PEDIDO );
    if( nVieja != 0 )
        NuiDestroy( oPC, nVieja );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiWidth( NuiHeight( NuiText( JsonString(
        GetName( oPide ) + " te pide rehacer este personaje.\n\n" +
        "Si aceptas, se guardan tus objetos, tu oro y tu XP, se BORRA este personaje y sales del servidor.\n\n" +
        "Vuelve a entrar y crea un personaje nuevo con EXACTAMENTE el mismo nombre (" + GetName( oPC ) + ") desde la misma cuenta: " +
        "se te devolverá todo. Los objetos vuelven sin equipar." ), FALSE, NUI_SCROLLBARS_AUTO ), 250.0 ), 500.0 ) );
    json jBotones = JsonArray();
    jBotones = JsonArrayInsert( jBotones, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Aceptar: borrar y rehacer" ) ), "rhp_si" ), 245.0 ), 40.0 ) );
    jBotones = JsonArrayInsert( jBotones, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Rechazar" ) ), "rhp_no" ), 245.0 ), 40.0 ) );
    jCol = JsonArrayInsert( jCol, NuiRow( jBotones ) );
    NuiCreate( oPC, NuiWindow( NuiCol( jCol ), JsonString( "Pedido para rehacer tu personaje" ), NuiRect( -1.0, -1.0, 530.0, 370.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) ), RHP_PEDIDO );
    SendMessageToPC( oPide, "Pedido enviado a " + GetName( oPC ) + "." );
    WriteTimestampedLogEntry( "rdo_rehpide: " + GetName( oPide ) + " pide rehacer a " + GetName( oPC ) );
}

void RHP_responder( object oPC, int bAcepta );
void RHP_responder( object oPC, int bAcepta ) {
    object oPide = GetLocalObject( oPC, RHP_QUIEN );
    if( !GetIsObjectValid( oPide ) )
        return; // no hay pedido pendiente
    if( bAcepta && ( GetIsDead( oPC ) || GetCurrentHitPoints( oPC ) < 1 || GetIsInCombat( oPC ) ) ) {
        SendMessageToPC( oPC, "No puedes hacerlo muerto, inconsciente ni en combate. Pide que te lo envíen de nuevo." );
        bAcepta = FALSE;
    }
    effect e = GetFirstEffect( oPC );
    while( bAcepta && GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_POLYMORPH ) {
            SendMessageToPC( oPC, "Vuelve a tu forma normal y pide que te lo envíen de nuevo." );
            bAcepta = FALSE;
        }
        e = GetNextEffect( oPC );
    }
    DeleteLocalObject( oPC, RHP_QUIEN );
    int nVentana = NuiFindWindow( oPC, RHP_PEDIDO );
    if( nVentana != 0 )
        NuiDestroy( oPC, nVentana );
    SendMessageToPC( oPide, GetName( oPC ) + ( bAcepta ? " aceptó rehacerse." : " no aceptó rehacerse." ) );
    if( !bAcepta || !RDO_rehacerActivo() )
        return;
    SetCampaignInt( "XP", "Xp", GetXP( oPC ), oPC ); // la XP que devuelve mod_onenter: la de ahora
    SetLocalInt( oPC, RDO_REHACER_MOTIVO, 2 );
    SetLocalInt( oPC, RDO_REHACER_VIEJO, TRUE );
    RDO_rehacerGuardar( oPC );
    // si no se pudo guardar no se borro nada: que siga siendo un personaje normal
    if( GetCampaignInt( RDO_REHACER_DB, "estado", oPC ) != 1 ) {
        DeleteLocalInt( oPC, RDO_REHACER_VIEJO );
        DeleteLocalInt( oPC, RDO_REHACER_MOTIVO );
    }
}

void RHP_onNui();
void RHP_onNui() {
    object oPC = NuiGetEventPlayer();
    int nVentana = NuiGetEventWindow();
    string sVentana = NuiGetWindowId( oPC, nVentana );
    string sTipo = NuiGetEventType();
    string sElem = NuiGetEventElement();
    if( sVentana == RHP_LISTA && sTipo == "click" && GetStringLeft( sElem, 7 ) == "rhp_pj_" && PRB_activo( oPC ) ) {
        object oElegido = GetLocalObject( oPC, "RHPobj" + GetStringRight( sElem, GetStringLength( sElem ) - 7 ) );
        NuiDestroy( oPC, nVentana );
        RHP_pedir( oPC, oElegido );
    } else if( sVentana == RHP_PEDIDO ) {
        if( sTipo == "click" && ( sElem == "rhp_si" || sElem == "rhp_no" ) )
            RHP_responder( oPC, sElem == "rhp_si" );
        else if( sTipo == "close" )
            RHP_responder( oPC, FALSE );
    }
}
