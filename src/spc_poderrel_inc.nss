/*******************************************************************************
Package: Sistema Premio Combate - poder relativo
Author: Inquisidor
Version: 1.0
Descripcion: funciones para obtener el poder relativo
*******************************************************************************/
#include "RDO_Races_itf"
#include "Mercenario_itf"

/* Las siguients dos constantes se determinaron matematicamente para que se cumpla lo siguiente:
 poderRelativoSujeto[ 5, 3 ] == poderRelativoSujeto[ 22, 17 ] == 2
Esto significa que segun estos valores, un PJ nivel 5 empata contra dos nivel 3,
y un PJ nivel 22 empata contra dos PJs nivel 17. Las luchas deben ser entre PJs
de la misma clase y sin tretas.
Si esto parece descabellado, contactarme para que calcule los valores de las
constantes partiendo de otros puntos. */
const float K1 = -0.0798878;
const int K2 = 23; // (este debe ser entero para simplificar la implementacion).


// Calcula el poder de un sujeto (conciderando exclusivamente su nivel) respecto a un nivel de referencia.
// Definicion de poder absoluto (conciderando solo el nivel del sujeto):
// Sea X un equipo comprendido por los sujetos de nivel { x1,x2,..,xn } y sea Y otro equipo comprendido
// por los sujetos de nivel { y1, y2,..., yn } tal que empate combatiendo contra el equipo X.
// Entonces la suma de los poderes absolutos de los sujetos de X es igual a la suma de los poderes absolutos de los sujetos en Y.
// Dado que el sistema de lucha del D&D usa tanto variables que dependen de la diferencia
// entre los niveles (hit rate), y variables que dependen del nivel absoluto (hit points,
// damage); es imposible definir una función que de el poder de un personaje o criatura en
// función del nivel de forma absoluta.
// Sin embargo se puede aproximar bastante bien si los poderes se miden relativos a un nivel
// de referencia cercano al nivel de los sujetos que se quiere medir el poder. Esta funcion
// hace justamente eso. Da el poder de un sujeto de nivelX respecto al nivelY de referencia.
// Entonces, usando esta funcion la igualdad de la definicion de poder se daría aproximadamente.
// Tanto mas cuanto mas cercano sea el nivel de referencia a los niveles de los sujetos en juego.
// La igualdad de la definicion de poder quedaría asi:
//    pr(x1,nr) + pr(x2,nr) + ... + pr(xn,nr) =arpox= pr(y1,nr) + pr(y2,nr) +...+ pr(yn,nr)
// donde 'nr' es el nivel de referencia.
// Nota: nivelX y nivelY deben ser ambos mayores a -K1
float SisPremioCombate_poderRelativoSujeto( int nivelX, int nivelY );
float SisPremioCombate_poderRelativoSujeto( int nivelX, int nivelY ) {
    float factorDiferencia;
    int diferenciaLevel = nivelX - nivelY;
    if( diferenciaLevel >= K2 )
        factorDiferencia = 2.0 * K2;
    else if( diferenciaLevel <= -K2 )
        factorDiferencia = 0.5 / K2;
    else
        factorDiferencia = IntToFloat( K2 + diferenciaLevel ) / IntToFloat( K2 - diferenciaLevel );

    return factorDiferencia * ( K1 + nivelX ) / ( K1 + nivelY );
}

// Calcula en nivel X tal que poderRelativoSujeto( X, 'nivelY' ) sea igual a 'poderRelativo'
float SisPremioCombate_calcularNivelParaPoderRelativo( float nivelY, float poderRelativo );
float SisPremioCombate_calcularNivelParaPoderRelativo( float nivelY, float poderRelativo ) {
    float b = K1 + K2 - nivelY + K1*poderRelativo + nivelY*poderRelativo;
    float c = (K2 - nivelY - K2*poderRelativo - nivelY*poderRelativo)*K1 - (K2 + nivelY)*nivelY*poderRelativo;
    return ( -b + pow( b*b - 4*c, 0.5 ) )/2.0;
}


struct ResultadoPoderRelativoParty {
    float poderPersonajes;      // suma de los poderes relativos aportados por los personajes del party
    float poderHenchmans;       // suma de los poderes relativos aportados por los henchmans del party
    float poderMedio;           // media de la distribucion del poder relativo del party ( Sumatoria( poderRel<i>^2 ) / Sumatoria( poderRel<i> ) )
    int cantMiembros;           // cantidad de miembros que se concideran para el poder del party
    int nivelMayor;             // nivel del miembro de mayor nivel de entre los que se concideran para el poder del party
    int nivelMenor;             // nivel del miembro de menor nivel de entre los que se concideran para el poder del party
};

