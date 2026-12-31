//::///////////////////////////////////////////////
// Evento OnItemEquipped
// Script original por Zero
// Retocado por Dragoncin
//:://////////////////////////////////////////////

//#include "Tesoro_inc"
#include "inventario_inc"
#include "IPS_inc"
#include "InvRed_inc"
#include "Item_inc"
#include "Horses_inc"
#include "Competencias_inc"
#include "RdO_Clases_inc"
#include "ReglasDeLaCasa"
#include "Mod_inc"
#include "inc_ca_arma"
#include "prc_inc_skin"
#include "prc_ipfeat_const"


int tieneEfectoPolymorph( object creature ) {
    effect effectIterator = GetFirstEffect( creature );
    while( GetIsEffectValid( effectIterator ) ) {
        if( GetEffectType( effectIterator ) == EFFECT_TYPE_POLYMORPH )
            return TRUE;
        effectIterator = GetNextEffect( creature );
    }
    return FALSE;
}

void main() {
    DelayCommand(0.3, ExecuteScript("rdo_tam_ent", GetPCItemLastEquippedBy())); // (12/2026) tamaño: daño del arma
    DelayCommand(0.5, ExecuteScript("rdo_copo", GetPCItemLastEquippedBy())); // (12/2026) Snowflake Wardance

    object oItem = GetPCItemLastEquipped();
    object oPC   = GetPCItemLastEquippedBy();

    ExecuteScript("rdo_arma_intel", oPC); // (12/2026) el arma inteligente rechaza a quien no tiene fama
    // (12/2026) el arma danzante no se puede empuñar mientras su copia pelea
    if( GetIsObjectValid( GetLocalObject( oPC, "RDOdanza" ) ) && GetLocalObject( oPC, "RDOdanzaArma" ) == oItem ) {
        SetLocalInt( oPC, "RDOarmaRechaza", TRUE ); // que no cobre el cambio de arma
        SendMessageToPC( oPC, "Tu arma todavía está bailando." );
        AssignCommand( oPC, ActionUnequipItem( oItem ) );
    }

    if( GetIsPC(oPC) && (!GetIsDM(oPC)) ) {
        if( IPS_Item_getIsAdept(oItem) )
            IPS_Subject_onEquip( oPC, oItem );
        else if( Item_esMunicionInfinita( oItem, oPC ) )
            Item_marcarMunicionInfinita( oItem ); // (12/2026) la crea el motor: ni ilegal ni "debe ser convertido"
        else if( GetLocalInt( oItem, "MUNinf" ) )
            DestroyObject( oItem ); // resto de esa municion sin el arma empunada
        else if( !Mod_esItemHabilitadoEquipar( oItem ) && !tieneEfectoPolymorph(oPC) ) {
            //Extension del control de items ilegales
            if( GetTag(oItem) != Tesoro_ITEM_TAG  &&  GetGoldPieceValue(oItem) > 3000 ) {
                SendMessageToPC( oPC, "Este objecto se registra como ilegal: "+GetName(oItem)+", type="+IntToString(GetBaseItemType(oItem)) );
                WriteTimestampedLogEntry(GetName(oPC)+" ha intentado tomar un objeto que se registra como ilegal:"+GetName(oItem)+", type="+IntToString(GetBaseItemType(oItem)) );
                Item_tirar( oItem, oPC );
                return;
            }
            SendMessageToPC( oPC, "ADVERTENCIA: el item '"+GetName(oItem)+"' recién equipado debe ser convertido al nuevo sistema. Tag="+GetTag(oItem) );
            AssignCommand( oPC, ActionUnequipItem( oItem ) );
        }
    }

    ExecuteScript("prc_equip", oPC);

    if( GetIsPC(oPC) && !GetIsDM(oPC) )
        CaArma_sincronizar( oPC ); // (12/2026) CA de armas dobles como CA de escudo

    Competencias_onEquip( oPC, oItem );
    RdO_Classes_onEquip( oPC, oItem );
    Horses_onEquip(oItem, oPC);

    Speed_applyModifiedSpeed( oPC );

    RdlC_ajustarFalloArcano( oPC );

    if (!GetIsDM(oPC) && GetIsPC(oPC)) {
        int tipoBase = GetBaseItemType(oItem);
        if (GetIsInCombat(oPC) == TRUE && !GetLocalInt(oPC, "RDOarmaRechaza"))
        {
            if ( !(  tipoBase==BASE_ITEM_ARROW ||
                     tipoBase==BASE_ITEM_BOLT ||
                     tipoBase==BASE_ITEM_BULLET ||
                     (GetHasFeat(FEAT_IMPROVED_INITIATIVE, oPC) && (Item_GetIsMeleeWeapon(oItem) || Item_GetIsRangedWeapon(oItem)))
                   )
                )
            {
                // (12/2026) Pierde sus acciones pero no la Destreza en la CA: Esquiva prodigiosa en la piel mientras dura
                ExecuteScript("rdo_esquiva_lim", oPC);
                AddItemProperty(DURATION_TYPE_TEMPORARY, ItemPropertyBonusFeat(IP_CONST_FEAT_UNCANNY_DODGE1), GetPCSkin(oPC), 6.0);
                ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectCutsceneParalyze(), oPC, 6.0);
                DelayCommand(6.0, ExecuteScript("rdo_esquiva_lim", oPC));
                // (12/2026) decir por qué: la dote solo evita la demora al cambiar de arma
                SendMessageToPC( oPC, Item_GetIsMeleeWeapon(oItem) || Item_GetIsRangedWeapon(oItem)
                    ? "Pierdes el asalto al cambiar de arma en combate porque no tienes la dote Iniciativa mejorada."
                    : "Pierdes el asalto por equiparte esto en combate." );
            }
        }

        if ((GetLocalInt(oPC, ESTADO_INVENTARIO_REDUCIDO) == INVENTARIO_REDUCIDO_ACTIVADO) && (GetLocalInt(GetArea(oPC), "puede") != 1))
            inventory_cambiarItem(oPC, oItem);

        InventarioReducido_onEquip(oPC, oItem);
    }
}
