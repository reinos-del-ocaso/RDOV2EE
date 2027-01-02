// qst_cul_spawn - crea UNA criatura del ritual (qst_cul_inc). OBJECT_SELF = area; lee CULtipo (0 sectario, 1 demonio), CULcr,
// CULmin, CULmax y CULloc; la deja en CULnuevo. Usa las tablas ADE y el marcado del RandomSpawn (XP normal).
#include "RS_sgeTools"
#include "RS_ade"

// Descriptor al azar entre los de CR nMin..nMax; si no hay, el de CR mas cercano. Los lideres ("L") no cuentan.
string CUL_elegir( string sTabla, int nMin, int nMax ) {
    int n = GetStringLength( sTabla ) / 40;
    int i, nVistos = 0, nDif = 1000;
    string sElegido = "", sCercano = "";
    for( i = 0; i < n; i++ ) {
        string s = GetSubString( sTabla, i * 40, 40 );
        if( GetSubString( s, 4, 1 ) == "L" )
            continue;
        int nCr = StringToInt( GetSubString( s, 0, 3 ) );
        if( nCr >= nMin && nCr <= nMax ) {
            nVistos++;
            if( Random( nVistos ) == 0 )
                sElegido = s;
        }
        int d = nCr < nMin ? nMin - nCr : nCr - nMax;
        if( d < nDif ) {
            nDif = d;
            sCercano = s;
        }
    }
    return sElegido != "" ? sElegido : sCercano;
}

void main() {
    int nMin = GetLocalInt( OBJECT_SELF, "CULmin" );
    int nMax = GetLocalInt( OBJECT_SELF, "CULmax" );
    string sTabla = GetLocalInt( OBJECT_SELF, "CULtipo" )
        ? RS_ArregloDMDs_sumar( ADE_Planar_Demon_get(), ADE_Demon_Abisai_get() )
        : ADE_Merc_HuSorc_get();
    string s = CUL_elegir( sTabla, nMin, nMax );
    if( s == "" )
        return;
    string sRes = GetSubString( s, 23, 16 );
    while( GetStringRight( sRes, 1 ) == " " )
        sRes = GetStringLeft( sRes, GetStringLength( sRes ) - 1 );

    struct RS_DatosSGE datosSGE = RS_getDatosSGE_sinUbicacion();
    datosSGE.dificultadEncuentro = GetLocalInt( OBJECT_SELF, "CULcr" );
    datosSGE.numeroEncuentroSucesivo = -3; // encuentro forzado: sin fta ni refuerzos
    datosSGE.cantidadRefuerzos = 0;
    datosSGE.poderRelativoEncuentro = RS_PODER_RELATIVO_TIPICO_ENCUENTROS_INCIALES;
    datosSGE.faccionId = STANDARD_FACTION_MERCHANT;
    datosSGE.ubicacionEncuentro = GetLocalLocation( OBJECT_SELF, "CULloc" );

    SetLocalInt( OBJECT_SELF, "QSTcapt", TRUE ); // RS_marcarCriatura anota la criatura creada
    SetLocalInt( OBJECT_SELF, "QSTcaptN", 0 );
    RS_generarCriatura( datosSGE, StringToInt( GetSubString( s, 0, 3 ) ), sRes );
    if( GetLocalInt( OBJECT_SELF, "QSTcaptN" ) > 0 )
        SetLocalObject( OBJECT_SELF, "CULnuevo", GetLocalObject( OBJECT_SELF, "QSTcapt0" ) );
    DeleteLocalObject( OBJECT_SELF, "QSTcapt0" );
    DeleteLocalInt( OBJECT_SELF, "QSTcapt" );
    DeleteLocalInt( OBJECT_SELF, "QSTcaptN" );
    DeleteLocalFloat( OBJECT_SELF, "QSTcaptFae" );
}
