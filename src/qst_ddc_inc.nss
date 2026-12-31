// qst_ddc_inc - Comerciante de aspecto dudoso (12/2026). Incluido al final de qst_inc.
//
// Sale en lugar de una misión (3 % de las ofertas, solo en ciudades): se acerca y llama; la ventana se abre con clic. Solo si
// se le habla corre el enfriamiento de una semana. Vende por 5000 el "paquete de utilidad asombroso de aventureros"
// (paq_aventurero): la mitad de las veces es cierto (pociones, trampas y ganzúas según las habilidades, y pergaminos que el
// mago no conoce) y la otra mitad son porquerías. Al usar el paquete tarda 30 s en abrirse; él se va al cobrar, corre cuando
// se empieza a abrir y desaparece 10 s después. Averiguar intenciones (oculta, CD 15 + nivel/2): con éxito, si es un engaño,
// "te huele raro".
// Debug: /quest 10 (sub 1: es cierto; sub 2: es engaño).

const int DDC_PROB   = 3;
const int DDC_ENFRIA = 604800;
const int DDC_PRECIO = 5000;
const int DDC_ESPERA = 120; // segundos llamando antes de irse, sin enfriamiento

int DDC_libre( object pc );
int DDC_libre( object pc ) {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_ddc(clave TEXT PRIMARY KEY, hasta INTEGER NOT NULL);" ) );
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT hasta FROM qst_ddc WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    return !SqlStep( q ) || QST_ahora() >= SqlGetInt( q, 0 );
}

void DDC_desaparecer( object npc );
void DDC_desaparecer( object npc ) {
    if( !GetIsObjectValid( npc ) )
        return;
    SetPlotFlag( npc, FALSE );
    DestroyObject( npc );
}

void DDC_irse( object npc, int bCorre, float fPlazo );
void DDC_irse( object npc, int bCorre, float fPlazo ) {
    if( !GetIsObjectValid( npc ) )
        return;
    SetLocalInt( npc, "DDCfase", 2 );
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, ActionMoveAwayFromLocation( GetLocation( npc ), bCorre, 60.0 ) );
    AssignCommand( GetModule(), DelayCommand( fPlazo, DDC_desaparecer( npc ) ) );
}

void DDC_pulso();
void DDC_pulso() {
    object npc = OBJECT_SELF;
    if( GetLocalInt( npc, "DDCfase" ) == 2 )
        return;
    object pc = GetLocalObject( npc, "DDCpj" );
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != GetArea( npc ) || QST_ahora() > GetLocalInt( npc, "DDChasta" ) ) {
        DDC_irse( npc, FALSE, 6.0 );
        return;
    }
    if( !GetLocalInt( npc, "DDCfase" ) ) {
        if( GetDistanceBetween( npc, pc ) > 3.5 )
            AssignCommand( npc, ActionMoveToObject( pc, FALSE, 2.5 ) );
        int n = GetLocalInt( npc, "DDCpulso" );
        SetLocalInt( npc, "DDCpulso", n + 1 );
        if( n % 6 == 1 ) {
            string t = QST_tratamiento( pc, GetLocalInt( npc, "DDCforma" ) );
            AssignCommand( npc, SpeakString( QST_alAzar( "Psst... " + t + ". No vas a creer lo que tengo aquí.|¡" + t + "! Un momento. Tengo algo que no se ve todos los días.|" +
                t + "... acércate, sin llamar la atención. Es una oportunidad única." ) ) );
        }
    }
    DelayCommand( 2.0, DDC_pulso() );
}

