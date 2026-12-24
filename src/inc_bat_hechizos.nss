/******************** Recuperacion gradual de hechizos (fondo de puntos) ********************
Recupera hechizos de a poco, sin ForceRest (no cura, no toca efectos ni summons).

FONDO ("libro"): cada espacio de hechizo vale su nivel en puntos; los trucos (nivel 0) valen
medio punto. El libro es la suma de todos los espacios de todas las clases lanzadoras del
personaje, asi que un atributo de lanzador alto (mas espacios) tambien acelera la recuperacion.

VELOCIDAD: el personaje junta puntos a un ritmo que llena el libro disponible en
BAT_HZ_MINUTOS_RECUPERACION minutos reales. El libro disponible es el libro menos el desgaste.
Si el area tiene la variable float "SpellRecoveryMultiplier" (> 0), el ritmo se multiplica por
ella (2.0 = el doble de rapido). Solo se juntan puntos mientras falte algun hechizo.

REPOSICION: con los puntos juntados se devuelven primero los hechizos de nivel mas bajo que falten
(cualquier clase). Un hechizo de nivel N cuesta N puntos (un truco, 0,5).

DESGASTE: cada vez que vuelve un hechizo se tira d20 + Concentracion (rango total) contra
CD = (15 + nivel del hechizo) x (1 + puntos ya recuperados desde el descanso / libro).
- Exito: no pasa nada mas.
- Fallo: el desgaste sube lo que vale el hechizo, y con eso baja la velocidad.
Cuando el desgaste alcanza el libro, el personaje ya no recupera nada hasta descansar.

DESCANSO: BatHechizosOnRest( oPJ ) borra puntos, desgaste y lo recuperado del PJ y sus henchmen.
Se llama al final de un descanso exitoso (mod_onrest). La meditacion no la llama.

HENCHMEN: los henchmen del PJ (mercenarios) recuperan con el mismo sistema, pero sin mensajes y
sin desgaste: no tiran Concentracion y su ritmo nunca baja.

Todo se guarda en variables locales del personaje (sin base de datos): al reiniciar el modulo se
borra, y el personaje arranca con el libro lleno.

Clases que memorizan (mago, clerigo, druida, paladin, explorador...): se devuelve el hechizo gastado
mas a la derecha del nivel (indice mas alto), con SetMemorizedSpellReady.
Espontaneas (hechicero, bardo...): ReadySpellLevel( criatura, nivel, clase, 1 ). El maximo de cada
nivel se aprende: es el mayor numero de usos que se le vio, y se corrige cuando el nivel ya no
acepta mas (el motor no deja pasar el maximo).
Si classes.2da no tiene la columna MemorizesSpells (2da viejo, como el de rdo_top), se toma
como espontaneas a hechicero y bardo, y como memorizadoras al resto.

Requiere NWN:EE 1.89.8193.37 o posterior (ReadySpellLevel con nSlotsToReady).
Referencia: https://nwnlexicon.com/ReadySpellLevel

Uso:
- Heartbeat por PJ (cada 6 segundos), como heartbeat_inc de RDO:
    #include "inc_bat_hechizos"
    ...
    BatHechizosHeartbeatPJ( oPC );
- O desde el OnHeartbeat del modulo, que recorre todos los PJs:
    BatHechizosHeartbeat();
  No usar las dos a la vez: se recuperaria al doble de velocidad.
- Al descansar:
    BatHechizosOnRest( oPC );
********************************************************************************************/
#include "rdo_arcana_inc" // (12/2026) los espacios que cuestan los High Arcana no vuelven

//////////////////////////// CONFIGURACION /////////////////////////////////////

const float BAT_HZ_MINUTOS_RECUPERACION = 36.0; // minutos reales para llenar el libro disponible
const float BAT_HZ_SEGUNDOS_HEARTBEAT   = 6.0;  // segundos reales entre llamadas
const float BAT_HZ_CD_BASE              = 15.0; // CD de Concentracion = (base + nivel) x (1 + recuperado / libro)
const float BAT_HZ_COSTO_TRUCO          = 0.5;  // puntos que vale un truco (nivel 0)

