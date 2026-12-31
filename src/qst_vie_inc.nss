// qst_vie_inc - El mercenario conocido (12/2026). Incluido al final de qst_inc, después de qst_ase_inc.
//
// Subtipo del mercenario herido (mismo disparo que ASE_onEnter: 2 %, mismas áreas, debug tipo 8). Quien ya salvó a uno, en
// lugar de otro rescate lo puede volver a encontrar, a 4 mapas o más de una ciudad. El área queda sin spawn y él, solo, pide
// ayuda: perdió a su grupo y lo que busca está en un mapa vecino. Si el PJ acepta, es una misión de jefe (CR = nivel del
// PJ + 2) con la paga de siempre, y el mercenario lo acompaña como dominado (no cuenta para la XP). Una de cada cuatro veces
// aparece muerto, con un bandido que se burla y desaparece. Enfriamiento propio de un día desde que se lo ve.
// Además puede aparecer en los grupos de mercenarios (qst_mer_inc), sin enfriamiento. Mientras viva no vuelve a salir el
// rescate; si muere se borra y el rescate se habilita otra vez.
// Debug: qst_debug_forzar tipo 8 (sub 2: aparece muerto): sale sin azar, enfriamiento ni distancia.

const int VIE_PROB_MUERTO = 25;
const int VIE_ENFRIA      = 86400;  // un día real
const int VIE_DIST_CIUDAD = 4;      // mapas
const int VIE_VACIO       = 180;    // segundos sin PJ antes de retirar la escena
const int VIE_FASE_NOMBRE  = 1;     // recién llegado a la ciudad: pregunta el nombre
const int VIE_FASE_PEDIDO  = 2;     // esperando en el mapa a que lo ayuden
const int VIE_FASE_MISION  = 3;

void VIE_tabla();
void VIE_tabla() {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_amigo(clave TEXT PRIMARY KEY, merc TEXT NOT NULL, "
        + "trato TEXT NOT NULL DEFAULT '', disfraz INTEGER NOT NULL DEFAULT 0, veces INTEGER NOT NULL DEFAULT 0, hasta INTEGER NOT NULL DEFAULT 0);" ) );
}

int VIE_tieneAmigo( object pc );
int VIE_tieneAmigo( object pc ) {
    VIE_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT 1 FROM qst_amigo WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    return SqlStep( q );
}

// alguien del grupo tiene un mercenario salvado que sigue vivo
int VIE_grupoTieneAmigo( object pc );
int VIE_grupoTieneAmigo( object pc ) {
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( VIE_tieneAmigo( m ) )
            return TRUE;
        m = GetNextFactionMember( pc, TRUE );
    }
    return FALSE;
}

void VIE_olvidar( object pc );
void VIE_olvidar( object pc ) {
    VIE_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "DELETE FROM qst_amigo WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    SqlStep( q );
}

// guarda su aspecto y su nombre tal como está
void VIE_guardar( object pc, object h );
void VIE_guardar( object pc, object h ) {
    VIE_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_amigo(clave, merc, trato, disfraz, veces) VALUES(@k, @m, '', @d, 0);" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    SqlBindJson( q, "@m", ObjectToJson( h ) );
    SqlBindInt( q, "@d", GetLocalString( pc, "RDOdisfTok" ) != "" );
    SqlStep( q );
}

string VIE_salvador( object pc );
string VIE_salvador( object pc ) {
    return GetGender( pc ) == GENDER_FEMALE ? "mi salvadora" : "mi salvador";
}

// cómo lo llama él: el nombre que le dio, o "mi salvador"; disfrazado cuando antes no lo estaba, duda
string VIE_trato( object pc );
string VIE_trato( object pc ) {
    VIE_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT trato, disfraz FROM qst_amigo WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    string sSalvador = GetGender( pc ) == GENDER_FEMALE ? "Mi salvadora" : "Mi salvador";
    if( !SqlStep( q ) || SqlGetString( q, 0 ) == "" )
        return sSalvador;
    if( GetLocalString( pc, "RDOdisfTok" ) != "" && !SqlGetInt( q, 1 ) )
        return "No recuerdo bien tu nombre, pero sé que eres tú";
    return SqlGetString( q, 0 );
}

