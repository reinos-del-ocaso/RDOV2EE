// (12/2026) Nombre propio de cada arma inteligente: se elige la primera vez y queda guardado en el arma.
const string ARMA_INTEL_NOMBRES = "Aldara|Brunilda|Ceniza|Dagmar|Elarion|Fenris|Galatea|Hesper|Ishara|Jorund|Kaelen|Lirio|Morgana|Nahar|Orión|Perdición|Quimera|Rocío|Sombra|Talos|Umbra|Vesper|Yrsa|Zarathel|";

string ArmaIntel_nombre( object oArma ) {
    string sNombre = GetLocalString( oArma, "RDOarmaNombre" );
    if( sNombre != "" )
        return sNombre;
    string sResto = ARMA_INTEL_NOMBRES;
    int nCuantos = 0, i;
    for( i = 0; i < GetStringLength( sResto ); i++ )
        if( GetSubString( sResto, i, 1 ) == "|" )
            nCuantos++;
    for( i = Random( nCuantos ); i > 0; i-- )
        sResto = GetSubString( sResto, FindSubString( sResto, "|" ) + 1, GetStringLength( sResto ) );
    sNombre = GetSubString( sResto, 0, FindSubString( sResto, "|" ) );
    SetLocalString( oArma, "RDOarmaNombre", sNombre );
    return sNombre;
}
