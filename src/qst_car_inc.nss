// qst_car_inc - Carreta rota: defensa (12/2026). Incluido al final de qst_inc, despues de qst_amb_inc (usa sus funciones).
// Ver el skill, references/qst.md. Es un subtipo del mercader ambulante (1 de cada CAR_UNO_DE): carreta rota a CAR_DIST_SALIDA m o mas de las transiciones,
// con el mercader, 4 guardias y 6 cosas pesadas alrededor. Empieza cuando un PJ se acerca. Oleadas (3 atacantes CR grupo -1/-2 y
// 3 ladrones CR -3/-4) desde la transicion mas cercana; jefe solo (CR +2) desde la 3a (50 %), seguro en la 5a. Al arreglarla cargan
// las cosas y se van; el pago (600 + 150 por cosa salvada) se cobra en la ciudad que dicen. Debug: /quest 6 2.
// El estado vive en el area (OBJECT_SELF de CAR_pulso): asi sigue aunque muera el mercader.

const float  CAR_DIST_SALIDA   = 45.0;  // tres bolas de fuego (13,3 m de diametro) mas el radio de las cosas
const float  CAR_RADIO_COSAS   = 4.5;   // las cosas van en circulo alrededor de la carreta
const float  CAR_DIST_PJ       = 25.0;  // en juego normal, la carreta no sale mas cerca que esto de quien entra
const float  CAR_DESNIVEL      = 0.3;   // diferencia de altura maxima entre la carreta y cada cosa
const float  CAR_DIST_EMPIEZA  = 15.0;  // un PJ a esta distancia del mercader arranca el ataque
const int    CAR_COSAS         = 6;
const int    CAR_OLEADAS_MIN   = 3;
const int    CAR_OLEADAS_MAX   = 5;
const int    CAR_PRIMERA       = 10;    // segundos hasta la primera oleada
const int    CAR_PLAZO         = 120;   // segundos para limpiar una oleada; despues llega la siguiente igual
const int    CAR_RESPIRO       = 30;    // segundos de descanso antes de la siguiente
const int    CAR_RAPIDO        = 60;    // limpiandola en este tiempo adelanta el arreglo (CAR_PREMIO)
const float  CAR_PREMIO        = 0.15;
const int    CAR_ARREGLO       = 150;   // segundos de arreglo, sin pelea y con los 5 (3 oleadas rapidas: sale en la 3a)
const int    CAR_ARREGLO_FALTA = 30;    // segundos de mas por cada uno que no trabaja
const int    CAR_LIMITE        = 750;   // al minuto 12:30, si quedan bichos, huyen en panico
const float  CAR_PELEA         = 30.0;  // con un enemigo vivo a esta distancia de la carreta no se arregla
const float  CAR_LEJOS         = 70.0;  // rechazo: recien con todos los PJ a esta distancia (o fuera del mapa) caen
const float  CAR_AMENAZA       = 10.0;  // un enemigo a esta distancia interrumpe al que arregla o carga
const float  CAR_VE_LADRON     = 20.0;  // un guardia (uno solo por ladron) va a frenar al que roba a esta distancia
const float  CAR_EN_LA_CARA    = 4.0;   // los guardias solo reaccionan a quien tienen asi de cerca (o a quien los ataca)
const string CAR_ITEM          = "CARitem"; // objeto que representa la cosa que carga un PJ; al usarlo la suelta
const int    CAR_XP_BASE       = 600;
const int    CAR_XP_COSA       = 150;

// Estado de cada cosa (CARi<k>e)
const int    CAR_SUELO   = 0;
const int    CAR_LLEVADA = 1;
const int    CAR_CARGADA = 2;
const int    CAR_PERDIDA = 3;

void CAR_pulso( string sId );
void CAR_penalizar( object area, string sMsg );
/////////////////////////////////////// cosas //////////////////////////////////////////

string CAR_k( int k );
string CAR_k( int k ) { return "CARi" + IntToString( k ); }

void CAR_cosaAlSuelo( object area, int k, location l );
void CAR_cosaAlSuelo( object area, int k, location l ) {
    vector v = GetPositionFromLocation( l );
    v.z = GetGroundHeight( l );
    l = Location( area, v, GetFacingFromLocation( l ) );
    object o = CreateObject( OBJECT_TYPE_PLACEABLE, k % 2 == 0 ? "plc_barrel" : "plc_crate", l );
    if( !GetIsObjectValid( o ) )
        o = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_barrel", l );
    SetName( o, k % 2 == 0 ? "Barril de provisiones (muy pesado)" : "Cajón de mercancías (muy pesado)" );
    SetPlotFlag( o, TRUE );
    SetUseableFlag( o, TRUE );
    // sin los scripts del blueprint (llenaban el barril de botin) ni nada dentro
    int nEv;
    for( nEv = EVENT_SCRIPT_PLACEABLE_ON_CLOSED; nEv <= EVENT_SCRIPT_PLACEABLE_ON_LEFT_CLICK; nEv++ )
        SetEventScript( o, nEv, "" );
    object oDentro = GetFirstItemInInventory( o );
    while( GetIsObjectValid( oDentro ) ) {
        DestroyObject( oDentro );
        oDentro = GetNextItemInInventory( o );
    }
    SetEventScript( o, EVENT_SCRIPT_PLACEABLE_ON_USED, "qst_car_obj" );
    RDO_noTrabar( o );
    SetLocalInt( o, "CARcosa", k + 1 );
    SetLocalObject( area, CAR_k( k ) + "o", o );
    SetLocalInt( area, CAR_k( k ) + "e", CAR_SUELO );
    SetLocalLocation( area, CAR_k( k ) + "l", l );
    DeleteLocalObject( area, CAR_k( k ) + "p" );
    DeleteLocalObject( area, CAR_k( k ) + "r" );
}

void CAR_quitar( object o );
void CAR_quitar( object o ) {
    if( !GetIsObjectValid( o ) )
        return;
    SetPlotFlag( o, FALSE );
    DestroyObject( o );
}

void CAR_quitarItem( object pc );
void CAR_quitarItem( object pc ) {
    object it = GetFirstItemInInventory( pc );
    while( GetIsObjectValid( it ) ) {
        if( GetTag( it ) == CAR_ITEM ) {
            SetPlotFlag( it, FALSE );
            DestroyObject( it );
        }
        it = GetNextItemInInventory( pc );
    }
}

void CAR_darItem( object pc, int k );
void CAR_darItem( object pc, int k ) {
    object it = CreateItemOnObject( k % 2 == 0 ? "car_barril" : "car_cajon", pc, 1, CAR_ITEM );
    if( !GetIsObjectValid( it ) || GetItemPossessor( it ) != pc ) { // sin sitio en la mochila
        if( GetIsObjectValid( it ) )
            DestroyObject( it );
        SendMessageToPC( pc, "No tienes sitio en la mochila: usa la carreta para dejar la carga." );
        return;
    }
    SetIdentified( it, TRUE );
    SetPlotFlag( it, TRUE );
    SetItemCursedFlag( it, TRUE ); // no se tira ni se pasa: se suelta usandolo
    AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyCastSpell( IP_CONST_CASTSPELL_UNIQUE_POWER_SELF_ONLY,
        IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE ), it );
}

void CAR_frenado( object o, int bPoner, int nPorciento );
void CAR_frenado( object o, int bPoner, int nPorciento ) {
    if( !bPoner && GetIsPC( o ) )
        CAR_quitarItem( o ); // dejo la carga: se va el objeto que la representa
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "CARpeso" )
            RemoveEffect( o, e );
        e = GetNextEffect( o );
    }
    if( bPoner )
        // temporal: si el PJ se desconecta cargando, no le queda para siempre
        ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectMovementSpeedDecrease( nPorciento ) ), "CARpeso" ), o, 300.0 );
}

// 'o' (PJ, guardia, mercader o ladron) levanta la cosa k
void CAR_levantar( object area, object o, int k );
void CAR_levantar( object area, object o, int k ) {
    CAR_quitar( GetLocalObject( area, CAR_k( k ) + "o" ) );
    DeleteLocalObject( area, CAR_k( k ) + "o" );
    DeleteLocalObject( area, CAR_k( k ) + "r" );
    SetLocalInt( area, CAR_k( k ) + "e", CAR_LLEVADA );
    SetLocalObject( area, CAR_k( k ) + "p", o );
    SetLocalLocation( area, CAR_k( k ) + "l", GetLocation( o ) );
    SetLocalInt( o, "CARlleva", k + 1 );
    CAR_frenado( o, TRUE, GetIsPC( o ) ? 50 : 30 );
    if( GetIsPC( o ) )
        CAR_darItem( o, k );
}

// La suelta donde esta (o en su ultimo lugar conocido)
void CAR_soltar( object area, int k );
void CAR_soltar( object area, int k ) {
    object o = GetLocalObject( area, CAR_k( k ) + "p" );
    location l = GetLocalLocation( area, CAR_k( k ) + "l" );
    if( GetIsObjectValid( o ) ) {
        if( GetArea( o ) == area )
            l = GetLocation( o );
        DeleteLocalInt( o, "CARlleva" );
        CAR_frenado( o, FALSE, 0 );
    }
    CAR_cosaAlSuelo( area, k, l );
}

void CAR_cargar( object area, int k );
void CAR_cargar( object area, int k ) {
    object o = GetLocalObject( area, CAR_k( k ) + "p" );
    if( GetIsObjectValid( o ) ) {
        DeleteLocalInt( o, "CARlleva" );
        CAR_frenado( o, FALSE, 0 );
    }
    DeleteLocalObject( area, CAR_k( k ) + "p" );
    SetLocalInt( area, CAR_k( k ) + "e", CAR_CARGADA );
}

int CAR_cuantas( object area, int nEstado );
int CAR_cuantas( object area, int nEstado ) {
    int k, n = 0;
    for( k = 0; k < CAR_COSAS; k++ )
        if( GetLocalInt( area, CAR_k( k ) + "e" ) == nEstado )
            n++;
    return n;
}

/////////////////////////////////////// ayudas //////////////////////////////////////////

void CAR_aviso( object area, string sMsg );
void CAR_aviso( object area, string sMsg ) {
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area )
            SendMessageToPC( pc, sMsg );
        pc = GetNextPC();
    }
}

/////////////////////////////////////// frases ///////////////////////////////////////////

// una de tres al azar
string CAR_una( string a, string b, string c );
string CAR_una( string a, string b, string c ) {
    int n = Random( 3 );
    return n == 0 ? a : n == 1 ? b : c;
}

// quienes venian persiguiendo (CARtipo, como en qst_car_spawn)
string CAR_perseguidores( object area );
string CAR_perseguidores( object area ) {
    int n = GetLocalInt( area, "CARtipo" );
    return n == 1 ? "trasgos" : n == 2 ? "orcos" : n == 3 ? "gnolls" : "bandidos";
}

void CAR_dice( object o, string s );
void CAR_dice( object o, string s ) {
    if( GetIsObjectValid( o ) && !GetIsDead( o ) )
        AssignCommand( o, SpeakString( s ) );
}

// habla un guardia vivo al azar
void CAR_diceGuardia( object area, string s );
void CAR_diceGuardia( object area, string s ) {
    object oElegido = OBJECT_INVALID;
    int i, n = 0;
    for( i = 0; i < 4; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) && Random( ++n ) == 0 )
            oElegido = c;
    }
    CAR_dice( oElegido, s );
}

// trabajador i: 0 el mercader, 1 a 4 los guardias
object CAR_trabajador( object area, int i );
object CAR_trabajador( object area, int i ) {
    object o = i == 0 ? GetLocalObject( area, "CARnpc" ) : GetLocalObject( area, "QSTc" + IntToString( i - 1 ) );
    if( !GetIsObjectValid( o ) || GetIsDead( o ) )
        return OBJECT_INVALID;
    return o;
}