// Calcula el poder del party respecto a una criatura/personaje del nivel dado.
struct ResultadoPoderRelativoParty SisPremioCombate_poderRelativoParty( object party, int nivelReferencia );
struct ResultadoPoderRelativoParty SisPremioCombate_poderRelativoParty( object party, int nivelReferencia ) {
    struct ResultadoPoderRelativoParty resultado;
    resultado.nivelMenor = 2000000; // basta que sea superior al maximo nivel posible
    float sumatoriaPoderesCuadrados;
    object partyMember = GetFirstFactionMember( party, FALSE );
    while( GetIsObjectValid( partyMember ) == TRUE ) {
        int memberAssociateType = GetAssociateType( partyMember );
        if( memberAssociateType == ASSOCIATE_TYPE_NONE ) {
            int memberLevel = GetHitDice( partyMember ) + GetLocalInt( partyMember, RDO_modificadorNivelSubraza_PN );  // sumar el ajuste de nivel para subraza
            if( memberLevel > resultado.nivelMayor )
                resultado.nivelMayor = memberLevel;
            if( memberLevel < resultado.nivelMenor )
                resultado.nivelMenor = memberLevel;
            float memberPower = SisPremioCombate_poderRelativoSujeto( memberLevel, nivelReferencia );
            resultado.poderPersonajes += memberPower;
            sumatoriaPoderesCuadrados += memberPower*memberPower;
            resultado.cantMiembros += 1;
        }
        else if( memberAssociateType == ASSOCIATE_TYPE_HENCHMAN && GetTag(partyMember) == Mercenario_ES_DE_TABERNA_TAG ) {
            int memberLevel = GetHitDice( partyMember );
            if( memberLevel > resultado.nivelMayor )
                resultado.nivelMayor = memberLevel;
            if( memberLevel < resultado.nivelMenor )
                resultado.nivelMenor = memberLevel;
            float memberPower = SisPremioCombate_poderRelativoSujeto( memberLevel, nivelReferencia );
            resultado.poderHenchmans += memberPower;
            sumatoriaPoderesCuadrados += memberPower*memberPower;
            resultado.cantMiembros += 1;
        }
        partyMember = GetNextFactionMember( party, FALSE );
    }
    resultado.poderMedio = sumatoriaPoderesCuadrados /( resultado.poderPersonajes + resultado.poderHenchmans );
//    SendMessageToPC( GetFirstPC(), "poderRelativoParty: poderPersonajes="+FloatToString( resultado.poderPersonajes )+", poderHenchmans="+FloatToString(resultado.poderHenchmans) );
    return resultado;
}


// Calcula el factor pena suave. Da el factor usado para atenuar los premios cuando la dificultadRelativa es menor a uno.
float SisPremioCombate_factorPenaSuave( float dificultadRelativa );
float SisPremioCombate_factorPenaSuave( float dificultadRelativa ) {
    if( dificultadRelativa >= 1.0 )
        return 1.0;
    // assert( 0 < dificultadRelativa < 1 );
    if( dificultadRelativa > 0.5 )
        return -2.666667 * dificultadRelativa*dificultadRelativa + 5.333333 * dificultadRelativa - 1.666667;  // = -8/3*x^2 + 16/3*x - 5/3
    else if( dificultadRelativa > 0.25 )
        return 5.333333 * dificultadRelativa*dificultadRelativa - 2.666667 * dificultadRelativa + 0.3333333;  // = 16/3*x^2 - 8/3*x + 1/3
    else
        return 0.0; // si la dificultadRelativa grupal es nula, no se le da premio a nadie.

}

// Calcula el factor pena severa. Da el factor usado para atenuar los premios cuando la dificultadRelativa es menor a uno.
float SisPremioCombate_factorPenaSevera( float dificultadRelativa );
float SisPremioCombate_factorPenaSevera( float dificultadRelativa ) {
    if( dificultadRelativa >= 1.0  )
        return 1.0;
    // assert( 0 < dificultadRelativa < 1 );
    if( dificultadRelativa > 0.6666666666666 )
        return -4.5 * dificultadRelativa*dificultadRelativa + 9.0 * dificultadRelativa - 3.5;  // = -9/2*x^2 + 9*x - 7/2
    else if( dificultadRelativa > 0.3333333333333 )
        return 4.5 * dificultadRelativa*dificultadRelativa - 3.0 * dificultadRelativa + 0.5;  // = 9/2*x^2 - 3*x + 1/2
    else
        return 0.0; // si la dificutad grupal es nula, no se le da premio a nadie.
}


