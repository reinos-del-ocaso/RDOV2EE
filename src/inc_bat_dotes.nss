/**************** Recuperacion gradual de usos diarios de dotes (un fondo por dote) *****************
Igual idea que inc_bat_hechizos, pero cada dote con usos por dia tiene su propio fondo.

QUE DOTES: al entrar y en cada descanso (BatDotesRegistrar) se recorren las dotes del personaje
y se anotan las que tienen usos diarios, con su maximo. Las de mas de BAT_DT_MAXIMO_USOS se
ignoran (implementaciones "infinitas"). Tambien las invocaciones y las dotes de conjuro epico.
El maximo sale de NWNX (Creature); sin NWNX se sondea incrementando y se deja como estaba.

VELOCIDAD: cada fondo se llena en BAT_DT_MINUTOS_RECUPERACION minutos reales (usa tambien la
variable de area SpellRecoveryMultiplier).

DESGASTE: por cada uso que vuelve, el PJ tira d20 + su modificador de caracteristica mas alto
contra CD = 10 x (1 + usos ya recuperados de esa dote / maximo). Si falla, el fondo de esa dote
pierde un punto (se recupera mas lento); sin puntos no recupera mas hasta descansar.
Los henchmen no tiran ni se desgastan.
********************************************************************************************/

#include "nwnx_creature"

const float BAT_DT_MINUTOS_RECUPERACION = 36.0;
const float BAT_DT_SEGUNDOS_HEARTBEAT   = 6.0;
const float BAT_DT_CD_BASE              = 10.0;
const int   BAT_DT_MAXIMO_USOS          = 200;  // mas que esto se considera infinito
const int   BAT_DT_MAXIMO_DEVUELVE     = 50;   // con un maximo guardado mayor no se devuelven usos (dotes "libres")
const int   BAT_DT_FILAS_SIN_NWNX       = 1200; // dotes que se revisan si NWNX no responde
const string BAT_DT_DB            = "RDO_USOS"; // maximo de cada dote de un PJ + 1 (0 = en blanco)

const string BAT_DT_CANTIDAD_VN   = "BAT_DT_N";
const string BAT_DT_ID_VN         = "BAT_DT_ID_";   // + posicion en la lista
const string BAT_DT_MAXIMO_VN     = "BAT_DT_MAX_";  // + numero de dote
const string BAT_DT_PUNTOS_VN     = "BAT_DT_PTS_";
const string BAT_DT_DESGASTE_VN   = "BAT_DT_DESG_";
const string BAT_DT_RECUPERADO_VN = "BAT_DT_REC_";
const string BAT_DT_AGOTADO_VN    = "BAT_DT_AGOT";

const string BAT_DT_MSG_RECUPERA  = "Sientes que recuperas fuerzas.";
const string BAT_DT_MSG_CANSANCIO = "Recuperas fuerzas, pero el cansancio se acumula.";
const string BAT_DT_MSG_AGOTADO   = "Estás exhausto. Necesitas descansar.";

// Invocaciones y conjuros epicos: no se recuperan.
int BatDtExcluida( int nDote );
int BatDtExcluida( int nDote ) {
    return nDote == FEAT_SUMMON_FAMILIAR
        || nDote == FEAT_ANIMAL_COMPANION
        || nDote == FEAT_SUMMON_SHADOW
        || ( nDote >= FEAT_EPIC_SPELL_MUMMY_DUST && nDote <= FEAT_EPIC_SPELL_RUIN )
        || nDote == FEAT_EPIC_SPELL_EPIC_WARDING;
}

// Maximo de usos sin NWNX: incrementa hasta que deja de subir y devuelve los usos a como estaban.
int BatDtSondearMaximo( object oCriatura, int nDote );
int BatDtSondearMaximo( object oCriatura, int nDote ) {
    int nAntes = GetFeatRemainingUses( nDote, oCriatura );
    int nActual = nAntes;
    int i;
    for( i = 0; i <= BAT_DT_MAXIMO_USOS; i++ ) {
        IncrementRemainingFeatUses( oCriatura, nDote );
        int nNuevo = GetFeatRemainingUses( nDote, oCriatura );
        if( nNuevo <= nActual )
            break;
        nActual = nNuevo;
    }
    for( i = nAntes; i < nActual; i++ )
        DecrementRemainingFeatUses( oCriatura, nDote );
    return nActual;
}

