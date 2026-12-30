// rdo_ia_aviso - (12/2026) OBJECT_SELF ve a un invisible (local RDOavisoA): lo grita a su manera (rdo_ia_voz) y los
// suyos (los de su grupo de spawn) quedan sabiendo donde esta.
#include "rdo_grupo_inc"

void main() {
    object o = GetLocalObject( OBJECT_SELF, "RDOavisoA" );
    // solo avisa el que lo tiene a melee: de lejos o con arma de rango no se sabe donde esta, y hasta entonces lo buscan
    if( !GetIsObjectValid( o ) || GetDistanceBetween( OBJECT_SELF, o ) > 3.0 ||
        GetWeaponRanged( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND ) ) )
        return;
    // avisan todos, animales incluidos; la voz es solo de los que hablan
    if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) > 2 && !GetLocalInt( OBJECT_SELF, "RDOaviso" ) ) { // el grito a lo sumo cada 18 s; avisar, siempre
        SetLocalInt( OBJECT_SELF, "RDOaviso", TRUE );
        DelayCommand( 18.0, DeleteLocalInt( OBJECT_SELF, "RDOaviso" ) );
        SetLocalInt( OBJECT_SELF, "RDOvozTipo", 2 );
        ExecuteScript( "rdo_ia_voz", OBJECT_SELF );
    }
    int n;
    int nAvisados = 0;
    for( n = 1; n <= 12 && nAvisados < 6; n++ ) {
        object c = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n );
        if( !GetIsObjectValid( c ) || GetDistanceToObject( c ) > 20.0 )
            break;
        if( !RDO_mismoGrupo( OBJECT_SELF, c ) ) // solo su grupo: si no, se dispara la dificultad del encuentro
            continue;
        nAvisados++;
        SetLocalInt( c, "RDOvisto", TRUE );
        SetLocalLocation( c, "RDOvistoLoc", GetLocation( o ) );
        SetLocalObject( c, "RDOinv", o );
        // con el dato lo siguen 3 s y atacan ya (rdo_ia_rastro); el que ya lo venia siguiendo sigue con lo suyo
        if( !GetLocalInt( c, "RDOrastroOn" ) && GetStringLeft( GetLocalString( c, "AI_CUSTOM_AI_SCRIPT" ), 6 ) == "rdo_ia" &&
            ( GetIsPC( o ) || GetIsPC( GetMaster( o ) ) ) ) {
            SetLocalObject( c, "RDOrastroA", o );
            SetLocalInt( c, "RDOrastroT", 0 );
            SetLocalInt( c, "RDOrastroAli", TRUE );
            SetLocalInt( c, "RDOrastroOn", TRUE );
            DelayCommand( 0.1, ExecuteScript( "rdo_ia_rastro", c ) );
        }
        if( !GetIsInCombat( c ) )
            ExecuteScript( "nw_c2_default3", c ); // que se ponga en marcha
    }
}