void VIE_despedir( object h );
void VIE_despedir( object h ) {
    if( !GetIsObjectValid( h ) || GetLocalInt( h, "VIEfuera" ) )
        return;
    SetLocalInt( h, "VIEfuera", TRUE );
    object amo = GetMaster( h );
    effect e = GetFirstEffect( h );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "VIEdominio" )
            RemoveEffect( h, e );
        e = GetNextEffect( h );
    }
    if( GetIsObjectValid( amo ) && GetAssociateType( h ) == ASSOCIATE_TYPE_HENCHMAN )
        RemoveHenchman( amo, h );
    SetPlotFlag( h, TRUE );
    AssignCommand( h, ClearAllActions( TRUE ) );
    object pc = GetIsObjectValid( GetLocalObject( h, "QSTdueno" ) ) ? GetLocalObject( h, "QSTdueno" ) : GetLocalObject( h, "VIEpj" );
    if( GetIsObjectValid( pc ) )
        AssignCommand( h, SpeakString( QST_alAzar( "Cuídate, " + VIE_salvador( pc ) + ".|Hasta la próxima, " + VIE_salvador( pc ) + ". Que los dioses te guarden.|Si alguna vez me necesitas, ya sabes a quién buscar." ) ) );
    AssignCommand( h, ActionMoveAwayFromLocation( GetLocation( h ), FALSE, 30.0 ) );
    AssignCommand( GetModule(), DelayCommand( 8.0, ASE_borrar( h ) ) );
}

/////////////////////////////// al salvarlo: el nombre ///////////////////////////

// (la llama ASE_llegar) antes de irse pregunta cómo te llamas; se abre al hablarle
void VIE_preguntarNombre( object h );
void VIE_preguntarNombre( object h ) {
    SetLocalInt( h, "VIEnpc", TRUE );
    SetLocalInt( h, "VIEfase", VIE_FASE_NOMBRE );
    DeleteLocalInt( h, "ASEnpc" );
    AMB_sinIA( h, "qst_onconv" );
    AssignCommand( h, SpeakString( "Lo logramos... No olvidaré lo que has hecho. Antes de que me vaya, ¿cómo te llamas? (háblame)" ) );
    AssignCommand( GetModule(), DelayCommand( 90.0, VIE_despedir( h ) ) );
}

void VIE_abrirNombre( object pc, object h );
void VIE_abrirNombre( object pc, object h ) {
    if( !VIE_tieneAmigo( pc ) )
        return;
    QST_cerrarVentanas( pc );
    json jFila = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( h ) ), QST_texto( "Quiero saber a quién le debo la vida. ¿Cómo te llamas?", 410.0, 200.0 ) ) );
    json jCol = JsonArrayInsert( JsonArray(), jFila );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_vie_mio", "Me llamo " + GetName( pc ) + ".", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_vie_nada", "Prefiero no decirlo.", 550.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( h ) ), NuiRect( -1.0, -1.0, 580.0, 360.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_vie" );
    SetLocalObject( pc, "QSTnpcVentana", h );
    RDO_gestoHablar( h, pc, "qst_vie" );
}

/////////////////////////////// el reencuentro ///////////////////////////////////

// un mapa vecino libre y vacío para el jefe
object VIE_vecina( object area );
object VIE_vecina( object area ) {
    object oMod = GetModule();
    sqlquery q = SqlPrepareQueryObject( oMod, "SELECT b FROM qst_vec WHERE a = @a ORDER BY random();" );
    SqlBindString( q, "@a", GetResRef( area ) );
    while( SqlStep( q ) ) {
        object b = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( b ) && b != area && !ASE_esCiudad( b ) && !GetLocalInt( b, "seguro" ) && !GetLocalInt( b, "QSTsolo" )
            && GetLocalInt( b, RS_estado_VN ) == RS_Estado_PASIVO && QST_areaLibre( b, TRUE ) )
            return b;
    }
    return OBJECT_INVALID;
}

