// (12/2026) Clérigos con una combinación inválida de dios, alineamiento, raza y dominios: se les abre una ventana
// para elegir un dios que los acepte y dos de sus dominios. Se aplica con NWNX (dios, dominios y dotes de poder)
// y recién después se entregan las dotes extra de dominio (domains_inc). Eventos: RDO_diosOnNui en qst_nui.
#include "nw_inc_nui"
#include "deity_include"
#include "domains_inc"

const string RDO_DIOS_VENTANA = "rdo_dios";
const string RDO_DIOS_ELEGIDO = "RDOdiosElegido";
const string RDO_DIOS_PEND = "RDOdiosPend";
const int RDO_DIOS_MAX_FILAS = 80; // filas de domains.2da que se revisan

// TRUE si el clérigo tiene que ajustar dios o dominios.
int RDO_diosInvalido( object oPC );
int RDO_diosInvalido( object oPC ) {
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) || GetIsDMPossessed( oPC ) || !RDO_nwnxCreature() || GetDeityCount() == 0 )
        return FALSE;
    if( GetLevelByClass( CLASS_TYPE_CLERIC, oPC ) == 0 )
        return FALSE;
    int nDios = GetDeityIndex( oPC );
    return nDios < 0 || !CheckClericAlignment( oPC, nDios ) || !CheckClericRace( oPC, nDios ) || !CheckClericDomains( oPC, nDios );
}

// Id en domains.2da del dominio que da esa dote; -1 si no está en la tabla.
int RDO_dominioDeDote( int nDote );
int RDO_dominioDeDote( int nDote ) {
    string sDote = IntToString( nDote );
    int i;
    for( i = 0; i < RDO_DIOS_MAX_FILAS; i++ )
        if( Get2DAString( "domains", "GrantedFeat", i ) == sDote )
            return i;
    return -1;
}

int RDO_dominioDote( int nDominio );
int RDO_dominioDote( int nDominio ) {
    string sDote = Get2DAString( "domains", "GrantedFeat", nDominio );
    return sDote == "" ? -1 : StringToInt( sDote );
}

string RDO_dominioNombre( int nDote );
string RDO_dominioNombre( int nDote ) {
    switch( nDote ) {
        case DEITY_DOMAIN_AIR: return "Aire";
        case DEITY_DOMAIN_ANIMAL: return "Animal";
        case DEITY_DOMAIN_DEATH: return "Muerte";
        case DEITY_DOMAIN_DESTRUCTION: return "Destrucción";
        case DEITY_DOMAIN_EARTH: return "Tierra";
        case DEITY_DOMAIN_EVIL: return "Mal";
        case DEITY_DOMAIN_FIRE: return "Fuego";
        case DEITY_DOMAIN_GOOD: return "Bien";
        case DEITY_DOMAIN_HEALING: return "Curación";
        case DEITY_DOMAIN_KNOWLEDGE: return "Saber";
        case DEITY_DOMAIN_LUCK: return "Suerte";
        case DEITY_DOMAIN_MAGIC: return "Magia";
        case DEITY_DOMAIN_PLANT: return "Vegetal";
        case DEITY_DOMAIN_PROTECTION: return "Protección";
        case DEITY_DOMAIN_STRENGTH: return "Fuerza";
        case DEITY_DOMAIN_SUN: return "Sol";
        case DEITY_DOMAIN_TRAVEL: return "Viaje";
        case DEITY_DOMAIN_TRICKERY: return "Superchería";
        case DEITY_DOMAIN_WAR: return "Guerra";
        case DEITY_DOMAIN_WATER: return "Agua";
        case DEITY_DOMAIN_METAL: return "Metal";
        case DEITY_DOMAIN_STORM: return "Tormenta";
        case DEITY_DOMAIN_PORTAL: return "Portal";
        case DEITY_DOMAIN_DWARF: return "Enano";
        case DEITY_DOMAIN_ORC: return "Orco";
        case DEITY_DOMAIN_SLIME: return "Cieno";
        case DEITY_DOMAIN_TIME: return "Tiempo";
        case DEITY_DOMAIN_CHARM: return "Encanto";
        case DEITY_DOMAIN_SPELLS: return "Conjuros";
        case DEITY_DOMAIN_RUNE: return "Runas";
        case DEITY_DOMAIN_FATE: return "Destino";
        case DEITY_DOMAIN_UNDEATH: return "No muerte";
        case DEITY_DOMAIN_FAMILY: return "Familia";
        case DEITY_DOMAIN_HALFLING: return "Mediano";
        case DEITY_DOMAIN_ILLUSION: return "Ilusión";
        case DEITY_DOMAIN_HATRED: return "Odio";
        case DEITY_DOMAIN_NOBILITY: return "Nobleza";
        case DEITY_DOMAIN_RETRIBUTION: return "Retribución";
        case DEITY_DOMAIN_SCALEYKIND: return "Escamosos";
        case DEITY_DOMAIN_GNOME: return "Gnomo";
        case DEITY_DOMAIN_ELF: return "Elfo";
        case DEITY_DOMAIN_RENEWAL: return "Renovación";
        case DEITY_DOMAIN_SPYDER: return "Araña";
        case DEITY_DOMAIN_TYRANNY: return "Tiranía";
        case DEITY_DOMAIN_OCEAN: return "Océano";
        case DEITY_DOMAIN_DARKNESS: return "Oscuridad";
    }
    return "Dominio " + IntToString( nDote );
}

