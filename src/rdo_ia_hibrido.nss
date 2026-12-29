// rdo_ia_hibrido - (12/2026) Perfil hibrido: pelea y ademas tiene con que (paladines, exploradores, de pelea con
// apoyo, mezclas con poca magia). Cada turno pesa conjuro, cura o apoyo contra el arma; si gana el arma maniobra como
// el de cuerpo a cuerpo (furtivo, sigilo, dotes). No se aparta como el lanzador ni pierde moral sin conjuros.
#include "rdo_ia_magia_inc"

void main() {
    if( IA_ocupado() || IA_purga() )
        return;
    if( !GetHasSpell( SPELL_CURE_LIGHT_WOUNDS ) && !GetHasSpell( SPELL_CURE_MODERATE_WOUNDS ) && IA_pocion() )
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
    if( IA_preparar( o ) || IA_aptitud( o ) )
        return;
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    IA_curas();
    if( !GetIsObjectValid( IA_amenaza() ) )
        IA_apoyo();
    int nEscudo = IA_escudo( o );
    IA_disipar( o, nEscudo );
    IA_toque( o, nEscudo );
    int nArma = IA_valorArma( o );
    if( IA_atacar( o, gValor > nArma ? gValor : nArma, nEscudo ) )
        return;
    if( gApoyo >= 0 && gValor >= nArma ) {
        ClearAllActions();
        if( bZona )
            ActionCastSpellAtLocation( gApoyo, gZona );
        else
            ActionCastSpellAtObject( gApoyo, oApoyo );
        return;
    }
    if( IA_desenganche() || IA_esconderse( o ) || IA_dote( o ) )
        return;
    if( GetDistanceToObject( o ) <= 3.0 ) {
        DeleteLocalInt( OBJECT_SELF, "RDOsinLlegar" );
        IA_pegar( o );
        return;
    }
    // el de arco dispara; el de mano solo si esta clavado o hace 3 turnos que no llega
    int nTiene = GetLocalInt( OBJECT_SELF, "RDOarma" );
    int nSin = GetLocalInt( OBJECT_SELF, "RDOsinLlegar" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOsinLlegar", nSin );
    if( nTiene && ( nTiene == 2 || nSin >= 3 || IA_trabado() ) )
        IA_disparar( o );
    else
        IA_pegar( o );
}