// Variable float del area que multiplica la velocidad (no existe o <= 0: vale 1).
const string BAT_HZ_MULT_AREA_VN = "SpellRecoveryMultiplier";

// Clases por tipo de mensaje: agregar el numero de clase entre barras en la lista que corresponda.
// Una clase lanzadora que no figure en ninguna usa el mensaje arcano.
const string BAT_HZ_CLASES_ARCANAS   = "|9|10|";       // hechicero, mago
const string BAT_HZ_CLASES_DIVINAS   = "|2|6|31|113|"; // clerigo, paladin, guardia negro, antipaladin
const string BAT_HZ_CLASES_NATURALES = "|3|7|";        // druida, explorador
const string BAT_HZ_CLASES_BARDICAS  = "|1|";          // bardo

//////////////////////////// VARIABLES (locales del PJ) ///////////////////////

const string BAT_HZ_PUNTOS_VN    = "BAT_HZ_PTS";  // float: puntos juntados todavia sin usar
const string BAT_HZ_DESGASTE_VN  = "BAT_HZ_DESG"; // float: puntos descontados del libro desde el descanso
const string BAT_HZ_RECUPERADO_VN = "BAT_HZ_REC"; // float: puntos recuperados desde el descanso
const string BAT_HZ_AGOTADO_VN   = "BAT_HZ_AGOT"; // int: ya se aviso que el fondo esta agotado
const string BAT_HZ_MAXIMO_VN    = "BAT_HZ_M_";   // int por clase y nivel: maximo conocido (espontaneos)

//////////////////////////// MENSAJES //////////////////////////////////////////

const int BAT_HZ_TIPO_ARCANO  = 0;
const int BAT_HZ_TIPO_DIVINO  = 1;
const int BAT_HZ_TIPO_NATURAL = 2;
const int BAT_HZ_TIPO_BARDICO = 3;

const int BAT_HZ_MSG_RECUPERA = 0; // tirada exitosa
const int BAT_HZ_MSG_CANSANCIO = 1; // tirada fallida: el fondo se desgasta
const int BAT_HZ_MSG_AGOTADO  = 2; // el fondo llego a cero (una vez hasta descansar)

// Tipo de mensaje de una clase, segun las listas de arriba.
int BatHzTipoMensaje( int nClase );
int BatHzTipoMensaje( int nClase ) {
    string sClase = "|" + IntToString( nClase ) + "|";
    if( FindSubString( BAT_HZ_CLASES_DIVINAS, sClase ) >= 0 )   return BAT_HZ_TIPO_DIVINO;
    if( FindSubString( BAT_HZ_CLASES_NATURALES, sClase ) >= 0 ) return BAT_HZ_TIPO_NATURAL;
    if( FindSubString( BAT_HZ_CLASES_BARDICAS, sClase ) >= 0 )  return BAT_HZ_TIPO_BARDICO;
    return BAT_HZ_TIPO_ARCANO;
}

// Texto para un tipo de mensaje y una situacion.
string BatHzMensaje( int nTipo, int nSituacion );
string BatHzMensaje( int nTipo, int nSituacion ) {
    if( nTipo == BAT_HZ_TIPO_DIVINO ) {
        if( nSituacion == BAT_HZ_MSG_RECUPERA )  return "Sientes que tu fe te renueva.";
        if( nSituacion == BAT_HZ_MSG_CANSANCIO ) return "Tu fe te renueva, pero sientes el peso del cansancio en tu espíritu.";
        return "Tu fe sigue firme, pero tu espíritu está exhausto. Necesitas descansar.";
    }
    if( nTipo == BAT_HZ_TIPO_NATURAL ) {
        if( nSituacion == BAT_HZ_MSG_RECUPERA )  return "Sientes que la naturaleza te devuelve su poder.";
        if( nSituacion == BAT_HZ_MSG_CANSANCIO ) return "La naturaleza te devuelve su poder, pero tu cuerpo apenas logra contenerlo.";
        return "La naturaleza calla; ya no puedes recibir más de ella sin descansar.";
    }
    if( nTipo == BAT_HZ_TIPO_BARDICO ) {
        if( nSituacion == BAT_HZ_MSG_RECUPERA )  return "Sientes la inspiración de las musas.";
        if( nSituacion == BAT_HZ_MSG_CANSANCIO ) return "Las musas te inspiran, pero su voz suena cada vez más lejana.";
        return "Las musas guardan silencio. Necesitas descansar.";
    }
    if( nSituacion == BAT_HZ_MSG_RECUPERA )  return "Sientes que la energía arcana vuelve a ti.";
    if( nSituacion == BAT_HZ_MSG_CANSANCIO ) return "La energía arcana vuelve a ti, pero tu mente empieza a resentir el esfuerzo.";
    return "La energía arcana ya no responde a tu llamado. Necesitas descansar.";
}

