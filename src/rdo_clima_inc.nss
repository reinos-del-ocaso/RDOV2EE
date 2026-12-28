// (12/2026) Clima unico para todo el modulo. Reemplaza la probabilidad de lluvia de cada area, que iba cada una por su lado.
// - Con cielo despejado se espera entre 16 y 28 horas del juego (48 a 84 minutos) y empieza a llover; dura 5 horas del juego (15 minutos).
//   Una de cada tres veces es tormenta (cielo oscuro ademas de lluvia): en promedio lluvia cada 2 horas reales y tormenta cada 4.
// - En las areas nevadas (terreno "nieve") siempre nieva como antes. En el desierto no llueve, salvo por un conjuro.
// - Tormenta: ademas de lo que hace la lluvia (apaga fogatas, +3 a rastrear), todos los que estan al aire libre tienen -4 a Avistar, Escuchar y
//   Buscar, y -4 al ataque mientras llevan un arma a distancia en la mano (como en mesa). Caen rayos en puntos al azar del mapa, uno cada 24 segundos en
//   promedio, solo en terreno abierto (CLI_caenRayos): en la ciudad no. No apuntan a nadie; solo lastiman a quien este a menos de 2 metros.
// - Los conjuros de Controlar el clima (sp_ctrlweather y sp_controlwea) cambian el clima de todo el modulo mientras duran (hasta 24 horas).
// - DM o modo de prueba (rdo_prueba_inc): /clima lluvia, /clima tormenta, /clima nieve, /clima despejado.
// Para el rastreo (rdo_huella_inc) se anota la ultima lluvia: CLIllDesde y CLIllHasta (segundos desde 1970; Hasta 0 = sigue) y CLIllConj.
// Variables del modulo: CLItipo, CLIhoras (horas que quedan; 0 = sin limite), CLIconj (puesto por un conjuro o un DM), CLIturno.
#include "rdo_terreno_inc"
#include "rdo_prueba_inc"

const int CLIMA_DESPEJADO = 0;
const int CLIMA_LLUVIA    = 1;
const int CLIMA_TORMENTA  = 2;
const int CLIMA_NIEVE     = 3;

const int CLIMA_ESPERA_MIN    = 16; // horas del juego despejadas antes de la proxima lluvia...
const int CLIMA_ESPERA_AZAR   = 13; // ...mas 0 a 12
const int CLIMA_DURA          = 5;  // horas del juego (15 minutos)
const int CLIMA_CADA_TORMENTA = 3;  // una de cada tantas lluvias es tormenta
const int CLIMA_MAX_CONJURO   = 24; // horas del juego

const int CLIMA_RAYO          = 25; // % cada 6 segundos de que caiga un rayo en un area con jugadores
const int CLIMA_RAYO_CD       = 15; // Reflejos para la mitad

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

///////////////////////////////// tormenta ////////////////////////////////////

int CLI_hayTormenta( object area );
int CLI_hayTormenta( object area ) {
    object oMod = GetModule();
    return GetLocalInt( oMod, "CLItipo" ) == CLIMA_TORMENTA && CLI_esExterior( area )
        && CLI_deArea( area, CLIMA_TORMENTA, GetLocalInt( oMod, "CLIconj" ) ) == WEATHER_RAIN;
}

void CLI_quitarEfecto( object o );
void CLI_quitarEfecto( object o ) {
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetStringLeft( GetEffectTag( e ), 7 ) == "CLItorm" )
            RemoveEffect( o, e );
        e = GetNextEffect( o );
    }
}