string VIE_hacia( object area, object vecina );
string VIE_hacia( object area, object vecina ) {
    string r = QST_rumboDe( GetResRef( area ), GetResRef( vecina ) );
    string sDir = r == "norte" || r == "sur" || r == "este" || r == "oeste" ? "hacia el " + r
                : r == "sube" ? "más arriba" : r == "baja" ? "más abajo" : "en la zona de al lado";
    return sDir + ", en " + GetName( vecina );
}

// la escena solo cuenta cuando un PJ la ve: ahí corre su enfriamiento (propio, no el del rescate)
void VIE_enfriar( object area );
void VIE_enfriar( object area ) {
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && !GetIsDM( m ) ) {
            sqlquery q = SqlPrepareQueryCampaign( QST_DB, "UPDATE qst_amigo SET hasta = @h WHERE clave = @k;" );
            SqlBindString( q, "@k", QST_clave( m ) );
            SqlBindInt( q, "@h", QST_ahora() + VIE_ENFRIA );
            SqlStep( q );
        }
        m = GetNextPC();
    }
}

void VIE_cerrar( object area );
void VIE_cerrar( object area ) {
    DeleteLocalString( area, "VIEid" );
    DeleteLocalObject( area, "VIEmerc" );
    DeleteLocalObject( area, "VIEpj" );
    DeleteLocalObject( area, "VIEbandido" );
    QST_deshacerZona( area, TRUE ); // si queda alguien, se reintenta hasta que se vacíe
}

void VIE_humo( object o );
void VIE_humo( object o ) {
    if( !GetIsObjectValid( o ) )
        return;
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( o ) );
    ASE_borrar( o );
}

void VIE_pulsoEscena( string sId );
void VIE_pulsoEscena( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "VIEid" ) != sId )
        return;
    object h = GetLocalObject( area, "VIEmerc" );
    object bandido = GetLocalObject( area, "VIEbandido" );
    object pc = GetLocalObject( area, "VIEpj" );
    if( !Area_isAPjInside( area ) ) {
        SetLocalInt( area, "VIEvacio", GetLocalInt( area, "VIEvacio" ) + 2 );
        if( GetLocalInt( area, "VIEvacio" ) >= VIE_VACIO ) {
            ASE_borrar( h );
            ASE_borrar( bandido );
            VIE_cerrar( area );
            return;
        }
    } else
        DeleteLocalInt( area, "VIEvacio" );
    if( !GetIsObjectValid( h ) || !GetIsObjectValid( pc ) ) {
        ASE_borrar( h );
        ASE_borrar( bandido );
        VIE_cerrar( area );
        return;
    }
    if( !GetLocalInt( h, "VIEvisto" ) && GetArea( pc ) == area && !GetIsDead( pc )
        && ( GetDistanceBetween( pc, h ) < 15.0 || GetObjectSeen( pc, h ) ) ) {
        SetLocalInt( h, "VIEvisto", TRUE );
        VIE_enfriar( area );
        if( GetIsObjectValid( bandido ) ) { // está muerto
            AssignCommand( bandido, SetFacingPoint( GetPosition( pc ) ) );
            AssignCommand( bandido, SpeakString( "¿No pensaste que iba a estar seguro por siempre?" ) );
            DelayCommand( 4.0, VIE_humo( bandido ) );
            object m = GetFirstPC();
            while( GetIsObjectValid( m ) ) {
                if( GetArea( m ) == area && !GetIsDM( m ) && VIE_tieneAmigo( m ) && ( m == pc || GetFactionEqual( m, pc ) ) ) {
                    VIE_olvidar( m );
                    SendMessageToPC( m, "Han matado a " + GetName( h ) + ", a quien salvaste." );
                }
                m = GetNextPC();
            }
            AssignCommand( GetModule(), DelayCommand( 120.0, ASE_borrar( h ) ) );
            VIE_cerrar( area );
            return;
        }
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT veces FROM qst_amigo WHERE clave = @k;" );
        SqlBindString( q, "@k", QST_clave( pc ) );
        int nVeces = SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
        sqlquery u = SqlPrepareQueryCampaign( QST_DB, "UPDATE qst_amigo SET veces = veces + 1 WHERE clave = @k;" );
        SqlBindString( u, "@k", QST_clave( pc ) );
        SqlStep( u );
        SetLocalInt( h, "VIEveces", nVeces );
        AssignCommand( h, SetFacingPoint( GetPosition( pc ) ) );
        AssignCommand( h, SpeakString( "¡" + VIE_trato( pc ) + "! " + ( nVeces
            ? QST_alAzar( "¡A que no adivinas! Otra vez me ha pasado lo mismo (háblame).|No te vas a creer esto... Me ha vuelto a pasar (háblame).|Empiezo a pensar que los dioses me pierden a propósito para que me encuentres, " + VIE_salvador( pc ) + " (háblame)." )
            : QST_alAzar( "¡Qué suerte encontrarte! Necesito ayuda otra vez (háblame).|¡" + ( GetGender( pc ) == GENDER_FEMALE ? "Mi salvadora" : "Mi salvador" ) + " en persona! Los dioses me sonríen (háblame).|Sabía que volveríamos a vernos. Y llegas justo a tiempo (háblame)." ) ) ) );
    }
    DelayCommand( 2.0, VIE_pulsoEscena( sId ) );
}