// TRUE si apareció (la llama la oferta de misiones, ya en zona CR 0 y con el sorteo ganado)
int DDC_ofrecer( object pc, int bForzado );
int DDC_ofrecer( object pc, int bForzado ) {
    if( !bForzado && ( Random( 100 ) >= DDC_PROB || GetGold( pc ) <= DDC_PRECIO || !ASE_esCiudad( GetArea( pc ) ) || !DDC_libre( pc ) ) )
        return FALSE;
    if( GetIsObjectValid( GetLocalObject( pc, "DDCnpc" ) ) )
        return FALSE;
    object npc = CreateObject( OBJECT_TYPE_CREATURE, "vendedor", QST_ubicCerca( GetLocation( pc ), 9.0, IntToFloat( Random( 360 ) ) ), FALSE, "QSTddc" );
    if( !GetIsObjectValid( npc ) )
        return FALSE;
    AMB_sinIA( npc, "qst_onconv" );
    SetName( npc, "Comerciante de aspecto dudoso" );
    SetPlotFlag( npc, TRUE );
    int nSub = bForzado ? GetLocalInt( pc, "QSTdbgSub" ) : 0;
    SetLocalInt( npc, "DDCnpc", TRUE );
    SetLocalInt( npc, "DDCcierto", nSub == 1 || ( nSub != 2 && Random( 2 ) ) );
    SetLocalObject( npc, "DDCpj", pc );
    SetLocalInt( npc, "DDCforma", QST_formaDeLlamar( pc, npc ) );
    SetLocalInt( npc, "DDChasta", QST_ahora() + DDC_ESPERA );
    SetLocalObject( pc, "DDCnpc", npc );
    SetLocalInt( pc, "QSTenfriar", QST_ahora() + QST_ENFRIAMIENTO );
    AssignCommand( npc, DelayCommand( 1.0, DDC_pulso() ) );
    QST_dbg( pc, "comerciante dudoso: SALE" );
    return TRUE;
}

/////////////////////////////// pergaminos del mago ////////////////////////////////

int DDC_nivelMago( object pc );
int DDC_nivelMago( object pc ) {
    if( GetLevelByClass( CLASS_TYPE_WIZARD, pc ) <= 0 )
        return 0;
    int nMax = RDO_pergaminoNivelMaximo( pc, CLASS_TYPE_WIZARD );
    int i;
    for( i = 9; i > nMax; i-- ) // clases de prestigio que suman nivel de lanzador
        if( GetKnownSpellCount( pc, CLASS_TYPE_WIZARD, i ) > 0 )
            return i;
    return nMax;
}

// hasta nCuantos conjuros distintos de ese nivel que no conoce, como " 12 34 ". "" si no llega a nCuantos.
string DDC_elegirConjuros( object pc, int nNivel, int nCuantos );
string DDC_elegirConjuros( object pc, int nNivel, int nCuantos ) {
    if( nNivel < 1 )
        return "";
    string sLista = RDO_pergaminosDeNivel( nNivel ), sLibres = " "; // lista 0 (mago): la clave es el nivel
    int nIni = 1, nLibres = 0;
    while( nIni < GetStringLength( sLista ) ) {
        int nFin = FindSubString( sLista, " ", nIni );
        if( nFin < 0 )
            break;
        string s = GetSubString( sLista, nIni, nFin - nIni );
        if( !GetIsInKnownSpellList( pc, CLASS_TYPE_WIZARD, StringToInt( s ) ) ) {
            sLibres += s + " ";
            nLibres++;
        }
        nIni = nFin + 1;
    }
    if( nLibres < nCuantos )
        return "";
    string sElegidos = " ";
    while( nCuantos > 0 ) {
        int k = Random( nLibres ), i = 1;
        while( k-- > 0 )
            i = FindSubString( sLibres, " ", i ) + 1;
        string s = GetSubString( sLibres, i, FindSubString( sLibres, " ", i ) - i );
        if( FindSubString( sElegidos, " " + s + " " ) == -1 ) {
            sElegidos += s + " ";
            nCuantos--;
        }
    }
    return sElegidos;
}

/////////////////////////////// la venta ///////////////////////////////////////////

