/************************ Rehacer personajes por PRC8 ********************************
(12/2026) Los personajes creados antes de PRC8 se rehacen: se guardan sus objetos, oro y XP, se borra el .bic (queda una copia .deleted en
el servervault) y al crear otro personaje CON EL MISMO NOMBRE desde la misma cuenta se le devuelve todo.
- Personaje "nuevo": tiene la marca RDO_REHACER_MARCA en su propia base (la del .bic), puesta en su primer ingreso.
- Personaje "viejo": no la tiene y ya habia jugado.
- Lo guardado esta en la base de campaña "rdo_rehacer" (por cuenta + nombre). No se borra al entregarlo: queda como respaldo.
Necesita el plugin NWNX Administration; sin el, el sistema queda apagado.
*********************************************************************************/

#include "rdo_lugar_inc"
#include "nwnx_core"
#include "nwnx_admin"

// CORTE: todo personaje sin esta marca se rehace. Para obligar a rehacer de nuevo a los creados hasta ahora, cambiarla (fecha y hora).
const string RDO_REHACER_MARCA   = "rdo_prc8_202612251045";
const string RDO_REHACER_DB      = "rdo_rehacer";
const string RDO_REHACER_VENTANA = "rdo_rehacer";
const string RDO_REHACER_VIEJO   = "RDOrehViejo"; // [local PJ] hay que rehacerlo
const string RDO_REHACER_DANDO   = "RDOrehDando"; // [local PJ] se le estan devolviendo los objetos (ver mod_onacquire)

int RDO_rehacerActivo();
int RDO_rehacerActivo() {
    return NWNX_Core_PluginExists( "NWNX_Administration" );
}

int RDO_rehacerHayFila( object oPC, string sTabla );
int RDO_rehacerHayFila( object oPC, string sTabla ) {
    sqlquery q = SqlPrepareQueryObject( oPC, "CREATE TABLE IF NOT EXISTS " + sTabla + "(v INTEGER)" );
    SqlStep( q );
    q = SqlPrepareQueryObject( oPC, "SELECT v FROM " + sTabla );
    return SqlStep( q );
}

// TRUE si hay objetos guardados esperando al personaje nuevo.
int RDO_rehacerPendiente( object oPC );
int RDO_rehacerPendiente( object oPC ) {
    return GetCampaignInt( RDO_REHACER_DB, "estado", oPC ) == 1;
}

// Al entrar. TRUE si es un personaje viejo. A un personaje recien creado le pone la marca.
int RDO_rehacerEntrar( object oPC );
int RDO_rehacerEntrar( object oPC ) {
    DeleteLocalInt( oPC, RDO_REHACER_VIEJO );
    DeleteLocalInt( oPC, RDO_REHACER_DANDO );
    if( !RDO_rehacerActivo() || RDO_rehacerHayFila( oPC, RDO_REHACER_MARCA ) )
        return FALSE;
    if( GetXP( oPC ) > 0 || RDO_rehacerHayFila( oPC, "rdo_migracion" ) ) {
        SetLocalInt( oPC, RDO_REHACER_VIEJO, TRUE );
        return TRUE;
    }
    sqlquery q = SqlPrepareQueryObject( oPC, "INSERT INTO " + RDO_REHACER_MARCA + " VALUES(1)" );
    SqlStep( q );
    return FALSE;
}

