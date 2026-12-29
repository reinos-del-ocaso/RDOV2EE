// rdo_ia_melee - (12/2026) perfil cuerpo a cuerpo. Con arco (RDOarma) dispara si esta clavado o hace 3 turnos que no llega.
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
    IA_grito();
    if( IA_aptitud( o ) )
        return;
    if( GetDistanceToObject( o ) <= 3.0 ) {
        DeleteLocalInt( OBJECT_SELF, "RDOsinLlegar" );
        if( GetHasFeat( FEAT_KNOCKDOWN ) && !Random( 4 ) && GetCreatureSize( o ) <= GetCreatureSize( OBJECT_SELF ) ) {
            ClearAllActions();
            ActionUseFeat( FEAT_KNOCKDOWN, o );
        } else
            IA_pegar( o );
        return;
    }
    int nSin = GetLocalInt( OBJECT_SELF, "RDOsinLlegar" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOsinLlegar", nSin );
    if( GetLocalInt( OBJECT_SELF, "RDOarma" ) && ( nSin >= 3 || IA_trabado() ) )
        IA_disparar( o );
    else
        IA_pegar( o );
}