void BatDtAnotar( object oCriatura, int nDote, int nMaximo );
void BatDtAnotar( object oCriatura, int nDote, int nMaximo ) {
    if( nMaximo <= 0 || nMaximo > BAT_DT_MAXIMO_USOS )
        return;
    // En muchas dotes de PRC feat.2da trae un tope alto (10, 33, 50) y el script pone los usos reales:
    // manda el maximo anotado (al entrar si estaba en blanco, y de nuevo en cada descanso).
    if( GetIsPC( oCriatura ) ) {
        int nReal = GetCampaignInt( BAT_DT_DB, "m" + IntToString( nDote ), oCriatura );
        if( nReal > 0 && nReal - 1 < nMaximo )
            nMaximo = nReal - 1;
    }
    int n = GetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN );
    SetLocalInt( oCriatura, BAT_DT_ID_VN + IntToString( n ), nDote );
    SetLocalInt( oCriatura, BAT_DT_MAXIMO_VN + IntToString( nDote ), nMaximo );
    SetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN, n + 1 );
}

// Arma la lista de dotes con usos diarios. No toca puntos ni desgaste.
void BatDotesRegistrar( object oCriatura );
void BatDotesRegistrar( object oCriatura ) {
    if( !GetIsObjectValid( oCriatura ) || GetIsDM( oCriatura ) )
        return;
    SetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN, 0 );
    int nCantidad = NWNX_Creature_GetFeatCount( oCriatura );
    int i;
    if( nCantidad > 0 ) {
        for( i = 0; i < nCantidad; i++ ) {
            int nDote = NWNX_Creature_GetFeatByIndex( oCriatura, i );
            if( !BatDtExcluida( nDote ) )
                BatDtAnotar( oCriatura, nDote, NWNX_Creature_GetFeatTotalUses( oCriatura, nDote ) );
        }
    } else {
        for( i = 0; i < BAT_DT_FILAS_SIN_NWNX; i++ )
            if( GetHasFeat( i, oCriatura, TRUE ) && !BatDtExcluida( i ) )
                BatDtAnotar( oCriatura, i, BatDtSondearMaximo( oCriatura, i ) );
    }
}

// Quita los usos que pasen del maximo anotado (se acumulaban).
void BatDotesTopar( object oCriatura );
void BatDotesTopar( object oCriatura ) {
    int n = GetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN );
    int i, j;
    for( i = 0; i < n; i++ ) {
        int nDote = GetLocalInt( oCriatura, BAT_DT_ID_VN + IntToString( i ) );
        int nMaximo = GetLocalInt( oCriatura, BAT_DT_MAXIMO_VN + IntToString( nDote ) );
        for( j = 0; j < BAT_DT_MAXIMO_USOS && GetFeatRemainingUses( nDote, oCriatura ) > nMaximo; j++ )
            DecrementRemainingFeatUses( oCriatura, nDote );
    }
}

// Al entrar: la dote sin maximo anotado toma como maximo lo que tenga (se corrige al descansar).
void BatDotesTomarBlancos( object oPJ );
void BatDotesTomarBlancos( object oPJ ) {
    if( !GetIsObjectValid( oPJ ) || GetIsDM( oPJ ) )
        return;
    int n = GetLocalInt( oPJ, BAT_DT_CANTIDAD_VN );
    int i;
    for( i = 0; i < n; i++ ) {
        int nDote = GetLocalInt( oPJ, BAT_DT_ID_VN + IntToString( i ) );
        string sDote = IntToString( nDote );
        if( GetCampaignInt( BAT_DT_DB, "m" + sDote, oPJ ) > 0 )
            continue;
        int nUsos = GetFeatRemainingUses( nDote, oPJ );
        if( nUsos < 0 || nUsos > GetLocalInt( oPJ, BAT_DT_MAXIMO_VN + sDote ) )
            continue;
        SetLocalInt( oPJ, BAT_DT_MAXIMO_VN + sDote, nUsos );
        SetCampaignInt( BAT_DT_DB, "m" + sDote, nUsos + 1, oPJ );
    }
}