void RDO_rehacerVentana( object oPC );
void RDO_rehacerVentana( object oPC ) {
    if( !GetIsObjectValid( oPC ) || !GetLocalInt( oPC, RDO_REHACER_VIEJO ) || NuiFindWindow( oPC, RDO_REHACER_VENTANA ) != 0 )
        return;
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiWidth( NuiHeight( NuiText( JsonString(
        "El módulo ahora usa PRC8 y hay que rehacer todos los personajes.\n\n" +
        "Al pulsar el botón se guardan tus objetos, tu oro y tu XP, se borra este personaje y sales del servidor.\n\n" +
        "Vuelve a entrar y crea un personaje nuevo con EXACTAMENTE el mismo nombre (" + GetName( oPC ) + ") desde la misma cuenta: " +
        "se te devolverá todo. Los objetos vuelven sin equipar." ), FALSE, NUI_SCROLLBARS_AUTO ), 290.0 ), 530.0 ) );
    jCol = JsonArrayInsert( jCol, NuiWidth( NuiHeight( NuiId( NuiButton( JsonString( "Borrar este personaje y rehacerlo" ) ), "rdo_reh_ok" ), 40.0 ), 530.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Hay que rehacer tu personaje" ), NuiRect( -1.0, -1.0, 560.0, 400.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    NuiCreate( oPC, jVentana, RDO_REHACER_VENTANA );
}

// Reabre la ventana si no llego a mostrarse (cliente todavia cargando) o si la cerro.
void RDO_rehacerVigilar( object oPC );
void RDO_rehacerVigilar( object oPC ) {
    if( !GetIsObjectValid( oPC ) || !GetLocalInt( oPC, RDO_REHACER_VIEJO ) )
        return;
    RDO_rehacerVentana( oPC );
    DelayCommand( 60.0, RDO_rehacerVigilar( oPC ) );
}

int RDO_rehacerGuardarUno( object oPC, object oItem, int n );
int RDO_rehacerGuardarUno( object oPC, object oItem, int n ) {
    return StoreCampaignObject( RDO_REHACER_DB, "item" + IntToString( n ), oItem, oPC, TRUE );
}

// Objetos que genera el PRC solo (piel, fichas, armas creadas por dotes): no se guardan.
int RDO_rehacerEsDelSistema( object oItem );
int RDO_rehacerEsDelSistema( object oItem ) {
    string s = GetStringLowerCase( GetResRef( oItem ) );
    if( s == "base_prc_skin" || s == "hidetoken" || GetStringLeft( s, 13 ) == "prc_sk_mblade" || GetStringLeft( s, 11 ) == "prc_eldrtch" )
        return TRUE;
    // lo que mod_onenter le da a todos al entrar, los idiomas y los objetos que ya no se usan: no se devuelven
    string t = GetTag( oItem );
    return t == "dmfi_pc_emote" || t == "dmfi_pc_dicebag" || t == "summon" || t == "RDO_TUTORIAL" || GetStringLeft( t, 8 ) == "hlslang_" ||
        t == "SEGURIDAD" || t == "SEGURIDAD2" || t == "meditar" || t == "Horses_TOOL" || t == "IPS_magnifyglass" || t == "cib_oro_racionad";
}

// Guarda todo y borra el personaje. Si algo no se puede guardar, no borra nada.
void RDO_rehacerGuardar( object oPC );
void RDO_rehacerGuardar( object oPC ) {
    if( !GetLocalInt( oPC, RDO_REHACER_VIEJO ) || !RDO_rehacerActivo() )
        return;
    int n = 0;
    int nFallos = 0;
    int nSlot;
    object oItem;
    for( nSlot = 0; nSlot <= INVENTORY_SLOT_BOLTS; nSlot++ ) {
        oItem = GetItemInSlot( nSlot, oPC );
        if( GetIsObjectValid( oItem ) && !RDO_rehacerEsDelSistema( oItem ) ) {
            if( RDO_rehacerGuardarUno( oPC, oItem, n ) ) n++; else nFallos++;
        }
    }
    // El inventario del PJ tambien lista lo que esta dentro de las bolsas, y la bolsa se guarda con su contenido: no repetirlo.
    for( oItem = GetFirstItemInInventory( oPC ); GetIsObjectValid( oItem ); oItem = GetNextItemInInventory( oPC ) )
        DeleteLocalInt( oItem, "RDOrehDentro" );
    for( oItem = GetFirstItemInInventory( oPC ); GetIsObjectValid( oItem ); oItem = GetNextItemInInventory( oPC ) ) {
        if( !GetHasInventory( oItem ) )
            continue;
        object oDentro;
        for( oDentro = GetFirstItemInInventory( oItem ); GetIsObjectValid( oDentro ); oDentro = GetNextItemInInventory( oItem ) )
            SetLocalInt( oDentro, "RDOrehDentro", TRUE );
    }
    for( oItem = GetFirstItemInInventory( oPC ); GetIsObjectValid( oItem ); oItem = GetNextItemInInventory( oPC ) ) {
        if( GetLocalInt( oItem, "RDOrehDentro" ) || RDO_rehacerEsDelSistema( oItem ) )
            continue;
        if( RDO_rehacerGuardarUno( oPC, oItem, n ) ) n++; else nFallos++;
    }
    if( nFallos > 0 ) {
        SendMessageToPC( oPC, "No se pudieron guardar " + IntToString( nFallos ) + " objetos. No se borró nada: avisa a un DM." );
        WriteTimestampedLogEntry( "rdo_rehacer: ERROR al guardar " + GetName( oPC ) + " - fallos " + IntToString( nFallos ) );
        return;
    }
    SetCampaignInt( RDO_REHACER_DB, "n", n, oPC );
    SetCampaignInt( RDO_REHACER_DB, "oro", GetGold( oPC ), oPC );
    SetCampaignInt( RDO_REHACER_DB, "estado", 1, oPC );
    // el nuevo tendra otro UUID: se guarda el viejo para reenganchar gremio y apodos (ver GRM_vincularRehecho)
    SetCampaignString( RDO_REHACER_DB, "uuid", GetObjectUUID( oPC ), oPC );
    SetCampaignInt( RDO_REHACER_DB, "vinculado", 0, oPC );
    // Marcas de "ya hecho" del personaje viejo: el nuevo tiene que volver a pasar por ellas
    DeleteCampaignVariable( "races", "SubRaces_DB_SUBRACE_WAS_SET", oPC );
    DeleteCampaignVariable( "rdlc", "NivelPrimeraClase", oPC );
    DeleteCampaignVariable( "classes", "SKILLS_RANGER_RESETEADAS", oPC );
    DeleteCampaignVariable( "idiomas", "IDIOMAS_APRENDIDOS_EN_NIVEL1", oPC );
    DeleteCampaignVariable( "idiomas", "IDIOMAS_APRENDIDOS_POR_SKILL", oPC );
    string sID = GetStringLeft( GetName( oPC ), 25 );
    DeleteCampaignVariable( "Vidade", "vida" + sID );
    DeleteCampaignVariable( "delogs", "muerto" + sID );
    RDO_lugarBorrar( oPC );
    DeleteCampaignVariable( "Lugares", "area" + sID ); // baja por la escalera, como cualquier personaje nuevo
    WriteTimestampedLogEntry( "rdo_rehacer: guardado y borrado " + GetPCPlayerName( oPC ) + " / " + GetName( oPC ) + " - objetos " +
        IntToString( n ) + ", oro " + IntToString( GetGold( oPC ) ) + ", XP " + IntToString( GetCampaignInt( "XP", "Xp", oPC ) ) );
    NWNX_Administration_DeletePlayerCharacter( oPC, TRUE, "Crea un personaje nuevo con el mismo nombre para recuperar tus cosas." );
}

void RDO_rehacerOnNui();
void RDO_rehacerOnNui() {
    object oPC = NuiGetEventPlayer();
    if( NuiGetEventType() == "click" && NuiGetEventElement() == "rdo_reh_ok" &&
        NuiGetWindowId( oPC, NuiGetEventWindow() ) == RDO_REHACER_VENTANA )
        RDO_rehacerGuardar( oPC );
}

void RDO_rehacerTerminar( object oPC );
void RDO_rehacerTerminar( object oPC ) {
    DeleteLocalInt( oPC, RDO_REHACER_DANDO );
    ExportSingleCharacter( oPC );
}

// Devuelve objetos y oro al personaje nuevo (la XP se le da al prepararlo, ver mod_onenter).
void RDO_rehacerEntregar( object oPC );
void RDO_rehacerEntregar( object oPC ) {
    if( !GetIsObjectValid( oPC ) || !RDO_rehacerPendiente( oPC ) )
        return;
    SetCampaignInt( RDO_REHACER_DB, "estado", 2, oPC ); // antes de crear nada: nunca se entrega dos veces
    SetLocalInt( oPC, RDO_REHACER_DANDO, TRUE );
    int n = GetCampaignInt( RDO_REHACER_DB, "n", oPC );
    int i;
    int nDados = 0;
    for( i = 0; i < n; i++ ) {
        object oItem = RetrieveCampaignObject( RDO_REHACER_DB, "item" + IntToString( i ), GetLocation( oPC ), oPC, oPC, TRUE );
        if( GetIsObjectValid( oItem ) )
            nDados++;
    }
    GiveGoldToCreature( oPC, GetCampaignInt( RDO_REHACER_DB, "oro", oPC ) );
    DelayCommand( 3.0, RDO_rehacerTerminar( oPC ) );
    WriteTimestampedLogEntry( "rdo_rehacer: entregado a " + GetPCPlayerName( oPC ) + " / " + GetName( oPC ) + " - " +
        IntToString( nDados ) + " de " + IntToString( n ) + " objetos" );
    SendMessageToPC( oPC, "Recuperaste " + IntToString( nDados ) + " de " + IntToString( n ) + " objetos y tu oro. Sube de nivel para usar tu XP." );
}
