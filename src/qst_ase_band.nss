// (12/2026) Crea los bandidos que rodean al mercenario herido (qst_ase_inc). OBJECT_SELF = el area, ya marcada (QSTid, CR efectivo en
// "Cr"). Entradas: ASEbN y las ubicaciones ASEb<i>. Salidas: QSTc<i> y QSTcN. Va aparte porque RS_ADE es muy grande para qst_inc.
// Entre los 3 o 4 suman un encuentro normal del area: cada uno aporta 1/N del poder (o lo mas parecido que haya en las tablas).
#include "RS_sgeTools"
#include "RS_ADE"

void main() {
    object area = OBJECT_SELF;
    int nCr = GetLocalInt( area, RS_crArea_PN );
    int nCant = GetLocalInt( area, "ASEbN" );
    if( nCr < 1 || nCant < 1 )
        return;
    struct RS_DatosSGE datos = RS_getDatosSGE_sinUbicacion();
    datos.dificultadEncuentro = nCr;
    datos.poderRelativoEncuentro = 1.0;
    datos.numeroEncuentroSucesivo = 0;
    datos.faccionId = STANDARD_FACTION_MERCHANT; // no son hostiles hasta que se rompa el trato

    string sLista = RS_ArregloDMDs_sumar( ADE_Merc_HuRogue_get(), ADE_Merc_HuFight_get() );
    int nTotal = GetStringLength( sLista ) / RS_DMD_TOTAL_SIZE;
    // el CR cuyo poder se acerca mas a 1/N del encuentro
    float fBuscado = 1.0 / IntToFloat( nCant );
    float fMejor = 1000.0;
    int nCrElegido = 0;
    int i;
    for( i = 0; i < nTotal; ++i ) {
        int c = StringToInt( GetSubString( sLista, i*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) );
        if( c == nCrElegido )
            continue;
        float fDif = fabs( SisPremioCombate_poderRelativoSujeto( c, nCr ) - fBuscado );
        if( fDif < fMejor ) {
            fMejor = fDif;
            nCrElegido = c;
        }
    }
    int nHechos = 0;
    int k;
    for( k = 0; k < nCant; ++k ) {
        // uno al azar entre los de ese CR
        int nElegido = -1;
        int nVistos = 0;
        for( i = 0; i < nTotal; ++i ) {
            if( StringToInt( GetSubString( sLista, i*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) ) == nCrElegido && Random( ++nVistos ) == 0 )
                nElegido = i;
        }
        if( nElegido < 0 )
            return;
        string sPlantilla = RS_DMD_plantilla( sLista, nElegido );
        if( k == nCant - 1 && GetLocalInt( area, "EMBcaster" ) ) { // (12/2026) emboscada: el último es un lanzador de CR parecido
            string sMagos = ADE_Merc_HuSorc_get();
            int j;
            int nMejor = 1000;
            for( j = 0; j < GetStringLength( sMagos ) / RS_DMD_TOTAL_SIZE; ++j ) {
                int nDif = abs( StringToInt( GetSubString( sMagos, j*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) ) - nCrElegido );
                if( nDif < nMejor ) {
                    nMejor = nDif;
                    sPlantilla = RS_DMD_plantilla( sMagos, j );
                }
            }
        }
        object g = RS_crearCriatura( sPlantilla, GetLocalLocation( area, "ASEb" + IntToString( k ) ) );
        if( !GetIsObjectValid( g ) ) {
            WriteTimestampedLogEntry( "QST: mercenario herido: no existe el blueprint " + sPlantilla );
            continue;
        }
        RS_marcarCriatura( datos, g, SisPremioCombate_poderRelativoSujeto( nCrElegido, nCr ) );
        SetLocalInt( g, RS_temporizadorInactividad_LN, 1200 );
        SetLocalInt( g, RS_isCleanExempt_VN, TRUE );
        SetLocalObject( area, "QSTc" + IntToString( nHechos ), g );
        nHechos++;
    }
    SetLocalInt( area, "QSTcN", nHechos );
}
