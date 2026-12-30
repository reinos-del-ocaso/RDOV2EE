// (12/2026) "/tablon <tipo>" en modo de prueba: arma un evento de tablon del tipo pedido. OBJECT_SELF = el PJ.
#include "tablon_inc"

void main() {
    object pc = OBJECT_SELF;
    object oMod = GetModule();
    string sTipo = GetLocalString( pc, "TABdbg" );
    DeleteLocalString( pc, "TABdbg" );
    int k;
    if( sTipo == "fin" ) {
        for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
            TAB_terminar( k, TRUE );
        SendMessageToPC( pc, "Eventos de tablón cerrados." );
        return;
    }
    string sSge = sTipo == "dragon" ? "sgedragones" : sTipo == "orcos" ? "sgeorcos" : sTipo == "diablos" ? "sgediablos" :
                  sTipo == "demonios" ? "sgedemonios" : sTipo == "muertos" ? "sgeundeadnecro" : "";
    if( sSge == "" && sTipo != "azar" ) {
        SendMessageToPC( pc, "Uso: /tablon dragon | orcos | diablos | demonios | muertos | azar | fin" );
        return;
    }
    int nTabs = GetLocalInt( oMod, "TABn" );
    if( nTabs == 0 || !GetLocalInt( oMod, "QSTgrafoListo" ) ) {
        SendMessageToPC( pc, "El mapa de áreas todavía no está listo; probá en un minuto." );
        return;
    }
    for( k = 1; k <= TAB_MAX_EVENTOS; k++ )
        if( GetLocalString( oMod, "TABid" + IntToString( k ) ) == "" )
            break;
    if( k > TAB_MAX_EVENTOS ) { // sin lugar: cierra el primero
        k = 1;
        TAB_terminar( k, TRUE );
    }
    int nLo = sSge == "sgedragones" ? TAB_CR_DRAGON - QST_SUBA_CR : TAB_CR_MIN_SIN_SESGO;
    int nInicio = Random( nTabs );
    int i;
    SetLocalString( oMod, "TABforzar", sSge );
    for( i = 0; i < nTabs; i++ ) {
        object t = GetLocalObject( oMod, "TAB" + IntToString( ( nInicio + i ) % nTabs ) );
        if( GetIsObjectValid( t ) && TAB_armar( k, t, nLo, 999 ) ) {
            DeleteLocalString( oMod, "TABforzar" );
            SendMessageToPC( pc, "Evento creado: tablón de " + GetName( GetArea( t ) ) + ", centro " +
                GetName( GetLocalObject( oMod, "TABcentro" + IntToString( k ) ) ) + ". " + GetLocalString( oMod, "TABruta" + IntToString( k ) ) );
            return;
        }
    }
    DeleteLocalString( oMod, "TABforzar" );
    SendMessageToPC( pc, "No se pudo armar: no hay un área central libre." );
}