// (la llama ASE_onEnter, que ya filtró azar, área y otros grupos) el área queda ocupada y sin spawn
void VIE_reencuentro( object area, object pc, int bForzado );
void VIE_reencuentro( object area, object pc, int bForzado ) {
    if( GetLocalString( pc, "QSTid" ) != "" || GetIsObjectValid( GetLocalObject( pc, "QSTnpcPend" ) ) || !QST_slotLibre() )
        return;
    if( !bForzado ) {
        sqlquery f = SqlPrepareQueryCampaign( QST_DB, "SELECT hasta FROM qst_amigo WHERE clave = @k;" );
        SqlBindString( f, "@k", QST_clave( pc ) );
        if( !SqlStep( f ) || QST_ahora() < SqlGetInt( f, 0 ) )
            return;
        object ciudad = ASE_ciudadCercana( area );
        if( !GetIsObjectValid( ciudad ) || GetLocalInt( GetModule(), "ASEdist" ) < VIE_DIST_CIUDAD )
            return;
    }
    object vecina = VIE_vecina( area );
    if( !GetIsObjectValid( vecina ) || !ASE_buscarLugar( area, pc ) )
        return;
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT merc FROM qst_amigo WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    if( !SqlStep( q ) )
        return;
    location l = GetLocalLocation( area, "ASElugar" );
    object h = JsonToObject( SqlGetJson( q, 0 ), l );
    if( !GetIsObjectValid( h ) )
        return;
    AMB_sinIA( h, "qst_onconv" );
    ChangeToStandardFaction( h, STANDARD_FACTION_MERCHANT );
    ASE_sinBotin( h );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( GetMaxHitPoints( h ) ), h );
    SetLocalInt( h, "VIEnpc", TRUE );
    SetLocalInt( h, "VIEfase", VIE_FASE_PEDIDO );
    SetLocalInt( h, "INFcivil", TRUE ); // matarlo da infamia
    SetLocalObject( h, "VIEpj", pc );

    // área ocupada y sin spawn; la devuelve QST_deshacerZona
    string sId = "VIE" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );
    SetLocalString( area, "VIEid", sId );
    SetLocalObject( area, "VIEmerc", h );
    SetLocalObject( area, "VIEpj", pc );
    DeleteLocalInt( area, "VIEvacio" );

    if( bForzado ? GetLocalInt( pc, "QSTdbgSub" ) == 2 : Random( 100 ) < VIE_PROB_MUERTO ) {
        object b = ASE_crearMercenario( ASE_alrededor( l, 2.5, IntToFloat( Random( 360 ) ) ), QST_crEfectivo( area ) );
        SetName( b, "Bandido" );
        SetPlotFlag( b, TRUE );
        SetLocalObject( area, "VIEbandido", b );
        AssignCommand( h, SetIsDestroyable( FALSE, FALSE, FALSE ) );
        AssignCommand( area, DelayCommand( 0.3, ASE_matarCompanero( h ) ) );
    } else
        SetPlotFlag( h, TRUE );
    AssignCommand( area, DelayCommand( 2.0, VIE_pulsoEscena( sId ) ) );
    QST_dbg( pc, "mercenario conocido: SALE" );
}