// Dotes de los dominios del dios que se pueden asignar (están en domains.2da).
json RDO_diosDominios( int nDios );
json RDO_diosDominios( int nDios ) {
    string sLista = GetLocalString( GetModule(), CLERIC_DOMAIN + IntToHexString( nDios ) );
    json jDotes = JsonArray();
    while( sLista != "" ) {
        int nDote = StringToInt( GetStringLeft( sLista, 10 ) );
        if( RDO_dominioDeDote( nDote ) >= 0 )
            jDotes = JsonArrayInsert( jDotes, JsonInt( nDote ) );
        sLista = GetStringRight( sLista, GetStringLength( sLista ) - 10 );
    }
    return jDotes;
}

// TRUE si ese dios puede aceptar al personaje (con sus dominios o cambiándolos).
int RDO_diosPosible( object oPC, int nDios );
int RDO_diosPosible( object oPC, int nDios ) {
    if( nDios < 0 || nDios >= GetDeityCount() || !CheckClericAlignment( oPC, nDios ) || !CheckClericRace( oPC, nDios ) )
        return FALSE;
    if( GetDeityName( nDios ) == "Lolth" && GetGender( oPC ) != GENDER_FEMALE )
        return FALSE;
    return CheckClericDomains( oPC, nDios ) || JsonGetLength( RDO_diosDominios( nDios ) ) > 1;
}

