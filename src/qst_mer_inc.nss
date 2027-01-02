// qst_mer_inc - Grupos de mercenarios que recorren los mapas (12/2026). Incluido al final de qst_inc, despues de qst_amb_inc.
//
// Al entrar a un area con spawn que NO sea ruta ni camino, 1 %: a los 15 s (cuando ya esta el spawn inicial) aparecen junto a
// una criatura del spawn 4 mercenarios (blueprints party* de las posadas) y pelean con ella. Al menos uno es lanzador (letra b,
// clerigo/druida, o e, mago/hechicero). Nivel = CR efectivo del area (minimo 4, el de los blueprints mas bajos). El primero es
// el lider: saluda al ver un PJ si no hay enemigos cerca y, al hablarle (de a uno), cuenta que estuvo haciendo y si va o vuelve.
// Despues: los que vuelven salen hacia la ciudad mas cercana; los que van siguen cazando enemigos del spawn (hasta 8 min) y salen
// para el lado contrario. Mientras hablan con un PJ esperan. No dan XP, oro ni botin y los saca la limpieza normal del area (tag del spawn, sin exencion).
// Debug (qst_debug + qst_debug_forzar tipo 7): 100 %.
#include "rdo_junto_inc"
#include "rdo_ciudad_inc"

const int   MER_PROB    = 1;
const int   MER_CANT    = 4;
const float MER_PULSO   = 4.0;
const float MER_ESPERA  = 15.0;
const int   MER_CIUDAD_MAX = 12;    // distancia maxima (areas) para orientarse hacia una ciudad
const int   MER_CAZA_PULSOS = 120;  // 8 minutos como mucho buscando enemigos
const int   MER_OBJETIVO_PULSOS = 20; // si no puede matarlo en este tiempo (inalcanzable), busca otro

int MER_enemigosCerca( object lider );
int MER_enemigosCerca( object lider ) {
    if( GetIsInCombat( lider ) )
        return TRUE;
    object e = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, lider, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    return GetIsObjectValid( e ) && GetDistanceBetween( e, lider ) < 20.0;
}

// El enemigo del spawn mas cercano al lider.
object MER_buscarEnemigo( object lider );
object MER_buscarEnemigo( object lider ) {
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) && ( GetIsDM( pc ) || GetArea( pc ) != GetArea( lider ) ) )
        pc = GetNextPC();
    int i = 1;
    object o = GetNearestObject( OBJECT_TYPE_CREATURE, lider, i );
    while( GetIsObjectValid( o ) ) {
        if( GetTag( o ) == RS_CRIATURA_TAG && !GetIsDead( o ) && !GetLocalInt( o, "SPCsinPremio" ) && !GetLocalInt( o, "MERsalta" )
            && ( GetIsEnemy( o, lider ) || ( GetIsObjectValid( pc ) && GetIsEnemy( pc, o ) ) ) )
            return o;
        o = GetNearestObject( OBJECT_TYPE_CREATURE, lider, ++i );
    }
    return OBJECT_INVALID;
}

// Por donde se van: los que vuelven, hacia la ciudad mas cercana; los que van, para el lado contrario.
object MER_salida( object area, int bVuelve );
object MER_salida( object area, int bVuelve ) {
    if( GetLocalInt( GetModule(), "QSTgrafoListo" ) && PAT_buscarCiudad( area, MER_CIUDAD_MAX ) ) {
        object s = bVuelve ? PAT_salida( area ) : PAT_salidaOpuesta( area, MER_CIUDAD_MAX );
        if( GetIsObjectValid( s ) )
            return s;
    }
    // sin ciudad a la vista: cualquier transicion
    object oElegida = OBJECT_INVALID;
    int n = 0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( ( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ) && GetIsObjectValid( GetTransitionTarget( o ) ) && Random( ++n ) == 0 )
            oElegida = o;
        o = GetNextObjectInArea( area );
    }
    return oElegida;
}