// Penalizadores de la tormenta. Duran 30 segundos y se renuevan: quien sale del area los pierde solo.
void CLI_efecto( object o );
void CLI_efecto( object o ) {
    if( GetIsDM( o ) || GetIsDMPossessed( o ) || GetIsDead( o ) )
        return;
    int bDistancia = GetWeaponRanged( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, o ) );
    string sTag = bDistancia ? "CLItorm2" : "CLItorm1";
    int bTenia = FALSE;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        string s = GetEffectTag( e );
        if( s == sTag && GetEffectDurationRemaining( e ) > 12 )
            return; // ya esta y le queda tiempo
        if( GetStringLeft( s, 7 ) == "CLItorm" )
            bTenia = TRUE;
        e = GetNextEffect( o );
    }
    if( bTenia )
        CLI_quitarEfecto( o );
    else if( GetIsPC( o ) )
        SendMessageToPC( o, "La tormenta te da -4 a Avistar, Escuchar y Buscar, y -4 al ataque con armas a distancia." );
    e = EffectLinkEffects( EffectSkillDecrease( SKILL_SPOT, 4 ), EffectLinkEffects( EffectSkillDecrease( SKILL_LISTEN, 4 ), EffectSkillDecrease( SKILL_SEARCH, 4 ) ) );
    if( bDistancia )
        e = EffectLinkEffects( e, EffectAttackDecrease( 4 ) );
    e = TagEffect( ExtraordinaryEffect( e ), sTag );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, e, o, 30.0 );
}

int CLI_caenRayos( object area );
int CLI_caenRayos( object area ) {
    string s = RDO_terreno( area );
    return s == "bosque" || s == "pantano" || s == "pradera" || s == "colinas" || s == "montana" || s == "costa" || s == "ruinas" || s == "desierto";
}

// Un rayo en un punto al azar del area. pc: el jugador desde donde se oye el trueno.
void CLI_rayo( object area, object pc );
void CLI_rayo( object area, object pc ) {
    vector v = Vector( IntToFloat( Random( GetAreaSize( AREA_WIDTH, area ) * 10 ) ), IntToFloat( Random( GetAreaSize( AREA_HEIGHT, area ) * 10 ) ), 0.0 );
    v.z = GetGroundHeight( Location( area, v, 0.0 ) );
    if( v.z < -100.0 )
        v.z = 0.0; // punto sin suelo
    location l = Location( area, v, 0.0 );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_LIGHTNING_M ), l );
    object o = GetFirstObjectInShape( SHAPE_SPHERE, 2.0, l );
    while( GetIsObjectValid( o ) ) {
        if( !GetIsDM( o ) && !GetPlotFlag( o ) && !GetIsDead( o ) ) {
            int nNivel = GetHitDice( o );
            int nDano = GetReflexAdjustedDamage( d8( nNivel < 3 ? 1 : ( nNivel < 6 ? 2 : ( nNivel < 10 ? 3 : 4 ) ) ), o, CLIMA_RAYO_CD, SAVING_THROW_TYPE_ELECTRICITY );
            if( nDano > 0 )
                ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( nDano, DAMAGE_TYPE_ELECTRICAL ), o );
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, 2.0, l );
    }
    int bCerca = GetDistanceBetweenLocations( GetLocation( pc ), l ) < 40.0;
    AssignCommand( pc, DelayCommand( bCerca ? 0.3 : 2.0, PlaySound( ( bCerca ? "as_wt_thundercl" : "as_wt_thunderds" ) + IntToString( d4() ) ) ) );
}

// Corre en el area cada 6 segundos mientras haya tormenta y jugadores.
void CLI_tormenta();
void CLI_tormenta() {
    object area = OBJECT_SELF;
    int nPj = 0;
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && !GetIsDM( pc ) && !GetIsDead( pc ) ) {
            nPj++;
            if( Random( nPj ) == 0 )
                SetLocalObject( area, "CLIblanco", pc ); // uno al azar entre los que hay
        }
        pc = GetNextPC();
    }
    int bSigue = nPj > 0 && CLI_hayTormenta( area );
    object o = GetFirstObjectInArea( area, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( bSigue )
            CLI_efecto( o );
        else
            CLI_quitarEfecto( o );
        o = GetNextObjectInArea( area, OBJECT_TYPE_CREATURE );
    }
    if( !bSigue ) {
        DeleteLocalInt( area, "CLIcorre" );
        return;
    }
    // en el area donde alguien lanzo la tormenta ya caen los rayos del conjuro (sp_ctrlweather)
    if( Random( 100 ) < CLIMA_RAYO && CLI_caenRayos( area ) && !GetLocalInt( area, "ControlWeather_IS_STORM" ) )
        CLI_rayo( area, GetLocalObject( area, "CLIblanco" ) );
    DelayCommand( 6.0, CLI_tormenta() );
}

