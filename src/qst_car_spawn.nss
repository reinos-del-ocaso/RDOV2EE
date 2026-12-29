// qst_car_spawn - crea UN enemigo de la carreta rota (qst_car_inc). OBJECT_SELF = area; lee CARtipo, CARcr, CARmin, CARmax,
// CARcaster y CARsalida; deja la criatura en CARnuevo. Usa las tablas ADE y el marcado del RandomSpawn (XP y botin normales).
#include "RS_sgeTools"
#include "RS_ade"

string CAR_tablaTipo( int nTipo, int bCaster ) {
    switch( nTipo ) {
        case 1: return bCaster ? ADE_Humanoid_Trasgo_getCaster() : ADE_Humanoid_Trasgo_getMelee();
        case 2: return bCaster ? ADE_Humanoid_Orco_getCaster() : ADE_Humanoid_Orco_getMelee();
        case 3: return bCaster ? ADE_Humanoid_Gnoll_getCaster() : ADE_Humanoid_Gnoll_getMelee();
    }
    return bCaster ? ADE_Merc_HuSorc_get() : RS_ArregloDMDs_sumar( ADE_Merc_HuRogue_get(), ADE_Merc_HuFight_get() );
}

// Descriptor al azar entre los de CR nMin..nMax; si no hay, el de CR mas cercano. Los lideres ("L") no cuentan.
string CAR_elegir( string sTabla, int nMin, int nMax ) {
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
    int nMin = GetLocalInt( OBJECT_SELF, "CARmin" );
    int nMax = GetLocalInt( OBJECT_SELF, "CARmax" );
    if( nMin < 1 ) nMin = 1;
    if( nMax < 1 ) nMax = 1;
    int bCaster = GetLocalInt( OBJECT_SELF, "CARcaster" );
    string s = CAR_elegir( CAR_tablaTipo( GetLocalInt( OBJECT_SELF, "CARtipo" ), bCaster ), nMin, nMax );
    int nCr = StringToInt( GetSubString( s, 0, 3 ) );
    int nTipo = GetLocalInt( OBJECT_SELF, "CARtipo" );
    int bHumano = nTipo < 1 || nTipo > 3;
    // si el tipo sorteado no llega a ese CR (trasgos en grupos altos), bandidos humanos
    if( s == "" || nCr < nMin - 2 || nCr > nMax + 2 ) {
        s = CAR_elegir( CAR_tablaTipo( 0, bCaster ), nMin, nMax );
        nCr = StringToInt( GetSubString( s, 0, 3 ) );
        bHumano = TRUE;
    }
    string sRes = GetSubString( s, 23, 16 );
    while( GetStringRight( sRes, 1 ) == " " )
        sRes = GetStringLeft( sRes, GetStringLength( sRes ) - 1 );

    struct RS_DatosSGE datosSGE = RS_getDatosSGE_sinUbicacion();
    datosSGE.dificultadEncuentro = GetLocalInt( OBJECT_SELF, "CARcr" );
    datosSGE.numeroEncuentroSucesivo = -3; // encuentro forzado: sin fta ni refuerzos
    datosSGE.cantidadRefuerzos = 0;
    datosSGE.poderRelativoEncuentro = RS_PODER_RELATIVO_TIPICO_ENCUENTROS_INCIALES;
    datosSGE.faccionId = STANDARD_FACTION_HOSTILE;
    datosSGE.ubicacionEncuentro = GetLocalLocation( OBJECT_SELF, "CARsalida" );

    SetLocalInt( OBJECT_SELF, "QSTcapt", TRUE ); // RS_marcarCriatura anota la criatura creada
    SetLocalInt( OBJECT_SELF, "QSTcaptN", 0 );
    RS_generarCriatura( datosSGE, nCr, sRes );
    if( GetLocalInt( OBJECT_SELF, "QSTcaptN" ) > 0 ) {
        object e = GetLocalObject( OBJECT_SELF, "QSTcapt0" );
        SetLocalObject( OBJECT_SELF, "CARnuevo", e );
        if( bHumano ) // los blueprints se llaman "Humano", "Guerrero D&D"...
            SetName( e, GetGender( e ) == GENDER_FEMALE ? "Bandida" : "Bandido" );
    }
    DeleteLocalObject( OBJECT_SELF, "QSTcapt0" );
    DeleteLocalInt( OBJECT_SELF, "QSTcapt" );
    DeleteLocalInt( OBJECT_SELF, "QSTcaptN" );
    DeleteLocalFloat( OBJECT_SELF, "QSTcaptFae" );
}
