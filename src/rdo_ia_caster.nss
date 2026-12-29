// rdo_ia_caster - (12/2026) perfil lanzador. Sin buffs propios en pelea. Cura si esta mal; el apoyo se tira solo sin
// amenaza y si rinde mas que atacar; elige el ataque por su valor (area solo sin aliados dentro); sin conjuros, pelea.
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
    if( !GetIsObjectValid( IA_amenaza() ) ) // con uno en la cara no se buffea
        IA_apoyo();
    int nEscudo = IA_escudo( o );
    IA_disipar( o, nEscudo );
    IA_toque( o, nEscudo );
    // siempre se comparan las tres: pegar con lo que tiene, el mejor conjuro, o apartarse
    int nArma = IA_valorArma( o );
    int nPiso = gValor > nArma ? gValor : nArma;
    if( IA_apartarse( o, IA_mejor( o, nPiso, nEscudo ) ) )
        return;
    if( IA_atacar( o, nPiso, nEscudo ) )
        return;
    if( gApoyo >= 0 && gValor >= nArma ) {
        ClearAllActions();
        if( bZona )
            ActionCastSpellAtLocation( gApoyo, gZona );
        else
            ActionCastSpellAtObject( gApoyo, oApoyo );
        return;
    }
    if( IA_sinConjuros( o ) || IA_dote( o ) )
        return;
    // sin conjuro que sirva pelea con lo que tenga, como su arma: el de arco dispara de lejos, el de mano va al cuerpo
    int nTiene = GetLocalInt( OBJECT_SELF, "RDOarma" );
    if( nTiene && GetDistanceToObject( o ) > 3.0 && ( nTiene == 2 || IA_trabado() ) )
        IA_disparar( o );
    else
        IA_pegar( o );
}
