/************************ Examinar items "vírgenes": reemplaza a la lupa (IPS + NWNX Events + NUI) ****************************
Autor: Claude para Reinos del Ocaso (12/2026).
Al examinar un item de adepto (IPS) que el jugador aun no conoce, NWNX_ON_EXAMINE_OBJECT_BEFORE (script rdo_ev_exam) cancela la ventana normal y
se estudia el item como lo hacia la lupa (IPS_Item_inspect, DC 75% del nivel). El resultado, que antes iba al texto amarillo, se muestra en una ventana
NUI sin scroll con estos botones:
 - Cerrar. Al cerrarla ya no se puede ocultar lo que se sabe del item.
 - Ocultar lo que sé (solo si el estudio fue completo): el item vuelve a "desconocido".
 - Identificar (X oro): si el estudio fue parcial, el jugador esta en una tienda que identifica y el item esta en su inventario (mismo precio que la lupa).
 Si el estudio fue parcial, el texto sugiere ir con un mercader.
Los items ya conocidos y los que no son de adepto se examinan con la ventana normal.
*********************************************************************************/

#include "nw_inc_nui"
#include "nwnx_events"
#include "ips_inc"

const string IPS_EXAMEN_VENTANA = "ips_examen";

// Costo en oro de que el mercader identifique el item (el mismo de la lupa: 15% del valor genuino, +20% si esta maldito).
int IPS_examenCosto( object oItem );
int IPS_examenCosto( object oItem ) {
    int bMaldito = ( IPS_Item_getFlags( oItem ) & IPS_ITEM_FLAG_IS_CURSED ) != 0;
    return ( IPS_Item_getGenuineGoldValue( oItem ) * ( 15 + ( bMaldito ? 20 : 0 ) ) ) / 100;
}

// Nombres de las maldiciones de oItem que se logran identificar con ese estudio ("Confusión, Hostilidad"); "" si ninguna.
string IPS_examenMaldiciones( object oItem, int nNivelMod, int nHabilidad );
string IPS_examenMaldiciones( object oItem, int nNivelMod, int nHabilidad ) {
    string sTag = GetTag( oItem );
    string sLista = "";
    int nPtr = IPS_ITEM_TAG_PROPERTIES_OFFSET;
    while( nPtr < GetStringLength( sTag ) ) {
        string sDesc = GetSubString( sTag, nPtr, IPS_ItemProperty_TOTAL_WIDTH );
        int nIndice = B62_toInt( GetSubString( sDesc, IPS_ItemProperty_INDEX_OFFSET, IPS_ItemProperty_INDEX_WIDTH ) );
        string sNombre = "";
        if( nIndice == IPS_ItemProperty_Index_CONFUSION ) sNombre = "Confusión";
        else if( nIndice == IPS_ItemProperty_Index_HOSTILITY ) sNombre = "Hostilidad";
        else if( nIndice == IPS_ItemProperty_Index_BLOODLUST ) sNombre = "Sed de sangre";
        if( sNombre != "" && IPS_ItemProperty_inspect( sDesc, oItem, nNivelMod, nHabilidad ) != "" )
            sLista += ( sLista == "" ? "" : ", " ) + sNombre;
        nPtr += IPS_ItemProperty_TOTAL_WIDTH;
    }
    return sLista;
}

// Deja en el nombre del item las maldiciones identificadas: "Espada larga (Maldito: Confusión)". No hay una propiedad de maldición visible, asi que el nombre es lo que queda.
void IPS_examenMarcarMaldito( object oItem, string sLista );
void IPS_examenMarcarMaldito( object oItem, string sLista ) {
    if( sLista == "" )
        return;
    string sNombre = GetName( oItem );
    int nPos = FindSubString( sNombre, " (Maldito:" );
    if( nPos >= 0 )
        sNombre = GetStringLeft( sNombre, nPos );
    SetName( oItem, sNombre + " (Maldito: " + sLista + ")" );
}