/////////////////////////////// en un grupo de mercenarios ///////////////////////

// (la llama MER_crear) si alguien del grupo que llega salvó a uno, ocupa el lugar del mercenario c
object VIE_unirseAlGrupo( object pc, object c );
object VIE_unirseAlGrupo( object pc, object c ) {
    object amo = VIE_tieneAmigo( pc ) ? pc : OBJECT_INVALID;
    object m = GetFirstFactionMember( pc, TRUE );
    while( !GetIsObjectValid( amo ) && GetIsObjectValid( m ) ) {
        if( GetArea( m ) == GetArea( pc ) && VIE_tieneAmigo( m ) )
            amo = m;
        m = GetNextFactionMember( pc, TRUE );
    }
    if( !GetIsObjectValid( amo ) )
        return c;
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT merc FROM qst_amigo WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( amo ) );
    if( !SqlStep( q ) )
        return c;
    object h = JsonToObject( SqlGetJson( q, 0 ), GetLocation( c ) );
    if( !GetIsObjectValid( h ) )
        return c;
    int nEvento; // la IA de combate del grupo (él se guardó sin ninguna)
    for( nEvento = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEvento <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEvento++ )
        SetEventScript( h, nEvento, GetEventScript( c, nEvento ) );
    ExecuteScript( GetEventScript( h, EVENT_SCRIPT_CREATURE_ON_SPAWN_IN ), h );
    SetTag( h, GetTag( c ) ); // así la limpieza del área lo saca con los demás
    SetPlotFlag( h, FALSE );
    ASE_sinBotin( h );
    SetLocalString( h, "MERamigoDe", QST_clave( amo ) );
    AssignCommand( h, DelayCommand( 4.0, SpeakString( QST_alAzar( "¡" + VIE_trato( amo ) + "! ¡Qué alegría volver a verte!|¡Muchachos, mirad! Es " + VIE_salvador( amo ) + ", de quien tanto os hablé.|¡" + VIE_trato( amo ) + "! La primera ronda la pago yo." ) ) ) );
    DestroyObject( c );
    return h;
}

/////////////////////////////// la misión ////////////////////////////////////////

void VIE_dominar( object h, object pc );
void VIE_dominar( object h, object pc ) {
    // la dominación de escena permite tener además otros dominados
    AssignCommand( pc, ApplyEffectToObject( DURATION_TYPE_PERMANENT, TagEffect( SupernaturalEffect( EffectCutsceneDominated() ), "VIEdominio" ), h ) );
}

