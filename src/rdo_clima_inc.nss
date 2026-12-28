// (12/2026) Clima unico para todo el modulo. Reemplaza la probabilidad de lluvia de cada area, que iba cada una por su lado.
// - Cada hora del juego (3 minutos) con cielo despejado hay CLIMA_PROB % de que empiece a llover: en promedio una vez cada 33 horas (100 minutos).
//   Dura 2d4 horas del juego (6 a 24 minutos). CLIMA_PROB_TORMENTA % de las veces es tormenta (cielo oscuro ademas de lluvia).
// - En las areas nevadas (terreno "nieve") siempre nieva como antes. En el desierto no llueve, salvo por un conjuro.
// - Los conjuros de Controlar el clima (sp_ctrlweather y sp_controlwea) cambian el clima de todo el modulo mientras duran (hasta 24 horas).
// - DM o modo de prueba (rdo_prueba_inc): /clima lluvia, /clima tormenta, /clima nieve, /clima despejado.
// Variables del modulo: CLItipo, CLIhoras (horas que quedan; 0 = sin limite), CLIconj (puesto por un conjuro o un DM), CLIturno.
#include "rdo_terreno_inc"
#include "rdo_prueba_inc"

const int CLIMA_DESPEJADO = 0;
const int CLIMA_LLUVIA    = 1;
const int CLIMA_TORMENTA  = 2;
const int CLIMA_NIEVE     = 3;

const int CLIMA_PROB          = 3;  // % por hora del juego
const int CLIMA_PROB_TORMENTA = 30; // de cada 100 lluvias
const int CLIMA_MAX_CONJURO   = 24; // horas del juego

int CLI_tipo();
int CLI_tipo() {
    return GetLocalInt( GetModule(), "CLItipo" );
}

int CLI_esExterior( object area );
int CLI_esExterior( object area ) {
    return GetIsObjectValid( area ) && !GetIsAreaInterior( area ) && GetIsAreaAboveGround( area ) && RDO_terrenoCd( RDO_terreno( area ) ) > 0;
}

// Clima que le toca a esa area (WEATHER_*)
int CLI_deArea( object area, int nTipo, int bConjuro );
int CLI_deArea( object area, int nTipo, int bConjuro ) {
    string sTer = RDO_terreno( area );
    if( nTipo == CLIMA_DESPEJADO )
        return sTer == "nieve" && !bConjuro ? WEATHER_USE_AREA_SETTINGS : WEATHER_CLEAR;
    if( nTipo == CLIMA_NIEVE || sTer == "nieve" )
        return WEATHER_SNOW;
    if( sTer == "desierto" && !bConjuro )
        return WEATHER_CLEAR;
    return WEATHER_RAIN;
}

void CLI_aplicarArea( object area );
void CLI_aplicarArea( object area ) {
    if( !CLI_esExterior( area ) )
        return;
    object oMod = GetModule();
    int nTipo = GetLocalInt( oMod, "CLItipo" );
    int nClima = CLI_deArea( area, nTipo, GetLocalInt( oMod, "CLIconj" ) );
    SetWeather( area, nClima );
    // cielo de tormenta: solo en areas que tienen cielo; se guarda el suyo para devolverlo
    if( GetLocalInt( area, "CLIcielo" ) == 0 )
        SetLocalInt( area, "CLIcielo", GetSkyBox( area ) + 1 );
    int nCielo = GetLocalInt( area, "CLIcielo" ) - 1;
    if( nCielo != SKYBOX_NONE )
        SetSkyBox( nTipo == CLIMA_TORMENTA && nClima == WEATHER_RAIN ? SKYBOX_GRASS_STORM : nCielo, area );
}

// Pone el clima del modulo en el area si todavia no lo tiene. No se recorren todas las areas: solo se actualizan las que tienen jugadores
// (al cambiar el clima, al entrar un PJ por def_area_onenter, y en su pulso de 6 segundos para las areas con otro script de entrada).
void CLI_alDia( object area );
void CLI_alDia( object area ) {
    int nTurno = GetLocalInt( GetModule(), "CLIturno" );
    if( !GetIsObjectValid( area ) || GetLocalInt( area, "CLIturno" ) == nTurno )
        return;
    SetLocalInt( area, "CLIturno", nTurno );
    CLI_aplicarArea( area );
}