// Texto que explica la maldicion al jugador.
string IPS_examenTextoMaldito( string sLista );
string IPS_examenTextoMaldito( string sLista ) {
    return "\n\n¡ESTE ÍTEM ESTÁ MALDITO (" + sLista + ")! Quedó anotado en su nombre. Si la maldición despierta mientras lo llevas puesto, no podrás quitártelo por tu cuenta: se vuelve a equipar solo hasta que le lances Quitar maldición.";
}

// TRUE si oPJ puede pagar la identificacion de oItem ahora: lo tiene en su inventario y esta en una tienda que identifica.
int IPS_examenPuedePagar( object oPJ, object oItem );
int IPS_examenPuedePagar( object oPJ, object oItem ) {
    object oTienda = GetLocalObject( oPJ, IPS_Subject_storeRef_VN );
    return GetItemPossessor( oItem ) == oPJ && GetIsObjectValid( oTienda ) && GetLocalInt( oTienda, IPS_Store_doesIdentifyItems_PN );
}

// Abre (o reemplaza) la ventana con el texto y los botones indicados.
void IPS_examenVentana( object oPJ, object oItem, string sTxt, int bOcultar, int nCosto );
void IPS_examenVentana( object oPJ, object oItem, string sTxt, int bOcultar, int nCosto ) {
    int nViejo = NuiFindWindow( oPJ, IPS_EXAMEN_VENTANA );
    if( nViejo != 0 )
        NuiDestroy( oPJ, nViejo );
    SetLocalObject( oPJ, "IPSexItem", oItem );
    json jTxt = NuiHeight( NuiWidth( NuiText( NuiBind( "ex_txt" ), TRUE, NUI_SCROLLBARS_NONE ), 550.0 ), 330.0 );
    json jBtns = JsonArray();
    jBtns = JsonArrayInsert( jBtns, NuiVisible( NuiHeight( NuiWidth( NuiId( NuiButton( NuiBind( "ex_pagar_t" ) ), "ex_pagar" ), 190.0 ), 34.0 ), NuiBind( "ex_pagar_v" ) ) );
    jBtns = JsonArrayInsert( jBtns, NuiVisible( NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Ocultar lo que sé" ) ), "ex_ocultar" ), 160.0 ), 34.0 ), NuiBind( "ex_ocultar_v" ) ) );
    jBtns = JsonArrayInsert( jBtns, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Cerrar" ) ), "ex_cerrar" ), 100.0 ), 34.0 ) );
    json jRaiz = NuiGroup( NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jTxt ), NuiRow( jBtns ) ) ), FALSE, NUI_SCROLLBARS_NONE );
    json jVentana = NuiWindow( jRaiz, JsonString( GetName( oItem ) ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    int nTok = NuiCreate( oPJ, jVentana, IPS_EXAMEN_VENTANA );
    NuiSetBind( oPJ, nTok, "ex_txt", JsonString( sTxt ) );
    NuiSetBind( oPJ, nTok, "ex_ocultar_v", JsonBool( bOcultar ) );
    NuiSetBind( oPJ, nTok, "ex_pagar_v", JsonBool( nCosto > 0 ) );
    NuiSetBind( oPJ, nTok, "ex_pagar_t", JsonString( "Identificar (" + IntToString( nCosto ) + " oro)" ) );
}

// Estudia oItem como la lupa y muestra el resultado. Llamado desde el evento de examinar.
void IPS_examenAbrir( object oPJ, object oItem );
void IPS_examenAbrir( object oPJ, object oItem ) {
    int bEquipado = Item_getEquipedSlotId( oItem, oPJ ) >= 0;
    int bEnTienda = GetLocalInt( oPJ, IPS_Subject_isInAStore_VN );
    int nHabilidad = IPS_Subject_getInspectSkill( oPJ, FALSE );
    struct IPS_ItemInspectionReport report = IPS_Item_inspect( oItem, 75, nHabilidad );
    string sMaldito = IPS_examenMaldiciones( oItem, 75, nHabilidad );
    string sTxt;
    int bOcultar = FALSE;
    int nCosto = 0;
    if( report.successfulIdentificationsCounter == report.propertiesCounter ) {
        if( report.propertiesCounter > 0 )
            sTxt = "Resultados del estudio del ítem:" + report.message + "\n\nEstás convencido de que las anteriores son todas las propiedades mágicas que tiene.";
        else
            sTxt = "Resultados del estudio del ítem: no tiene propiedades mágicas.";
        if( sMaldito != "" ) {
            sTxt += IPS_examenTextoMaldito( sMaldito );
            IPS_examenMarcarMaldito( oItem, sMaldito );
        }
        sTxt += "\n\nSi cierras esta ventana ya no podrás ocultar lo que sabes de él.";
        IPS_Item_setAsKnown( oItem, bEquipado ? oPJ : OBJECT_INVALID );
        if( bEnTienda )
            IPS_Item_adjustGoldValue( oItem, oPJ );
        // si el item estudiado esta en el suelo, se pierde el conocimiento si pasa un minuto sin que nadie lo tome.
        if( GetItemPossessor( oItem ) == OBJECT_INVALID )
            AssignCommand( oItem, DelayCommand( 60.0, IPS_Item_setAsUnknownIfNotPossessed() ) );
        bOcultar = TRUE;
    } else {
        if( report.successfulIdentificationsCounter > 0 )
            sTxt = "Resultados parciales del estudio del ítem:" + report.message;
        else
            sTxt = "No notas nada fuera de lo común.";
        if( sMaldito != "" ) {
            sTxt += IPS_examenTextoMaldito( sMaldito );
            IPS_examenMarcarMaldito( oItem, sMaldito );
        }
        // (12/2026) arma doble: si el estudio parcial reconocio la CA, queda en el nombre
        string sDescCA = IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_AC_BONUS, oItem );
        if( sDescCA != "" && IPS_ItemProperty_inspect( sDescCA, oItem, 75, nHabilidad ) != "" )
            CaArma_marcarNombre( oItem, TRUE );
        sTxt += "\n\nNo logras estudiarlo por completo. Un mercader que identifique ítems podría hacerlo: llévaselo, abre su tienda y vuelve a examinarlo ahí.";
        if( IPS_examenPuedePagar( oPJ, oItem ) ) {
            nCosto = IPS_examenCosto( oItem );
            if( nCosto < 1 )
                nCosto = 1;
            sTxt += "\n\n*El mercader se ofrece a identificarlo por " + IntToString( nCosto ) + " monedas.*";
        } else if( !bEquipado )
            SetIdentified( oItem, TRUE ); // por si un item no equipado quedo sin identificar y se volvio inutilizable (igual que la lupa)
    }
    IPS_examenVentana( oPJ, oItem, sTxt, bOcultar, nCosto );
}

// Evento NWNX_ON_EXAMINE_OBJECT_BEFORE (script rdo_ev_exam). OBJECT_SELF = quien examina.
void IPS_examenEvento();
void IPS_examenEvento() {
    object oPJ = OBJECT_SELF;
    if( !GetIsPC( oPJ ) || GetIsDM( oPJ ) )
        return;
    object oItem = StringToObject( NWNX_Events_GetEventData( "EXAMINEE_OBJECT_ID" ) );
    if( !GetIsObjectValid( oItem ) || GetObjectType( oItem ) != OBJECT_TYPE_ITEM )
        return;
    if( !IPS_Item_getIsAdept( oItem ) || IPS_Item_getIsKnown( oItem ) )
        return;
    NWNX_Events_SkipEvent();
    IPS_examenAbrir( oPJ, oItem );
}

// Eventos NUI de la ventana (los despacha qst_nui).
void IPS_examenOnNui();
void IPS_examenOnNui() {
    object oPJ = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( oPJ, nTok ) != IPS_EXAMEN_VENTANA || NuiGetEventType() != "click" )
        return;
    string sElem = NuiGetEventElement();
    object oItem = GetLocalObject( oPJ, "IPSexItem" );
    if( sElem == "ex_cerrar" ) {
        NuiDestroy( oPJ, nTok );
        return;
    }
    if( !GetIsObjectValid( oItem ) ) {
        NuiDestroy( oPJ, nTok );
        SendMessageToPC( oPJ, "Ese ítem ya no está." );
        return;
    }
    int bEquipado = Item_getEquipedSlotId( oItem, oPJ ) >= 0;
    if( sElem == "ex_ocultar" ) {
        if( IPS_Item_getIsKnown( oItem ) ) {
            IPS_Item_setAsUnknown( oItem, bEquipado ? oPJ : OBJECT_INVALID );
            if( GetLocalInt( oPJ, IPS_Subject_isInAStore_VN ) )
                IPS_Item_adjustGoldValue( oItem, oPJ );
            SendMessageToPC( oPJ, "*Ocultas lo que sabes del ítem*" );
        }
        NuiDestroy( oPJ, nTok );
        return;
    }
    if( sElem == "ex_pagar" ) {
        if( IPS_Item_getIsKnown( oItem ) || !IPS_examenPuedePagar( oPJ, oItem ) ) {
            NuiDestroy( oPJ, nTok );
            SendMessageToPC( oPJ, "Ya no puedes pagar la identificación: el ítem no está en tu mochila o cerraste la tienda. Vuelve a examinarlo." );
            return;
        }
        int nCosto = IPS_examenCosto( oItem );
        if( nCosto < 1 )
            nCosto = 1;
        // el oro se vuelve a comprobar ahora (pudo haberlo dejado en el suelo o gastado con la ventana abierta) y se cobra ANTES de identificar
        int nOroAntes = GetGold( oPJ );
        if( nOroAntes < nCosto ) {
            SendMessageToPC( oPJ, "No tenías suficiente oro (" + IntToString( nCosto ) + "). Inténtalo de nuevo cuando lo tengas." );
            return;
        }
        // (12/2026) sin segunda comprobacion: el cobro es diferido y GetGold sigue mostrando el valor anterior (cobraba y no identificaba)
        AssignCommand( oPJ, TakeGoldFromCreature( nCosto, oPJ, TRUE ) );
        int bMaldito = ( IPS_Item_getFlags( oItem ) & IPS_ITEM_FLAG_IS_CURSED ) != 0;
        struct IPS_ItemInspectionReport report = IPS_Item_inspect( oItem, 0, 999 );
        string sMaldiciones = IPS_examenMaldiciones( oItem, 0, 999 );
        IPS_examenMarcarMaldito( oItem, sMaldiciones );
        IPS_Item_setAsKnown( oItem, bEquipado ? oPJ : OBJECT_INVALID );
        IPS_Item_adjustGoldValue( oItem, oPJ );
        string sTxt;
        if( bMaldito )
            sTxt = "*El mercader estudia el objeto un momento, y luego de revisar en algunos libros se dirige hacia ti para enumerarte sus cualidades mágicas:*" + report.message + "\n\n¿Entendió bien lo que le dije? ¡Está maldito! Yo que usted me quito eso de encima." + ( sMaldiciones != "" ? IPS_examenTextoMaldito( sMaldiciones ) : "" );
        else if( report.propertiesCounter > 0 )
            sTxt = "*El mercader estudia el objeto un momento, y luego de revisar en algunos libros se dirige hacia ti para enumerarte sus cualidades mágicas:*" + report.message + "\n\nLo que tienes aquí es un objeto excepcional, ¡una maravilla!";
        else
            sTxt = "*El mercader estudia el objeto un momento y te dice:* Temo decirle que esto es una baratija.";
        sTxt += "\n\nSi cierras esta ventana ya no podrás ocultar lo que sabes de él.";
        NuiSetBind( oPJ, nTok, "ex_txt", JsonString( sTxt ) );
        NuiSetBind( oPJ, nTok, "ex_pagar_v", JsonBool( FALSE ) );
        NuiSetBind( oPJ, nTok, "ex_ocultar_v", JsonBool( TRUE ) );
    }
}