// Solo justo despues de descansar (rdo_usos): los usos que quedan SON el maximo de cada dote. Se anotan.
void BatDotesFijarMaximos( object oPJ );
void BatDotesFijarMaximos( object oPJ ) {
    BatDotesRegistrar( oPJ );
    int n = GetLocalInt( oPJ, BAT_DT_CANTIDAD_VN );
    int i;
    for( i = 0; i < n; i++ ) {
        int nDote = GetLocalInt( oPJ, BAT_DT_ID_VN + IntToString( i ) );
        int nUsos = GetFeatRemainingUses( nDote, oPJ );
        if( nUsos <= 0 || nUsos > BAT_DT_MAXIMO_USOS )
            continue;
        SetLocalInt( oPJ, BAT_DT_MAXIMO_VN + IntToString( nDote ), nUsos );
        SetCampaignInt( BAT_DT_DB, "m" + IntToString( nDote ), nUsos + 1, oPJ );
    }
}

// Modificador de la caracteristica mas alta.
int BatDtModificador( object oCriatura );
int BatDtModificador( object oCriatura ) {
    int nMejor = GetAbilityModifier( ABILITY_STRENGTH, oCriatura );
    int i;
    for( i = ABILITY_DEXTERITY; i <= ABILITY_CHARISMA; i++ )
        if( GetAbilityModifier( i, oCriatura ) > nMejor )
            nMejor = GetAbilityModifier( i, oCriatura );
    return nMejor;
}

void BatDtTick( object oCriatura );
void BatDtTick( object oCriatura ) {
    float fMultiplicador = GetLocalFloat( GetArea( oCriatura ), "SpellRecoveryMultiplier" );
    if( fMultiplicador <= 0.0 )
        fMultiplicador = 1.0;

    int bEsPJ = GetIsPC( oCriatura );
    int bExito = FALSE, bCansancio = FALSE, bQuedaFondo = FALSE, bHayFondo = FALSE;
    int nCantidad = GetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN );
    int i;
    for( i = 0; i < nCantidad; i++ ) {
        int nDote = GetLocalInt( oCriatura, BAT_DT_ID_VN + IntToString( i ) );
        string sDote = IntToString( nDote );
        int nMaximo = GetLocalInt( oCriatura, BAT_DT_MAXIMO_VN + sDote );
        int nDesgaste = GetLocalInt( oCriatura, BAT_DT_DESGASTE_VN + sDote );
        if( nMaximo > BAT_DT_MAXIMO_DEVUELVE )
            continue;
        bHayFondo = TRUE;
        if( nDesgaste >= nMaximo )
            continue;
        bQuedaFondo = TRUE;
        int nUsos = GetFeatRemainingUses( nDote, oCriatura );
        if( nUsos >= nMaximo ) {
            DeleteLocalFloat( oCriatura, BAT_DT_PUNTOS_VN + sDote );
            continue;
        }
        float fPuntos = GetLocalFloat( oCriatura, BAT_DT_PUNTOS_VN + sDote )
            + IntToFloat( nMaximo - nDesgaste ) * BAT_DT_SEGUNDOS_HEARTBEAT / ( BAT_DT_MINUTOS_RECUPERACION * 60.0 ) * fMultiplicador;

        while( fPuntos >= 1.0 && nUsos < nMaximo && nDesgaste < nMaximo ) {
            IncrementRemainingFeatUses( oCriatura, nDote );
            int nNuevo = GetFeatRemainingUses( nDote, oCriatura );
            if( nNuevo <= nUsos ) { // el motor no deja subir mas: se corrige el maximo
                SetLocalInt( oCriatura, BAT_DT_MAXIMO_VN + sDote, nUsos );
                fPuntos = 0.0;
                break;
            }
            nUsos = nNuevo;
            fPuntos -= 1.0;
            if( !bEsPJ )
                continue;

            int nRecuperado = GetLocalInt( oCriatura, BAT_DT_RECUPERADO_VN + sDote );
            int nCD = FloatToInt( BAT_DT_CD_BASE * ( 1.0 + IntToFloat( nRecuperado ) / IntToFloat( nMaximo ) ) + 0.5 );
            SetLocalInt( oCriatura, BAT_DT_RECUPERADO_VN + sDote, nRecuperado + 1 );
            if( d20() + BatDtModificador( oCriatura ) >= nCD ) {
                bExito = TRUE;
            } else {
                nDesgaste++;
                SetLocalInt( oCriatura, BAT_DT_DESGASTE_VN + sDote, nDesgaste );
                bCansancio = TRUE;
            }
        }
        SetLocalFloat( oCriatura, BAT_DT_PUNTOS_VN + sDote, fPuntos );
    }

    if( !bEsPJ )
        return;
    // un solo aviso por chequeo; "exhausto" solo cuando no queda fondo en ninguna dote, una vez
    if( bHayFondo && !bQuedaFondo ) {
        if( !GetLocalInt( oCriatura, BAT_DT_AGOTADO_VN ) ) {
            SetLocalInt( oCriatura, BAT_DT_AGOTADO_VN, TRUE );
            FloatingTextStringOnCreature( BAT_DT_MSG_AGOTADO, oCriatura, FALSE );
        }
    } else if( bCansancio )
        FloatingTextStringOnCreature( BAT_DT_MSG_CANSANCIO, oCriatura, FALSE );
    else if( bExito )
        FloatingTextStringOnCreature( BAT_DT_MSG_RECUPERA, oCriatura, FALSE );
}