void MER_saludar( object lider );
void MER_saludar( object lider ) {
    object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, lider );
    if( !GetIsObjectValid( pc ) || GetIsDM( pc ) || GetIsEnemy( pc, lider ) || GetDistanceBetween( pc, lider ) >= 15.0
        || !GetObjectSeen( pc, lider ) || GetLocalInt( lider, "MERsaludo_" + QST_clave( pc ) ) )
        return;
    SetLocalInt( lider, "MERsaludo_" + QST_clave( pc ), TRUE );
    SetLocalInt( lider, "MERpausa", QST_ahora() + 20 ); // espera a que se acerquen
    string s = "¡Salud, viajero! Acércate si quieres cambiar unas palabras.";
    if( GetGender( pc ) == GENDER_FEMALE )
        s = "¡Salud, viajera! Acércate si quieres cambiar unas palabras.";
    AssignCommand( lider, ClearAllActions() );
    AssignCommand( lider, SetFacingPoint( GetPosition( pc ) ) );
    AssignCommand( lider, PlayAnimation( ANIMATION_FIREFORGET_GREETING ) );
    AssignCommand( lider, SpeakString( s ) );
}

// Ciclo del grupo (OBJECT_SELF = el area): pelear, buscar enemigos y despues irse.
void MER_pulso();
void MER_pulso() {
    object area = OBJECT_SELF;
    object lider = OBJECT_INVALID;
    int bCombate = FALSE;
    int i;
    for( i = 0; i < MER_CANT; i++ ) {
        object c = GetLocalObject( area, "MERg" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        if( !GetIsObjectValid( lider ) )
            lider = c;
        if( GetIsInCombat( c ) )
            bCombate = TRUE;
        SetLocalObject( c, "MERlider", lider ); // si cae el lider, dirige el siguiente
    }
    if( !GetIsObjectValid( lider ) ) {
        DeleteLocalObject( area, "MERlider" );
        return;
    }
    SetLocalObject( area, "MERlider", lider );
    DelayCommand( MER_PULSO, MER_pulso() );
    if( bCombate || MER_enemigosCerca( lider ) && GetLocalInt( area, "MERsale" ) )
        return;
    if( !RDO_hablando( lider ) && !MER_enemigosCerca( lider ) )
        MER_saludar( lider );
    if( RDO_hablando( lider ) || GetLocalInt( lider, "MERpausa" ) > QST_ahora() )
        return;

    object oObjetivo = GetLocalObject( area, "MERobj" );
    int nPulsos = GetLocalInt( area, "MERpulsos" ) + 1;
    SetLocalInt( area, "MERpulsos", nPulsos );
    if( !GetLocalInt( area, "MERsale" ) ) {
        int nEnObjetivo = GetLocalInt( area, "MERenObj" ) + 1;
        SetLocalInt( area, "MERenObj", nEnObjetivo );
        if( GetIsObjectValid( oObjetivo ) && !GetIsDead( oObjetivo ) && nEnObjetivo > MER_OBJETIVO_PULSOS ) {
            SetLocalInt( oObjetivo, "MERsalta", TRUE );
            oObjetivo = OBJECT_INVALID;
        }
        if( !GetIsObjectValid( oObjetivo ) || GetIsDead( oObjetivo ) ) {
            // los que vuelven ya mataron y siguen a casa; los que van buscan mas
            oObjetivo = GetLocalInt( area, "MERvuelve" ) || nPulsos > MER_CAZA_PULSOS ? OBJECT_INVALID : MER_buscarEnemigo( lider );
            if( GetIsObjectValid( oObjetivo ) ) {
                SetLocalObject( area, "MERobj", oObjetivo );
                SetLocalInt( area, "MERenObj", 0 );
            }
            else {
                SetLocalInt( area, "MERsale", TRUE );
                SetLocalObject( area, "MERsalida", MER_salida( area, GetLocalInt( area, "MERvuelve" ) ) );
            }
        }
    }
    object oSalida = GetLocalObject( area, "MERsalida" );
    for( i = 0; i < MER_CANT; i++ ) {
        object c = GetLocalObject( area, "MERg" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        if( !GetLocalInt( area, "MERsale" ) ) {
            if( GetDistanceBetween( c, oObjetivo ) > 10.0 ) {
                AssignCommand( c, ClearAllActions() );
                AssignCommand( c, ActionForceMoveToObject( oObjetivo, TRUE, 5.0, 30.0 ) );
            }
            else
                RDO_pelear( c, oObjetivo );
        }
        else if( GetIsObjectValid( oSalida ) ) {
            float fDist = GetDistanceBetween( c, oSalida );
            if( fDist >= 0.0 && fDist < 4.0 )
                DestroyObject( c );
            else if( GetCurrentAction( c ) != ACTION_MOVETOPOINT ) {
                AssignCommand( c, ClearAllActions() );
                AssignCommand( c, ActionForceMoveToObject( oSalida, FALSE, 1.0, 600.0 ) );
            }
        }
    }
}

string MER_relato( int bVuelve );
string MER_relato( int bVuelve ) {
    if( bVuelve ) {
        switch( Random( 5 ) ) {
            case 0: return "Venimos de escoltar a un recaudador que veía ladrones detrás de cada árbol. Cobramos la mitad de lo prometido, así que no preguntes por él. Ya vamos de vuelta.";
            case 1: return "Pasamos tres noches vigilando las ovejas de un granjero. El lobo resultó ser su vecino con una piel encima. Ahora volvemos, a gastar lo poco que pagó.";
            case 2: return "Fuimos a sacar unas alimañas de una bodega. Eran bastante más grandes de lo que nos dijeron. Estamos de regreso, y la próxima vez cobramos por adelantado.";
            case 3: return "Acompañamos a unos peregrinos hasta su santuario. Rezaron mucho y pagaron poco. Ya emprendimos la vuelta.";
        }
        return "Estuvimos buscando a un cazador que no regresaba. Lo encontramos, sano y borracho. Volvemos a informar a su familia.";
    }
    switch( Random( 5 ) ) {
        case 0: return "Un comerciante nos contrató para recuperar un cargamento perdido. Seguimos el rastro desde hace dos días y todavía vamos de camino.";
        case 1: return "Se habla de unas ruinas donde nadie se atreve a entrar. Vamos para allá a comprobar si además de fantasmas hay oro.";
        case 2: return "Nos esperan para reforzar la guardia de una aldea que lleva semanas sin dormir tranquila. Vamos hacia allí.";
        case 3: return "Ofrecen una buena suma por las cabezas de unos salteadores. Vamos tras ellos, así que si los ves no les avises.";
    }
    return "Llevamos un mensaje que, según quien paga, no puede esperar. Vamos de ida y con prisa, aunque siempre hay tiempo para un saludo.";
}

void MER_hablar( object pc, object npc );
void MER_hablar( object pc, object npc ) {
    object lider = GetLocalObject( npc, "MERlider" );
    if( GetIsEnemy( pc, npc ) || GetIsInCombat( npc ) )
        return;
    AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
    int bAmigo = GetLocalString( npc, "MERamigoDe" ) == QST_clave( pc ); // (12/2026) mercenario conocido
    if( bAmigo )
        AssignCommand( npc, SpeakString( QST_alAzar( "¡" + VIE_trato( pc ) + "! Ahora dirijo mi propio grupo. Te debo la vida, no lo olvido.|" +
            "Míranos, " + VIE_salvador( pc ) + ": de malherido a capitán, y todo gracias a ti.|Siéntate un momento, " + VIE_salvador( pc ) + ". Te cuento en qué andamos." ) ) );
    if( lider != npc && GetIsObjectValid( lider ) && !GetIsDead( lider ) ) {
        AssignCommand( npc, SpeakString( "Habla con quien nos dirige." ) );
        return;
    }
    if( MER_enemigosCerca( npc ) ) {
        AssignCommand( npc, SpeakString( "¡Ahora no! ¡Tenemos compañía!" ) );
        return;
    }
    object h = GetLocalObject( npc, "HABpc" );
    if( h != pc && RDO_hablando( npc ) ) {
        AssignCommand( npc, SpeakString( "Un momento, estoy hablando con " + GetName( h ) + "." ) );
        return;
    }
    string sTexto = GetLocalString( npc, "MERrelato" );
    if( sTexto == "" ) {
        sTexto = MER_relato( GetLocalInt( GetArea( npc ), "MERvuelve" ) );
        SetLocalString( npc, "MERrelato", sTexto );
    }
    if( bAmigo )
        sTexto = "¡" + VIE_trato( pc ) + "! Para ti no tengo secretos.\n\n" + sTexto;
    QST_cerrarVentanas( pc );
    int nTok = NuiFindWindow( pc, "qst_mer" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 440.0, 200.0 ) ) );
    json jBotones = JsonArrayInsert( JsonArrayInsert( JsonArray(), NuiSpacer() ), QST_boton( "qst_mer_ok", "Buen viaje.", 140.0 ) );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jFila1 ), NuiRow( jBotones ) ) );
    NuiCreate( pc, NuiWindow( jRaiz, JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 620.0, 320.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_mer" );
    RDO_gestoHablar( npc, pc, "qst_mer" );
}

// Se ejecuta sobre el area.
void MER_crear( object pc, int nNivel );
void MER_crear( object pc, int nNivel ) {
    object area = OBJECT_SELF;
    if( GetArea( pc ) != area || GetLocalString( area, "QSTid" ) != "" || GetIsObjectValid( GetLocalObject( area, "MERlider" ) ) )
        return;
    object oObjetivo = RDO_criaturaSpawn( area, pc );
    if( !GetIsObjectValid( oObjetivo ) ) {
        QST_dbg( pc, "mercenarios: no hay una criatura del spawn junto a la cual aparecer" );
        return;
    }
    int nGrupo = nNivel < 6 ? 0 : nNivel < 8 ? 1 : nNivel < 11 ? 2 : nNivel < 14 ? 3 : 4;
    int bVuelve = Random( 2 );
    object lider = OBJECT_INVALID;
    int bConocido = Random( 100 ) < 20 || ( QST_esDebug( pc ) && GetLocalInt( pc, "QSTdbgTipo" ) == 8 && GetLocalInt( pc, "QSTdbgSub" ) == 4 );
    int i;
    for( i = 0; i < MER_CANT; i++ ) {
        int nLetra = i == MER_CANT - 1 ? ( Random( 2 ) ? 1 : 4 ) : Random( 5 ); // el ultimo siempre es lanzador (b o e)
        int nPorGrupo = nLetra == 0 || nLetra == 3 ? 20 : nLetra == 1 ? 16 : nLetra == 2 ? 18 : 12;
        string sRes = "party" + GetSubString( "abcde", nLetra, 1 ) + "00" + IntToString( 1 + Random( nPorGrupo ) + nGrupo * nPorGrupo );
        object c = CreateObject( OBJECT_TYPE_CREATURE, sRes, RDO_juntoA( oObjetivo, i ), FALSE, RS_CRIATURA_TAG );
        if( !GetIsObjectValid( c ) ) {
            WriteTimestampedLogEntry( "QST: mercenarios: no existe el blueprint " + sRes );
            continue;
        }
        if( i == 0 && bConocido ) // (12/2026) lo lidera el mercenario que salvaron (qst_vie_inc)
            c = VIE_unirseAlGrupo( pc, c );
        string sPropio = GetLocalString( c, "MERamigoDe" ) != "" ? GetName( c ) : "";
        while( GetHitDice( c ) < nNivel && LevelUpHenchman( c, CLASS_TYPE_INVALID, TRUE ) > 0 ) {}
        ChangeToStandardFaction( c, STANDARD_FACTION_MERCHANT );
        ForceRest( c );
        SetName( c, GetGender( c ) == GENDER_FEMALE ? "Mercenaria" : "Mercenario" );
        if( !GetIsObjectValid( lider ) ) {
            lider = c;
            SetName( c, GetGender( c ) == GENDER_FEMALE ? "Capitana mercenaria" : "Capitán mercenario" );
        }
        if( sPropio != "" )
            SetName( c, sPropio );
        SetEventScript( c, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" ); // sin el dialogo de posada
        SetLocalInt( c, "MERnpc", TRUE );
        SetLocalObject( c, "MERlider", lider );
        SetLocalInt( c, "SPCsinPremio", TRUE );
        SetLocalInt( c, "INFcivil", TRUE ); // matarlo da infamia (grd_agresion)
        SetLootable( c, FALSE );
        TakeGoldFromCreature( GetGold( c ), c, TRUE );
        object it = GetFirstItemInInventory( c );
        while( GetIsObjectValid( it ) ) {
            SetDroppableFlag( it, FALSE );
            it = GetNextItemInInventory( c );
        }
        int nSlot;
        for( nSlot = 0; nSlot < NUM_INVENTORY_SLOTS; nSlot++ ) {
            object e = GetItemInSlot( nSlot, c );
            if( GetIsObjectValid( e ) )
                SetDroppableFlag( e, FALSE );
        }
        SetLocalObject( area, "MERg" + IntToString( i ), c );
        RDO_pelear( c, oObjetivo );
    }
    if( !GetIsObjectValid( lider ) )
        return;
    SetLocalObject( area, "MERlider", lider );
    SetLocalInt( area, "MERvuelve", bVuelve );
    SetLocalObject( area, "MERobj", oObjetivo );
    DeleteLocalInt( area, "MERenObj" );
    DeleteLocalInt( area, "MERpulsos" );
    DeleteLocalInt( area, "MERsale" );
    DeleteLocalObject( area, "MERsalida" );
    AssignCommand( area, DelayCommand( MER_PULSO, MER_pulso() ) );
    QST_dbg( pc, "mercenarios: SALE un grupo de nivel " + IntToString( nNivel ) + ( bVuelve ? ", volviendo" : ", yendo" ) );
}

// Entrada de un PJ a un area con spawn (qst_nino_enter).
void MER_onEnter( object area, object pc );
void MER_onEnter( object area, object pc ) {
    int bLider = FALSE; // /quest 8 4: el grupo que lidera el mercenario salvado
    if( QST_esDebug( pc ) ) {
        QST_dbgLeer( pc );
        bLider = GetLocalInt( pc, "QSTdbgTipo" ) == 8 && GetLocalInt( pc, "QSTdbgSub" ) == 4;
    }
    if( !bLider && !QST_permitida( pc, 7, 7 ) )
        return;
    if( !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDead( pc ) || AMB_esRuta( area ) )
        return;
    int bForzado = bLider || ( QST_esDebug( pc ) && GetLocalInt( pc, "QSTdbgTipo" ) == 7 );
    if( !bForzado && Random( 100 ) >= MER_PROB )
        return;
    int nCr = GetLocalInt( area, RS_crArea_PN );
    if( nCr < 1 || GetLocalString( area, RS_sge_PN ) == "" || GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" )
        || GetLocalString( area, "QSTid" ) != "" || GetLocalString( area, "TABid" ) != "" || GetLocalInt( area, "QSTsolo" )
        || GetIsObjectValid( GetLocalObject( area, "MERlider" ) ) )
        return;
    int nNivel = ( nCr * ( 100 + GetLocalInt( area, RS_factorTransitoArea_PN ) ) + 50 ) / 100; // CR efectivo
    if( nNivel > 40 )
        nNivel = 40;
    DelayCommand( MER_ESPERA, MER_crear( pc, nNivel ) );
}