// enemigo vivo de la carreta mas cercano a 'o' (bLadron: solo ladrones)
object CAR_enemigo( object area, object o, int bLadron );
object CAR_enemigo( object area, object o, int bLadron ) {
    object oMejor = OBJECT_INVALID;
    float fMejor = 1000.0;
    int n = GetLocalInt( area, "CARen" );
    int i;
    for( i = 0; i < n; i++ ) {
        object e = GetLocalObject( area, "CARe" + IntToString( i ) );
        if( !GetIsObjectValid( e ) || GetIsDead( e ) || ( bLadron && !GetLocalInt( e, "CARladron" ) ) )
            continue;
        float d = GetDistanceBetween( o, e );
        if( d < fMejor ) {
            fMejor = d;
            oMejor = e;
        }
    }
    return oMejor;
}

object CAR_pjCercano( object area, object o );
object CAR_pjCercano( object area, object o ) {
    object oMejor = OBJECT_INVALID;
    float fMejor = 1000.0;
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && !GetIsDM( pc ) && !GetIsDead( pc ) && GetDistanceBetween( o, pc ) < fMejor ) {
            fMejor = GetDistanceBetween( o, pc );
            oMejor = pc;
        }
        pc = GetNextPC();
    }
    return oMejor;
}

void CAR_atacar( object o, object oBlanco );
void CAR_atacar( object o, object oBlanco ) {
    SetLocalInt( o, "CARorden", 2 ); // para qst_car_bloq
    SetLocalObject( o, "CARblanco", oBlanco );
    SetIsTemporaryEnemy( oBlanco, o, FALSE, 60.0 );
    SetIsTemporaryEnemy( o, oBlanco, FALSE, 60.0 );
    if( GetCurrentAction( o ) != ACTION_ATTACKOBJECT && GetCurrentAction( o ) != ACTION_CASTSPELL ) {
        AssignCommand( o, ClearAllActions() );
        AssignCommand( o, ActionAttack( oBlanco ) );
    }
}

void CAR_ir( object o, location l, int bCorre );
void CAR_ir( object o, location l, int bCorre ) {
    SetLocalInt( o, "CARorden", 1 ); // para qst_car_bloq
    SetLocalLocation( o, "CARdest", l );
    SetLocalInt( o, "CARcorre", bCorre );
    // se llama una vez por segundo: si no avanza, a los 2 s rodea y a los 4 s salta un tramo
    vector p = GetPosition( o );
    vector d = GetPositionFromLocation( l ) - p;
    d.z = 0.0;
    int n = VectorMagnitude( p - Vector( GetLocalFloat( o, "CARux" ), GetLocalFloat( o, "CARuy" ), p.z ) ) < 0.5 ?
        GetLocalInt( o, "CARtrab" ) + 1 : 0;
    SetLocalFloat( o, "CARux", p.x );
    SetLocalFloat( o, "CARuy", p.y );
    if( n >= 4 ) {
        float fPaso = VectorMagnitude( d ) < 5.0 ? VectorMagnitude( d ) : 5.0;
        AssignCommand( o, ClearAllActions( TRUE ) );
        AssignCommand( o, ActionJumpToLocation( Location( GetArea( o ), p + VectorNormalize( d ) * fPaso, GetFacing( o ) ) ) );
        n = 0;
    }
    else if( n == 2 ) {
        vector v = VectorNormalize( d );
        float fLado = Random( 2 ) ? 3.5 : -3.5;
        AssignCommand( o, ClearAllActions( TRUE ) );
        AssignCommand( o, ActionMoveToLocation( Location( GetArea( o ), p + Vector( -v.y * fLado, v.x * fLado, 0.0 ), GetFacing( o ) ), bCorre ) );
        AssignCommand( o, ActionMoveToLocation( l, bCorre ) );
    }
    SetLocalInt( o, "CARtrab", n );
    if( n != 2 && GetCurrentAction( o ) != ACTION_MOVETOPOINT ) {
        AssignCommand( o, ClearAllActions( TRUE ) );
        AssignCommand( o, ActionMoveToLocation( l, bCorre ) );
    }
}

/////////////////////////////////////// oleadas //////////////////////////////////////////

// Crea un enemigo (qst_car_spawn, que carga las tablas ADE) y lo anota
object CAR_crearEnemigo( object area, int nCr, int nMin, int nMax, int bCaster );
object CAR_crearEnemigo( object area, int nCr, int nMin, int nMax, int bCaster ) {
    SetLocalInt( area, "CARcr", nCr );
    SetLocalInt( area, "CARmin", nMin );
    SetLocalInt( area, "CARmax", nMax );
    SetLocalInt( area, "CARcaster", bCaster );
    DeleteLocalObject( area, "CARnuevo" );
    ExecuteScript( "qst_car_spawn", area );
    object e = GetLocalObject( area, "CARnuevo" );
    if( !GetIsObjectValid( e ) ) {
        WriteTimestampedLogEntry( "QST: carreta: no salio un enemigo de CR " + IntToString( nMin ) + "-" + IntToString( nMax ) );
        return e;
    }
    int n = GetLocalInt( area, "CARen" );
    SetLocalObject( area, "CARe" + IntToString( n ), e );
    SetLocalInt( area, "CARen", n + 1 );
    return e;
}

// nombre propio del jefe segun lo que salio (humano, trasgo, orco o gnoll)
string CAR_nombreJefe( object j );
string CAR_nombreJefe( object j ) {
    int nRaza = GetRacialType( j );
    if( nRaza == RACIAL_TYPE_HUMANOID_GOBLINOID )
        return QST_alAzar( "Snikk Dientenegro|Grubnak el Rata|Vrik Tresdedos|Mugz el Chillón|Zarrig Cuchillo Sucio" );
    if( nRaza == RACIAL_TYPE_HUMANOID_ORC )
        return QST_alAzar( "Gruumak Rompecráneos|Thokk el Desollador|Urzog Colmillo Roto|Mag'duk Puño de Hierro|Kragan el Tuerto" );
    if( nRaza == RACIAL_TYPE_HUMANOID_MONSTROUS )
        return QST_alAzar( "Yeenak Carroñero|Hrrgaz Risa Rota|Gnarl el Despellejador|Krakk Fauces Rojas" );
    if( GetGender( j ) == GENDER_FEMALE )
        return QST_alAzar( "Mara la Cuervo|Ysolda Dagaroja|Brunna la Tuerta|Selka Manos Largas|Vessa la Víbora" );
    return QST_alAzar( "Rurik el Tuerto|Darro Malasangre|Ulric Mediamano|Vargo el Carnicero|Tobas Lenguafría" );
}

void CAR_oleada( object area, int nOleada );
void CAR_oleada( object area, int nOleada ) {
    int nCr = GetLocalInt( area, "CARgrupo" );
    int i;
    for( i = 0; i < 3; i++ )
        CAR_crearEnemigo( area, nCr, nCr - 2, nCr - 1, FALSE );
    for( i = 0; i < 3; i++ ) {
        object e = CAR_crearEnemigo( area, nCr, nCr - 4, nCr - 3, FALSE );
        if( !GetIsObjectValid( e ) )
            continue;
        SetLocalInt( e, "CARladron", TRUE );
        // sin IA propia (solo queda la muerte, que paga XP): lo mueve el pulso
        int nEv;
        for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
            if( nEv != EVENT_SCRIPT_CREATURE_ON_DEATH )
                SetEventScript( e, nEv, "" );
        SetEventScript( e, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "qst_car_bloq" );
    }
    CAR_aviso( area, "¡Llegan atacantes! (oleada " + IntToString( nOleada ) + ")" +
        ( GetLocalInt( area, "CARarreglada" ) ? "" : ". La rueda no se arregla mientras estén encima." ) );
    object npc = GetLocalObject( area, "CARnpc" );
    string q = CAR_perseguidores( area );
    if( nOleada == 1 )
        CAR_dice( npc, CAR_una( "¡Ahí están! ¡Los " + q + " nos alcanzaron!",
            "¡Ya llegan! ¡No dejen que toquen la carga!", "¡Son ellos! ¡A las armas!" ) );
    else
        CAR_dice( npc, CAR_una( "¡Vienen más " + q + "! ¡Aguanten!",
            "¡Otra oleada! ¡Ojo con los que van por las cosas!", "¡No se terminan nunca! ¡Cuidado, por el camino!" ) );
    if( !GetLocalInt( area, "CARjefeHecho" ) && nOleada >= CAR_OLEADAS_MIN && ( nOleada >= CAR_OLEADAS_MAX || Random( 100 ) < 50 ) ) {
        SetLocalInt( area, "CARjefeHecho", TRUE );
        object j = CAR_crearEnemigo( area, nCr + 2, nCr + 2, nCr + 2, Random( 2 ) );
        if( GetIsObjectValid( j ) ) {
            SetLocalInt( j, "CARjefe", TRUE );
            string sJefe = CAR_nombreJefe( j );
            SetName( j, sJefe );
            SetLocalInt( j, "Boss", 1 ); // vida maxima (RS_vida_inc no la promedia)
            AssignCommand( j, SpeakString( "¡¡AAAHHH!! ¡Vamos, traigan las cosas!" ) );
            DelayCommand( 3.0, CAR_dice( npc, CAR_una( "¡Es " + sJefe + "! ¡El que los manda! ¡A por él!",
                "¡Cuidado, ese es " + sJefe + "! ¡He oído lo que hace!", "¡" + sJefe + "! Sabía que estaba detrás de esto. ¡No lo dejen acercarse!" ) ) );
            AssignCommand( j, ActionPlayAnimation( ANIMATION_FIREFORGET_VICTORY1 ) );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_HOWL_WAR_CRY ), j );
        }
    }
}

void CAR_ladron( object area, object e );
void CAR_ladron( object area, object e ) {
    location lSalida = GetLocalLocation( area, "CARsalida" );
    int k = GetLocalInt( e, "CARlleva" ) - 1;
    if( k >= 0 ) {
        SetLocalLocation( area, CAR_k( k ) + "l", GetLocation( e ) );
        if( GetDistanceBetweenLocations( GetLocation( e ), lSalida ) <= 4.0 ) {
            SetLocalInt( area, CAR_k( k ) + "e", CAR_PERDIDA );
            SetLocalInt( area, "CARescapo", TRUE ); // esta oleada ya no da premio
            DeleteLocalObject( area, CAR_k( k ) + "p" );
            CAR_aviso( area, "Un ladrón se escapó con parte de la carga." );
            CAR_dice( GetLocalObject( area, "CARnpc" ), CAR_una( "¡Mi mercancía! ¡Se la lleva!",
                "¡Se escapó con la carga! ¡No pierdan de vista a los otros!", "¡Eso me costó una fortuna!" ) );
            SetPlotFlag( e, FALSE );
            AssignCommand( e, SetIsDestroyable( TRUE, FALSE, FALSE ) );
            DestroyObject( e, 0.2 );
        }
        else
            CAR_ir( e, lSalida, FALSE );
        return;
    }
    // la cosa en el suelo mas cercana que no tenga otro ladron
    int i, nMejor = -1;
    float fMejor = 1000.0;
    for( i = 0; i < CAR_COSAS; i++ ) {
        object o = GetLocalObject( area, CAR_k( i ) + "o" );
        if( GetLocalInt( area, CAR_k( i ) + "e" ) != CAR_SUELO || !GetIsObjectValid( o ) )
            continue;
        object r = GetLocalObject( area, CAR_k( i ) + "r" );
        if( GetIsObjectValid( r ) && r != e && !GetIsDead( r ) && GetLocalInt( r, "CARladron" ) )
            continue;
        if( GetDistanceBetween( e, o ) < fMejor ) {
            fMejor = GetDistanceBetween( e, o );
            nMejor = i;
        }
    }
    if( nMejor < 0 ) { // nada que robar: pelea
        object b = CAR_pjCercano( area, e );
        if( !GetIsObjectValid( b ) )
            b = CAR_trabajador( area, 0 );
        if( GetIsObjectValid( b ) )
            CAR_atacar( e, b );
        return;
    }
    SetLocalObject( area, CAR_k( nMejor ) + "r", e );
    if( fMejor <= 2.0 )
        CAR_levantar( area, e, nMejor );
    else
        CAR_ir( e, GetLocation( GetLocalObject( area, CAR_k( nMejor ) + "o" ) ), TRUE );
}

