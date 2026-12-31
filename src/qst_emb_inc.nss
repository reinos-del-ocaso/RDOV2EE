// qst_emb_inc - Emboscada de represalia (12/2026). Incluido al final de qst_inc.
//
// A quien ya evitó el asesinato (hito detuvo_asesinato), como mucho una vez por día real, al entrar a un área con spawn (5 %)
// lo pueden buscar 3 o 4 bandidos, a veces con un lanzador. El área queda sin spawn. El jefe se acerca y la ventana se abre
// SOLA (pedido expreso, es la excepción a la regla de abrir solo con clic): persuadir, engañar, intimidar o atacar. Con 40 s
// sin respuesta, al fallar la tirada o si los atacan, pelean. Son un encuentro normal (XP y botín), no un jefe.
// Debug: /quest 10 (qst_debug_forzar tipo 10): sale sin azar, hito ni enfriamiento; sub 1 sin lanzador, sub 2 con lanzador.

const int EMB_PROB    = 5;
const int EMB_ENFRIA  = 86400;
const int EMB_NIVEL_MIN = 5; // los bandidos van por el nivel del PJ, no por el CR del mapa
const int EMB_PLAZO   = 40;   // segundos para responder

void EMB_cerrarVentana( object pc );
void EMB_cerrarVentana( object pc ) {
    int nTok = NuiFindWindow( pc, "qst_emb" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
}

object EMB_bandido( object area, int i );
object EMB_bandido( object area, int i ) {
    return GetLocalObject( area, "QSTc" + IntToString( i ) );
}

// se terminó la escena: el área se devuelve cuando quede vacía (y ahí desaparecen los que queden vivos)
void EMB_cerrar( object area );
void EMB_cerrar( object area ) {
    object pc = GetLocalObject( area, "EMBpj" );
    if( GetIsObjectValid( pc ) )
        EMB_cerrarVentana( pc );
    DeleteLocalString( area, "EMBid" );
    DeleteLocalObject( area, "EMBpj" );
    DeleteLocalInt( area, "EMBdesde" );
    QST_deshacerZona( area, TRUE );
}

void EMB_atacar( object area, string sGrito );
void EMB_atacar( object area, string sGrito ) {
    object pc = GetLocalObject( area, "EMBpj" );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    int bGrito = TRUE;
    for( i = 0; i < n; i++ ) {
        object c = EMB_bandido( area, i );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        DeleteLocalInt( c, "EMBnpc" );
        SetEventScript( c, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, GetLocalString( c, "EMBconv" ) ); // vuelven a oír los gritos
        ChangeToStandardFaction( c, STANDARD_FACTION_HOSTILE );
        AssignCommand( c, ClearAllActions( TRUE ) );
        if( bGrito ) {
            AssignCommand( c, SpeakString( sGrito ) );
            bGrito = FALSE;
        }
        if( GetIsObjectValid( pc ) && GetArea( pc ) == area )
            RDO_pelear( c, pc );
    }
    EMB_cerrar( area );
}

void EMB_irse( object area );
void EMB_irse( object area ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = EMB_bandido( area, i );
        if( !GetIsObjectValid( c ) )
            continue;
        DeleteLocalInt( c, "EMBnpc" );
        SetPlotFlag( c, TRUE );
        AssignCommand( c, ClearAllActions( TRUE ) );
        AssignCommand( c, ActionMoveAwayFromLocation( GetLocation( c ), FALSE, 40.0 ) );
        AssignCommand( GetModule(), DelayCommand( 8.0, ASE_borrar( c ) ) );
    }
    DeleteLocalInt( area, "QSTcN" ); // ya se están yendo: que no los borre QST_deshacerZona antes
    EMB_cerrar( area );
}