void BatHzAvisar( object oPJ, string sMensaje );
void BatHzAvisar( object oPJ, string sMensaje ) {
    if( GetIsPC( oPJ ) ) // a los henchmen no se les muestran mensajes
        FloatingTextStringOnCreature( sMensaje, oPJ, FALSE );
}

//////////////////////////// CLASES Y ESPACIOS /////////////////////////////////

// TRUE si la clase lanza hechizos (columna SpellCaster de classes.2da).
int BatHzEsLanzador( int nClase );
int BatHzEsLanzador( int nClase ) {
    return Get2DAString( "classes", "SpellCaster", nClase ) == "1";
}

// TRUE si la clase memoriza hechizos. Usa la columna MemorizesSpells de classes.2da; si el 2da no
// la tiene, hechicero y bardo son espontaneos y el resto memoriza.
int BatHzEsMemorizador( int nClase );
int BatHzEsMemorizador( int nClase ) {
    string sValor = Get2DAString( "classes", "MemorizesSpells", nClase );
    if( sValor == "1" ) return TRUE;
    if( sValor == "0" ) return FALSE;
    return nClase != CLASS_TYPE_SORCERER && nClase != CLASS_TYPE_BARD;
}

// Puntos que vale un hechizo de ese nivel.
float BatHzCosto( int nNivel );
float BatHzCosto( int nNivel ) {
    if( nNivel == 0 ) return BAT_HZ_COSTO_TRUCO;
    return IntToFloat( nNivel );
}

// Usos que le quedan a un nivel de una clase espontanea; -1 si no conoce hechizos de ese nivel.
int BatHzUsosEspontaneo( object oPJ, int nClase, int nNivel );
int BatHzUsosEspontaneo( object oPJ, int nClase, int nNivel ) {
    if( GetKnownSpellCount( oPJ, nClase, nNivel ) <= 0 )
        return -1;
    int nHechizo = GetKnownSpellId( oPJ, nClase, nNivel, 0 ); // cualquier hechizo conocido del nivel da los usos del nivel
    if( nHechizo < 0 )
        return -1;
    return GetSpellUsesLeft( oPJ, nClase, nHechizo );
}

// Espacios maximos de un nivel de una clase. Memorizadoras: espacios con un hechizo memorizado.
// Espontaneas: el mayor numero de usos visto (se actualiza aca).
int BatHzMaximo( object oPJ, int nClase, int nNivel, int bMemoriza );
int BatHzMaximo( object oPJ, int nClase, int nNivel, int bMemoriza ) {
    if( bMemoriza ) {
        int nSlots = GetMemorizedSpellCountByLevel( oPJ, nClase, nNivel );
        int nMemorizados = 0;
        int i;
        for( i = 0; i < nSlots; i++ )
            if( GetMemorizedSpellId( oPJ, nClase, nNivel, i ) >= 0 )
                nMemorizados++;
        return nMemorizados;
    }
    int nUsos = BatHzUsosEspontaneo( oPJ, nClase, nNivel );
    if( nUsos < 0 )
        return 0;
    string sMaximo = BAT_HZ_MAXIMO_VN + IntToString( nClase ) + "_" + IntToString( nNivel );
    int nMaximo = GetLocalInt( oPJ, sMaximo );
    if( nUsos > nMaximo ) {
        nMaximo = nUsos;
        SetLocalInt( oPJ, sMaximo, nMaximo );
    }
    return nMaximo;
}