void CAR_atacante( object area, object e );
void CAR_atacante( object area, object e ) {
    if( GetIsInCombat( e ) && GetCurrentAction( e ) != ACTION_INVALID )
        return;
    object b = CAR_pjCercano( area, e );
    if( !GetLocalInt( e, "CARjefe" ) ) { // el primero que encuentren
        int i;
        for( i = 0; i < 5; i++ ) {
            object w = CAR_trabajador( area, i );
            if( GetIsObjectValid( w ) && ( !GetIsObjectValid( b ) || GetDistanceBetween( e, w ) < GetDistanceBetween( e, b ) ) )
                b = w;
        }
    }
    if( !GetIsObjectValid( b ) )
        b = CAR_trabajador( area, 0 );
    if( GetIsObjectValid( b ) )
        CAR_atacar( e, b );
}

/////////////////////////////////////// defensores //////////////////////////////////////////

// El ladron (con algo encima, o que ataca al mercader) del que se ocupa este guardia: uno solo por ladron
object CAR_ladronDe( object area, object w );
object CAR_ladronDe( object area, object w ) {
    object npc = GetLocalObject( area, "CARnpc" ), oLibre = OBJECT_INVALID;
    int n = GetLocalInt( area, "CARen" );
    int i;
    for( i = 0; i < n; i++ ) {
        object e = GetLocalObject( area, "CARe" + IntToString( i ) );
        if( !GetIsObjectValid( e ) || GetIsDead( e ) || ( !GetLocalInt( e, "CARlleva" ) && GetAttackTarget( e ) != npc ) )
            continue;
        object g = GetLocalObject( e, "CARguardia" );
        if( g == w )
            return e;
        if( ( !GetIsObjectValid( g ) || GetIsDead( g ) ) && !GetIsObjectValid( oLibre ) && GetDistanceBetween( w, e ) <= CAR_VE_LADRON )
            oLibre = e;
    }
    if( GetIsObjectValid( oLibre ) )
        SetLocalObject( oLibre, "CARguardia", w );
    return oLibre;
}

// Devuelve TRUE si este trabajador estuvo arreglando
int CAR_defensor( object area, object w, int i, int bArreglada );
int CAR_defensor( object area, object w, int i, int bArreglada ) {
    int k = GetLocalInt( w, "CARlleva" ) - 1;
    // Los guardias pelean con quien los ataca o tienen en la cara, y de a uno salen tras el que roba.
    // El mercader no pelea: deja lo que lleva si hay un enemigo cerca.
    object e = OBJECT_INVALID;
    if( i > 0 ) {
        e = GetLastHostileActor( w );
        if( !GetIsObjectValid( e ) || GetIsDead( e ) || GetArea( e ) != area || GetDistanceBetween( w, e ) > CAR_VE_LADRON
            || ( bArreglada && GetAttackTarget( e ) != w ) // a cargar: solo se defienden del que los esta atacando
            || ( GetIsPC( e ) && GetAttackTarget( e ) != w ) ) // un conjuro de area de quien ayuda no cuenta
            e = OBJECT_INVALID;
    }
    if( !GetIsObjectValid( e ) ) {
        e = CAR_enemigo( area, w, FALSE );
        if( GetIsObjectValid( e ) && GetDistanceBetween( w, e ) > ( i > 0 || bArreglada ? CAR_EN_LA_CARA : CAR_AMENAZA ) )
            e = OBJECT_INVALID;
    }
    if( !GetIsObjectValid( e ) && i > 0 && !bArreglada )
        e = CAR_ladronDe( area, w );
    if( GetIsObjectValid( e ) ) {
        if( k >= 0 )
            CAR_soltar( area, k );
        DeleteLocalInt( w, "CARobj" ); // libera la cosa que iba a buscar
        if( i > 0 ) // el mercader no pelea
            CAR_atacar( w, e );
        return FALSE;
    }
    location lCarreta = GetLocation( GetLocalObject( area, "CARcarreta" ) );
    // el punto de la carreta del lado del que viene (el centro esta ocupado y se trababan)
    vector vC = GetPositionFromLocation( lCarreta );
    vector vL = GetPosition( w ) - vC;
    vL.z = 0.0;
    location lJunto = Location( area, vC + VectorNormalize( vL ) * 3.5, 0.0 );
    if( k >= 0 ) { // lleva algo: a la carreta
        SetLocalLocation( area, CAR_k( k ) + "l", GetLocation( w ) );
        if( GetDistanceBetweenLocations( GetLocation( w ), lCarreta ) <= 6.0 ) {
            if( bArreglada )
                CAR_cargar( area, k );
            else
                CAR_soltar( area, k );
        }
        else
            CAR_ir( w, lJunto, bArreglada );
        return FALSE;
    }
    // con la carreta arreglada cargan todo; antes, solo los guardias traen de vuelta lo que quedo lejos
    if( bArreglada || i > 0 ) {
        int n, nMejor = -1;
        float fMejor = 1000.0;
        for( n = 0; n < CAR_COSAS; n++ ) {
            object o = GetLocalObject( area, CAR_k( n ) + "o" );
            if( GetLocalInt( area, CAR_k( n ) + "e" ) != CAR_SUELO || !GetIsObjectValid( o ) )
                continue;
            if( !bArreglada && GetDistanceBetweenLocations( GetLocation( o ), lCarreta ) <= 8.0 )
                continue;
            object r = GetLocalObject( area, CAR_k( n ) + "r" );
            if( GetIsObjectValid( r ) && r != w && !GetIsDead( r ) && GetLocalInt( r, "CARobj" ) == n + 1 )
                continue;
            if( GetDistanceBetween( w, o ) < fMejor ) {
                fMejor = GetDistanceBetween( w, o );
                nMejor = n;
            }
        }
        if( nMejor >= 0 ) {
            SetLocalObject( area, CAR_k( nMejor ) + "r", w );
            SetLocalInt( w, "CARobj", nMejor + 1 );
            if( fMejor <= 2.5 )
                CAR_levantar( area, w, nMejor );
            else
                CAR_ir( w, GetLocation( GetLocalObject( area, CAR_k( nMejor ) + "o" ) ), TRUE );
            return FALSE;
        }
    }
    if( bArreglada )
        return FALSE;
    if( GetDistanceBetweenLocations( GetLocation( w ), lCarreta ) > 5.0 ) {
        CAR_ir( w, lJunto, TRUE );
        return FALSE;
    }
    DeleteLocalInt( w, "CARorden" );
    if( GetCurrentAction( w ) != ACTION_WAIT ) {
        AssignCommand( w, SetFacingPoint( GetPositionFromLocation( lCarreta ) ) );
        AssignCommand( w, ActionPlayAnimation( ANIMATION_LOOPING_GET_MID, 1.0, 3.0 ) );
    }
    return TRUE;
}

/////////////////////////////////////// final //////////////////////////////////////////

/////////////////////////////////////// dominio //////////////////////////////////////////
// (12/2026) Al aceptar ayudar, el mercader y los guardias pasan a ser DOMINADOS (cutscene) de quien acepto: quedan en su
// grupo (no se enojan por un golpe sin querer) y, como los convocados, no cuentan para la XP.

// Corre como accion del PJ: asi el creador del efecto es el
// Ignoran las ordenes del jugador: sin acciones nuevas salvo durante el pulso, que los destraba, les ordena y los vuelve a trabar.
void CAR_trabar( object area, int bTrabar );
void CAR_trabar( object area, int bTrabar ) {
    if( bTrabar && GetLocalInt( area, "CARfase" ) != 1 )
        return;
    int i;
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( GetIsObjectValid( w ) )
            SetCommandable( !bTrabar, w );
    }
}

// Cada pulso del ataque: la gente de la carreta no tiene comportamiento propio. Si algo les puso un script (al
// dominarlos o por otro lado) se borra, y queda anotado en el log para saber cual era.
void CAR_sinComportamiento( object area );
void CAR_sinComportamiento( object area ) {
    int i, nEv;
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( !GetIsObjectValid( w ) )
            continue;
        for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ ) {
            if( nEv == EVENT_SCRIPT_CREATURE_ON_DEATH )
                continue;
            string sDebe = nEv == EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR ? "qst_car_bloq" :
                nEv != EVENT_SCRIPT_CREATURE_ON_DIALOGUE ? "" : i == 0 ? "qst_car_obj" : "amb_guardia";
            string sTiene = GetEventScript( w, nEv );
            if( sTiene != sDebe ) {
                WriteTimestampedLogEntry( "QST: carreta: " + GetName( w ) + " tenia el script " + sTiene + " en el evento " + IntToString( nEv ) );
                SetEventScript( w, nEv, sDebe );
            }
        }
        SetListening( w, FALSE );
        if( GetCurrentAction( w ) == ACTION_FOLLOW ) // se iba detras del jugador
            AssignCommand( w, ClearAllActions( TRUE ) );
    }
}

void CAR_aplicarDominio( object w );
void CAR_aplicarDominio( object w ) {
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, TagEffect( SupernaturalEffect( EffectCutsceneDominated() ), "CARdominio" ), w );
}

void CAR_liberar( object w );
void CAR_liberar( object w ) {
    effect e = GetFirstEffect( w );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "CARdominio" )
            RemoveEffect( w, e );
        e = GetNextEffect( w );
    }
}

// Cada pulso (y al aceptar): todos dominados por el mismo PJ presente. El motor arrastra a los dominados cuando el amo
// cambia de mapa: se los libera y vuelven junto a la carreta.
void CAR_dominar( object area );
void CAR_dominar( object area ) {
    object amo = GetLocalObject( area, "CARamo" );
    if( !GetIsObjectValid( amo ) || GetArea( amo ) != area ) {
        amo = CAR_pjCercano( area, GetLocalObject( area, "CARcarreta" ) );
        SetLocalObject( area, "CARamo", amo );
    }
    int i;
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( !GetIsObjectValid( w ) || GetIsDead( w ) )
            continue;
        if( GetArea( w ) != area ) {
            CAR_liberar( w );
            AssignCommand( w, ClearAllActions( TRUE ) );
            AssignCommand( w, JumpToLocation( GetLocation( GetLocalObject( area, "CARcarreta" ) ) ) );
        }
        else if( !GetIsObjectValid( amo ) )
            CAR_liberar( w );
        else if( GetMaster( w ) != amo ) {
            CAR_liberar( w );
            AssignCommand( amo, CAR_aplicarDominio( w ) );
        }
    }
}