/////////////////////////////////////////////////////////////////////////////////////////
// REWORK XP (12/2026): curva de poder de los JUGADORES, separada de la del SGE.
// Las funciones de arriba (SisPremioCombate_poderRelativoSujeto y su inversa) quedan
// intactas porque las usan el SGE, RandomWay, las subrazas y la perdida de items.
// Estas solo las usa el calculo de la XP (spc_inc, spc_cre_ondeath, spc_cofre_inc).
/////////////////////////////////////////////////////////////////////////////////////////

// Curva moderada: los niveles de diferencia necesarios para duplicar el poder son 2 + CR/4
// (3 en CR 4, 4 en CR 8, 5 en CR 12, 6 en CR 16, 7 en CR 20).
const float SPC_CURVA_JUGADOR_DIVISOR_CR = 4.0;

// El party de referencia tiene 4 lugares. Los lugares vacios se llenan con miembros fantasma.
const int SPC_LUGARES_PARTY = 4;

// Los fantasmas son de este numero de niveles por debajo del miembro de mayor nivel.
const int SPC_FANTASMA_NIVELES_ABAJO = 5;
// Nivel minimo de un fantasma (12/2026), solo contra encuentros de CR menor que el nivel del miembro de mayor
// nivel (no cambia las peleas parejas ni las dificiles), y sin pasar ese nivel.
const int SPC_FANTASMA_NIVEL_MIN = 3;

// Pena por brecha: sin pena hasta BRECHA_SIN_PENA niveles por debajo del nivel del party; cero desde BRECHA_CERO.
const float SPC_BRECHA_SIN_PENA = 5.0;
const float SPC_BRECHA_CERO = 11.0;

// Pena por sobrenivel (12/2026): factor = e^( -SOBRENIVEL_COEF * escala * d^2 ), d = nivel del party - CR,
// escala = ( SOBRENIVEL_CR_REF / CR )^SOBRENIVEL_EXP debajo de CR_REF (1 desde ahi). Curva suave, sin cortes a 0.
const float SPC_SOBRENIVEL_COEF = 0.0387;
const float SPC_SOBRENIVEL_CR_REF = 13.0;
const float SPC_SOBRENIVEL_EXP = 0.65;


// Poder de un sujeto de nivel X respecto al nivel de referencia Y, con la curva de jugadores.
float SPC_poderRelativoJugador( float nivelX, float nivelY );
float SPC_poderRelativoJugador( float nivelX, float nivelY ) {
    if( nivelY < 1.0 )
        nivelY = 1.0;
    float nivelesParaDuplicar = 2.0 + nivelY / SPC_CURVA_JUGADOR_DIVISOR_CR;
    return pow( 2.0, ( nivelX - nivelY ) / nivelesParaDuplicar );
}

// Inversa: nivel X tal que SPC_poderRelativoJugador( X, nivelY ) == poderRelativo.
float SPC_nivelParaPoderJugador( float nivelY, float poderRelativo );
float SPC_nivelParaPoderJugador( float nivelY, float poderRelativo ) {
    if( nivelY < 1.0 )
        nivelY = 1.0;
    if( poderRelativo <= 0.0 )
        return 0.0;
    float nivelesParaDuplicar = 2.0 + nivelY / SPC_CURVA_JUGADOR_DIVISOR_CR;
    return nivelY + nivelesParaDuplicar * log( poderRelativo ) / log( 2.0 );
}


struct SPC_ResultadoParty {
    float poder;        // suma de los poderes (miembros reales + fantasmas) respecto al CR
    float poderReal;    // suma de los poderes de los miembros reales
    float poderMedio;   // Sumatoria( p^2 ) / Sumatoria( p ), incluyendo fantasmas
    float nivelParty;   // nivel equivalente al poder medio (incluye fantasmas)
    int cantMiembros;   // miembros reales en el area: PJs y mercenarios de taberna (los summons no cuentan)
    int nivelMayor;     // nivel del miembro real de mayor nivel
};

// Calcula el poder del party respecto al nivel de referencia (CR del encuentro).
// Solo cuentan los miembros que estan en 'area'. Si hay menos de SPC_LUGARES_PARTY miembros,
// los lugares vacios se llenan con fantasmas de (nivelMayor - SPC_FANTASMA_NIVELES_ABAJO).
struct SPC_ResultadoParty SPC_calcularParty( object party, int nivelReferencia, object area );
struct SPC_ResultadoParty SPC_calcularParty( object party, int nivelReferencia, object area ) {
    struct SPC_ResultadoParty resultado;
    float referencia = IntToFloat( nivelReferencia );
    float sumatoriaCuadrados = 0.0;

