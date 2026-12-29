// rdo_marcas_inc - (12/2026) Marcas que la IA le deja a su blanco (RDOya<conjuro>, RDOprov). Las borra el propio blanco
// (si la criatura muere sus temporizadores se pierden) y mod_onenter limpia las que hayan quedado guardadas.
void RDO_marcar( object o, string sMarca, float fSegundos ) {
    SetLocalInt( o, sMarca, TRUE );
    string s = GetLocalString( o, "RDOmarcas" );
    if( FindSubString( s, "," + sMarca + "," ) < 0 )
        SetLocalString( o, "RDOmarcas", ( s == "" ? "," : s ) + sMarca + "," );
    AssignCommand( o, DelayCommand( fSegundos, DeleteLocalInt( o, sMarca ) ) );
}

void RDO_limpiarMarcas( object o ) {
    string s = GetLocalString( o, "RDOmarcas" );
    DeleteLocalInt( o, "RDOprov" );
    while( GetStringLength( s ) > 1 ) {
        s = GetStringRight( s, GetStringLength( s ) - 1 ); // saca la coma inicial
        int p = FindSubString( s, "," );
        if( p < 0 )
            break;
        DeleteLocalInt( o, GetStringLeft( s, p ) );
        s = GetStringRight( s, GetStringLength( s ) - p );
    }
    DeleteLocalString( o, "RDOmarcas" );
}