void CAR_limpiar( object area, int bExito );
void CAR_limpiar( object area, int bExito ) {
    CAR_trabar( area, FALSE );
    object npc = GetLocalObject( area, "CARnpc" );
    object oCarreta = GetLocalObject( area, "CARcarreta" );
    int k;
    for( k = 0; k < CAR_COSAS; k++ ) {
        object p = GetLocalObject( area, CAR_k( k ) + "p" );
        if( GetIsObjectValid( p ) ) {
            DeleteLocalInt( p, "CARlleva" );
            CAR_frenado( p, FALSE, 0 );
        }
        CAR_quitar( GetLocalObject( area, CAR_k( k ) + "o" ) );
        DeleteLocalObject( area, CAR_k( k ) + "o" );
        DeleteLocalObject( area, CAR_k( k ) + "p" );
        DeleteLocalObject( area, CAR_k( k ) + "r" );
        DeleteLocalInt( area, CAR_k( k ) + "e" );
    }
    int n = GetLocalInt( area, "CARen" );
    for( k = 0; k < n; k++ ) {
        object e = GetLocalObject( area, "CARe" + IntToString( k ) );
        if( GetIsObjectValid( e ) && !GetIsDead( e ) ) { // los que quedan se van
            ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( e ) );
            SetPlotFlag( e, FALSE );
            AssignCommand( e, SetIsDestroyable( TRUE, FALSE, FALSE ) );
            DestroyObject( e, 0.5 );
        }
        DeleteLocalObject( area, "CARe" + IntToString( k ) );
    }
    DeleteLocalInt( area, "CARen" );
    for( k = 0; k < 5; k++ )
        CAR_liberar( CAR_trabajador( area, k ) );
    DeleteLocalObject( area, "CARamo" );
    DeleteLocalString( area, "CARid" );
    DeleteLocalObject( area, "CARnpc" );
    DeleteLocalObject( area, "CARcarreta" );
    if( GetIsObjectValid( npc ) && !GetIsDead( npc ) ) {
        CAR_frenado( npc, FALSE, 0 );
        SetLocalInt( npc, "AMBsinDespedida", TRUE );
        AMB_irse( npc, FALSE ); // humo, se lleva carreta y guardias, y el area vuelve a su spawn
    }
    else {
        CAR_quitar( oCarreta );
        QST_deshacerZona( area, FALSE );
    }
}

// Pierden fama los que aceptaron y siguen en el area
void CAR_penalizar( object area, string sMsg ) {
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetLocalString( pc, "CARvio" ) == GetLocalString( area, "CARid" ) && !GetIsDM( pc ) ) {
            SendMessageToPC( pc, sMsg );
            QST_sumarFama( pc, -CAR_XP_BASE );
        }
        pc = GetNextPC();
    }
}

void CAR_fallar( object area, string sMsg );
void CAR_fallar( object area, string sMsg ) {
    CAR_trabar( area, FALSE );
    object npc = GetLocalObject( area, "CARnpc" );
    if( GetIsObjectValid( npc ) && !GetIsDead( npc ) )
        AssignCommand( npc, SpeakString( "¡Está todo perdido, yo me largo!" ) );
    CAR_penalizar( area, sMsg );
    AMB_log( area, "carreta rota: fallo (" + sMsg + ")" );
    CAR_limpiar( area, FALSE );
}

string CAR_nombreCiudad( int n );
string CAR_nombreCiudad( int n ) {
    switch( n ) {
        case 1: return "Benzor";
        case 2: return "Brosna";
        case 3: return "Tobaro";
        case 4: case 5: return "Trommel";
        case 6: return "Bria";
        case 7: return "Ornal";
        case 8: return "Sholo";
    }
    return "Benzor";
}

// Un solo recorrido del grafo de areas (qst_vec) para las 8 ciudades. Con QST_camino ciudad por ciudad el juego
// se trababa unos segundos al terminar la carga.
int CAR_ciudadCercana( object area );
int CAR_ciudadCercana( object area ) {
    if( GetLocalInt( area, "RDOcobro" ) )
        return GetLocalInt( area, "RDOcobro" ); // ya calculada (scripts/caminos.py del skill)
    object oMod = GetModule();
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS car_bfs(ref TEXT PRIMARY KEY, d INTEGER);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "DELETE FROM car_bfs;" ) );
    sqlquery q = SqlPrepareQueryObject( oMod, "INSERT INTO car_bfs(ref, d) VALUES(@r, 0);" );
    SqlBindString( q, "@r", GetResRef( area ) );
    SqlStep( q );
    int d;
    for( d = 1; d <= 30; d++ ) {
        q = SqlPrepareQueryObject( oMod, "INSERT OR IGNORE INTO car_bfs(ref, d) SELECT v.b, @d FROM car_bfs f JOIN qst_vec v ON v.a = f.ref WHERE f.d = @d - 1;" );
        SqlBindInt( q, "@d", d );
        SqlStep( q );
    }
    int n, nMejor = 1, nDist = 1000;
    for( n = 1; n <= 8; n++ ) {
        object a = QST_msjAreaDe( n );
        if( !GetIsObjectValid( a ) )
            continue;
        q = SqlPrepareQueryObject( oMod, "SELECT d FROM car_bfs WHERE ref = @r;" );
        SqlBindString( q, "@r", GetResRef( a ) );
        if( !SqlStep( q ) )
            continue;
        d = SqlGetInt( q, 0 );
        if( d > 0 && d < nDist ) {
            nDist = d;
            nMejor = n;
        }
    }
    return nMejor;
}

void CAR_tabla();
void CAR_tabla() {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_car_pago(clave TEXT PRIMARY KEY, ciudad INTEGER NOT NULL, xp INTEGER NOT NULL);" ) );
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_car_cr(clave TEXT PRIMARY KEY, cr INTEGER NOT NULL);" ) );
}

// (12/2026) Quien salvo a quien: el mercader tal cual era (nombre y aspecto), para una mision futura en la que vuelve
// a pedir ayuda. Tabla qst_car_salvado, una fila por PJ y carreta.
void CAR_tablaSalvado();
void CAR_tablaSalvado() {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_car_salvado(clave TEXT, sid TEXT, nombre TEXT, cr INTEGER, cuando INTEGER, npc BLOB, PRIMARY KEY(clave, sid));" ) );
}

void CAR_recordar( object pc, object npc, string sId, int nCr );
void CAR_recordar( object pc, object npc, string sId, int nCr ) {
    CAR_tablaSalvado();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_car_salvado(clave, sid, nombre, cr, cuando, npc) VALUES(@k, @s, @n, @c, @t, @o);" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    SqlBindString( q, "@s", sId );
    SqlBindString( q, "@n", GetName( npc ) );
    SqlBindInt( q, "@c", nCr );
    SqlBindInt( q, "@t", QST_ahora() );
    SqlBindObject( q, "@o", npc );
    SqlStep( q );
}

// El ultimo que salvo este PJ, recreado en 'l'; OBJECT_INVALID si no hay ninguno
object CAR_salvado( object pc, location l );
object CAR_salvado( object pc, location l ) {
    CAR_tablaSalvado();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT npc FROM qst_car_salvado WHERE clave = @k ORDER BY cuando DESC LIMIT 1;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    if( !SqlStep( q ) )
        return OBJECT_INVALID;
    return SqlGetObject( q, 0, l );
}

void CAR_exito( object area );
void CAR_exito( object area ) {
    CAR_trabar( area, FALSE );
    int nSalvadas = CAR_cuantas( area, CAR_CARGADA );
    int nXp = CAR_XP_BASE + CAR_XP_COSA * nSalvadas;
    int nCiudad = CAR_ciudadCercana( area );
    string sCiudad = CAR_nombreCiudad( nCiudad );
    object npc = GetLocalObject( area, "CARnpc" );
    object pc = GetFirstPC();
    CAR_tabla();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && !GetIsDM( pc ) ) {
            // si ya tenia un pago sin cobrar, se suma
            sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT INTO qst_car_pago(clave, ciudad, xp) VALUES(@k, @c, @x) ON CONFLICT(clave) DO UPDATE SET ciudad = @c, xp = xp + @x;" );
            SqlBindString( q, "@k", QST_clave( pc ) );
            SqlBindInt( q, "@c", nCiudad );
            SqlBindInt( q, "@x", nXp );
            SqlStep( q );
            q = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_car_cr(clave, cr) VALUES(@k, @c);" );
            SqlBindString( q, "@k", QST_clave( pc ) );
            SqlBindInt( q, "@c", GetLocalInt( area, "CARgrupo" ) ); // para el regateo al cobrar
            SqlStep( q );
            SendMessageToPC( pc, "Carreta salvada con " + IntToString( nSalvadas ) + " de " + IntToString( CAR_COSAS ) + " cosas. Cobra tu recompensa en " + sCiudad + "." );
        }
        pc = GetNextPC();
    }
    int i;
    for( i = 0; i < 5; i++ )
        CAR_liberar( CAR_trabajador( area, i ) );
    pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && !GetIsDM( pc ) )
            CAR_recordar( pc, npc, GetLocalString( area, "CARid" ), GetLocalInt( area, "CARgrupo" ) );
        pc = GetNextPC();
    }
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, SpeakString( "¡Lista! Los espero en " + sCiudad + " para darles la recompensa." ) );
    AMB_log( area, "carreta rota: salvada, " + IntToString( nSalvadas ) + " cosas, se cobra en " + sCiudad );
    AssignCommand( area, DelayCommand( 6.0, CAR_limpiar( area, TRUE ) ) );
}

// Lo que le deben a este PJ en la ciudad donde esta (XP), 0 si nada
int CAR_pendiente( object pc );
int CAR_pendiente( object pc ) {
    int nAqui = QST_msjCiudadDe( GetArea( pc ) );
    if( !nAqui || GetIsDM( pc ) )
        return 0;
    CAR_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT ciudad, xp FROM qst_car_pago WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    if( !SqlStep( q ) || CAR_nombreCiudad( SqlGetInt( q, 0 ) ) != CAR_nombreCiudad( nAqui ) )
        return 0;
    return SqlGetInt( q, 1 );
}

// El unico pagador del area: llama a los que faltan cobrar y se va cuando no queda ninguno
void CAR_pagadorPulso( object npc, int n );
void CAR_pagadorPulso( object npc, int n ) {
    if( !GetIsObjectValid( npc ) )
        return;
    object area = GetArea( npc );
    object pc = GetFirstPC();
    object oMejor = OBJECT_INVALID;
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && CAR_pendiente( pc ) &&
            ( !GetIsObjectValid( oMejor ) || GetDistanceBetween( npc, pc ) < GetDistanceBetween( npc, oMejor ) ) )
            oMejor = pc;
        pc = GetNextPC();
    }
    if( !GetIsObjectValid( oMejor ) ) {
        AssignCommand( npc, SpeakString( "¡Gracias de nuevo! Que los caminos les sean leves." ) );
        DeleteLocalObject( area, "CARpagador" );
        DestroyObject( npc, 6.0 );
        return;
    }
    if( !RDO_hablando( npc ) ) {
        if( GetDistanceBetween( npc, oMejor ) > 3.0 )
            AssignCommand( npc, ActionForceMoveToObject( oMejor, TRUE, 2.0, 8.0 ) );
        if( n % 5 == 0 ) {
            // (12/2026) como en las demas misiones: segun la fama y el disfraz (la tirada, una vez por PJ)
            string sVar = "CARtrato" + GetObjectUUID( oMejor );
            int nForma = GetLocalInt( npc, sVar ) - 1;
            if( nForma < 0 ) {
                nForma = QST_formaDeLlamar( oMejor, npc );
                SetLocalInt( npc, sVar, nForma + 1 );
            }
            AssignCommand( npc, SpeakString( "¡" + QST_tratamiento( oMejor, nForma ) + "! Lo de la carreta: háblame y te doy lo prometido." ) );
        }
    }
    DelayCommand( 3.0, CAR_pagadorPulso( npc, n + 1 ) );
}

