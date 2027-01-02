// (12/2026) Arma danzante: la activa el poder único del arma (mod_onactivate; OBJECT_SELF = el PJ, local RDOdanzaPedida).
// Una criatura sin cuerpo visible pelea 10 asaltos con una copia del arma y con el ataque base del portador.
// El arma original queda en el inventario del jugador: si el servidor se cae no se pierde nada.
#include "ips_property_inc"
#include "item_inc"
#include "nwnx_creature"
#include "rdo_nwnx_inc"

void RDO_danzaSoltar( object oArma, int nIntentos ) {
    object oPC = OBJECT_SELF;
    if( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC ) != oArma && GetItemInSlot( INVENTORY_SLOT_LEFTHAND, oPC ) != oArma )
        return;
    ActionUnequipItem( oArma );
    if( nIntentos > 0 )
        DelayCommand( 1.0, RDO_danzaSoltar( oArma, nIntentos - 1 ) );
}

void RDO_danzaPreparar( object oCre, object oPC, object oCopia ) {
    int nBase = GetBaseAttackBonus( oPC );
    if( RDO_nwnxCreature() )
        NWNX_Creature_SetBaseAttackBonus( oCre, nBase );
    else
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectAttackIncrease( nBase > 1 ? nBase - 1 : 1 ) ), oCre );
    int nAtaques = ( nBase - 1 ) / 5 + 1;
    SetBaseAttackBonus( nAtaques > 4 ? 4 : nAtaques, oCre ); // la función del juego fija la cantidad de ataques
    // la dominación de escena permite tener además otros dominados; la marca de trama va después
    AssignCommand( oPC, ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneDominated() ), oCre ) );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneGhost() ), oCre );
    DelayCommand( 0.5, SetPlotFlag( oCre, TRUE ) );
    // el primer paso la hace empuñar (después de dominarla, que le borra las acciones); lo agenda ella por si el dueño se va
    AssignCommand( oCre, DelayCommand( 0.5, ExecuteScript( "rdo_danza_paso", oCre ) ) );
}

void main() {
    object oPC = OBJECT_SELF;
    object oArma = GetLocalObject( oPC, "RDOdanzaPedida" );
    DeleteLocalObject( oPC, "RDOdanzaPedida" );
    if( !GetIsObjectValid( oArma ) || IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_DANCING_WEAPON, oArma ) == "" )
        return;
    if( GetIsObjectValid( GetLocalObject( oPC, "RDOdanza" ) ) ) {
        SendMessageToPC( oPC, "Ya tienes un arma bailando." );
        return;
    }
    if( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC ) != oArma && GetItemInSlot( INVENTORY_SLOT_LEFTHAND, oPC ) != oArma ) {
        SendMessageToPC( oPC, "Tienes que empuñar el arma para soltarla." );
        return;
    }
    object oCre = CreateObject( OBJECT_TYPE_CREATURE, "rdo_danzante", GetLocation( oPC ) );
    if( !GetIsObjectValid( oCre ) )
        return;
    SetName( oCre, GetName( oArma ) );
    object oCopia = CopyItem( oArma, oCre, TRUE );
    if( !GetIsObjectValid( oCopia ) ) {
        DestroyObject( oCre );
        return;
    }
    SetIdentified( oCopia, TRUE );
    SetDroppableFlag( oCopia, FALSE );
    // Competencias propias del tipo de arma (las exóticas del módulo)
    if( RDO_nwnxCreature() ) {
        int i;
        for( i = 0; i < 5; i++ ) {
            string sDote = Get2DAString( "baseitems", "ReqFeat" + IntToString( i ), GetBaseItemType( oCopia ) );
            if( sDote != "" )
                NWNX_Creature_AddFeat( oCre, StringToInt( sDote ) );
        }
    }
    SetLocalObject( oPC, "RDOdanza", oCre );
    SetLocalObject( oPC, "RDOdanzaArma", oArma );
    SetLocalObject( oCre, "RDOdueno", oPC );
    SetLocalObject( oCre, "RDOarma", oArma );
    SetLocalObject( oCre, "RDOcopia", oCopia );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SUMMON_MONSTER_1 ), GetLocation( oPC ) );
    FloatingTextStringOnCreature( GetName( oArma ) + " se suelta y pelea sola.", oPC, FALSE );
    AssignCommand( oPC, RDO_danzaSoltar( oArma, 6 ) );
    DelayCommand( 0.2, RDO_danzaPreparar( oCre, oPC, oCopia ) );
}
