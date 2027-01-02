// rdo_cono_inc - (1/2027) Esta bajo el cono antimagia de un beholder (rdo_cono)? Sin dependencias: la usan el gancho
// de conjuros y las validaciones de objetivo de PRC.
int RDO_bajoCono( object o ) {
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOcono" )
            return TRUE;
        e = GetNextEffect( o );
    }
    return FALSE;
}
