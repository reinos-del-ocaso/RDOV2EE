/************************ Cuenta personal del banco (ventana NUI) **************
(12/2026) Reemplaza en el dialogo del banquero las opciones de depositar, retirar y ver el saldo.
Mismos datos ("kpb_bank") que el dialogo anterior. Tributo progresivo sobre el deposito (ver KPB_tributo); las cuentas
de gremio no lo pagan.
Ventana "kpb_cuenta"; los clics llegan por qst_nui. La abre kpb_nui_abrir.
*********************************************************************************/
#include "nw_inc_nui"
#include "rdo_nwnx_inc"
#include "kpb_ppis_inc"

const string KPB_CTA = "kpb_cuenta";

int KPB_saldo( object oPC );
int KPB_saldo( object oPC ) {
    return GetCampaignInt( "kpb_bank", "KPB_BANK_BALANCE", oPC );
}

// (12/2026) Tasa segun el saldo de la cuenta: nada hasta 50.000, 3% ahi, sube parejo hasta 50% en 100.000 y queda en 50%.
// Cada moneda del deposito paga la tasa del tramo en el que entra, asi partir el deposito casi no cambia el total.
const int KPB_TRAMO_DESDE = 50000;
const int KPB_TRAMO_HASTA = 100000;

// Tributo acumulado de la rampa hasta un saldo dado.
float KPB_rampa( int nSaldo );
float KPB_rampa( int nSaldo ) {
    int x = nSaldo - KPB_TRAMO_DESDE;
    if( x <= 0 )
        return 0.0;
    if( x > KPB_TRAMO_HASTA - KPB_TRAMO_DESDE )
        x = KPB_TRAMO_HASTA - KPB_TRAMO_DESDE;
    float f = IntToFloat( x );
    return 0.03 * f + 0.47 * f * f / ( 2.0 * IntToFloat( KPB_TRAMO_HASTA - KPB_TRAMO_DESDE ) );
}

int KPB_tributo( object oPC, int nDeposito );
int KPB_tributo( object oPC, int nDeposito ) {
    int nAntes = KPB_saldo( oPC );
    int nDespues = nAntes + nDeposito;
    int nAlto = ( nDespues > KPB_TRAMO_HASTA ? nDespues - KPB_TRAMO_HASTA : 0 ) - ( nAntes > KPB_TRAMO_HASTA ? nAntes - KPB_TRAMO_HASTA : 0 );
    return FloatToInt( KPB_rampa( nDespues ) - KPB_rampa( nAntes ) ) + nAlto / 2;
}

json KPB_texto( string sBind );
json KPB_texto( string sBind ) {
    return NuiHeight( NuiLabel( NuiBind( sBind ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 26.0 );
}

json KPB_boton( string s, string sId );
json KPB_boton( string s, string sId ) {
    return NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( s ) ), sId ), 190.0 ), 30.0 );
}

json KPB_fila( json a, json b );
json KPB_fila( json a, json b ) {
    return NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), a ), b ) );
}

// Actualiza saldo y aviso. nPendiente > 0 habilita "Confirmar".
void KPB_refrescar( object oPC, int nTok, string sAviso, int nPendiente );
void KPB_refrescar( object oPC, int nTok, string sAviso, int nPendiente ) {
    SetLocalInt( oPC, "KPBdep", nPendiente );
    NuiSetBind( oPC, nTok, "saldo", JsonString( "Saldo en la cuenta: " + IntToString( KPB_saldo( oPC ) ) + " po" ) );
    NuiSetBind( oPC, nTok, "aviso", JsonString( sAviso ) );
    NuiSetBind( oPC, nTok, "confirmar", JsonBool( nPendiente > 0 ) );
}

