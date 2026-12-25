/******************* onItemUnAquire handler *************************************
Author: original por Zero. Emprolijado y agregados por Inquisidor.
ScripName: x2_mod_def_unaqu
*******************************************************************************/

#include "x2_inc_switches"
#include "CIB_frente"
#include "IPS_Pj_inc"
#include "InvRed_inc"
#include "inventario_inc"
#include "Muerte_inc"
#include "Mercenario_inc"


// (12/2026) desarme: un arma perdida en combate vuelve al inventario en lugar de quedar en el suelo.
void devolverArmaPerdida( object oArma, object oPJ )
{
    // solo si sigue en el suelo (no la tiene otro, ni un contenedor, ni la ventana de trueque)
    if( !GetIsObjectValid( oArma ) || !GetIsObjectValid( oPJ ) )
        return;
    if( GetIsObjectValid( GetItemPossessor( oArma ) ) || !GetIsObjectValid( GetArea( oArma ) ) )
        return;

    DeleteLocalInt( oArma, "pj" );              // no penalizar al duenio al recuperarla
    SetLocalInt( oArma, "RDOdevArma", TRUE );   // sin aviso al party (cib_frente)
    SetLocalInt( oArma, "RDOdevReciente", TRUE ); // evita un bucle si otro sistema la vuelve a tirar

    object oCopia = CopyItem( oArma, oPJ, TRUE );
    if( !GetIsObjectValid( oCopia ) )
        return;
    DestroyObject( oArma );
    DelayCommand( 3.0, DeleteLocalInt( oCopia, "RDOdevReciente" ) );
    FloatingTextStringOnCreature( "Recuperas tu arma: " + GetName( oCopia ), oPJ, FALSE );
}


void main()
// Original por Zero. Emprolijado y agregados por Inquisidor
{

    object oItem = GetModuleItemLost();
    object oUser = GetModuleItemLostBy();

    if( GetIsDM(oUser) )
    {
        if (!Inventario_esObjetoTomadoDelModulo(oItem)) {
            SendMessageToPC(oUser, "No se permite traer objetos de fuera del modulo");
            DestroyObject(oItem, 0.1);
        }
    } else if ( GetIsPC(oUser) ) {

        Muerte_onUnacquire( oUser, oItem );
        Mercenario_onPcUnacquiresItem( oUser, oItem );

        if( GetCampaignInt("PVP", "Assasin", oUser) == 1 )
            SetLocalInt(oItem, "pj", 2);
        else
            SetLocalInt(oItem, "pj", 1);

        if( oItem != OBJECT_INVALID )
            IPS_Pj_onUnacquire( oUser, oItem );

        InventarioReducido_onUnacquire( oUser, oItem );

        // (12/2026) al copiar un pergamino al libro puede haber aprendido Volar
        if( !GetIsObjectValid( oItem ) || GetBaseItemType( oItem ) == BASE_ITEM_SPELLSCROLL )
            DelayCommand( 1.0, ExecuteScript( "rdo_alas", oUser ) );

        // (12/2026) arma perdida en combate (p. ej. desarme)
        if( GetIsInCombat( oUser )
            && GetCurrentHitPoints( oUser ) > 0
            && Get2DAString( "baseitems", "WeaponType", GetBaseItemType( oItem ) ) != ""
            && !GetLocalInt( oItem, "RDOdevReciente" )
        )
            DelayCommand( 0.2, devolverArmaPerdida( oItem, oUser ) );

    } else if( GetIsObjectValid(GetMaster(oUser)) ) {

        if( GetLocalInt(oItem, "esDelMercenario") == TRUE) {
            AssignCommand(oUser, ClearAllActions());
            if (GetRacialType(oUser)!=RACIAL_TYPE_UNDEAD)
                AssignCommand(oUser, ActionSpeakString("Creo que eso me pertenece", TALKVOLUME_TALK));
            //FloatingTextStringOnCreature("Creo que eso me pertenece", oUser, TRUE);
            object oCopia = CopyItem(oItem, oUser, TRUE);
            SetDroppableFlag(oCopia, FALSE);
            DestroyObject(oItem, 0.2);
            return;
        }
    }

    CIB_onUnaquire( oItem, oUser );

    ExecuteScript("prc_onunaquire", oItem);


    // * Generic Item Script Execution Code
    // * If MODULE_SWITCH_EXECUTE_TAGBASED_SCRIPTS is set to TRUE on the module,
    // * it will execute a script that has the same name as the item's tag
    // * inside this script you can manage scripts for all events by checking against
    // * GetUserDefinedItemEventNumber(). See x2_it_example.nss
    if (GetModuleSwitchValue(MODULE_SWITCH_ENABLE_TAGBASED_SCRIPTS) == TRUE)
    {
        SetUserDefinedItemEventNumber(X2_ITEM_EVENT_UNACQUIRE);
        int nRet =   ExecuteScriptAndReturnInt(GetUserDefinedItemEventScriptName(oItem),OBJECT_SELF);
        if (nRet == X2_EXECUTE_SCRIPT_END)
        {
            return;
        }
    }

}