// Desde QST_heartbeatPJ, cada 6 s
void CAR_pulsoPj( object pc );
void CAR_pulsoPj( object pc ) {
    object area = GetArea( pc );
    // el objeto de la carga sin nada a cuestas (se desconecto cargando): sobra
    if( !GetLocalInt( pc, "CARlleva" ) && GetIsObjectValid( GetItemPossessedBy( pc, CAR_ITEM ) ) )
        CAR_quitarItem( pc );
    if( GetIsDead( pc ) || GetIsInCombat( pc ) || !CAR_pendiente( pc ) || GetIsObjectValid( GetLocalObject( area, "CARpagador" ) ) )
        return;
    location lAca = Location_createRelative( GetLocation( pc ), 3.0, 0.0, 180.0 );
    object npc = CAR_salvado( pc, lAca ); // el mismo al que salvo
    if( GetIsObjectValid( npc ) )
        ChangeToStandardFaction( npc, STANDARD_FACTION_MERCHANT );
    else {
        npc = CreateObject( OBJECT_TYPE_CREATURE, AMB_MERCADER, lAca );
        SetName( npc, "Mercader de la carreta" );
    }
    if( !GetIsObjectValid( npc ) )
        return;
    AMB_sinIA( npc, "qst_car_pago" );
    SetPlotFlag( npc, TRUE );
    SetLocalObject( area, "CARpagador", npc );
    DelayCommand( 2.0, CAR_pagadorPulso( npc, 0 ) ); // recien creado el cliente no muestra lo que dice
}

// CD del regateo: 10 + CR de la carreta, como en las demas misiones
int CAR_cdRegateo( object pc );
int CAR_cdRegateo( object pc ) {
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT cr FROM qst_car_cr WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    return 10 + ( SqlStep( q ) ? SqlGetInt( q, 0 ) : GetHitDice( pc ) );
}

// Clic en el pagador (qst_car_pago)
void CAR_cobroHablar( object pc, object npc );
void CAR_cobroHablar( object pc, object npc ) {
    if( !GetIsPC( pc ) )
        return;
    if( !CAR_pendiente( pc ) ) {
        AssignCommand( npc, SpeakString( "A ti no te debo nada, amigo." ) );
        return;
    }
    int nVieja = NuiFindWindow( pc, "qst_carp" );
    if( nVieja != 0 )
        NuiDestroy( pc, nVieja );
    json col = JsonArrayInsert( JsonArray(), NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ),
        QST_texto( "¡Ahí están! Sin ustedes no llegaba con la carga.\n\nAquí tienen lo prometido. Se lo han ganado.", 410.0, 200.0 ) ) ) );
    col = QST_botonesRegateo( col, "car_cobrar_", CAR_cdRegateo( pc ) );
    SetLocalObject( pc, "CARpaga", npc );
    NuiCreate( pc, NuiWindow( NuiCol( col ), JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_carp" );
    RDO_gestoHablar( npc, pc, "qst_carp" );
}

// Opcion: 0 gracias, 1 persuadir, 2 enganar, 3 intimidar (mismas reglas que QST_entregar)
void CAR_cobrar( object pc, int nOpcion );
void CAR_cobrar( object pc, int nOpcion ) {
    int nXp = CAR_pendiente( pc );
    if( !nXp )
        return;
    int nCd = CAR_cdRegateo( pc );
    sqlquery d = SqlPrepareQueryCampaign( QST_DB, "DELETE FROM qst_car_pago WHERE clave = @k;" );
    SqlBindString( d, "@k", QST_clave( pc ) );
    SqlStep( d );
    int nBonoOro = QST_regatear( pc, nOpcion, nCd, nXp );
    Experience_dar( pc, nXp );
    QST_sumarFama( pc, nXp );
    int nOro = QST_oroDeXp( nXp );
    nOro += nOro * nBonoOro / 100;
    GiveGoldToCreature( pc, nOro );
    CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
    SendMessageToPC( pc, "Recompensa de la carreta: " + IntToString( nXp ) + " de experiencia y " + IntToString( nOro ) + " de oro." );
    QST_sumarFama( pc, GetLocalInt( pc, "QSTregFama" ) );
    AssignCommand( GetLocalObject( pc, "CARpaga" ), SpeakString( GetLocalString( pc, "QSTregDice" ) ) );
}

/////////////////////////////////////// pulso //////////////////////////////////////////

/////////////////////////////////////// rechazo y huida //////////////////////////////////////////

// Sin IA: que no vuelvan a pelear mientras huyen o esperan
void CAR_apagar( object o );
void CAR_apagar( object o ) {
    SetCommandable( TRUE, o );
    CAR_liberar( o );
    int nEv;
    for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
        SetEventScript( o, nEv, "" );
    AssignCommand( o, ClearAllActions( TRUE ) );
}

// Los PJ que cargan algo lo sueltan donde estan
void CAR_soltarPJ( object area );
void CAR_soltarPJ( object area ) {
    int i;
    for( i = 0; i < CAR_COSAS; i++ )
        if( GetLocalInt( area, CAR_k( i ) + "e" ) == CAR_LLEVADA && GetIsPC( GetLocalObject( area, CAR_k( i ) + "p" ) ) )
            CAR_soltar( area, i );
}

// Queda algun PJ (vivo o caido) en el area
int CAR_hayPJ( object area );
int CAR_hayPJ( object area ) {
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area && !GetIsDM( pc ) )
            return TRUE;
        pc = GetNextPC();
    }
    return FALSE;
}

// Saca la escena sin humo ni despedida (huida o matanza): las cosas desaparecen, la carreta queda nDura segundos
void CAR_cerrarEscena( object area, int nDura );
void CAR_cerrarEscena( object area, int nDura ) {
    int k;
    for( k = 0; k < CAR_COSAS; k++ ) {
        object p = GetLocalObject( area, CAR_k( k ) + "p" );
        if( GetIsObjectValid( p ) ) {
            DeleteLocalInt( p, "CARlleva" );
            CAR_frenado( p, FALSE, 0 );
        }
        CAR_quitar( GetLocalObject( area, CAR_k( k ) + "o" ) );
        DeleteLocalObject( area, CAR_k( k ) + "o" );
        DeleteLocalObject( area, CAR_k( k ) + "p" );
        DeleteLocalObject( area, CAR_k( k ) + "r" );
        DeleteLocalInt( area, CAR_k( k ) + "e" );
    }
    int n = GetLocalInt( area, "CARen" );
    for( k = 0; k < n; k++ ) // los atacantes se quedan: los limpia el RandomSpawn como a cualquier spawn
        DeleteLocalObject( area, "CARe" + IntToString( k ) );
    DeleteLocalInt( area, "CARen" );
    object oCarreta = GetLocalObject( area, "CARcarreta" );
    SetPlotFlag( oCarreta, FALSE );
    SetUseableFlag( oCarreta, FALSE );
    DestroyObject( oCarreta, IntToFloat( nDura ) );
    DeleteLocalString( area, "CARid" );
    DeleteLocalObject( area, "CARnpc" );
    DeleteLocalObject( area, "CARcarreta" );
    QST_deshacerZona( area, FALSE );
}

string CAR_frasePanico( int n );
string CAR_frasePanico( int n ) {
    switch( n ) {
        case 0: return "¡Ya basta! ¡Es demasiado!";
        case 1: return "¡Son demasiados! ¡Corran!";
        case 2: return "¡No pienso morir por unos barriles!";
        case 3: return "¡Sálvese quien pueda!";
        case 4: return "¡Que se queden con todo!";
        case 5: return "¡No me pagan para esto!";
        case 6: return "¡Vienen de todas partes!";
        case 7: return "¡Dioses, ayúdennos! ¡Huyan!";
        case 8: return "¡Se acabó, yo me largo!";
    }
    return "¡Quiero volver con mi familia!";
}

// Mercader y guardias huyen gritando, cada uno para un lado, y se pierde fama
void CAR_huir( object area );
void CAR_huir( object area ) {
    CAR_trabar( area, FALSE );
    object npc = GetLocalObject( area, "CARnpc" );
    location lCentro = GetLocation( GetLocalObject( area, "CARcarreta" ) );
    int i, nFrase = Random( 10 );
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( !GetIsObjectValid( w ) )
            continue;
        CAR_apagar( w );
        CAR_frenado( w, FALSE, 0 );
        float fAng = 72.0 * IntToFloat( i );
        vector v = GetPositionFromLocation( lCentro ) + Vector( 40.0 * cos( fAng ), 40.0 * sin( fAng ), 0.0 );
        AssignCommand( w, SpeakString( CAR_frasePanico( ( nFrase + 3 * i ) % 10 ) ) );
        AssignCommand( w, ActionMoveToLocation( Location( area, v, fAng ), TRUE ) );
        SetPlotFlag( w, FALSE );
        SetImmortal( w, TRUE );
        AssignCommand( w, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( w, 7.0 );
    }
    CAR_penalizar( area, "Los de la carreta huyeron: no pudiste protegerlos." );
    AMB_log( area, "carreta rota: huyeron en panico" );
    CAR_soltarPJ( area );
    SetLocalInt( area, "CARfase", 4 ); // la carreta y las cosas quedan hasta que salgan del area
}

// Rechazaron la ayuda y ya no miran: se oye el grito y mueren todos (quedan los cuerpos y la carreta)
void CAR_matanza( object area );
void CAR_matanza( object area ) {
    CAR_trabar( area, FALSE );
    SetLocalInt( area, "CARfase", 4 );
    int nCr = GetLocalInt( area, "CARgrupo" );
    int i;
    for( i = 0; i < 6; i++ )
        CAR_crearEnemigo( area, nCr, nCr - 3, nCr - 1, FALSE );
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetLocalString( pc, "CARvio" ) == GetLocalString( area, "CARid" ) ) {
            SendMessageToPC( pc, "A lo lejos se oye un grito: ¡¡AAAHHH!! Abandonaste a los de la carreta, y han muerto." );
            AssignCommand( pc, PlaySound( "as_pl_screamm1" ) );
        }
        pc = GetNextPC();
    }
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( !GetIsObjectValid( w ) )
            continue;
        if( i == 0 )
            AssignCommand( w, SpeakString( "¡¡AAAHHH!!", TALKVOLUME_SHOUT ) );
        CAR_apagar( w );
        SetPlotFlag( w, FALSE );
        SetImmortal( w, FALSE );
        AssignCommand( w, SetIsDestroyable( FALSE, FALSE, FALSE ) ); // quedan los cuerpos
        ApplyEffectToObject( DURATION_TYPE_INSTANT, SupernaturalEffect( EffectDeath( FALSE, FALSE ) ), w );
    }
    AMB_log( area, "carreta rota: rechazada, murieron todos" );
}

/////////////////////////////////////// ofrecimiento //////////////////////////////////////////