    object miembro = GetFirstFactionMember( party, FALSE );
    while( GetIsObjectValid( miembro ) ) {
        if( GetArea( miembro ) == area ) {
            int tipoAsociado = GetAssociateType( miembro );
            int nivel = -1;
            if( tipoAsociado == ASSOCIATE_TYPE_NONE )
                nivel = GetHitDice( miembro ) + GetLocalInt( miembro, RDO_modificadorNivelSubraza_PN );
            else if( tipoAsociado == ASSOCIATE_TYPE_HENCHMAN && GetTag( miembro ) == Mercenario_ES_DE_TABERNA_TAG )
                nivel = GetHitDice( miembro );
            if( nivel >= 0 ) {
                float poder = SPC_poderRelativoJugador( IntToFloat( nivel ), referencia );
                resultado.poderReal += poder;
                sumatoriaCuadrados += poder * poder;
                resultado.cantMiembros += 1;
                if( nivel > resultado.nivelMayor )
                    resultado.nivelMayor = nivel;
            }
        }
        miembro = GetNextFactionMember( party, FALSE );
    }
    resultado.poder = resultado.poderReal;

    if( resultado.cantMiembros > 0 && resultado.cantMiembros < SPC_LUGARES_PARTY ) {
        int nivelFantasma = resultado.nivelMayor - SPC_FANTASMA_NIVELES_ABAJO;
        if( nivelFantasma < SPC_FANTASMA_NIVEL_MIN && nivelReferencia < resultado.nivelMayor )
            nivelFantasma = SPC_FANTASMA_NIVEL_MIN;
        if( nivelFantasma > resultado.nivelMayor )
            nivelFantasma = resultado.nivelMayor;
        if( nivelFantasma < 1 )
            nivelFantasma = 1;
        float poderFantasma = SPC_poderRelativoJugador( IntToFloat( nivelFantasma ), referencia );
        float cantFantasmas = IntToFloat( SPC_LUGARES_PARTY - resultado.cantMiembros );
        resultado.poder += cantFantasmas * poderFantasma;
        sumatoriaCuadrados += cantFantasmas * poderFantasma * poderFantasma;
    }

    if( resultado.poder > 0.0 ) {
        resultado.poderMedio = sumatoriaCuadrados / resultado.poder;
        resultado.nivelParty = SPC_nivelParaPoderJugador( referencia, resultado.poderMedio );
    }
    return resultado;
}

// Factor por brecha: 'diferencia' = nivel del party - nivel del miembro.
// 1 hasta SPC_BRECHA_SIN_PENA, curva suave hasta 0 en SPC_BRECHA_CERO (8 niveles: 50 %).
float SPC_factorBrecha( float diferencia );
float SPC_factorBrecha( float diferencia ) {
    if( diferencia <= SPC_BRECHA_SIN_PENA )
        return 1.0;
    if( diferencia >= SPC_BRECHA_CERO )
        return 0.0;
    float t = ( diferencia - SPC_BRECHA_SIN_PENA ) / ( SPC_BRECHA_CERO - SPC_BRECHA_SIN_PENA );
    return 1.0 - ( 3.0 * t * t - 2.0 * t * t * t );
}

// Factor por sobrenivel: 'diferencia' = nivel del party - CR del encuentro.
// Premio que queda segun la diferencia (d) y el CR:
//   CR 13+:  d1 96%, d2 86%, d3 71%, d4 54%, d5 38%, d6 25%, d7 15%
//   CR 10:   d1 96%, d2 83%, d3 66%, d4 48%, d5 32%, d6 19%, d7 11%
//   CR 8:    d1 95%, d2 81%, d3 62%, d4 43%, d5 27%, d6 15%, d7  7%
//   CR 6:    d1 94%, d2 77%, d3 56%, d4 36%, d5 20%, d6 10%, d7  4%
//   CR 4:    d1 92%, d2 72%, d3 47%, d4 26%, d5 12%, d6  5%, d7  2%
//   CR 2:    d1 88%, d2 59%, d3 31%, d4 12%, d5  4%, d6  1%
float SPC_factorSobrenivel( float diferencia, int nCr );
float SPC_factorSobrenivel( float diferencia, int nCr ) {
    if( diferencia <= 0.0 )
        return 1.0;
    float fEscala = 1.0;
    if( nCr > 0 && IntToFloat( nCr ) < SPC_SOBRENIVEL_CR_REF )
        fEscala = pow( SPC_SOBRENIVEL_CR_REF / IntToFloat( nCr ), SPC_SOBRENIVEL_EXP );
    return pow( 2.718281828, -SPC_SOBRENIVEL_COEF * fEscala * diferencia * diferencia );
}