// Hechizos gastados de un nivel de una clase.
int BatHzFaltan( object oPJ, int nClase, int nNivel, int bMemoriza );
int BatHzFaltan( object oPJ, int nClase, int nNivel, int bMemoriza ) {
    if( bMemoriza ) {
        int nSlots = GetMemorizedSpellCountByLevel( oPJ, nClase, nNivel )
                     - RDO_ArcanaPerdidos( oPJ, nClase, nNivel );
        int nGastados = 0;
        int i;
        for( i = 0; i < nSlots; i++ )
            if( GetMemorizedSpellId( oPJ, nClase, nNivel, i ) >= 0
                && !GetMemorizedSpellReady( oPJ, nClase, nNivel, i ) )
                nGastados++;
        return nGastados;
    }
    int nUsos = BatHzUsosEspontaneo( oPJ, nClase, nNivel );
    if( nUsos < 0 )
        return 0;
    int nFaltan = BatHzMaximo( oPJ, nClase, nNivel, FALSE ) - nUsos;
    int nPerdidos = RDO_ArcanaPerdidos( oPJ, nClase, nNivel );
    if( nPerdidos > 0 ) // (12/2026) High Arcana: el tope es el maximo real menos lo perdido
        nFaltan = RDO_ArcanaEspacios( oPJ, nClase, nNivel ) - nPerdidos - nUsos;
    if( nFaltan < 0 )
        nFaltan = 0;
    return nFaltan;
}

// Devuelve un hechizo de ese nivel y clase. FALSE si no se pudo (en espontaneos: el nivel ya estaba
// lleno, y se corrige el maximo aprendido).
int BatHzReponerUno( object oPJ, int nClase, int nNivel, int bMemoriza );
int BatHzReponerUno( object oPJ, int nClase, int nNivel, int bMemoriza ) {
    if( bMemoriza ) {
        int nIndice = GetMemorizedSpellCountByLevel( oPJ, nClase, nNivel )
                      - RDO_ArcanaPerdidos( oPJ, nClase, nNivel ) - 1;
        while( nIndice >= 0 ) {
            if( GetMemorizedSpellId( oPJ, nClase, nNivel, nIndice ) >= 0
                && !GetMemorizedSpellReady( oPJ, nClase, nNivel, nIndice ) ) {
                SetMemorizedSpellReady( oPJ, nClase, nNivel, nIndice, TRUE );
                return TRUE;
            }
            nIndice--;
        }
        return FALSE;
    }
    int nAntes = BatHzUsosEspontaneo( oPJ, nClase, nNivel );
    ReadySpellLevel( oPJ, nNivel, nClase, 1 ); // nunca con 0: borraria todos los usos del nivel
    int nDespues = BatHzUsosEspontaneo( oPJ, nClase, nNivel );
    if( nDespues > nAntes )
        return TRUE;
    SetLocalInt( oPJ, BAT_HZ_MAXIMO_VN + IntToString( nClase ) + "_" + IntToString( nNivel ), nDespues );
    return FALSE;
}

// Hechizo gastado de nivel mas bajo, entre todas las clases lanzadoras.
// Devuelve nivel * 10 + posicion de la clase (1 a 8), o -1 si no falta nada.
int BatHzBuscarFaltante( object oPJ );
int BatHzBuscarFaltante( object oPJ ) {
    int nNivel, nPos;
    for( nNivel = 0; nNivel <= 9; nNivel++ ) {
        for( nPos = 1; nPos <= 8; nPos++ ) {
            int nClase = GetClassByPosition( nPos, oPJ );
            if( nClase == CLASS_TYPE_INVALID )
                break;
            if( BatHzEsLanzador( nClase )
                && BatHzFaltan( oPJ, nClase, nNivel, BatHzEsMemorizador( nClase ) ) > 0 )
                return nNivel * 10 + nPos;
        }
    }
    return -1;
}

//////////////////////////// RECUPERACION //////////////////////////////////////