void EMB_abrir( object area, object pc, object jefe );
void EMB_abrir( object area, object pc, object jefe ) {
    QST_cerrarVentanas( pc );
    EMB_cerrarVentana( pc );
    string sTexto = QST_alAzar(
        "Vaya, vaya... Mira a quién tenemos aquí. Te conocemos: metiste las narices donde no debías y nos costó un buen encargo. Vamos a asegurarnos de que sea la última vez." +
        "|Tú eres quien se llevó a ese mercenario vivo. ¿Sabes cuánto oro perdimos por tu culpa? Hay deudas que se cobran con sangre." +
        "|Nos han hablado mucho de ti. Has estorbado nuestros planes una vez; nuestro patrón no piensa permitir que haya una segunda." +
        "|Te hemos estado siguiendo. Aquel hombre tenía que morir, y tú decidiste hacerte el héroe. Hoy te toca a ti." +
        "|No es nada personal... bueno, sí lo es. Por tu culpa volvimos con las manos vacías, y eso no se perdona." );
    json jFila = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( jefe ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArrayInsert( JsonArray(), jFila );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_emb_persuadir", "[Persuadir] " + QST_alAzar(
        "Aquello ya está hecho. Matarme no os devuelve el oro.|No ganáis nada con esto. Marchaos y todos vivimos.|Vuestro patrón no paga lo suficiente para morir." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_emb_enganar", "[Engañar] " + QST_alAzar(
        "Os equivocáis de persona.|La guardia viene justo detrás de mí.|Vuestro patrón ya está preso, y ha dado vuestros nombres." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_emb_intimidar", "[Intimidar] " + QST_alAzar(
        "Los anteriores también eran unos cuantos. Pregunta por ellos.|Dad un paso más y no habrá quien cobre vuestra paga.|Miradme bien y decidid si hoy queréis morir." ), 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_emb_atacar", "[Atacar] " + QST_alAzar( "Basta de charla.|Venid a cobrar, entonces.|Que hable el acero." ), 550.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( jefe ) ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
        JSON_FALSE, JSON_FALSE, JSON_FALSE, JSON_FALSE, JSON_TRUE ), "qst_emb" );
    SetLocalObject( pc, "QSTnpcVentana", jefe );
    SetLocalInt( area, "EMBdesde", QST_ahora() );
    RDO_gestoHablar( jefe, pc, "qst_emb" );
}

void EMB_pulso( string sId );
void EMB_pulso( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "EMBid" ) != sId )
        return;
    object pc = GetLocalObject( area, "EMBpj" );
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != area || GetIsDead( pc ) ) { // se fue: se retiran
        EMB_cerrar( area );
        return;
    }
    object jefe = OBJECT_INVALID;
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = EMB_bandido( area, i );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) || GetIsInCombat( c ) || GetCurrentHitPoints( c ) < GetLocalInt( c, "EMBvida" ) ) {
            EMB_atacar( area, "¡Os lo habéis buscado!" );
            return;
        }
        if( !GetIsObjectValid( jefe ) )
            jefe = c;
    }
    if( !GetIsObjectValid( jefe ) ) {
        EMB_cerrar( area );
        return;
    }
    if( GetLocalInt( area, "EMBdesde" ) ) {
        if( QST_ahora() - GetLocalInt( area, "EMBdesde" ) >= EMB_PLAZO ) {
            EMB_atacar( area, QST_alAzar( "¿No contestas? Peor para ti.|Se te acabó el tiempo. ¡A por él!|Ya he esperado bastante. ¡Matad!" ) );
            return;
        }
    } else {
        SetLocalInt( area, "EMBpasos", GetLocalInt( area, "EMBpasos" ) + 1 );
        if( GetDistanceBetween( jefe, pc ) <= 8.0 || GetLocalInt( area, "EMBpasos" ) >= 8 )
            EMB_abrir( area, pc, jefe );
        else
            for( i = 0; i < n; i++ )
                AssignCommand( EMB_bandido( area, i ), ActionMoveToObject( pc, TRUE, 3.0 + IntToFloat( i ) ) );
    }
    DelayCommand( 1.0, EMB_pulso( sId ) );
}

