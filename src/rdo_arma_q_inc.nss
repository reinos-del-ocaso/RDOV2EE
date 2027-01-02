// (12/2026) Quita al portador todos los efectos que le puso su arma inteligente (llevan la etiqueta RDO_ARMA_...).
// La recarga de cada poder no cambia.
// La canción del arma llega al grupo: lleva su propia etiqueta, con el portador, para poder quitarla de todos.
string ArmaIntel_tagCancion( object oPC ) {
    return "RDO_ARMAC_" + ObjectToString( oPC );
}

void ArmaIntel_quitarEfectos( object oPC ) {
    string sCancion = ArmaIntel_tagCancion( oPC );
    object o = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( o ) ) {
        effect eCancion = GetFirstEffect( o );
        while( GetIsEffectValid( eCancion ) ) {
            if( GetEffectTag( eCancion ) == sCancion )
                RemoveEffect( o, eCancion );
            eCancion = GetNextEffect( o );
        }
        o = GetNextFactionMember( oPC, FALSE );
    }
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        if( GetStringLeft( GetEffectTag( e ), 9 ) == "RDO_ARMA_" )
            RemoveEffect( oPC, e );
        e = GetNextEffect( oPC );
    }
}