void DDC_hablar( object pc, object npc );
void DDC_hablar( object pc, object npc ) {
    if( GetLocalInt( npc, "DDCfase" ) == 2 )
        return;
    if( GetLocalObject( npc, "DDCpj" ) != pc ) {
        AssignCommand( npc, SpeakString( "Lo siento, esta oferta no es para cualquiera." ) );
        return;
    }
    if( !GetLocalInt( npc, "DDCfase" ) ) { // primera vez que se le habla: recién ahora corre el enfriamiento
        SetLocalInt( npc, "DDCfase", 1 );
        SetLocalInt( npc, "DDChasta", QST_ahora() + 180 );
        DDC_libre( pc );
        sqlquery u = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_ddc(clave, hasta) VALUES(@k, @h);" );
        SqlBindString( u, "@k", QST_clave( pc ) );
        SqlBindInt( u, "@h", QST_ahora() + DDC_ENFRIA );
        SqlStep( u );
        if( !GetLocalInt( npc, "DDCcierto" ) && d20() + GetSkillRank( SKILL_SENSE_MOTIVE, pc ) >= 15 + QST_nivelPj( pc ) / 2 )
            SetLocalInt( npc, "DDCraro", TRUE );
        int nMax = DDC_nivelMago( pc );
        if( nMax > 0 ) {
            SetLocalInt( npc, "DDCnivel", nMax );
            SetLocalString( npc, "DDCp1", DDC_elegirConjuros( pc, nMax, 1 ) );
            SetLocalString( npc, "DDCp2", DDC_elegirConjuros( pc, nMax - 2, 2 ) );
            SetLocalString( npc, "DDCp3", DDC_elegirConjuros( pc, nMax - 3, 3 ) );
        }
    }
    if( GetLocalInt( npc, "DDCraro" ) )
        SendMessageToPC( pc, "(Averiguar intenciones) Algo en su forma de hablar te huele raro." );
    string t = QST_tratamiento( pc, GetLocalInt( npc, "DDCforma" ) );
    string sTexto = t + ", no podrás creer lo que tengo aquí. Una caja con los contenidos más importantes, lo que cualquier aventurero desearía. " +
        "Un artefacto único: el paquete de utilidad asombroso de aventureros. Y para ti, solo " + IntToString( DDC_PRECIO ) + " monedas de oro.";
    json jBotones = JsonArray();
    int nMax = GetLocalInt( npc, "DDCnivel" );
    int i;
    for( i = 1; i <= 3; i++ ) {
        if( GetLocalString( npc, "DDCp" + IntToString( i ) ) == "" )
            continue;
        int nNivel = i == 1 ? nMax : ( i == 2 ? nMax - 2 : nMax - 3 );
        jBotones = JsonArrayInsert( jBotones, QST_boton( "qst_ddc_" + IntToString( i ), "Pagar " + IntToString( DDC_PRECIO ) + ": con " +
            ( i == 1 ? "un papiro de nivel " : ( i == 2 ? "un par de papiros de nivel " : "tres papiros de nivel " ) ) + IntToString( nNivel ), 550.0 ) );
    }
    if( JsonGetLength( jBotones ) > 0 )
        sTexto += "\n\nY como veo que entiendes de las artes arcanas... tengo unos papiros de conjuros únicos. Elige cuáles van dentro.";
    else
        jBotones = JsonArrayInsert( jBotones, QST_boton( "qst_ddc_0", "Trato hecho: pagar " + IntToString( DDC_PRECIO ) + " de oro.", 550.0 ) );
    jBotones = JsonArrayInsert( jBotones, QST_boton( "qst_ddc_no", "No, no me fío de ti.", 550.0 ) );
    QST_cerrarVentanas( pc );
    int nTok = NuiFindWindow( pc, "qst_ddc" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    json jCol = JsonArrayInsert( JsonArray(), NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 410.0, 220.0 ) ) ) );
    for( i = 0; i < JsonGetLength( jBotones ); i++ )
        jCol = JsonArrayInsert( jCol, JsonArrayGet( jBotones, i ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 580.0, 290.0 + 42.0 * IntToFloat( JsonGetLength( jBotones ) ) ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_ddc" );
    SetLocalObject( pc, "QSTnpcVentana", npc );
    RDO_gestoHablar( npc, pc, "qst_ddc" );
}

void DDC_onNui( object pc, object npc, string sElem );
void DDC_onNui( object pc, object npc, string sElem ) {
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "DDCfase" ) != 1 || GetLocalObject( npc, "DDCpj" ) != pc || GetArea( pc ) != GetArea( npc ) )
        return;
    if( sElem == "qst_ddc_no" ) {
        AssignCommand( npc, SpeakString( QST_alAzar( "Tú te lo pierdes. Otro sabrá apreciarlo.|¿Desconfiar de mí? Qué ofensa...|Como quieras. Luego no vengas llorando." ) ) );
        DDC_irse( npc, FALSE, 8.0 );
        return;
    }
    if( GetGold( pc ) < DDC_PRECIO ) {
        SendMessageToPC( pc, "No llevas " + IntToString( DDC_PRECIO ) + " de oro." );
        return;
    }
    object oPaq = CreateItemOnObject( "paq_aventurero", pc );
    if( !GetIsObjectValid( oPaq ) )
        return;
    TakeGoldFromCreature( DDC_PRECIO, pc, TRUE );
    SetLocalInt( oPaq, "DDCcierto", GetLocalInt( npc, "DDCcierto" ) );
    SetLocalString( oPaq, "DDCperg", GetLocalString( npc, "DDCp" + GetStringRight( sElem, 1 ) ) );
    SetLocalObject( oPaq, "DDCnpc", npc );
    AssignCommand( npc, SpeakString( "Un placer. Disfrútalo... yo tengo un poco de prisa." ) );
    DDC_irse( npc, FALSE, 40.0 );
}

