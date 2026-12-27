// (12/2026) Encuentros que aparecen junto a una criatura del spawn para pelear con ella (rs_patrulla, qst_mer_inc).
#include "rs_itf"

// Una criatura del spawn viva y hostil al PJ, al azar. Prefiere las que estan a mas de 20 m de cualquier PJ.
object RDO_criaturaSpawn( object area, object pc );
object RDO_criaturaSpawn( object area, object pc ) {
    object oLejos = OBJECT_INVALID;
    object oCerca = OBJECT_INVALID;
    int nLejos = 0;
    int nCerca = 0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && GetTag( o ) == RS_CRIATURA_TAG && !GetIsDead( o )
            && !GetLocalInt( o, "SPCsinPremio" ) && GetIsEnemy( pc, o ) ) {
            object p = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, o );
            if( !GetIsObjectValid( p ) || GetDistanceBetween( p, o ) > 20.0 ) {
                if( Random( ++nLejos ) == 0 )
                    oLejos = o;
            }
            else if( Random( ++nCerca ) == 0 )
                oCerca = o;
        }
        o = GetNextObjectInArea( area );
    }
    return GetIsObjectValid( oLejos ) ? oLejos : oCerca;
}

// Punto cerca de la criatura, para que aparezcan a su lado.
location RDO_juntoA( object oObjetivo, int i );
location RDO_juntoA( object oObjetivo, int i ) {
    vector v = GetPosition( oObjetivo );
    float fAng = IntToFloat( 40 * i + Random( 30 ) );
    v.x += 6.0 * cos( fAng );
    v.y += 6.0 * sin( fAng );
    return Location( GetArea( oObjetivo ), v, fAng + 180.0 );
}

void RDO_pelear( object atacante, object oObjetivo );
void RDO_pelear( object atacante, object oObjetivo ) {
    SetIsTemporaryEnemy( oObjetivo, atacante );
    SetIsTemporaryEnemy( atacante, oObjetivo );
    SetLocalObject( atacante, "RDOobjetivo", oObjetivo );
    DelayCommand( 1.0, ExecuteScript( "rdo_atacar", atacante ) );
}
