// (12/2026) Nombres no permitidos (con comillas): en vez de echar al jugador, elige otro nombre en una ventana.
// Mientras tanto no se lo prepara (ni heartbeat ni persistencia) y no puede bajar por el pozo.
// Cierra la ventana: se vuelve a abrir; la cierra otra vez: se lo echa y al volver a entrar aparece de nuevo.
// El cambio usa NWNX_Creature_SetOriginalName y necesita volver a entrar.
#include "nw_inc_nui"
#include "rdo_nwnx_inc"

const string RDO_NOMILEG_VENTANA = "rdo_nom_ileg";
const string RDO_NOMILEG_PEND = "RDOnomIlegal";
const string RDO_NOMILEG_CIERRES = "RDOnomCierres";

int RDO_nombreIlegal( string sNombre );
int RDO_nombreIlegal( string sNombre ) {
    return FindSubString( sNombre, "'" ) >= 0 || FindSubString( sNombre, GetStringByStrRef( 16777316 ) ) >= 0;
}

void RDO_nombreVentana( object oPC );
void RDO_nombreVentana( object oPC ) {
    if( !GetIsObjectValid( oPC ) || !GetLocalInt( oPC, RDO_NOMILEG_PEND ) || GetLocalInt( oPC, "RDOnomHecho" ) || NuiFindWindow( oPC, RDO_NOMILEG_VENTANA ) != 0 )
        return;
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( "Tu nombre no es válido: no puede tener comillas." ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( JsonString( "Escribe el nombre que quieres usar:" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiWidth( NuiTextEdit( JsonString( "Nombre" ), NuiBind( "nombre" ), 40, FALSE ), 390.0 ), 32.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( NuiBind( "aviso" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Aceptar" ) ), "rdo_nom_ok" ), 390.0 ), 34.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Elige tu nombre" ), NuiRect( -1.0, -1.0, 420.0, 220.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    int nTok = NuiCreate( oPC, jVentana, RDO_NOMILEG_VENTANA );
    SetLocalInt( oPC, "RDOnomToken", nTok );
    NuiSetBind( oPC, nTok, "nombre", JsonString( "" ) );
    NuiSetBind( oPC, nTok, "aviso", JsonString( "Al aceptar saldrás del servidor para aplicar el cambio." ) );
}

// Reabre la ventana si no llegó a mostrarse (cliente todavía cargando).
void RDO_nombreVigilar( object oPC );
void RDO_nombreVigilar( object oPC ) {
    if( !GetIsObjectValid( oPC ) || !GetLocalInt( oPC, RDO_NOMILEG_PEND ) )
        return;
    RDO_nombreVentana( oPC );
    DelayCommand( 15.0, RDO_nombreVigilar( oPC ) );
}

// Al entrar. TRUE si el personaje tiene que elegir nombre y no hay que seguir preparándolo.
int RDO_nombreEntrar( object oPC );
int RDO_nombreEntrar( object oPC ) {
    // las variables del PJ se guardan en el .bic: se limpian en cada entrada
    DeleteLocalInt( oPC, RDO_NOMILEG_PEND );
    DeleteLocalInt( oPC, RDO_NOMILEG_CIERRES );
    DeleteLocalInt( oPC, "RDOnomHecho" );
    DeleteLocalInt( oPC, "RDOnomToken" );
    if( !RDO_nombreIlegal( GetName( oPC ) ) )
        return FALSE;
    SetLocalInt( oPC, RDO_NOMILEG_PEND, TRUE );
    if( RDO_nwnxCreature() )
        DelayCommand( 6.0, RDO_nombreVigilar( oPC ) );
    else
        DelayCommand( 1.0, BootPC( oPC, "Tu nombre no es válido: no puede tener comillas." ) );
    return TRUE;
}

void RDO_nombrePoner( object oPC, string sNombre );
void RDO_nombrePoner( object oPC, string sNombre ) {
    int nEsp = FindSubString( sNombre, " " );
    string sApellido = "";
    if( nEsp > 0 ) {
        sApellido = GetSubString( sNombre, nEsp + 1, GetStringLength( sNombre ) - nEsp - 1 );
        sNombre = GetStringLeft( sNombre, nEsp );
    }
    NWNX_Creature_SetOriginalName( oPC, sNombre, FALSE );
    NWNX_Creature_SetOriginalName( oPC, sApellido, TRUE );
}

void RDO_nombreAceptar( object oPC, int nTok );
void RDO_nombreAceptar( object oPC, int nTok ) {
    string sNuevo = JsonGetString( NuiGetBind( oPC, nTok, "nombre" ) );
    while( GetStringLeft( sNuevo, 1 ) == " " )
        sNuevo = GetStringRight( sNuevo, GetStringLength( sNuevo ) - 1 );
    while( GetStringRight( sNuevo, 1 ) == " " )
        sNuevo = GetStringLeft( sNuevo, GetStringLength( sNuevo ) - 1 );
    if( GetStringLength( sNuevo ) < 3 || RDO_nombreIlegal( sNuevo ) || FindSubString( sNuevo, "<" ) >= 0 ) {
        NuiSetBind( oPC, nTok, "aviso", JsonString( "Al menos 3 letras, sin comillas." ) );
        return;
    }
    string sViejoNombre = GetName( oPC );
    string sViejoPila = GetName( oPC );
    int nEsp = FindSubString( sViejoPila, " " );
    if( nEsp > 0 )
        sViejoPila = GetStringLeft( sViejoPila, nEsp );
    RDO_nombrePoner( oPC, sNuevo );
    // un personaje nuevo no puede tomar el nombre de otro que ya jugó (ver mod_onenter)
    if( GetXP( oPC ) == 0 && GetCampaignInt( "XP", "Xp", oPC ) != 0 ) {
        RDO_nombrePoner( oPC, sViejoNombre );
        NuiSetBind( oPC, nTok, "aviso", JsonString( "Ya tienes un personaje con ese nombre. Elige otro." ) );
        return;
    }

    sqlquery q = SqlPrepareQueryCampaign( "rdo_nombres", "CREATE TABLE IF NOT EXISTS rdo_nombre(uuid TEXT PRIMARY KEY, cuenta TEXT, anterior TEXT, nuevo TEXT);" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_nombres", "REPLACE INTO rdo_nombre VALUES(@id,@cu,@a,@n);" );
    SqlBindString( q, "@id", GetObjectUUID( oPC ) );
    SqlBindString( q, "@cu", GetPCPlayerName( oPC ) );
    SqlBindString( q, "@a", sViejoNombre );
    SqlBindString( q, "@n", sNuevo );
    SqlStep( q );

    DeleteLocalInt( oPC, "RDOnomToken" );
    SetLocalInt( oPC, "RDOnomHecho", TRUE ); // no se reabre mientras sale
    ExportSingleCharacter( oPC );
    NuiDestroy( oPC, nTok );
    DelayCommand( 2.0, BootPC( oPC, "Nombre cambiado a " + sNuevo + ". Vuelve a entrar." ) );
}

void RDO_nombreOnNui();
void RDO_nombreOnNui() {
    object oPC = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( oPC, nTok ) != RDO_NOMILEG_VENTANA && NuiGetEventType() != "close" )
        return;
    if( !GetLocalInt( oPC, RDO_NOMILEG_PEND ) )
        return;
    if( NuiGetEventType() == "click" && NuiGetEventElement() == "rdo_nom_ok" )
        RDO_nombreAceptar( oPC, nTok );
    else if( NuiGetEventType() == "close" && GetLocalInt( oPC, "RDOnomToken" ) == nTok ) {
        int nCierres = GetLocalInt( oPC, RDO_NOMILEG_CIERRES ) + 1;
        SetLocalInt( oPC, RDO_NOMILEG_CIERRES, nCierres );
        if( nCierres >= 2 )
            BootPC( oPC, "Tienes que elegir un nombre válido para jugar." );
        else
            DelayCommand( 0.5, RDO_nombreVentana( oPC ) );
    }
}