// Un intervalo de recuperacion de fSegundos reales para el personaje.
void BatHzTick( object oPJ, float fSegundos );
void BatHzTick( object oPJ, float fSegundos ) {
    // libro: valor en puntos de todos los espacios del personaje; y si falta algo
    float fLibro = 0.0;
    int bFalta = FALSE;
    int nPos, nNivel, nClase;
    for( nPos = 1; nPos <= 8; nPos++ ) {
        nClase = GetClassByPosition( nPos, oPJ );
        if( nClase == CLASS_TYPE_INVALID )
            break;
        if( BatHzEsLanzador( nClase ) ) {
            int bMemoriza = BatHzEsMemorizador( nClase );
            for( nNivel = 0; nNivel <= 9; nNivel++ ) {
                int nMaximo = BatHzMaximo( oPJ, nClase, nNivel, bMemoriza );
                if( nMaximo > 0 ) {
                    fLibro += IntToFloat( nMaximo ) * BatHzCosto( nNivel );
                    if( !bFalta && BatHzFaltan( oPJ, nClase, nNivel, bMemoriza ) > 0 )
                        bFalta = TRUE;
                }
            }
        }
    }
    if( fLibro <= 0.0 || !bFalta ) {
        DeleteLocalFloat( oPJ, BAT_HZ_PUNTOS_VN ); // nada que recuperar: no se acumulan puntos
        return;
    }

    float fDesgaste = GetLocalFloat( oPJ, BAT_HZ_DESGASTE_VN );
    float fDisponible = fLibro - fDesgaste;
    if( fDisponible <= 0.0 ) {
        DeleteLocalFloat( oPJ, BAT_HZ_PUNTOS_VN ); // agotado: nada hasta descansar
        return;
    }

    float fMultiplicador = GetLocalFloat( GetArea( oPJ ), BAT_HZ_MULT_AREA_VN );
    if( fMultiplicador <= 0.0 )
        fMultiplicador = 1.0;

    float fPuntos = GetLocalFloat( oPJ, BAT_HZ_PUNTOS_VN )
        + fDisponible * fSegundos / ( BAT_HZ_MINUTOS_RECUPERACION * 60.0 ) * fMultiplicador;

    // reponer de abajo hacia arriba mientras alcancen los puntos.
    // Los mensajes se juntan: uno solo por chequeo aunque se repongan varios hechizos.
    int nTipoAviso = -1;     // tipo de mensaje de la ultima tirada (arcano, divino, ...)
    int bAvisoExito = FALSE;
    int bAvisoCansancio = FALSE;
    int nIntentos = 0;
    while( nIntentos < 40 ) {
        nIntentos++;
        int nCodigo = BatHzBuscarFaltante( oPJ );
        if( nCodigo < 0 ) {
            fPuntos = 0.0; // se completo todo: lo que sobra no se guarda
            break;
        }
        nNivel = nCodigo / 10;
        nClase = GetClassByPosition( nCodigo % 10, oPJ );
        float fCosto = BatHzCosto( nNivel );
        if( fPuntos < fCosto )
            break;
        if( !BatHzReponerUno( oPJ, nClase, nNivel, BatHzEsMemorizador( nClase ) ) )
            continue; // espontaneo que ya estaba lleno: se corrigio su maximo, buscar de nuevo
        fPuntos -= fCosto;
        if( !GetIsPC( oPJ ) )
            continue; // henchmen: sin tirada ni desgaste, siempre recuperan al ritmo completo

        // tirada de Concentracion contra el desgaste (solo PJs)
        int nTipo = BatHzTipoMensaje( nClase );
        float fRecuperado = GetLocalFloat( oPJ, BAT_HZ_RECUPERADO_VN );
        int nCD = FloatToInt( ( BAT_HZ_CD_BASE + IntToFloat( nNivel ) ) * ( 1.0 + fRecuperado / fLibro ) + 0.5 );
        SetLocalFloat( oPJ, BAT_HZ_RECUPERADO_VN, fRecuperado + fCosto );

        nTipoAviso = nTipo;
        if( d20() + GetSkillRank( SKILL_CONCENTRATION, oPJ ) >= nCD ) {
            bAvisoExito = TRUE;
        } else {
            fDesgaste += fCosto;
            SetLocalFloat( oPJ, BAT_HZ_DESGASTE_VN, fDesgaste );
            bAvisoCansancio = TRUE;
            if( fLibro - fDesgaste <= 0.0 ) {
                if( !GetLocalInt( oPJ, BAT_HZ_AGOTADO_VN ) ) {
                    SetLocalInt( oPJ, BAT_HZ_AGOTADO_VN, TRUE );
                    BatHzAvisar( oPJ, BatHzMensaje( nTipo, BAT_HZ_MSG_AGOTADO ) );
                }
                bAvisoCansancio = FALSE; // el aviso de agotado (o el silencio si ya se dio) reemplaza al de cansancio
                bAvisoExito = FALSE;
                fPuntos = 0.0;
                break;
            }
        }
    }
    SetLocalFloat( oPJ, BAT_HZ_PUNTOS_VN, fPuntos );

    // un solo aviso por chequeo: el de cansancio si alguna tirada fallo, si no el de recuperacion
    if( bAvisoCansancio )
        BatHzAvisar( oPJ, BatHzMensaje( nTipoAviso, BAT_HZ_MSG_CANSANCIO ) );
    else if( bAvisoExito )
        BatHzAvisar( oPJ, BatHzMensaje( nTipoAviso, BAT_HZ_MSG_RECUPERA ) );
}