// mientras dura la misión: sigue a quien la tomó y no se pierde
void VIE_pulsoMision( object h, string sId );
void VIE_pulsoMision( object h, string sId ) {
    if( !GetIsObjectValid( h ) || GetLocalString( h, "QSTid" ) != sId )
        return;
    object pc = GetLocalObject( h, "QSTdueno" );
    if( GetIsDead( h ) ) {
        if( GetIsObjectValid( pc ) )
            VIE_olvidar( pc );
        QST_fallarMision( h, GetName( h ) + " ha muerto. La misión ha fracasado." );
        return;
    }
    if( GetIsObjectValid( pc ) && GetIsObjectValid( GetArea( pc ) ) ) {
        if( GetArea( pc ) != GetArea( h ) )
            QST_escJuntoA( h, pc );
        if( GetLocalInt( pc, "QSTest" ) == 2 ) { // jefe muerto: deja de estar dominado, para que se le pueda hablar y pague
            if( !GetLocalInt( h, "VIEhecho" ) ) {
                SetLocalInt( h, "VIEhecho", TRUE );
                effect e = GetFirstEffect( h );
                while( GetIsEffectValid( e ) ) {
                    if( GetEffectTag( e ) == "VIEdominio" )
                        RemoveEffect( h, e );
                    e = GetNextEffect( h );
                }
                AMB_sinIA( h, "qst_onconv" );
                SetPlotFlag( h, TRUE );
                AssignCommand( h, DelayCommand( 2.0, SpeakString( QST_alAzar( "¡Lo conseguimos! Háblame y te pago lo prometido.|¡Cayó! Contigo al lado todo parece fácil. Háblame.|Otra que te debo, " + VIE_salvador( pc ) + ". Háblame y te doy tu parte." ) ) ) );
            }
            if( GetArea( pc ) == GetArea( h ) && GetDistanceBetween( h, pc ) > 4.0 )
                AssignCommand( h, ActionMoveToObject( pc, TRUE, 2.0 ) );
        } else if( GetMaster( h ) != pc )
            VIE_dominar( h, pc );
    }
    AssignCommand( GetModule(), DelayCommand( 6.0, VIE_pulsoMision( h, sId ) ) );
}

void VIE_aceptar( object pc, object h );
void VIE_aceptar( object pc, object h ) {
    object area = GetArea( h );
    if( GetLocalInt( h, "VIEfase" ) != VIE_FASE_PEDIDO || GetIsDead( h ) || GetArea( pc ) != area )
        return;
    if( GetLocalString( pc, "QSTid" ) != "" || GetIsObjectValid( GetLocalObject( pc, "QSTnpcPend" ) ) ) {
        SendMessageToPC( pc, "Ya tienes un encargo pendiente." );
        return;
    }
    object vecina = GetLocalObject( h, "VIEvecina" );
    if( !GetIsObjectValid( vecina ) || !QST_areaLibre( vecina, TRUE ) )
        vecina = VIE_vecina( area );
    if( !GetIsObjectValid( vecina ) ) {
        AssignCommand( h, SpeakString( "Se me ha escapado el rastro... Otra vez será." ) );
        return;
    }
    // como mercenario: su IA de acompañante, y al hablarle fuera de la misión, la de siempre
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "nw_ch_ac1" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_NOTICE, "nw_ch_ac2" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_END_COMBATROUND, "nw_ch_ac3" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "nw_ch_ac5" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "nw_ch_ac6" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "nw_ch_acb" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "nw_ch_ace" );

    SetLocalInt( vecina, "QSTcrForzado", QST_nivelPj( pc ) + 2 );
    QST_ofrecer( pc, h, vecina );
    DeleteLocalInt( vecina, "QSTcrForzado" );
    if( GetLocalString( h, "QSTid" ) == "" ) {
        SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
        AssignCommand( h, SpeakString( "Se me ha escapado el rastro... Otra vez será." ) );
        return;
    }
    SetLocalInt( h, "VIEfase", VIE_FASE_MISION );
    AssignCommand( h, SetIsDestroyable( FALSE, FALSE, FALSE ) );
    QST_aceptar( pc, h );
    ExecuteScript( "nw_ch_ac9", h ); // órdenes de acompañante
    VIE_dominar( h, pc );
    SetPlotFlag( h, FALSE );
    DeleteLocalString( area, "VIEid" ); // corta el pulso de la escena
    DeleteLocalObject( area, "VIEmerc" );
    DeleteLocalObject( area, "VIEpj" );
    QST_deshacerZona( area, FALSE );
    AssignCommand( GetModule(), DelayCommand( 6.0, VIE_pulsoMision( h, GetLocalString( h, "QSTid" ) ) ) );
}

