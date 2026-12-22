/////////////////////////////////
//: Kittrell's Persistent Banking
//: Originally By: OldManWhistler, modified by Brian J. Kittrell (19-2-2004)
//: (12/2026) Funciona como el Cofre del gremio: guarda en el acto en cada cambio y al cerrar, y devuelve lo rechazado sin demora.
//: EL FORMATO GUARDADO NO CAMBIA (lo que ya habia dentro se conserva): base "kpb_bank", una criatura "ppis_individual"
//: con los objetos, bajo la clave que da PPIS_clave.
/////////////////////////////////
#include "CIB_frente"
#include "CIB_oro"

const string PPIS_DB_NAME = "kpb_bank";
const int PPIS_MAX = 30;

string PPIS_clave( object oPC );
string PPIS_clave( object oPC ) {
    int iLength = ( 32 - GetStringLength( "KPB_PPIS" ) ) / 2;
    return "KPB_PPIS" + GetStringLeft( GetPCPlayerName( oPC ), iLength ) + GetStringRight( GetName( oPC ), iLength );
}

location PPIS_lugarCriatura( object oCofre );
location PPIS_lugarCriatura( object oCofre ) {
    return Location( GetArea( oCofre ), GetPosition( oCofre ) - 1.0 * AngleToVector( GetFacing( oCofre ) ), GetFacing( oCofre ) );
}

int PPIS_contar( object oCofre );
int PPIS_contar( object oCofre ) {
    int n = 0;
    object oItem = GetFirstItemInInventory( oCofre );
    while( GetIsObjectValid( oItem ) ) {
        if( !GetLocalInt( oItem, "PPISrech" ) )
            n++;
        oItem = GetNextItemInInventory( oCofre );
    }
    return n;
}

// Pasa lo guardado al contenedor. FALSE si algo no se pudo cargar (entonces no se debe guardar encima).
int PPIS_cargar( object oCofre );
int PPIS_cargar( object oCofre ) {
    string sID = GetTag( oCofre );
    object oBolsa = RetrieveCampaignObject( PPIS_DB_NAME, sID, PPIS_lugarCriatura( oCofre ) );
    if( !GetIsObjectValid( oBolsa ) ) // sin nada guardado todavia, salvo que la marca diga que si habia
        return !GetCampaignInt( PPIS_DB_NAME, sID + "_ok" );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), oBolsa );
    int bOk = TRUE;
    int nOro = GetGold( oBolsa );
    while( nOro > 0 ) {
        CreateItemOnObject( "NW_IT_GOLD001", oCofre, nOro > 50000 ? 50000 : nOro );
        nOro -= 50000;
    }
    object oItem = GetFirstItemInInventory( oBolsa );
    while( GetIsObjectValid( oItem ) ) {
        if( !GetIsObjectValid( CopyItem( oItem, oCofre, TRUE ) ) )
            bOk = FALSE;
        oItem = GetNextItemInInventory( oBolsa );
    }
    DestroyObject( oBolsa, 0.3 );
    return bOk;
}

// Guarda el contenido actual. Si algo no se puede copiar, queda lo guardado antes.
void PPIS_guardar( object oCofre );
void PPIS_guardar( object oCofre ) {
    if( !GetIsObjectValid( oCofre ) || !GetLocalInt( oCofre, "PPIScargado" ) )
        return;
    string sID = GetTag( oCofre );
    object oBolsa = CreateObject( OBJECT_TYPE_CREATURE, "ppis_individual", PPIS_lugarCriatura( oCofre ), FALSE, sID );
    int bOk = GetIsObjectValid( oBolsa );
    if( bOk ) {
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), oBolsa );
        object oItem = GetFirstItemInInventory( oCofre );
        while( GetIsObjectValid( oItem ) ) {
            if( !GetLocalInt( oItem, "PPISrech" ) && !GetIsObjectValid( CopyItem( oItem, oBolsa, TRUE ) ) )
                bOk = FALSE;
            oItem = GetNextItemInInventory( oCofre );
        }
        if( bOk )
            bOk = StoreCampaignObject( PPIS_DB_NAME, sID, oBolsa );
        DestroyObject( oBolsa, 0.3 );
    }
    if( bOk )
        SetCampaignInt( PPIS_DB_NAME, sID + "_ok", 1 );
    else {
        WriteTimestampedLogEntry( "PPIS: no se pudo guardar el baul " + sID );
        object oPC = GetLocalObject( oCofre, "PPISpj" );
        if( GetIsObjectValid( oPC ) )
            SendMessageToPC( oPC, "ERROR: no se pudo guardar el baúl. Avisa a un DM." );
    }
}

void PPIS_destruir( object oCofre );
void PPIS_destruir( object oCofre ) {
    if( !GetIsObjectValid( oCofre ) )
        return;
    DeleteLocalInt( oCofre, "PPIScargado" ); // los guardados pendientes ya no hacen nada
    object oItem = GetFirstItemInInventory( oCofre );
    while( GetIsObjectValid( oItem ) ) {
        DestroyObject( oItem );
        oItem = GetNextItemInInventory( oCofre );
    }
    SetPlotFlag( oCofre, FALSE );
    DestroyObject( oCofre, 0.2 );
}

// Vuelve a guardar mas tarde (lo devuelto por accion tarda en salir).
void PPIS_guardarLuego();
void PPIS_guardarLuego() {
    DelayCommand( 0.5, PPIS_guardar( OBJECT_SELF ) );
    DelayCommand( 4.0, PPIS_guardar( OBJECT_SELF ) );
    DelayCommand( 12.0, PPIS_guardar( OBJECT_SELF ) );
}

// Exporta el PJ para que la mochila coincida con el baul (transformado: en el heartbeat).
void PPIS_exportar( object oPC );
void PPIS_exportar( object oPC ) {
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_POLYMORPH ) {
            SetLocalInt( oPC, "isExportPending", TRUE );
            return;
        }
        e = GetNextEffect( oPC );
    }
    ExportSingleCharacter( oPC );
}