void KPB_ventana( object oPC );
void KPB_ventana( object oPC ) {
    int nViejo = NuiFindWindow( oPC, KPB_CTA );
    if( nViejo != 0 )
        NuiDestroy( oPC, nViejo );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, KPB_texto( "saldo" ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiWidth( NuiTextEdit( JsonString( "Cantidad" ), NuiBind( "oro" ), 9, FALSE ), 190.0 ), 30.0 ) );
    jCol = JsonArrayInsert( jCol, KPB_fila( KPB_boton( "Depositar", "kpb_dep" ), KPB_boton( "Retirar", "kpb_ret" ) ) );
    jCol = JsonArrayInsert( jCol, KPB_fila( KPB_boton( "Depositar todo", "kpb_dep_todo" ), KPB_boton( "Retirar todo", "kpb_ret_todo" ) ) );
    jCol = JsonArrayInsert( jCol, KPB_texto( "aviso" ) );
    jCol = JsonArrayInsert( jCol, NuiEnabled( KPB_boton( "Confirmar depósito", "kpb_conf" ), NuiBind( "confirmar" ) ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Cuenta personal" ), NuiRect( -1.0, -1.0, 440.0, 290.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    int nTok = NuiCreate( oPC, jVentana, KPB_CTA );
    NuiSetBind( oPC, nTok, "oro", JsonString( "" ) );
    KPB_refrescar( oPC, nTok, "Los depósitos pueden pagar tributo a la ciudad.", 0 );
}

void KPB_depositar( object oPC, int nTok, int nOro, int nTributo );
void KPB_depositar( object oPC, int nTok, int nOro, int nTributo ) {
    if( nOro > GetGold( oPC ) || KPB_saldo( oPC ) > 2000000000 - nOro || GetLocalInt( oPC, "KPBpago" ) ) {
        KPB_refrescar( oPC, nTok, "No tienes esa cantidad.", 0 );
        return;
    }
    if( RDO_nwnxCreature() )
        NWNX_Creature_SetGold( oPC, GetGold( oPC ) - nOro );
    else {
        SetLocalInt( oPC, "KPBpago", TRUE );
        AssignCommand( oPC, TakeGoldFromCreature( nOro, oPC, TRUE ) );
        DelayCommand( 1.0, DeleteLocalInt( oPC, "KPBpago" ) );
    }
    CIB_Oro_ajustarTrueque( oPC, -nOro );
    SetCampaignInt( "kpb_bank", "KPB_BANK_BALANCE", KPB_saldo( oPC ) + nOro - nTributo, oPC );
    SetCampaignInt( "kpb_bank", "KPB_DEPO_YEAR", GetCalendarYear(), oPC );
    SetCampaignInt( "kpb_bank", "KPB_DEPO_MONTH", GetCalendarMonth(), oPC );
    SetCampaignInt( "kpb_bank", "KPB_DEPO_DAY", GetCalendarDay(), oPC );
    PPIS_exportar( oPC );
    KPB_refrescar( oPC, nTok, "Depositaste " + IntToString( nOro ) + " po" + ( nTributo > 0 ? " (tributo: " + IntToString( nTributo ) + ")." : "." ), 0 );
}

void KPB_retirar( object oPC, int nTok, int nOro );
void KPB_retirar( object oPC, int nTok, int nOro ) {
    if( nOro <= 0 || nOro > KPB_saldo( oPC ) ) {
        KPB_refrescar( oPC, nTok, "No tienes esa cantidad en la cuenta.", 0 );
        return;
    }
    SetCampaignInt( "kpb_bank", "KPB_BANK_BALANCE", KPB_saldo( oPC ) - nOro, oPC );
    GiveGoldToCreature( oPC, nOro );
    CIB_Oro_ajustarTrueque( oPC, nOro );
    PPIS_exportar( oPC );
    KPB_refrescar( oPC, nTok, "Retiraste " + IntToString( nOro ) + " po.", 0 );
}

// Eventos NUI de la ventana "kpb_cuenta" (los despacha qst_nui).
void KPB_onNui();
void KPB_onNui() {
    object oPC = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( oPC, nTok ) != KPB_CTA || NuiGetEventType() != "click" || GetIsDM( oPC ) )
        return;
    object oBanquero = GetLocalObject( oPC, "KPBnpc" );
    if( !GetIsObjectValid( oBanquero ) || GetArea( oBanquero ) != GetArea( oPC ) || GetDistanceBetween( oBanquero, oPC ) > 8.0 ) {
        NuiDestroy( oPC, nTok );
        SendMessageToPC( oPC, "Acércate al banquero." );
        return;
    }
    string sElem = NuiGetEventElement();
    int nOro = StringToInt( JsonGetString( NuiGetBind( oPC, nTok, "oro" ) ) );
    if( sElem == "kpb_ret" )
        KPB_retirar( oPC, nTok, nOro );
    else if( sElem == "kpb_ret_todo" )
        KPB_retirar( oPC, nTok, KPB_saldo( oPC ) );
    else if( sElem == "kpb_dep" || sElem == "kpb_dep_todo" || sElem == "kpb_conf" ) {
        if( sElem == "kpb_dep_todo" )
            nOro = GetGold( oPC );
        else if( sElem == "kpb_conf" )
            nOro = GetLocalInt( oPC, "KPBdep" );
        if( nOro <= 0 || nOro > GetGold( oPC ) ) {
            KPB_refrescar( oPC, nTok, "No tienes esa cantidad.", 0 );
            return;
        }
        int nTributo = KPB_tributo( oPC, nOro );
        if( nTributo > 0 && sElem != "kpb_conf" )
            KPB_refrescar( oPC, nTok, "Tributo: " + IntToString( nTributo ) + " po. Entran " + IntToString( nOro - nTributo ) + " a tu cuenta.", nOro );
        else
            KPB_depositar( oPC, nTok, nOro, nTributo );
    }
}