json RDO_diosTexto( string sTexto );
json RDO_diosTexto( string sTexto ) {
    return NuiHeight( NuiLabel( JsonString( sTexto ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 22.0 );
}

void RDO_diosCrear( object oPC, json jCol, string sTitulo );
void RDO_diosCrear( object oPC, json jCol, string sTitulo ) {
    int nViejo = NuiFindWindow( oPC, RDO_DIOS_VENTANA );
    if( nViejo != 0 ) {
        DeleteLocalInt( oPC, "RDOdiosToken" ); // no avisar por el cierre
        NuiDestroy( oPC, nViejo );
    }
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( sTitulo ), NuiRect( -1.0, -1.0, 460.0, 520.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    SetLocalInt( oPC, "RDOdiosToken", NuiCreate( oPC, jVentana, RDO_DIOS_VENTANA ) );
}

void RDO_diosListar( object oPC );
void RDO_diosListar( object oPC ) {
    json jLista = JsonArray();
    int i;
    int nHay = 0;
    for( i = 0; i < GetDeityCount(); i++ )
        if( RDO_diosPosible( oPC, i ) ) {
            jLista = JsonArrayInsert( jLista, NuiHeight( NuiId( NuiButton( JsonString( GetDeityName( i ) ) ), "rdo_dios_" + IntToString( i ) ), 30.0 ) );
            nHay++;
        }
    if( nHay == 0 ) {
        SendMessageToPC( oPC, "Ningún dios acepta tu raza y alineamiento. Avisa a un DM." );
        SendMessageToAllDMs( GetName( oPC ) + ": clérigo sin ningún dios posible por raza y alineamiento." );
        return;
    }
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, RDO_diosTexto( "Tu dios o tus dominios no son válidos." ) );
    jCol = JsonArrayInsert( jCol, RDO_diosTexto( "Estos dioses aceptan tu raza y alineamiento:" ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiGroup( NuiCol( jLista ), TRUE, NUI_SCROLLBARS_Y ), 400.0 ) );
    RDO_diosCrear( oPC, jCol, "Elige tu dios" );
}

void RDO_diosElegirDominios( object oPC, int nDios );
void RDO_diosElegirDominios( object oPC, int nDios ) {
    json jDotes = RDO_diosDominios( nDios );
    int nTotal = JsonGetLength( jDotes );
    json jLista = JsonArray();
    int i;
    for( i = 0; i < nTotal; i++ ) {
        int nDote = JsonGetInt( JsonArrayGet( jDotes, i ) );
        jLista = JsonArrayInsert( jLista, NuiHeight( NuiCheck( JsonString( RDO_dominioNombre( nDote ) ), NuiBind( "d" + IntToString( i ) ) ), 26.0 ) );
    }
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, RDO_diosTexto( "Dios: " + GetDeityName( nDios ) ) );
    jCol = JsonArrayInsert( jCol, RDO_diosTexto( nTotal > 1 ? "Marca exactamente dos dominios:" : "Conservas tus dominios actuales." ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiGroup( NuiCol( jLista ), TRUE, NUI_SCROLLBARS_Y ), 320.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiLabel( NuiBind( "aviso" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 22.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiId( NuiButton( JsonString( "Confirmar" ) ), "rdo_dios_ok" ), 32.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiId( NuiButton( JsonString( "Volver" ) ), "rdo_dios_volver" ), 32.0 ) );
    SetLocalInt( oPC, RDO_DIOS_ELEGIDO, nDios + 1 );
    RDO_diosCrear( oPC, jCol, "Elige tus dominios" );
    int nTok = GetLocalInt( oPC, "RDOdiosToken" );
    // vienen marcados los dominios actuales que sirven para este dios
    for( i = 0; i < nTotal; i++ )
        NuiSetBind( oPC, nTok, "d" + IntToString( i ), JsonBool( GetHasFeat( JsonGetInt( JsonArrayGet( jDotes, i ) ), oPC, TRUE ) ) );
    NuiSetBind( oPC, nTok, "aviso", JsonString( "" ) );
}

// NWNX numera los dominios desde 1 como GetDomain; se comprueba por las dudas.
void RDO_dominioPoner( object oPC, int nPosicion, int nDominio );
void RDO_dominioPoner( object oPC, int nPosicion, int nDominio ) {
    NWNX_Creature_SetDomain( oPC, CLASS_TYPE_CLERIC, nPosicion, nDominio );
    if( GetDomain( oPC, nPosicion ) != nDominio )
        NWNX_Creature_SetDomain( oPC, CLASS_TYPE_CLERIC, nPosicion - 1, nDominio );
}

// Cambia los dos dominios. Las dotes extra del dominio anterior no se quitan: se avisa a los DM.
void RDO_dominiosCambiar( object oPC, int nDote1, int nDote2 );
void RDO_dominiosCambiar( object oPC, int nDote1, int nDote2 ) {
    int nVieja1 = RDO_dominioDote( GetDomain( oPC, 1 ) );
    int nVieja2 = RDO_dominioDote( GetDomain( oPC, 2 ) );
    // si conserva alguno, queda en su posición
    if( nDote1 == nVieja2 || nDote2 == nVieja1 ) {
        int nTemp = nDote1;
        nDote1 = nDote2;
        nDote2 = nTemp;
    }
    string sQuitados = "";
    if( nVieja1 > 0 && nVieja1 != nDote1 && nVieja1 != nDote2 ) {
        RDO_doteQuitar( oPC, nVieja1 );
        sQuitados += " " + RDO_dominioNombre( nVieja1 );
    }
    if( nVieja2 > 0 && nVieja2 != nDote1 && nVieja2 != nDote2 ) {
        RDO_doteQuitar( oPC, nVieja2 );
        sQuitados += " " + RDO_dominioNombre( nVieja2 );
    }
    RDO_dominioPoner( oPC, 1, RDO_dominioDeDote( nDote1 ) );
    RDO_dominioPoner( oPC, 2, RDO_dominioDeDote( nDote2 ) );
    RDO_doteAgregar( oPC, nDote1 );
    RDO_doteAgregar( oPC, nDote2 );
    if( sQuitados != "" )
        SendMessageToAllDMs( GetName( oPC ) + " cambió de dominios; revisar dotes extra de:" + sQuitados );
}

void RDO_diosConfirmar( object oPC, int nTok );
void RDO_diosConfirmar( object oPC, int nTok ) {
    int nDios = GetLocalInt( oPC, RDO_DIOS_ELEGIDO ) - 1;
    if( !RDO_diosInvalido( oPC ) || !RDO_diosPosible( oPC, nDios ) )
        return;
    json jDotes = RDO_diosDominios( nDios );
    int nTotal = JsonGetLength( jDotes );
    if( nTotal > 1 ) {
        int i;
        int nMarcados = 0;
        int nDote1 = 0;
        int nDote2 = 0;
        for( i = 0; i < nTotal; i++ )
            if( JsonGetInt( NuiGetBind( oPC, nTok, "d" + IntToString( i ) ) ) ) {
                nMarcados++;
                if( nDote1 == 0 )
                    nDote1 = JsonGetInt( JsonArrayGet( jDotes, i ) );
                else
                    nDote2 = JsonGetInt( JsonArrayGet( jDotes, i ) );
            }
        if( nMarcados != 2 || nDote1 == nDote2 ) {
            NuiSetBind( oPC, nTok, "aviso", JsonString( "Marca exactamente dos dominios." ) );
            return;
        }
        RDO_dominiosCambiar( oPC, nDote1, nDote2 );
    }
    SetDeity( oPC, GetDeityName( nDios ) );
    SetLocalInt( oPC, "ClericLevel", GetLevelByClass( CLASS_TYPE_CLERIC, oPC ) );
    DeleteLocalInt( oPC, RDO_DIOS_PEND );
    DeleteLocalInt( oPC, "RDOdiosToken" );
    NuiDestroy( oPC, nTok );
    Domains_applyDomainPowers( oPC );
    ExportSingleCharacter( oPC );
    string sResumen = GetName( oPC ) + " ahora sirve a " + GetDeityName( nDios ) + " (" +
        RDO_dominioNombre( RDO_dominioDote( GetDomain( oPC, 1 ) ) ) + " y " + RDO_dominioNombre( RDO_dominioDote( GetDomain( oPC, 2 ) ) ) + ").";
    WriteTimestampedLogEntry( "DIOS: " + sResumen );
    SendMessageToAllDMs( sResumen );
    SendMessageToPC( oPC, "Ahora sirves a " + GetDeityName( nDios ) + ". Descansa y vuelve a entrar para recibir todos los poderes de tus dominios." );
}

void RDO_diosMostrar( object oPC );
void RDO_diosMostrar( object oPC ) {
    if( GetLocalInt( oPC, RDO_DIOS_PEND ) && NuiFindWindow( oPC, RDO_DIOS_VENTANA ) == 0 && RDO_diosInvalido( oPC ) )
        RDO_diosListar( oPC );
}

// Abre la ventana (con demora, por si el cliente todavía está cargando).
void RDO_diosAbrir( object oPC, float fDemora = 1.0 );
void RDO_diosAbrir( object oPC, float fDemora = 1.0 ) {
    SetLocalInt( oPC, RDO_DIOS_PEND, TRUE );
    DelayCommand( fDemora, RDO_diosMostrar( oPC ) );
    DelayCommand( fDemora + 15.0, RDO_diosMostrar( oPC ) );
}

void RDO_diosOnNui();
void RDO_diosOnNui() {
    object oPC = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( nTok != GetLocalInt( oPC, "RDOdiosToken" ) || nTok == 0 )
        return;
    string sEvento = NuiGetEventType();
    string sElemento = NuiGetEventElement();
    if( sEvento == "close" ) {
        DeleteLocalInt( oPC, RDO_DIOS_PEND );
        DeleteLocalInt( oPC, "RDOdiosToken" );
        SendMessageToPC( oPC, "La elección de dios volverá a aparecer al entrar al módulo o al subir de nivel." );
    } else if( sEvento == "click" ) {
        if( sElemento == "rdo_dios_ok" )
            RDO_diosConfirmar( oPC, nTok );
        else if( sElemento == "rdo_dios_volver" )
            RDO_diosListar( oPC );
        else if( GetStringLeft( sElemento, 9 ) == "rdo_dios_" ) {
            int nDios = StringToInt( GetStringRight( sElemento, GetStringLength( sElemento ) - 9 ) );
            if( RDO_diosPosible( oPC, nDios ) )
                RDO_diosElegirDominios( oPC, nDios );
        }
    }
}