void VIE_abrirPedido( object pc, object h );
void VIE_abrirPedido( object pc, object h ) {
    object vecina = GetLocalObject( h, "VIEvecina" );
    if( !GetIsObjectValid( vecina ) ) {
        vecina = VIE_vecina( GetArea( h ) );
        SetLocalObject( h, "VIEvecina", vecina );
    }
    if( !GetIsObjectValid( vecina ) )
        return;
    QST_cerrarVentanas( pc );
    string sTexto = "Tomé un encargo, pero se torció: iba con mi grupo y los perdí de vista. Sé que lo que busco está cerca de aquí, "
        + VIE_hacia( GetArea( h ), vecina ) + ".\n\n¿Me echas una mano?";
    json jFila = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( h ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArrayInsert( JsonArray(), jFila );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_vie_si", "Cuenta conmigo.", 550.0 ) );
    jCol = JsonArrayInsert( jCol, QST_boton( "qst_vie_no", "Ahora no puedo.", 550.0 ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( h ) ), NuiRect( -1.0, -1.0, 580.0, 360.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_vie" );
    SetLocalObject( pc, "QSTnpcVentana", h );
    RDO_gestoHablar( h, pc, "qst_vie" );
}

// clic sobre él fuera de la misión (QST_onConversacion)
void VIE_hablar( object pc, object h );
void VIE_hablar( object pc, object h ) {
    if( GetIsDead( h ) || GetLocalInt( h, "VIEfuera" ) )
        return;
    if( GetLocalInt( h, "VIEfase" ) == VIE_FASE_NOMBRE )
        VIE_abrirNombre( pc, h );
    else if( GetLocalObject( h, "VIEpj" ) == pc )
        VIE_abrirPedido( pc, h );
    else
        AssignCommand( h, SpeakString( "Disculpa, estoy esperando a alguien de confianza." ) );
}

// Botones de la ventana qst_vie (se lee el texto antes de cerrarla)
void VIE_onNui( object pc, object h, string sElem, int nTok );
void VIE_onNui( object pc, object h, string sElem, int nTok ) {
    NuiDestroy( pc, nTok );
    if( !GetIsObjectValid( h ) || GetArea( h ) != GetArea( pc ) || !GetLocalInt( h, "VIEnpc" ) )
        return;
    if( sElem == "qst_vie_si" )
        VIE_aceptar( pc, h );
    else if( sElem == "qst_vie_no" ) {
        AssignCommand( h, SpeakString( "Lo entiendo. Me las arreglaré." ) );
        object area = GetArea( h );
        VIE_despedir( h );
        VIE_cerrar( area );
    } else if( GetLocalInt( h, "VIEfase" ) == VIE_FASE_NOMBRE && VIE_tieneAmigo( pc ) ) {
        string sTrato = sElem == "qst_vie_mio" ? GetName( pc ) : "";
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "UPDATE qst_amigo SET trato = @t WHERE clave = @k;" );
        SqlBindString( q, "@t", sTrato );
        SqlBindString( q, "@k", QST_clave( pc ) );
        SqlStep( q );
        AssignCommand( h, SpeakString( sTrato == ""
            ? QST_alAzar( "Como quieras. Para mí serás " + VIE_salvador( pc ) + ".|Sin nombres, entonces. Te llamaré " + VIE_salvador( pc ) + ".|Guárdate el secreto. Yo sé lo que hiciste, " + VIE_salvador( pc ) + "." )
            : QST_alAzar( sTrato + "... No lo olvidaré.|" + sTrato + ". Brindaré por ese nombre.|Recordaré ese nombre mientras viva, " + sTrato + "." ) ) );
    }
}
