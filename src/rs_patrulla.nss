// (12/2026) Patrulla de guardias en los caminos: un grupo de 3 o 4 guardias de la ciudad mas cercana (segun el grafo de
// areas) aparece y camina hacia la transicion que lleva a ella; al llegar desaparece. Es ambientacion, por eso la chance
// es baja (la decide RS_onPcEntersArea) y el premio se calcula con el CR efectivo del area, no con el de los guardias.
// Aparecen junto a una criatura del spawn y pelean con ella; despues siguen camino. Sin criatura no hay patrulla.
// Se ejecuta sobre el area.
#include "RS_sgeTools"
#include "RS_ADE"
#include "rdo_junto_inc"
#include "rdo_ciudad_inc"

// Solo areas con la variable RDOcamino = 1: los caminos que unen las ciudades. Van por el camino hasta la ciudad.
const int PATRULLA_MAX_AREAS = 12;         // distancia maxima a la ciudad, en areas
const int PATRULLA_ESPERA = 600;         // segundos minimos entre dos patrullas en la misma area
const int PATRULLA_MINIMO = 3;
const float PATRULLA_PASO = 6.0;         // cada cuanto se revisa que sigan caminando

void PAT_caminar( object oSalida );
void PAT_caminar( object oSalida ) {
    int nCant = GetLocalInt( OBJECT_SELF, "PATn" );
    int nQuedan = 0;
    int i;
    for( i = 0; i < nCant; ++i ) {
        object g = GetLocalObject( OBJECT_SELF, "PATg" + IntToString( i ) );
        if( !GetIsObjectValid( g ) || GetIsDead( g ) )
            continue;
        nQuedan++;
        if( GetIsInCombat( g ) || IsInConversation( g ) || GetIsDMPossessed( g ) )
            continue;
        object oBuscado = GetLocalObject( g, "GRDpersigue" ); // esta atendiendo un caso (guardia_inc): no interrumpirlo
        if( GetIsObjectValid( oBuscado ) && GetLocalObject( oBuscado, "GRDguardia" ) == g )
            continue;
        float fDist = GetDistanceBetween( g, oSalida );
        if( fDist >= 0.0 && fDist < 4.0 ) {
            DestroyObject( g );
            nQuedan--;
        }
        else if( GetCurrentAction( g ) != ACTION_MOVETOPOINT ) {
            AssignCommand( g, ClearAllActions() );
            AssignCommand( g, ActionForceMoveToObject( oSalida, FALSE, 1.0, 600.0 ) );
        }
    }
    if( nQuedan > 0 )
        DelayCommand( PATRULLA_PASO, PAT_caminar( oSalida ) );
    else
        SetLocalInt( OBJECT_SELF, "PATn", 0 );
}

void main() {
    object oArea = OBJECT_SELF;
    object oPC = GetLocalObject( oArea, "PATpj" );
    int nCr = GetLocalInt( oArea, RS_crArea_PN ); // CR de la zona, sin el fta
    if( GetArea( oPC ) != oArea || nCr < 1 || GetIsAreaInterior( oArea ) || GetLocalInt( oArea, "QSTsolo" )
        || !GetLocalInt( oArea, "RDOcamino" )
        || ( nCr * ( 100 + GetLocalInt( oArea, RS_factorTransitoArea_PN ) ) + 50 ) / 100 <= 1 // CR efectivo mayor a 1
        || !GetLocalInt( GetModule(), "QSTgrafoListo" ) )
        return;
    if( GetLocalInt( oArea, "PATn" ) > 0 )
        return; // ya hay una
    sqlquery t = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    int nAhora = SqlStep( t ) ? SqlGetInt( t, 0 ) : 0;
    if( nAhora - GetLocalInt( oArea, "PATultima" ) < PATRULLA_ESPERA )
        return;
    if( !PAT_buscarCiudad( oArea, PATRULLA_MAX_AREAS, TRUE ) )
        return;
    object oSalida = PAT_salida( oArea );
    if( !GetIsObjectValid( oSalida ) )
        return;

    struct RS_DatosSGE datos = RS_getDatosSGE_sinUbicacion();
    int nCrPremio = datos.dificultadEncuentro; // CR efectivo del area
    datos.dificultadEncuentro = nCr;
    datos.poderRelativoEncuentro = 1.0;
    datos.numeroEncuentroSucesivo = 0;
    datos.enteringPj = oPC;
    object oObjetivo = RDO_criaturaSpawn( oArea, oPC );
    if( !GetIsObjectValid( oObjetivo ) )
        return;
    datos.ubicacionEncuentro = GetLocation( oObjetivo );

    string sCiudad = GetLocalString( oArea, "PATciudad" );
    string sLista = RS_ArregloDMDs_sumar( ADE_Guardia_Base_get(), sCiudad == "mror" ? ADE_Guardia_Mror_get() : ADE_Guardia_Benzor_get() );
    int nTotal = GetStringLength( sLista ) / RS_DMD_TOTAL_SIZE;

    // la lista viene ordenada por CR: se toman los del CR mas alto que no pase al del area, y el anterior
    int nTope = 0;
    int nDesde = -1;
    int nHasta = 0;
    int i;
    for( i = 0; i < nTotal; ++i ) {
        int c = StringToInt( GetSubString( sLista, i*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) );
        if( c <= nCr ) {
            nTope = c;
            nHasta = i + 1;
        }
    }
    if( nHasta == 0 ) {
        nHasta = 1;
        nTope = nCr;
    }
    for( i = 0; i < nHasta && nDesde < 0; ++i ) {
        if( StringToInt( GetSubString( sLista, i*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) ) >= nTope - 1 )
            nDesde = i;
    }
    if( nDesde < 0 )
        nDesde = 0;

    SetLocalInt( oArea, "PATultima", nAhora );
    SetLocalString( oArea, "RDOciudadGuardia", sCiudad ); // uniforme y nombre de la ciudad (ver RS_marcarCriatura)
    int nCant = PATRULLA_MINIMO + Random( 2 );
    int nCreados = 0;
    for( i = 0; i < nCant; ++i ) {
        int nElegido = nDesde + Random( nHasta - nDesde );
        int nCrGuardia = StringToInt( GetSubString( sLista, nElegido*RS_DMD_TOTAL_SIZE + RS_DMD_CR_OFFSET, RS_DMD_CR_SIZE ) );
        string sPlantilla = RS_DMD_plantilla( sLista, nElegido );
        object g = RS_crearCriatura( sPlantilla, RDO_juntoA( oObjetivo, i ) );
        if( !GetIsObjectValid( g ) ) {
            WriteTimestampedLogEntry( "PATRULLA: no existe la plantilla " + sPlantilla );
            continue;
        }
        RS_marcarCriatura( datos, g, SisPremioCombate_poderRelativoSujeto( nCrGuardia, nCr ) );
        SetLocalInt( g, RS_nivelPremio_LN, nCrPremio );
        DeleteLocalInt( g, "RSVg" ); // tiene su propio camino (rs_vagar_inc)
        SetLocalObject( oArea, "PATg" + IntToString( nCreados++ ), g );
        RDO_pelear( g, oObjetivo );
    }
    DeleteLocalString( oArea, "RDOciudadGuardia" );
    SetLocalInt( oArea, "PATn", nCreados );
    if( nCreados > 0 )
        DelayCommand( 12.0, PAT_caminar( oSalida ) ); // primero la pelea
}