void CAR_ofrecer( object pc, object npc );
void CAR_ofrecer( object pc, object npc ) {
    object area = GetArea( npc );
    if( GetLocalInt( area, "CARfase" ) != 0 || GetLocalObject( area, "CARnpc" ) != npc || GetIsDM( pc ) )
        return;
    int nVieja = NuiFindWindow( pc, "qst_car" );
    if( nVieja != 0 )
        NuiDestroy( pc, nVieja );
    json col = JsonArray();
    string sPedido = GetLocalString( npc, "CARpedido" ); // el mismo cada vez que le hablan
    if( sPedido == "" ) {
        string q = CAR_perseguidores( area );
        sPedido = CAR_una(
            "Nos venía persiguiendo un grupo de " + q + " y los caballos salieron corriendo. Puedo activar una contingencia, " +
                "pero necesito tiempo... ¡y ya los oigo venir! ¡Por favor, ayúdennos!",
            "¡Menos mal que alguien aparece! Unos " + q + " nos pisan los talones, se partió la rueda y los caballos huyeron " +
                "espantados. Tengo un plan de emergencia, pero lleva un rato. ¡Cúbrannos, se los ruego!",
            "Escuchen, no hay tiempo: una banda de " + q + " nos sigue desde hace horas. Perdimos los caballos, pero guardo un " +
                "truco para estos casos. Solo necesito que me los quiten de encima. ¡Ya vienen!" ) +
            " Les pagaré bien.";
        SetLocalString( npc, "CARpedido", sPedido );
    }
    json txt = NuiText( JsonString( sPedido ), FALSE, NUI_SCROLLBARS_AUTO );
    col = JsonArrayInsert( col, NuiHeight( txt, 140.0 ) );
    json fila = JsonArray();
    fila = JsonArrayInsert( fila, NuiSpacer() );
    fila = JsonArrayInsert( fila, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Ayudarlos" ) ), "car_si" ), 130.0 ), 35.0 ) );
    fila = JsonArrayInsert( fila, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Seguir mi camino" ) ), "car_no" ), 160.0 ), 35.0 ) );
    fila = JsonArrayInsert( fila, NuiSpacer() );
    col = JsonArrayInsert( col, NuiRow( fila ) );
    json win = NuiWindow( NuiCol( col ), JsonString( "Carreta rota" ), NuiRect( -1.0, -1.0, 400.0, 240.0 ),
        JsonBool( FALSE ), JsonNull(), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    SetLocalObject( pc, "CARofrece", npc );
    NuiCreate( pc, win, "qst_car" );
}

// Desde qst_nui
void CAR_onNui();
void CAR_onNui() {
    object pc = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( pc, nTok ) == "qst_carp" && NuiGetEventType() == "click" ) {
        string sElem = NuiGetEventElement();
        if( GetStringLeft( sElem, 11 ) == "car_cobrar_" ) {
            int nOpcion = StringToInt( GetStringRight( sElem, 1 ) );
            NuiDestroy( pc, nTok );
            CAR_cobrar( pc, nOpcion );
        }
        return;
    }
    if( NuiGetWindowId( pc, nTok ) != "qst_car" || NuiGetEventType() != "click" )
        return;
    string sBoton = NuiGetEventElement();
    if( sBoton != "car_si" && sBoton != "car_no" )
        return;
    NuiDestroy( pc, nTok );
    object npc = GetLocalObject( pc, "CARofrece" );
    object area = GetArea( npc );
    if( !GetIsObjectValid( npc ) || GetArea( pc ) != area || GetLocalInt( area, "CARfase" ) != 0 )
        return;
    SetLocalInt( area, "CARseg", 0 );
    if( sBoton == "car_si" ) {
        SetLocalInt( area, "CARfase", 1 );
        SetLocalObject( area, "CARamo", pc );
        CAR_dominar( area );
        CAR_dice( npc, CAR_una( "¡Gracias! Yo preparo la contingencia. ¡Atentos, que ahí vienen!",
            "¡Benditos sean! Manténganlos lejos de mí mientras trabajo.",
            "¡Eso es! Ustedes a las armas, nosotros a la rueda. ¡Rápido!" ) );
    }
    else {
        SetLocalInt( area, "CARfase", 3 );
        AssignCommand( npc, SpeakString( "¡No nos dejen así, por favor...!" ) );
    }
}

// Mataron al mercader: los guardias salen corriendo; la carreta y las cosas quedan hasta que no haya PJ en el area (fase 4)
void CAR_sinLider( object area );
void CAR_sinLider( object area ) {
    CAR_trabar( area, FALSE );
    location lCentro = GetLocation( GetLocalObject( area, "CARcarreta" ) );
    int i, nFrase = Random( 10 );
    CAR_soltarPJ( area );
    for( i = 1; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( !GetIsObjectValid( w ) )
            continue;
        int k = GetLocalInt( w, "CARlleva" ) - 1;
        if( k >= 0 )
            CAR_soltar( area, k );
        CAR_apagar( w );
        float fAng = 72.0 * IntToFloat( i );
        vector v = GetPositionFromLocation( lCentro ) + Vector( 40.0 * cos( fAng ), 40.0 * sin( fAng ), 0.0 );
        AssignCommand( w, SpeakString( CAR_frasePanico( ( nFrase + 3 * i ) % 10 ) ) );
        AssignCommand( w, ActionMoveToLocation( Location( area, v, fAng ), TRUE ) );
        SetPlotFlag( w, FALSE );
        SetImmortal( w, TRUE );
        AssignCommand( w, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( w, 7.0 );
    }
    CAR_penalizar( area, "El mercader murió: la carreta se ha perdido." );
    AMB_log( area, "carreta rota: murio el mercader, los guardias huyen" );
    SetLocalInt( area, "CARsigue", TRUE ); // los atacantes siguen con el pulso
    SetLocalInt( area, "CARfase", 4 );
}

// Cada segundo. OBJECT_SELF = area.
void CAR_pulso( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "CARid" ) != sId )
        return;
    object npc = GetLocalObject( area, "CARnpc" );
    int nFase = GetLocalInt( area, "CARfase" ); // 0 ofrece, 1 ataque, 2 terminado, 3 rechazado
    CAR_trabar( area, FALSE );
    if( nFase == 2 )
        return;
    if( nFase == 4 ) { // terminado sin exito: la escena se limpia cuando no queda ningun PJ en el area
        if( !CAR_hayPJ( area ) ) {
            int c;
            for( c = 0; c < 5; c++ ) { // cuerpos
                object w = c == 0 ? npc : GetLocalObject( area, "QSTc" + IntToString( c - 1 ) );
                if( !GetIsObjectValid( w ) )
                    continue;
                AssignCommand( w, SetIsDestroyable( TRUE, FALSE, FALSE ) );
                SetPlotFlag( w, FALSE );
                DestroyObject( w, 0.5 );
            }
            CAR_cerrarEscena( area, 0 );
            return;
        }
        AssignCommand( area, DelayCommand( 1.0, CAR_pulso( sId ) ) );
        int j;
        for( j = 0; GetLocalInt( area, "CARsigue" ) && j < GetLocalInt( area, "CARen" ); j++ ) { // los ladrones se llevan lo que puedan
            object e = GetLocalObject( area, "CARe" + IntToString( j ) );
            if( !GetIsObjectValid( e ) || GetIsDead( e ) ) {
                int k = GetLocalInt( e, "CARlleva" ) - 1;
                if( k >= 0 && GetLocalObject( area, CAR_k( k ) + "p" ) == e )
                    CAR_soltar( area, k );
            }
            else if( GetLocalInt( e, "CARladron" ) )
                CAR_ladron( area, e );
            else
                CAR_atacante( area, e );
        }
        return;
    }
    if( !GetIsObjectValid( npc ) || GetIsDead( npc ) ) {
        CAR_sinLider( area );
        AssignCommand( area, DelayCommand( 1.0, CAR_pulso( sId ) ) );
        return;
    }
    int nVacio = GetIsObjectValid( CAR_pjCercano( area, npc ) ) ? 0 : GetLocalInt( area, "CARvacio" ) + 1;
    SetLocalInt( area, "CARvacio", nVacio );
    AssignCommand( area, DelayCommand( 1.0, CAR_pulso( sId ) ) );
    AssignCommand( area, DelayCommand( 0.1, CAR_trabar( area, TRUE ) ) ); // despues de las ordenes de este pulso
    int nSeg = GetLocalInt( area, "CARseg" ) + 1;
    SetLocalInt( area, "CARseg", nSeg );

    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && !GetIsDM( m ) ) {
            if( nFase != 3 )
                SetLocalString( m, "CARvio", sId ); // estuvo en esta carreta
            if( nFase == 0 ) { // CR = nivel de la party presente (con fantasmas), con tope; si llegan mas, sube
                int nParty = CAR_nivelParty( m, area );
                if( nParty > CAR_NIVEL_MAX )
                    nParty = CAR_NIVEL_MAX;
                if( nParty > GetLocalInt( area, "CARgrupo" ) )
                    SetLocalInt( area, "CARgrupo", nParty );
            }
        }
        m = GetNextPC();
    }

    if( nFase == 0 ) {
        object pc = CAR_pjCercano( area, npc );
        if( !GetLocalInt( area, "CARllamo" ) && GetIsObjectValid( pc ) && GetDistanceBetween( npc, pc ) <= CAR_DIST_EMPIEZA ) {
            SetLocalInt( area, "CARllamo", TRUE );
            AssignCommand( npc, SpeakString( "¡Por favor, ayúdanos! ¡Ven, habla conmigo!" ) ); // la ventana solo con clic
        }
        else if( nSeg > 600 || nVacio > 90 )
            CAR_limpiar( area, FALSE );
        return;
    }
    if( nFase == 3 ) { // cuando ya nadie los ve
        int bVisto = FALSE;
        object pc = GetFirstPC();
        while( GetIsObjectValid( pc ) ) {
            if( GetArea( pc ) == area && !GetIsDM( pc ) && GetDistanceBetween( npc, pc ) < CAR_LEJOS )
                bVisto = TRUE;
            pc = GetNextPC();
        }
        if( !bVisto )
            CAR_matanza( area );
        return;
    }

    if( nVacio > 30 ) {
        CAR_fallar( area, "Abandonaron la carreta." );
        return;
    }
    // cosas que llevaba alguien que murio o se fue
    int k;
    for( k = 0; k < CAR_COSAS; k++ ) {
        if( GetLocalInt( area, CAR_k( k ) + "e" ) != CAR_LLEVADA )
            continue;
        object p = GetLocalObject( area, CAR_k( k ) + "p" );
        if( !GetIsObjectValid( p ) || GetIsDead( p ) || GetArea( p ) != area )
            CAR_soltar( area, k );
        else
            SetLocalLocation( area, CAR_k( k ) + "l", GetLocation( p ) );
    }

    CAR_dominar( area );
    CAR_sinComportamiento( area );
    int bArreglada = GetLocalInt( area, "CARarreglada" );
    int nOleadas = GetLocalInt( area, "CARoleadas" );
    if( nOleadas < CAR_OLEADAS_MAX && nSeg >= ( nOleadas ? GetLocalInt( area, "CARproxima" ) : CAR_PRIMERA )
        && ( nOleadas < CAR_OLEADAS_MIN || !bArreglada ) ) {
        nOleadas++;
        SetLocalInt( area, "CARoleadas", nOleadas );
        SetLocalInt( area, "CARolaSeg", nSeg );
        SetLocalInt( area, "CARproxima", nSeg + CAR_PLAZO + CAR_RESPIRO );
        DeleteLocalInt( area, "CARlimpia" );
        DeleteLocalInt( area, "CARescapo" );
        CAR_oleada( area, nOleadas );
    }

    int i, nTrabajan = 0;
    for( i = 0; i < 5; i++ ) {
        object w = CAR_trabajador( area, i );
        if( GetIsObjectValid( w ) )
            nTrabajan += CAR_defensor( area, w, i, bArreglada );
    }
    // solo se arregla sin enemigos cerca: cuanto antes limpian la oleada, mas avanza
    object oPelea = CAR_enemigo( area, GetLocalObject( area, "CARcarreta" ), FALSE );
    if( !bArreglada && nTrabajan > 0 &&
        ( !GetIsObjectValid( oPelea ) || GetDistanceBetween( oPelea, GetLocalObject( area, "CARcarreta" ) ) > CAR_PELEA ) ) {
        float fAntes = GetLocalFloat( area, "CARavance" );
        float fAhora = fAntes + 1.0 / IntToFloat( CAR_ARREGLO + CAR_ARREGLO_FALTA * ( 5 - nTrabajan ) );
        SetLocalFloat( area, "CARavance", fAhora );
        if( fAhora >= 1.0 ) {
            SetLocalInt( area, "CARarreglada", TRUE );
            SetObjectVisualTransform( GetLocalObject( area, "CARcarreta" ), OBJECT_VISUAL_TRANSFORM_ROTATE_X, 0.0 );
            CAR_dice( npc, CAR_una( "¡La contingencia funcionó, la rueda ya está! ¡Carguen todo, rápido!",
                "¡Listo, aguanta! ¡Todo arriba, antes de que vuelvan!", "¡Rueda firme! ¡A cargar, que nos vamos!" ) );
            DelayCommand( 2.0, CAR_diceGuardia( area, CAR_una( "¡Vamos, vamos, las cajas arriba!",
                "¡Ya era hora! ¡Muevan esos barriles!", "¡Yo cargo, ustedes cubran!" ) ) );
            CAR_aviso( area, "La carreta está arreglada: hay que cargar las cosas." );
            for( i = 0; i < 5; i++ ) { // todos dejan lo que hacian y van a cargar
                object w = CAR_trabajador( area, i );
                if( GetIsObjectValid( w ) )
                    AssignCommand( w, ClearAllActions( TRUE ) );
            }
        }
        else if( FloatToInt( fAntes * 4.0 ) != FloatToInt( fAhora * 4.0 ) ) {
            int nCuarto = FloatToInt( fAhora * 4.0 );
            CAR_aviso( area, "Arreglo de la carreta: " + IntToString( 25 * nCuarto ) + " %." );
            string sM, sG;
            if( nCuarto == 1 ) {
                sM = CAR_una( "Ya tengo las piezas. ¡Denme más tiempo!", "Primer paso hecho. ¡Sigan así!",
                    "El eje resiste. Falta bastante todavía..." );
                sG = CAR_una( "¡Sostengan el eje, que se vence!", "Pásame la cuña. ¡Esa no, la otra!",
                    "Esta rueda está hecha pedazos..." );
            }
            else if( nCuarto == 2 ) {
                sM = CAR_una( "¡Vamos por la mitad!", "La contingencia está tomando forma. ¡Aguanten!",
                    "Mitad del trabajo. ¡No aflojen ahora!" );
                sG = CAR_una( "¡Levanten la carreta a la de tres!", "¡Martillo! ¿Quién tiene el martillo?",
                    "Encaja, encaja... ¡casi!" );
            }
            else {
                sM = CAR_una( "¡Ya casi está! ¡Un poco más!", "¡Solo falta asegurar la rueda!",
                    "¡Un momento más y nos vamos de aquí!" );
                sG = CAR_una( "¡Ajusten la clavija, rápido!", "¡Ya entró! Falta trabarla.",
                    "¡Sujeten fuerte, que la estoy calzando!" );
            }
            CAR_dice( npc, sM );
            DelayCommand( 2.0, CAR_diceGuardia( area, sG ) );
        }
    }

    int n = GetLocalInt( area, "CARen" );
    int nVivos = 0;
    for( i = 0; i < n; i++ ) {
        object e = GetLocalObject( area, "CARe" + IntToString( i ) );
        if( !GetIsObjectValid( e ) || GetIsDead( e ) )
            continue;
        nVivos++;
        if( GetLocalInt( e, "CARladron" ) )
            CAR_ladron( area, e );
        else
            CAR_atacante( area, e );
    }
    // oleada limpia: un respiro y llega la siguiente; si fue rapido, el arreglo avanza de golpe
    if( nOleadas > 0 && nVivos == 0 && !GetLocalInt( area, "CARlimpia" ) ) {
        SetLocalInt( area, "CARlimpia", TRUE );
        if( GetLocalInt( area, "CARproxima" ) > nSeg + CAR_RESPIRO )
            SetLocalInt( area, "CARproxima", nSeg + CAR_RESPIRO );
        if( !bArreglada && !GetLocalInt( area, "CARescapo" ) && nSeg - GetLocalInt( area, "CARolaSeg" ) <= CAR_RAPIDO ) {
            float fAvance = GetLocalFloat( area, "CARavance" ) + CAR_PREMIO;
            SetLocalFloat( area, "CARavance", fAvance );
            CAR_aviso( area, "¡Rápidos! La carreta adelanta: arreglo al " +
                IntToString( fAvance < 1.0 ? FloatToInt( fAvance * 100.0 ) : 100 ) + " %." );
        }
    }

    int bNadaSuelto = CAR_cuantas( area, CAR_SUELO ) + CAR_cuantas( area, CAR_LLEVADA ) == 0;
    bArreglada = GetLocalInt( area, "CARarreglada" );
    // no espera a limpiar la oleada: arreglada y cargada, se va
    if( bArreglada && nOleadas >= CAR_OLEADAS_MIN && ( bNadaSuelto || nSeg >= CAR_LIMITE ) ) {
        SetLocalInt( area, "CARfase", 2 );
        CAR_exito( area );
    }
    else {
        if( nVivos > 0 && nSeg >= CAR_LIMITE )
            CAR_huir( area );
        else if( nSeg >= CAR_LIMITE )
            CAR_fallar( area, "Se acabó el tiempo y la carreta queda abandonada." );
    }
}