// Pone el clima del modulo en el area si todavia no lo tiene. No se recorren todas las areas: solo se actualizan las que tienen jugadores
// (al cambiar el clima, al entrar un PJ por def_area_onenter, y en su pulso de 6 segundos para las areas con otro script de entrada).
void CLI_alDia( object area );
void CLI_alDia( object area ) {
    int nTurno = GetLocalInt( GetModule(), "CLIturno" );
    if( !GetIsObjectValid( area ) )
        return;
    if( GetLocalInt( area, "CLIturno" ) != nTurno ) {
        SetLocalInt( area, "CLIturno", nTurno );
        CLI_aplicarArea( area );
    }
    if( !GetLocalInt( area, "CLIcorre" ) && CLI_hayTormenta( area ) ) {
        SetLocalInt( area, "CLIcorre", TRUE );
        AssignCommand( area, DelayCommand( 2.0, CLI_tormenta() ) );
    }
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

// Anota cuando empezo y cuando paro la ultima lluvia (la tormenta cuenta como lluvia).
void CLI_anotarLluvia( int nAntes, int nTipo, int bConjuro );
void CLI_anotarLluvia( int nAntes, int nTipo, int bConjuro ) {
    int bAntes = nAntes == CLIMA_LLUVIA || nAntes == CLIMA_TORMENTA;
    int bAhora = nTipo == CLIMA_LLUVIA || nTipo == CLIMA_TORMENTA;
    if( bAntes == bAhora )
        return;
    object oMod = GetModule();
    sqlquery q = SqlPrepareQueryObject( oMod, "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    int nAhora = SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
    if( bAhora ) {
        SetLocalInt( oMod, "CLIllDesde", nAhora );
        DeleteLocalInt( oMod, "CLIllHasta" );
        SetLocalInt( oMod, "CLIllConj", bConjuro );
    } else
        SetLocalInt( oMod, "CLIllHasta", nAhora );
}

// Cambia el clima de todo el modulo. nHoras: horas del juego que dura.
void CLI_poner( int nTipo, int nHoras, int bConjuro = FALSE );
void CLI_poner( int nTipo, int nHoras, int bConjuro = FALSE ) {
    object oMod = GetModule();
    int nAntes = GetLocalInt( oMod, "CLItipo" );
    SetLocalInt( oMod, "CLItipo", nTipo );
    CLI_anotarLluvia( nAntes, nTipo, bConjuro );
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
    // (12/2026) con espera minima: no pueden caer dos seguidas. El tiempo puesto por un conjuro no descuenta.
    int nFalta = GetLocalInt( oMod, "CLIespera" );
    if( nFalta <= 0 ) {
        if( !GetLocalInt( oMod, "CLIcuenta" ) )
            SetLocalInt( oMod, "CLIcuenta", 1 + Random( CLIMA_CADA_TORMENTA ) ); // que un reinicio no posponga siempre la tormenta
        nFalta = CLIMA_ESPERA_MIN + Random( CLIMA_ESPERA_AZAR );
    }
    SetLocalInt( oMod, "CLIespera", --nFalta );
    if( nFalta == 0 ) {
        int nCuenta = GetLocalInt( oMod, "CLIcuenta" ) + 1;
        SetLocalInt( oMod, "CLIcuenta", nCuenta );
        CLI_poner( nCuenta % CLIMA_CADA_TORMENTA == 0 ? CLIMA_TORMENTA : CLIMA_LLUVIA, CLIMA_DURA );
    }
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