string CLI_aviso( int nAntes, int nTipo );
string CLI_aviso( int nAntes, int nTipo ) {
    switch( nTipo ) {
        case CLIMA_LLUVIA:   return "Empieza a llover.";
        case CLIMA_TORMENTA: return "Se desata una tormenta.";
        case CLIMA_NIEVE:    return "Empieza a nevar.";
    }
    return nAntes == CLIMA_NIEVE ? "Deja de nevar." : "Deja de llover.";
}

// Cambia el clima de todo el modulo. nHoras: horas del juego que dura.
void CLI_poner( int nTipo, int nHoras, int bConjuro = FALSE );
void CLI_poner( int nTipo, int nHoras, int bConjuro = FALSE ) {
    object oMod = GetModule();
    int nAntes = GetLocalInt( oMod, "CLItipo" );
    SetLocalInt( oMod, "CLItipo", nTipo );
    SetLocalInt( oMod, "CLIhoras", nHoras );
    SetLocalInt( oMod, "CLIconj", bConjuro );
    SetLocalInt( oMod, "CLIturno", GetLocalInt( oMod, "CLIturno" ) + 1 );
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        object area = GetArea( pc );
        CLI_alDia( area );
        if( nAntes != nTipo && CLI_esExterior( area ) && RDO_terreno( area ) != "nieve" && ( RDO_terreno( area ) != "desierto" || bConjuro ) )
            FloatingTextStringOnCreature( CLI_aviso( nAntes, nTipo ), pc, FALSE );
        pc = GetNextPC();
    }
    if( nAntes != nTipo )
        WriteTimestampedLogEntry( "CLIMA: tipo " + IntToString( nTipo ) + ", " + IntToString( nHoras ) + " horas" + ( bConjuro ? " (conjuro o DM)" : "" ) );
}

// Para los conjuros
void CLI_conjuro( int nTipo, int nHoras );
void CLI_conjuro( int nTipo, int nHoras ) {
    CLI_poner( nTipo, nHoras > CLIMA_MAX_CONJURO ? CLIMA_MAX_CONJURO : ( nHoras < 1 ? 1 : nHoras ), TRUE );
}

// Una vez por hora del juego
void CLI_ciclo();
void CLI_ciclo() {
    object oMod = GetModule();
    DelayCommand( HoursToSeconds( 1 ), CLI_ciclo() );
    int nHoras = GetLocalInt( oMod, "CLIhoras" );
    if( nHoras > 0 ) {
        SetLocalInt( oMod, "CLIhoras", --nHoras );
        if( nHoras == 0 )
            CLI_poner( CLIMA_DESPEJADO, 0 );
        return;
    }
    if( Random( 100 ) < CLIMA_PROB )
        CLI_poner( Random( 100 ) < CLIMA_PROB_TORMENTA ? CLIMA_TORMENTA : CLIMA_LLUVIA, d4( 2 ) );
}

// Comando de DM. TRUE si el mensaje era para esto.
int CLI_chat( object pc, string sMensaje );
int CLI_chat( object pc, string sMensaje ) {
    sMensaje = GetStringLowerCase( sMensaje );
    if( GetStringLeft( sMensaje, 6 ) != "/clima" || !( GetIsDM( pc ) || PRB_activo( pc ) ) )
        return FALSE;
    string s = GetStringRight( sMensaje, GetStringLength( sMensaje ) - 6 );
    if( s == " lluvia" )           CLI_conjuro( CLIMA_LLUVIA, 5 );
    else if( s == " tormenta" )    CLI_conjuro( CLIMA_TORMENTA, 5 );
    else if( s == " nieve" )       CLI_conjuro( CLIMA_NIEVE, 5 );
    else if( s == " despejado" )   CLI_conjuro( CLIMA_DESPEJADO, 5 );
    else
        SendMessageToPC( pc, "Usa /clima lluvia, tormenta, nieve o despejado. Dura 5 horas del juego." );
    return TRUE;
}