// El PJ usa el objeto de la carga (qst_car_item): la deja en el suelo, donde esta
void CAR_usarItem( object pc );
void CAR_usarItem( object pc ) {
    object area = GetArea( pc );
    int k = GetLocalInt( pc, "CARlleva" ) - 1;
    if( k >= 0 && GetLocalString( area, "CARid" ) != "" && GetLocalObject( area, CAR_k( k ) + "p" ) == pc ) {
        CAR_soltar( area, k );
        SendMessageToPC( pc, "Dejas la carga en el suelo." );
        return;
    }
    DeleteLocalInt( pc, "CARlleva" );
    CAR_frenado( pc, FALSE, 0 ); // resto de una carreta que ya no esta
}

// Clic en una cosa o en la carreta (qst_car_obj)
void CAR_usar( object o, object pc );
void CAR_usar( object o, object pc ) {
    object area = GetArea( o );
    if( GetLocalString( area, "CARid" ) == "" || GetLocalInt( area, "CARfase" ) == 4 || !GetIsPC( pc ) || GetIsDead( pc ) )
        return;
    int k = GetLocalInt( pc, "CARlleva" ) - 1;
    if( k >= 0 && ( GetLocalObject( area, CAR_k( k ) + "p" ) != pc || GetLocalInt( area, CAR_k( k ) + "e" ) != CAR_LLEVADA ) )
        k = -1; // resto de una carreta anterior
    int nCosa = GetLocalInt( o, "CARcosa" ) - 1;
    if( nCosa >= 0 ) {
        if( k >= 0 )
            SendMessageToPC( pc, "Ya cargas con algo: déjalo en la carreta." );
        else {
            CAR_levantar( area, pc, nCosa );
            SendMessageToPC( pc, "Pesa muchísimo. Usa la carreta para dejarlo, o el objeto de tu mochila para soltarlo." );
        }
        return;
    }
    if( k >= 0 ) {
        if( GetLocalInt( area, "CARarreglada" ) ) {
            CAR_cargar( area, k );
            SendMessageToPC( pc, "Cargado. Van " + IntToString( CAR_cuantas( area, CAR_CARGADA ) ) + " de " + IntToString( CAR_COSAS ) + "." );
        }
        else {
            CAR_soltar( area, k );
            SendMessageToPC( pc, "Lo dejas junto a la carreta; todavía no se puede cargar." );
        }
        return;
    }
    SendMessageToPC( pc, GetLocalInt( area, "CARarreglada" ) ? "La carreta está lista para cargar." :
        "La rueda está rota. Arreglo: " + IntToString( FloatToInt( GetLocalFloat( area, "CARavance" ) * 100.0 ) ) + " %." );
}

/////////////////////////////////////// armado //////////////////////////////////////////

// Transicion (puerta o disparador con destino) mas cercana a 'l'; OBJECT_INVALID si no hay
object CAR_transicion( object area, location l );
object CAR_transicion( object area, location l ) {
    object oMejor = OBJECT_INVALID;
    float fMejor = 100000.0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        int t = GetObjectType( o );
        if( ( t == OBJECT_TYPE_DOOR || t == OBJECT_TYPE_TRIGGER ) && GetIsObjectValid( GetTransitionTarget( o ) ) ) {
            vector a = GetPosition( o );
            vector b = GetPositionFromLocation( l );
            a.z = b.z;
            float d = VectorMagnitude( a - b );
            if( d < fMejor ) {
                fMejor = d;
                oMejor = o;
            }
        }
        o = GetNextObjectInArea( area );
    }
    return oMejor;
}

// Donde va la cosa k
location CAR_sitioCosa( location lCarreta, int k );
location CAR_sitioCosa( location lCarreta, int k ) {
    float fAng = 60.0 * IntToFloat( k );
    return AMB_enSuelo( lCarreta, CAR_RADIO_COSAS * cos( fAng ), CAR_RADIO_COSAS * sin( fAng ), 0.0 );
}

// TRUE si las 6 cosas quedan dentro del area, en suelo caminable y a la altura de la carreta
int CAR_parejo( location lCarreta );
int CAR_parejo( location lCarreta ) {
    object area = GetAreaFromLocation( lCarreta );
    float fAncho = GetAreaSize( AREA_WIDTH, area ) * 10.0;
    float fAlto = GetAreaSize( AREA_HEIGHT, area ) * 10.0;
    float fBase = GetGroundHeight( lCarreta );
    int k;
    for( k = 0; k < CAR_COSAS; k++ ) {
        location l = CAR_sitioCosa( lCarreta, k );
        vector v = GetPositionFromLocation( l );
        if( v.x < 0.0 || v.y < 0.0 || v.x > fAncho || v.y > fAlto
            || Get2DAString( "surfacemat", "Walk", GetSurfaceMaterial( l ) ) != "1"
            || fabs( GetGroundHeight( l ) - fBase ) > CAR_DESNIVEL )
            return FALSE;
    }
    return TRUE;
}

// Guarda las posiciones de las transiciones del area (CARtr<i>) para medir muchas veces
void CAR_anotarTransiciones( object area );
void CAR_anotarTransiciones( object area ) {
    int n = 0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        int t = GetObjectType( o );
        if( ( t == OBJECT_TYPE_DOOR || t == OBJECT_TYPE_TRIGGER ) && GetIsObjectValid( GetTransitionTarget( o ) ) )
            SetLocalLocation( area, "CARtr" + IntToString( n++ ), GetLocation( o ) );
        o = GetNextObjectInArea( area );
    }
    SetLocalInt( area, "CARtrN", n );
}

// TRUE si se puede caminar en linea recta de 'a' a 'b' (se mira cada 2 m)
int CAR_camino( object area, vector a, vector b );
int CAR_camino( object area, vector a, vector b ) {
    b.z = a.z;
    int n = FloatToInt( VectorMagnitude( b - a ) / 2.0 );
    int i;
    for( i = 1; i < n; i++ ) {
        location l = Location( area, a + ( b - a ) * ( IntToFloat( i ) / IntToFloat( n ) ), 0.0 );
        if( Get2DAString( "surfacemat", "Walk", GetSurfaceMaterial( l ) ) != "1" )
            return FALSE;
    }
    return TRUE;
}