// TRUE si salió: el área queda ocupada y sin spawn
int EMB_onEnter( object area, object pc );
int EMB_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 10, 10 ) || !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDead( pc ) || AMB_esRuta( area ) )
        return FALSE;
    int bForzado = FALSE, nSub = 0;
    if( QST_esDebug( pc ) ) {
        QST_dbgLeer( pc );
        bForzado = GetLocalInt( pc, "QSTdbgTipo" ) == 10;
        nSub = bForzado ? GetLocalInt( pc, "QSTdbgSub" ) : 0;
    }
    if( !bForzado && Random( 100 ) >= EMB_PROB )
        return FALSE;
    if( !bForzado && RDO_hitoVeces( pc, RDO_HITO_DETUVO_ASESINATO ) < 1 )
        return FALSE;
    if( GetLocalString( area, RS_sge_PN ) == "" || GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) || GetLocalInt( area, "QSTsolo" )
        || GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO || QST_crEfectivo( area ) < 1 || QST_nivelPj( pc ) < EMB_NIVEL_MIN || !QST_areaLibre( area )
        || GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) || GetIsObjectValid( GetLocalObject( area, "MERlider" ) ) )
        return FALSE;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( c != pc && GetArea( c ) == area && !GetIsDM( c ) && !GetFactionEqual( c, pc ) )
            return FALSE;
        c = GetNextPC();
    }
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_emb(clave TEXT PRIMARY KEY, hasta INTEGER NOT NULL);" ) );
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT hasta FROM qst_emb WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    if( !bForzado && SqlStep( q ) && QST_ahora() < SqlGetInt( q, 0 ) )
        return FALSE;
    if( !ASE_buscarLugar( area, pc ) )
        return FALSE;

    string sId = "EMB" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, QST_nivelPj( pc ) > 40 ? 40 : QST_nivelPj( pc ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );

    location lCentro = GetLocalLocation( area, "ASElugar" );
    int nCant = 3 + Random( 2 );
    int i;
    SetLocalInt( area, "ASEbN", nCant );
    for( i = 0; i < nCant; i++ )
        SetLocalLocation( area, "ASEb" + IntToString( i ), ASE_alrededor( lCentro, 2.0, IntToFloat( i * 360 / nCant ) ) );
    SetLocalInt( area, "EMBcaster", nSub == 2 || ( nSub != 1 && Random( 2 ) ) );
    SetLocalInt( area, "QSTcN", 0 );
    ExecuteScript( "qst_ase_band", area );
    DeleteLocalInt( area, "EMBcaster" );
    int nHechos = GetLocalInt( area, "QSTcN" );
    if( nHechos < 2 ) {
        QST_deshacerZona( area, TRUE );
        return FALSE;
    }
    for( i = 0; i < nHechos; i++ ) {
        object b = EMB_bandido( area, i );
        SetName( b, i == 0 ? ( GetGender( b ) == GENDER_FEMALE ? "Jefa bandida" : "Jefe bandido" ) : ( GetGender( b ) == GENDER_FEMALE ? "Bandida" : "Bandido" ) );
        SetLocalInt( b, "EMBnpc", TRUE );
        SetLocalInt( b, "EMBvida", GetCurrentHitPoints( b ) );
        SetLocalString( b, "EMBconv", GetEventScript( b, EVENT_SCRIPT_CREATURE_ON_DIALOGUE ) );
        SetEventScript( b, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    }
    SetLocalString( area, "EMBid", sId );
    SetLocalObject( area, "EMBpj", pc );
    DeleteLocalInt( area, "EMBdesde" );
    DeleteLocalInt( area, "EMBpasos" );
    sqlquery u = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_emb(clave, hasta) VALUES(@k, @h);" );
    SqlBindString( u, "@k", QST_clave( pc ) );
    SqlBindInt( u, "@h", QST_ahora() + EMB_ENFRIA );
    SqlStep( u );
    AssignCommand( area, DelayCommand( 2.0, EMB_pulso( sId ) ) );
    QST_dbg( pc, "emboscada de represalia: SALE" );
    return TRUE;
}

void EMB_onNui( object pc, object jefe, string sElem );
void EMB_onNui( object pc, object jefe, string sElem ) {
    object area = GetArea( jefe );
    if( !GetIsObjectValid( jefe ) || GetLocalObject( area, "EMBpj" ) != pc || GetArea( pc ) != area )
        return;
    if( sElem == "qst_emb_atacar" ) {
        EMB_atacar( area, "¡Así me gusta! ¡A por él!" );
        return;
    }
    int nSkill = sElem == "qst_emb_persuadir" ? SKILL_PERSUADE : ( sElem == "qst_emb_enganar" ? SKILL_BLUFF : SKILL_INTIMIDATE );
    int nCd = 10 + GetLocalInt( area, RS_crArea_PN );
    int nDado = d20();
    int nRango = GetSkillRank( nSkill, pc );
    SendMessageToPC( pc, "Tirada: " + IntToString( nDado ) + " + " + IntToString( nRango ) + " = " + IntToString( nDado + nRango ) + " contra CD " + IntToString( nCd ) + "." );
    if( nDado + nRango >= nCd ) {
        AssignCommand( jefe, SpeakString( nSkill == SKILL_INTIMIDATE
            ? QST_alAzar( "Está bien, está bien... no nos pagan para tanto. ¡Vámonos!|Tranquilo. Aquí no ha pasado nada. ¡Retirada!" )
            : QST_alAzar( "Bah. Hoy es tu día de suerte. ¡Vámonos!|Tienes razón, no vale la pena. Andando.|Mmm... más te vale que sea cierto. ¡Fuera de aquí, muchachos!" ) ) );
        EMB_irse( area );
    } else
        EMB_atacar( area, QST_alAzar( "¿Me tomas por idiota? ¡A por él!|Bonito discurso. No te va a salvar.|Se acabó la charla. ¡Matad!" ) );
}