/////////////////////////////// abrir el paquete ////////////////////////////////////

void DDC_texto( object pc, string s );
void DDC_texto( object pc, string s ) {
    if( !GetIsObjectValid( pc ) )
        return;
    FloatingTextStringOnCreature( s, pc, FALSE );
}

// crea nCant pociones iguales de un conjuro
void DDC_pocion( object pc, int nConjuro, string sNombre, int nCant );
void DDC_pocion( object pc, int nConjuro, string sNombre, int nCant ) {
    object it = CreateItemOnObject( "nw_it_mpotion001", pc, 1, "DDCpocion" );
    if( !GetIsObjectValid( it ) )
        return;
    itemproperty ip = GetFirstItemProperty( it );
    while( GetIsItemPropertyValid( ip ) ) {
        RemoveItemProperty( it, ip );
        ip = GetNextItemProperty( it );
    }
    AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyCastSpell( nConjuro, IP_CONST_CASTSPELL_NUMUSES_SINGLE_USE ), it );
    SetName( it, sNombre );
    SetIdentified( it, TRUE );
    while( --nCant > 0 )
        CopyItem( it, pc, TRUE );
}

void DDC_varios( object pc, string sResref, int nCant );
void DDC_varios( object pc, string sResref, int nCant ) {
    while( nCant-- > 0 ) {
        object it = CreateItemOnObject( sResref, pc );
        SetIdentified( it, TRUE );
    }
}

void DDC_contenido( object pc, string sPerg );
void DDC_contenido( object pc, string sPerg ) {
    int nNivel = QST_nivelPj( pc );
    int nCuras = d10();
    int nCriticas = ( nCuras + 1 ) / 2;
    DDC_varios( pc, "nw_it_mpotion003", nCriticas ); // curar heridas críticas
    DDC_varios( pc, "nw_it_mpotion020", nCuras - nCriticas ); // curar heridas moderadas
    // de refuerzo, según la característica principal
    int nMejor = ABILITY_STRENGTH, i;
    for( i = ABILITY_DEXTERITY; i <= ABILITY_CHARISMA; i++ )
        if( GetAbilityScore( pc, i, TRUE ) > GetAbilityScore( pc, nMejor, TRUE ) )
            nMejor = i;
    int nConjuro = IP_CONST_CASTSPELL_BULLS_STRENGTH_3;
    string sNombre = "Poción de fuerza de toro";
    switch( nMejor ) {
        case ABILITY_DEXTERITY:    nConjuro = IP_CONST_CASTSPELL_CATS_GRACE_3;    sNombre = "Poción de gracia felina"; break;
        case ABILITY_CONSTITUTION: nConjuro = IP_CONST_CASTSPELL_ENDURANCE_3;     sNombre = "Poción de resistencia de oso"; break;
        case ABILITY_INTELLIGENCE: nConjuro = IP_CONST_CASTSPELL_FOXS_CUNNING_3;  sNombre = "Poción de astucia de zorro"; break;
        case ABILITY_WISDOM:       nConjuro = IP_CONST_CASTSPELL_OWLS_WISDOM_3;   sNombre = "Poción de sabiduría de búho"; break;
        case ABILITY_CHARISMA:     nConjuro = IP_CONST_CASTSPELL_EAGLE_SPLEDOR_3; sNombre = "Poción de esplendor de águila"; break;
    }
    DDC_pocion( pc, nConjuro, sNombre, d6() );
    int nGrado = nNivel < 5 ? 1 : nNivel < 9 ? 2 : nNivel < 13 ? 3 : 4;
    if( GetSkillRank( SKILL_SET_TRAP, pc, TRUE ) > 0 ) {
        int nTrampa = nGrado + ( Random( 2 ) ? 8 : 0 );
        DDC_varios( pc, "nw_it_trap0" + ( nTrampa < 10 ? "0" : "" ) + IntToString( nTrampa ), d6() );
    }
    if( GetSkillRank( SKILL_OPEN_LOCK, pc, TRUE ) > 0 )
        DDC_varios( pc, "nw_it_picks00" + IntToString( nGrado ), d6() );
    int nIni = 1;
    while( nIni < GetStringLength( sPerg ) ) {
        int nFin = FindSubString( sPerg, " ", nIni );
        if( nFin < 0 )
            break;
        DDC_varios( pc, "prc_scr_" + GetSubString( sPerg, nIni, nFin - nIni ), 1 );
        nIni = nFin + 1;
    }
}

