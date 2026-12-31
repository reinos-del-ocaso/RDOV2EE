// (12/2026) Arma danzante: lo que hace la criatura cada 2 s (OBJECT_SELF). Ataca al enemigo más cercano del dueño o lo sigue.
// Termina a los 10 asaltos (60 s) o si el dueño muere, se va, cambia de área o ya no tiene el arma.
void RDO_danzaFin() {
    object oCopia = GetLocalObject( OBJECT_SELF, "RDOcopia" );
    object oPC = GetLocalObject( OBJECT_SELF, "RDOdueno" );
    if( GetIsObjectValid( oPC ) && GetLocalObject( oPC, "RDOdanza" ) == OBJECT_SELF ) {
        DeleteLocalObject( oPC, "RDOdanza" );
        DeleteLocalObject( oPC, "RDOdanzaArma" );
        SendMessageToPC( oPC, "Tu arma deja de bailar. La tienes en el inventario." );
    }
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_UNSUMMON ), GetLocation( OBJECT_SELF ) );
    DestroyObject( oCopia );
    SetPlotFlag( OBJECT_SELF, FALSE );
    DestroyObject( OBJECT_SELF, 0.1 );
}

void main() {
    object oPC = GetLocalObject( OBJECT_SELF, "RDOdueno" );
    object oArma = GetLocalObject( OBJECT_SELF, "RDOarma" );
    int nPaso = GetLocalInt( OBJECT_SELF, "RDOpaso" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOpaso", nPaso );
    if( nPaso > 30 || !GetIsObjectValid( oPC ) || GetIsDead( oPC ) || GetArea( oPC ) != GetArea( OBJECT_SELF )
        || !GetIsObjectValid( oArma ) || GetItemPossessor( oArma ) != oPC ) {
        RDO_danzaFin();
        return;
    }
    object oCopia = GetLocalObject( OBJECT_SELF, "RDOcopia" );
    if( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND ) != oCopia )
        ActionEquipItem( oCopia, INVENTORY_SLOT_RIGHTHAND );
    else if( GetCurrentAction() != ACTION_ATTACKOBJECT ) {
        object oRival = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
        // seguir no termina solo: hay que borrar las acciones antes de atacar
        if( GetIsObjectValid( oRival ) && GetIsEnemy( oRival, oPC ) && GetDistanceBetween( OBJECT_SELF, oRival ) <= 20.0 ) {
            ClearAllActions();
            ActionAttack( oRival );
        } else if( GetCurrentAction() != ACTION_FOLLOW && GetDistanceBetween( OBJECT_SELF, oPC ) > 3.0 ) {
            ClearAllActions();
            ActionForceFollowObject( oPC, 2.0 );
        }
    }
    DelayCommand( 2.0, ExecuteScript( "rdo_danza_paso", OBJECT_SELF ) );
}