//////////////////////////// INTERFAZ //////////////////////////////////////////

// Un intervalo para los henchmen del PJ (mercenarios): recuperan con el mismo sistema, sin mensajes.
void BatHzTickHenchmen( object oPJ );
void BatHzTickHenchmen( object oPJ ) {
    int n = 1;
    object oHench = GetHenchman( oPJ, n );
    while( GetIsObjectValid( oHench ) ) {
        if( !GetIsDead( oHench ) )
            BatHzTick( oHench, BAT_HZ_SEGUNDOS_HEARTBEAT );
        n++;
        oHench = GetHenchman( oPJ, n );
    }
}

// Llamar desde un heartbeat por PJ (cada BAT_HZ_SEGUNDOS_HEARTBEAT segundos). Incluye a sus henchmen.
void BatHechizosHeartbeatPJ( object oPJ );
void BatHechizosHeartbeatPJ( object oPJ ) {
    if( !GetIsObjectValid( oPJ ) || GetIsDM( oPJ ) )
        return;
    if( !GetIsDead( oPJ ) )
        BatHzTick( oPJ, BAT_HZ_SEGUNDOS_HEARTBEAT );
    BatHzTickHenchmen( oPJ );
}

// Llamar desde el OnHeartbeat del modulo: recorre todos los PJs vivos.
void BatHechizosHeartbeat();
void BatHechizosHeartbeat() {
    object oPJ = GetFirstPC();
    while( GetIsObjectValid( oPJ ) ) {
        if( !GetIsDM( oPJ ) ) {
            if( !GetIsDead( oPJ ) )
                BatHzTick( oPJ, BAT_HZ_SEGUNDOS_HEARTBEAT );
            BatHzTickHenchmen( oPJ );
        }
        oPJ = GetNextPC();
    }
}

void BatHzReiniciar( object oCriatura );
void BatHzReiniciar( object oCriatura ) {
    DeleteLocalFloat( oCriatura, BAT_HZ_PUNTOS_VN );
    DeleteLocalFloat( oCriatura, BAT_HZ_DESGASTE_VN );
    DeleteLocalFloat( oCriatura, BAT_HZ_RECUPERADO_VN );
    DeleteLocalInt( oCriatura, BAT_HZ_AGOTADO_VN );
}

// Llamar al final de un descanso exitoso del PJ: borra puntos, desgaste y lo recuperado,
// del PJ y de sus henchmen (que descansan junto con el).
void BatHechizosOnRest( object oPJ );
void BatHechizosOnRest( object oPJ ) {
    BatHzReiniciar( oPJ );
    int n = 1;
    object oHench = GetHenchman( oPJ, n );
    while( GetIsObjectValid( oHench ) ) {
        BatHzReiniciar( oHench );
        n++;
        oHench = GetHenchman( oPJ, n );
    }
}