void DDC_terminar( object pc, object oPaq );
void DDC_terminar( object pc, object oPaq ) {
    if( !GetIsObjectValid( pc ) || !GetIsObjectValid( oPaq ) || GetItemPossessor( oPaq ) != pc )
        return;
    int bCierto = GetLocalInt( oPaq, "DDCcierto" );
    string sPerg = GetLocalString( oPaq, "DDCperg" );
    SetPlotFlag( oPaq, FALSE );
    DestroyObject( oPaq );
    string sTexto;
    if( bCierto ) {
        DDC_contenido( pc, sPerg );
        return; // si salió bien no hay texto: las cosas aparecen y listo
    } else {
        object a = CreateItemOnObject( "leno2", pc, 1, "DDCpalos" );
        SetName( a, "Palos para fogata" );
        object b = CreateItemOnObject( "leno2", pc, 1, "DDCracion" );
        SetName( b, "Ración de comida reseca" );
        CreateItemOnObject( "nw_it_torch001", pc );
        sTexto = QST_alAzar(
            "Terminas de abrirlo y te das cuenta de que no es más que un par de porquerías: palos para fogata, raciones de comida... nada que no pudieras conseguir por 20 monedas de oro." +
            "|Tras la última capa aparece tu artefacto único: dos palos, una antorcha y una ración más vieja que tu abuelo. Por lo menos la cuerda era buena." +
            "|Dentro hay unos palos y una nota: \"Instrucciones para hacer fuego: frote con entusiasmo\". La nota es, con diferencia, lo más valioso." +
            "|El tintineo eran... dos piedritas. Las habrá puesto para darle emoción. También hay palos, y algo que alguna vez fue comida." +
            "|Cinco mil monedas de oro en leña. La leña más cara de la historia del reino. Los bardos cantarán sobre esto, y no con cariño." +
            "|Encuentras un kit completo de acampada, si por acampada entendemos sentarse en la oscuridad a masticar una ración dura como un yelmo." +
            "|Lo único que huele peor que la ración es un trapo anudado con una sorpresa marrón y una nota: 'Gracias por su generosidad'. Por el olor, el artefacto único lo hizo él mismo." );
    }
    json jBoton = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), NuiSpacer() ), QST_boton( "qst_mer_ok", "Entendido.", 140.0 ) ) );
    json jCol = JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_texto( sTexto, 440.0, 150.0 ) ), jBoton );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( "Paquete de utilidad asombroso" ), NuiRect( -1.0, -1.0, 470.0, 260.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_ddcfin" );
}

// (la llama qst_ddc_usar al usar el paquete)
void DDC_usar( object pc, object oPaq );
void DDC_usar( object pc, object oPaq ) {
    if( !GetIsObjectValid( oPaq ) || QST_ahora() < GetLocalInt( oPaq, "DDCabriendo" ) )
        return;
    SetLocalInt( oPaq, "DDCabriendo", QST_ahora() + 35 );
    object npc = GetLocalObject( oPaq, "DDCnpc" );
    if( GetIsObjectValid( npc ) )
        DDC_irse( npc, TRUE, 10.0 );
    DDC_texto( pc, "El nudo está bastante duro..." );
    object oMod = GetModule();
    AssignCommand( oMod, DelayCommand( 5.0, DDC_texto( pc, "Comienzas a aflojarlo, con paciencia..." ) ) );
    AssignCommand( oMod, DelayCommand( 10.0, DDC_texto( pc, "Lo abres... pero hay una segunda capa." ) ) );
    AssignCommand( oMod, DelayCommand( 15.0, DDC_texto( pc, "Esta está cosida a conciencia. Vas cortando las puntadas..." ) ) );
    AssignCommand( oMod, DelayCommand( 20.0, DDC_texto( pc, "Debajo, otra envoltura encerada. ¿Cuántas le puso?" ) ) );
    AssignCommand( oMod, DelayCommand( 25.0, DDC_texto( pc, "Ya casi... algo tintinea dentro." ) ) );
    AssignCommand( oMod, DelayCommand( 30.0, DDC_terminar( pc, oPaq ) ) );
}