// Llamar desde el heartbeat por PJ (cada 6 segundos). Incluye a sus henchmen.
void BatDotesHeartbeatPJ( object oPJ );
void BatDotesHeartbeatPJ( object oPJ ) {
    if( !GetIsObjectValid( oPJ ) || GetIsDM( oPJ ) )
        return;
    if( !GetIsDead( oPJ ) )
        BatDtTick( oPJ );
    int n = 1;
    object oHench = GetHenchman( oPJ, n );
    while( GetIsObjectValid( oHench ) ) {
        if( !GetIsDead( oHench ) )
            BatDtTick( oHench );
        n++;
        oHench = GetHenchman( oPJ, n );
    }
}

void BatDtReiniciar( object oCriatura );
void BatDtReiniciar( object oCriatura ) {
    BatDotesRegistrar( oCriatura );
    int nCantidad = GetLocalInt( oCriatura, BAT_DT_CANTIDAD_VN );
    int i;
    for( i = 0; i < nCantidad; i++ ) {
        string sDote = IntToString( GetLocalInt( oCriatura, BAT_DT_ID_VN + IntToString( i ) ) );
        DeleteLocalFloat( oCriatura, BAT_DT_PUNTOS_VN + sDote );
        DeleteLocalInt( oCriatura, BAT_DT_DESGASTE_VN + sDote );
        DeleteLocalInt( oCriatura, BAT_DT_RECUPERADO_VN + sDote );
    }
    DeleteLocalInt( oCriatura, BAT_DT_AGOTADO_VN );
}

// Llamar al final de un descanso exitoso del PJ (tambien reinicia a sus henchmen).
void BatDotesOnRest( object oPJ );
void BatDotesOnRest( object oPJ ) {
    BatDtReiniciar( oPJ );
    int n = 1;
    object oHench = GetHenchman( oPJ, n );
    while( GetIsObjectValid( oHench ) ) {
        BatDtReiniciar( oHench );
        n++;
        oHench = GetHenchman( oPJ, n );
    }
}