// Busca en todas las direcciones el sitio MAS LEJANO (del PJ y de las transiciones) y lo deja en CARsitio.
// pasada 0: juego normal (todo); 1: sin distancias minimas; 2: sin mirar la altura de las cosas; 3: sin mirar el camino.
int CAR_buscarSitio( object area, object pc, int nPasada );
int CAR_buscarSitio( object area, object pc, int nPasada ) {
    vector p = GetPosition( pc );
    float fAncho = GetAreaSize( AREA_WIDTH, area ) * 10.0;
    float fAlto = GetAreaSize( AREA_HEIGHT, area ) * 10.0;
    int nTr = GetLocalInt( area, "CARtrN" );
    float fMejor = -1.0;
    int g, d, i;
    for( g = 0; g < 12; g++ ) {
        float fAng = GetFacing( pc ) + 30.0 * IntToFloat( g );
        for( d = 0; d < 14; d++ ) {
            float fDist = 15.0 + 5.0 * IntToFloat( d );
            vector v = p + Vector( fDist * cos( fAng ), fDist * sin( fAng ), 0.0 );
            if( v.x < 5.0 || v.y < 5.0 || v.x > fAncho - 5.0 || v.y > fAlto - 5.0 )
                continue;
            location l = Location( area, v, fAng + 180.0 );
            if( Get2DAString( "surfacemat", "Walk", GetSurfaceMaterial( l ) ) != "1" )
                continue;
            v.z = GetGroundHeight( l );
            l = Location( area, v, fAng + 180.0 );
            float fPuntos = fDist;
            float fTr = 1000.0;
            for( i = 0; i < nTr; i++ ) {
                vector t = GetPositionFromLocation( GetLocalLocation( area, "CARtr" + IntToString( i ) ) );
                t.z = v.z;
                if( VectorMagnitude( t - v ) < fTr )
                    fTr = VectorMagnitude( t - v );
            }
            if( fTr < fPuntos )
                fPuntos = fTr;
            if( fPuntos <= fMejor || ( nPasada == 0 && ( fDist < CAR_DIST_PJ || fTr < CAR_DIST_SALIDA ) ) )
                continue;
            if( ( nPasada < 2 && !CAR_parejo( l ) ) || ( nPasada < 3 && !CAR_camino( area, p, v ) ) )
                continue;
            fMejor = fPuntos;
            SetLocalLocation( area, "CARsitio", l );
        }
    }
    return fMejor >= 0.0;
}

// bForzado (/quest 6 2): si no hay un lugar que cumpla todo, afloja las condiciones hasta que salga
int CAR_crear( object area, object pc, int bForzado = FALSE );
int CAR_crear( object area, object pc, int bForzado = FALSE ) {
    location lPc = GetLocation( pc );
    CAR_anotarTransiciones( area );
    int nPasada;
    int bOk = FALSE;
    int k;
    for( nPasada = 0; nPasada < ( bForzado ? 4 : 1 ) && !bOk; nPasada++ )
        bOk = CAR_buscarSitio( area, pc, nPasada );
    if( !bOk ) {
        AMB_log( area, "carreta rota: NO sale, sin lugar parejo y lejos (transiciones a " + IntToString( FloatToInt( CAR_DIST_SALIDA ) ) + " m)" );
        return FALSE;
    }
    location lCarreta = GetLocalLocation( area, "CARsitio" );
    object oSalida = CAR_transicion( area, lCarreta );
    if( bForzado ) {
        vector vD = GetPositionFromLocation( lCarreta ) - GetPosition( pc );
        vD.z = 0.0;
        QST_dbg( pc, "carreta rota: a " + IntToString( FloatToInt( VectorMagnitude( vD ) ) ) + " m tuyos" +
            ( nPasada > 1 ? " (forzada, pasada " + IntToString( nPasada - 1 ) + ")" : "" ) );
    }
    string sId = "CAR" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    int nNivel = CAR_nivelParty( pc, area );
    if( nNivel > CAR_NIVEL_MAX )
        nNivel = CAR_NIVEL_MAX;
    // los guardias son flojos a proposito: CR de los ladrones (grupo -3)
    int n = AMB_crearMercenarios( area, sId, lCarreta, nNivel > 4 ? nNivel - 3 : 1, TRUE );
    if( n < 3 ) {
        AMB_log( area, "carreta rota: NO sale, solo se crearon " + IntToString( n ) + " guardias" );
        QST_deshacerZona( area, TRUE );
        return FALSE;
    }
    object npc = CreateObject( OBJECT_TYPE_CREATURE, AMB_MERCADER, AMB_enSuelo( lCarreta, 2.0, 2.0, 0.0 ), FALSE, "CARmercader" );
    object oCarreta = CreateObject( OBJECT_TYPE_PLACEABLE, AMB_CARRETA, lCarreta );
    if( !GetIsObjectValid( npc ) || !GetIsObjectValid( oCarreta ) ) {
        AMB_log( area, "carreta rota: NO sale, fallo la creacion del mercader o la carreta" );
        DestroyObject( npc );
        DestroyObject( oCarreta );
        QST_deshacerZona( area, TRUE );
        return FALSE;
    }
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        ChangeToStandardFaction( c, STANDARD_FACTION_MERCHANT );
        SetName( c, "Guardia de la carreta" );
        TakeGoldFromCreature( GetGold( c ), c, TRUE );
        int nSlot;
        for( nSlot = 0; nSlot < NUM_INVENTORY_SLOTS; nSlot++ )
            SetDroppableFlag( GetItemInSlot( nSlot, c ), FALSE );
        object it = GetFirstItemInInventory( c );
        while( GetIsObjectValid( it ) ) {
            SetDroppableFlag( it, FALSE );
            it = GetNextItemInInventory( c );
        }
        // sin IA propia (atacaban todo lo que veian): los mueve el pulso
        int nEv;
        for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
            if( nEv != EVENT_SCRIPT_CREATURE_ON_DEATH && nEv != EVENT_SCRIPT_CREATURE_ON_DIALOGUE )
                SetEventScript( c, nEv, "" );
        SetEventScript( c, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "qst_car_bloq" );
        SetLocalInt( c, "RDOsinOrdenes", TRUE ); // x2_def_onconv
        SetListening( c, FALSE ); // no oyen los gritos de ordenes ("sigueme", "ataca")
        AssignCommand( c, ClearAllActions( TRUE ) );
    }
    // nombre propio: es a quien se salva (CAR_recordar)
    SetName( npc, GetGender( npc ) == GENDER_FEMALE ?
        QST_alAzar( "Nerea Valdés|Ilda Montero|Berta Soler|Odalys Ferro|Jimena Rocha|Telma Aranda|Rosaura Pinto|Elvira Camba" ) :
        QST_alAzar( "Aldo Ferrán|Benno Quiroga|Casimiro Vela|Dorian Salcedo|Efraín Moya|Gaspar Ledesma|Ruperto Ibarra|Tadeo Márquez" ) );
    AMB_sinIA( npc, "" );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_car_obj" );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "qst_car_bloq" );
    SetLocalInt( npc, "RDOsinOrdenes", TRUE );
    SetListening( npc, FALSE ); // no oyen los gritos de ordenes ("sigueme", "ataca")
    ChangeToStandardFaction( npc, STANDARD_FACTION_MERCHANT );
    SetLocalString( npc, "AMBid", sId );
    SetLocalInt( npc, "INFcivil", TRUE ); // matarlo da infamia
    SetLocalObject( npc, "AMBcarreta", oCarreta );
    // aguante: unos 10 puntos de golpe por nivel del grupo (temporales: se ven en la barra igual)
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectTemporaryHitpoints( 30 + 10 * nNivel ) ), npc );
    SetPlotFlag( oCarreta, TRUE );
    SetUseableFlag( oCarreta, TRUE );
    SetEventScript( oCarreta, EVENT_SCRIPT_PLACEABLE_ON_USED, "qst_car_obj" );
    RDO_noTrabar( oCarreta );
    SetName( oCarreta, "Carreta rota" );
    SetObjectVisualTransform( oCarreta, OBJECT_VISUAL_TRANSFORM_ROTATE_X, 15.0 );
    SetLocalString( area, "CARid", sId );
    SetLocalObject( area, "CARnpc", npc );
    SetLocalObject( area, "CARcarreta", oCarreta );
    DeleteLocalInt( area, "CARfase" );
    DeleteLocalInt( area, "CARseg" );
    DeleteLocalInt( area, "CARvacio" );
    DeleteLocalInt( area, "CARoleadas" );
    DeleteLocalInt( area, "CARproxima" );
    DeleteLocalInt( area, "CARlimpia" );
    DeleteLocalInt( area, "CARescapo" );
    DeleteLocalInt( area, "CARarreglada" );
    DeleteLocalInt( area, "CARjefeHecho" );
    DeleteLocalInt( area, "CARllamo" );
    DeleteLocalInt( area, "CARsigue" );
    SetLocalInt( area, "CARgrupo", nNivel );
    SetLocalInt( area, "CARtipo", Random( 4 ) );
    DeleteLocalFloat( area, "CARavance" );
    for( k = 0; k < CAR_COSAS; k++ ) {
        CAR_cosaAlSuelo( area, k, CAR_sitioCosa( lCarreta, k ) );
    }
    // los bichos entran por la transicion mas cercana (o por donde entro el PJ), un par de metros hacia adentro
    vector s = GetIsObjectValid( oSalida ) ? GetPosition( oSalida ) : GetPosition( pc );
    vector c = GetPositionFromLocation( lCarreta );
    s = s + VectorNormalize( c - s ) * 3.0;
    location lSalida = Location( area, s, 0.0 );
    s.z = GetGroundHeight( lSalida );
    SetLocalLocation( area, "CARsalida", Location( area, s, 0.0 ) );
    AssignCommand( npc, SpeakString( "¡Eh! ¡Aquí, por favor! ¡Necesito ayuda!" ) );
    AssignCommand( area, DelayCommand( 1.0, CAR_pulso( sId ) ) );
    AMB_log( area, "carreta rota: SALE con " + IntToString( n ) + " guardias" );
    return TRUE;
}

// Desde qst_nino_enter, antes del mercader ambulante: solo para forzarla (/quest 6 2, subtipo del mercader). El sorteo esta en AMB_onEnter.
int CAR_onEnter( object area, object pc );
int CAR_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 6, 6 ) )
        return FALSE;
    if( GetIsDM( pc ) || GetIsDead( pc ) || !GetIsPC( pc ) )
        return FALSE;
    int nTipo = 0;
    if( QST_esDebug( pc ) ) {
        QST_dbgLeer( pc );
        nTipo = GetLocalInt( pc, "QSTdbgTipo" );
    }
    if( nTipo != 6 || GetLocalInt( pc, "QSTdbgSub" ) != 2 )
        return FALSE;
    if( !AMB_esRuta( area ) ) {
        QST_dbg( pc, "carreta rota: no sale, el area no es camino" );
        return FALSE;
    }
    string sNo = "";
    if( GetLocalString( area, RS_sge_PN ) == "" ) sNo = "el area no tiene SGE";
    else if( GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) ) sNo = "es ciudad o lugar seguro";
    else if( GetLocalString( area, "QSTid" ) != "" || GetLocalString( area, "CARid" ) != "" ) sNo = "el area tiene otra mision";
    else if( GetLocalInt( area, "QSTcazaAlt" ) || GetLocalInt( area, "QSTescApag" ) || GetLocalString( area, "TABid" ) != "" ) sNo = "el area tiene caceria, escolta o evento";
    else if( GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) ) sNo = "esta el nino perdido";
    else if( GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO ) sNo = "el area no esta vacia";
    if( sNo != "" ) {
        QST_dbg( pc, "carreta rota: no sale, " + sNo );
        return FALSE;
    }
    return CAR_crear( area, pc, TRUE );
}
