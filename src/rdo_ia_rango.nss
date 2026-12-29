// rdo_ia_rango - (12/2026) perfil arquero. Con alguien encima elige: alejarse (a lo sumo 2 seguidas), sacar el arma
// de mano (si tiene y no tiene disparo a bocajarro) o seguir disparando.
#include "rdo_ia_inc"
void main() {
    if( IA_ocupado() || IA_pocion() )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) ) {
        IA_buscar();
        return;
    }
    IA_anotar( o );
    if( IA_zona( o ) )
        return;
    IA_grito();
    if( IA_preparar( o ) || IA_aptitud( o ) || IA_dote( o ) )
        return;
    object oCerca = IA_enemigo( 1 );
    if( GetIsObjectValid( oCerca ) && GetDistanceToObject( oCerca ) <= 4.0 ) {
        int nHuidas = GetLocalInt( OBJECT_SELF, "RDOhuidas" );
        if( nHuidas < 2 && Random( 100 ) < 35 && !IA_trabado() ) {
            SetLocalInt( OBJECT_SELF, "RDOhuidas", nHuidas + 1 );
            ClearAllActions();
            ActionMoveAwayFromObject( oCerca, TRUE, 10.0 );
            ActionAttack( o );
            return;
        }
        DeleteLocalInt( OBJECT_SELF, "RDOhuidas" );
        if( !GetHasFeat( FEAT_POINT_BLANK_SHOT ) && GetLocalInt( OBJECT_SELF, "RDOmano" ) && Random( 2 ) ) {
            IA_pegar( oCerca );
            return;
        }
    } else
        DeleteLocalInt( OBJECT_SELF, "RDOhuidas" );
    IA_disparar( o );
}
