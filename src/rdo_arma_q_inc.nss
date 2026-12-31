// (12/2026) Quita al portador todos los efectos que le puso su arma inteligente (llevan la etiqueta RDO_ARMA_...).
// La recarga de cada poder no cambia.
void ArmaIntel_quitarEfectos( object oPC ) {
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        if( GetStringLeft( GetEffectTag( e ), 9 ) == "RDO_ARMA_" )
            RemoveEffect( oPC, e );
        e = GetNextEffect( oPC );
    }
}
