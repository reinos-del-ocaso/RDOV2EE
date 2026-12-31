//:: qst_msj_inc
//:: (12/2026) Mision de mensajero (QSTtipo 4). Lo incluye qst_inc: no incluirlo por separado.
//:: Un "Mensajero" del Pony del Sur entrega al PJ (fama de nivel 6 o mas) una correspondencia y un santo y sena, para un
//:: destinatario de otra ciudad. Sin XP al entregar: 3 minutos despues otro mensajero trae el resultado y paga (o quita fama).

const int    QST_MSJ_PLAZO         = 900;   // 15 minutos
const int    QST_MSJ_PLAZO_EXTRA   = 120;   // +2 minutos por cada mapa mas alla de QST_MSJ_DIST
const int    QST_MSJ_DIST          = 5;
const int    QST_MSJ_DIST_MAX      = 30;    // (12/2026) busqueda de ruta: Benzor-Trommel son ~17 mapas y Benzor-Tobaro ~22 (QST_DIST_AREAS no alcanzaba)
const int    QST_MSJ_XP_MIN        = 1000;
const int    QST_MSJ_XP_MAX        = 1500;
const int    QST_MSJ_XP_EXTRA      = 100;   // por cada mapa mas alla de QST_MSJ_DIST
const int    QST_MSJ_PROB_IMPOSTOR = 25;
const int    QST_MSJ_AVISTAR       = 10;    // CD = 10 + CR de la mision
const int    QST_MSJ_PROB_EMBOSCADA = 20;   // por cada mapa vacio que se cruza
const float  QST_MSJ_ESPERA        = 20.0;  // tras el santo y seña correcto: lo que tardaría en llegar el verdadero
const int    QST_MSJ_DEMORA        = 180;   // segundos hasta que puede aparecer el mensajero con el resultado
const string QST_MSJ_ITEM          = "QSTcarta";      // tag de la correspondencia
const string QST_MSJ_RESREF        = "posurbriben";   // correspondencia del Pony del Sur Bria-Benzor
const string QST_MSJ_PLACA         = "plc_invisobj";  // guarda el estado de la mision

///////////////////////////////// ciudades ////////////////////////////////////////
// 1 Benzor, 2 Brosna, 3 Tobaro, 4 Trommel (Pueblo Alto), 5 Trommel (El Cruce), 6 Bria, 7 Ornal, 8 Sholo

string QST_msjAreas( int nCiudad );
string QST_msjAreas( int nCiudad ) {
    switch( nCiudad ) {
        case 1: return "|bencityne1|bencityno1|bencityse1|benzormercad|";
        case 2: return "|bromerca|brotemple|bropuertaocc|broantiguo|bronewdok|broolddok|";
        case 3: return "|tobdistnorthgate|tobdisttemple|tobdistfortaleza|";
        case 4: return "|area072|";
        case 5: return "|area073|";
        case 6: return "|colinabria|";
        case 7: return "|ornalpen|";
        case 8: return "|area089|";
    }
    return "";
}

// ciudades a un paso (una cifra por ciudad)
string QST_msjVecinas( int nCiudad );
string QST_msjVecinas( int nCiudad ) {
    switch( nCiudad ) {
        case 1: return "34576";
        case 2: return "83";
        case 3: return "12";
        case 4: return "1";
        case 5: return "18";
        case 6: return "1";
        case 7: return "1";
        case 8: return "25";
    }
    return "";
}

int QST_msjCiudadDe( object area );
int QST_msjCiudadDe( object area ) {
    string sRef = "|" + GetResRef( area ) + "|";
    int n;
    for( n = 1; n <= 8; n++ )
        if( FindSubString( QST_msjAreas( n ), sRef ) >= 0 )
            return n;
    return 0;
}

// un area al azar de la ciudad
object QST_msjAreaDe( int nCiudad );
object QST_msjAreaDe( int nCiudad ) {
    string sResto = QST_msjAreas( nCiudad );
    sResto = GetStringRight( sResto, GetStringLength( sResto ) - 1 );
    object oElegida = OBJECT_INVALID;
    int nVistas = 0;
    int i = FindSubString( sResto, "|" );
    while( i > 0 ) {
        object a = GetLocalObject( GetModule(), "QSTA_" + GetStringLeft( sResto, i ) );
        if( GetIsObjectValid( a ) ) {
            nVistas++;
            if( Random( nVistas ) == 0 )
                oElegida = a;
        }
        sResto = GetStringRight( sResto, GetStringLength( sResto ) - i - 1 );
        i = FindSubString( sResto, "|" );
    }
    return oElegida;
}

string QST_msjFrase( int n );
string QST_msjFrase( int n ) {
    switch( n ) {
        case 0: return "El halcón anida al alba";
        case 1: return "La marea no espera al pescador";
        case 2: return "Tres lunas sobre el río";
        case 3: return "El roble guarda silencio";
        case 4: return "Hierro frío, pan caliente";
        case 5: return "Las campanas suenan dos veces";
        case 6: return "El zorro duerme en el molino";
        case 7: return "Nieve en la puerta del norte";
        case 8: return "La lámpara arde sin aceite";
        case 9: return "El cuervo pide sal";
        case 10: return "Un caballo gris junto al pozo";
        case 11: return "La rosa crece entre piedras";
        case 12: return "El ancla flota en verano";
        case 13: return "Vino nuevo en odre viejo";
    }
    return "El faro mira hacia tierra";
}
const int QST_MSJ_FRASES = 15;

///////////////////////////////// objeto ///////////////////////////////////////////

// TRUE si la correspondencia pertenece a una mision en curso
int QST_msjCartaVigente( object oCarta );
int QST_msjCartaVigente( object oCarta ) {
    object oDueno = GetLocalObject( oCarta, "QSTmsjDueno" );
    return GetIsObjectValid( oDueno ) && GetLocalInt( oDueno, "QSTtipo" ) == 4
        && GetLocalString( oDueno, "QSTid" ) == GetLocalString( oCarta, "QSTmsjId" );
}

// la correspondencia de la mision del PJ esta en su inventario (o en una bolsa suya)
int QST_msjTieneCarta( object pc );
int QST_msjTieneCarta( object pc ) {
    object oCarta = GetLocalObject( GetLocalObject( pc, "QSTnpc" ), "QSTmsjCarta" );
    return GetIsObjectValid( oCarta ) && GetItemPossessor( oCarta ) == pc;
}

void QST_msjBorrarCarta( object holder );
void QST_msjBorrarCarta( object holder ) {
    object oCarta = GetLocalObject( holder, "QSTmsjCarta" );
    if( GetIsObjectValid( oCarta ) ) {
        SetPlotFlag( oCarta, FALSE );
        DestroyObject( oCarta );
    }
    DeleteLocalObject( holder, "QSTmsjCarta" );
}

///////////////////////////////// oferta ///////////////////////////////////////////

// Un empleado del Pony del Sur con su uniforme, junto al PJ. (12/2026) si la copia falla (visto en Brosna) se prueba
// mas cerca y, al final, se crea desde el blueprint.
object QST_msjCrearEmpleado( object pc, float fDist, string sTag );
object QST_msjCrearEmpleado( object pc, float fDist, string sTag ) {
    object oEmpleado = GetObjectByTag( "PonySurBria" );
    object npc = OBJECT_INVALID;
    if( GetIsObjectValid( oEmpleado ) ) {
        npc = CopyObject( oEmpleado, QST_ubicCerca( GetLocation( pc ), fDist, IntToFloat( Random( 360 ) ) ), OBJECT_INVALID, sTag );
        if( !GetIsObjectValid( npc ) ) {
            QST_dbg( pc, "mensajero: fallo la copia lejos, pruebo junto al PJ" );
            npc = CopyObject( oEmpleado, GetLocation( pc ), OBJECT_INVALID, sTag );
        }
    }
    if( !GetIsObjectValid( npc ) ) {
        QST_dbg( pc, "mensajero: fallo la copia junto al PJ, visto a un plebeyo con el uniforme" );
        npc = CreateObject( OBJECT_TYPE_CREATURE, Random( 2 ) == 0 ? "plebeyo" : "plebeyo001", GetLocation( pc ), FALSE, sTag );
        if( GetIsObjectValid( npc ) ) {
            object oRopa = CreateItemOnObject( "rdo_ropa_pony", npc );
            SetDroppableFlag( oRopa, FALSE );
        }
    }
    return npc;
}

int QST_msjOfrecer( object pc, int nNivel );
int QST_msjOfrecer( object pc, int nNivel ) {
    int nSlot = QST_slotLibre();
    int nOrigen = QST_msjCiudadDe( GetArea( pc ) );
    if( nSlot == 0 || nOrigen == 0 ) {
        QST_dbg( pc, "mensajero: no hay ranura o el area no es una de las ciudades" );
        return FALSE;
    }
    string sVec = QST_msjVecinas( nOrigen );
    int nDestino = StringToInt( GetSubString( sVec, Random( GetStringLength( sVec ) ), 1 ) );
    object dest = QST_msjAreaDe( nDestino );
    object oEmpleado = GetObjectByTag( "PonySurBria" );
    if( !GetIsObjectValid( dest ) || !GetIsObjectValid( oEmpleado ) ) {
        QST_dbg( pc, "mensajero: falta el area de destino o el empleado del Pony del Sur" );
        return FALSE;
    }
    object npc = QST_msjCrearEmpleado( pc, 12.0, "QSTmensajero" );
    if( !GetIsObjectValid( npc ) ) {
        QST_dbg( pc, "mensajero: no se pudo crear el mensajero en este punto" );
        return FALSE;
    }
    SetName( npc, "Mensajero" );
    QST_msjSinIA( npc );
    SetLocalInt( npc, "QSTmsjTemporal", TRUE );

    string sId = IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    string sRango;
    switch( Random( 5 ) ) {
        case 0: sRango = "Cabo"; break;
        case 1: sRango = "Sargento"; break;
        case 2: sRango = "Alférez"; break;
        case 3: sRango = "Teniente"; break;
        default: sRango = "Capitán"; break;
    }
    SetLocalString( npc, "QSTmsjNombre", sRango + " " + RandomName( NAME_FIRST_GENERIC_MALE ) + " " + RandomName( NAME_LAST_HUMAN ) );
    int nFrase = Random( QST_MSJ_FRASES );
    SetLocalString( npc, "QSTmsjSena", QST_msjFrase( nFrase ) );
    SetLocalString( npc, "QSTmsjFalsa", QST_msjFrase( ( nFrase + 1 + Random( QST_MSJ_FRASES - 1 ) ) % QST_MSJ_FRASES ) );

    int nDist = QST_camino( GetArea( pc ), dest, QST_MSJ_DIST_MAX );
    SetLocalInt( npc, "QSTdist", nDist );
    SetLocalString( npc, "QSTcamino", GetLocalString( GetModule(), "QSTcamino" ) );
    int nExtra = nDist > QST_MSJ_DIST ? nDist - QST_MSJ_DIST : 0;
    SetLocalInt( npc, "QSTxp", QST_MSJ_XP_MIN + Random( QST_MSJ_XP_MAX - QST_MSJ_XP_MIN + 1 ) + nExtra * QST_MSJ_XP_EXTRA );
    SetLocalInt( npc, "QSTtipo", 4 );
    SetLocalObject( npc, "QSTarea", dest );
    SetLocalString( GetModule(), "QSTslot" + IntToString( nSlot ), sId );
    QST_slotRegistrar( nSlot, npc, 1, dest, 0 );
    SetLocalInt( npc, "QSTslot", nSlot );
    SetLocalString( npc, "QSTid", sId );
    SetLocalInt( npc, "QSTestado", 1 );
    SetLocalObject( npc, "QSTpj", pc );
    SetLocalInt( npc, "QSTforma", QST_formaDeLlamar( pc, npc ) );
    SetLocalInt( npc, "QSTcr", nNivel );
    SetLocalInt( npc, "QSTinicio", QST_ahora() );
    SetLocalObject( pc, "QSTnpcPend", npc );
    AssignCommand( npc, ClearAllActions( TRUE ) );
    object oUniforme = GetItemPossessedBy( npc, "rdo_ropa_pony" );
    if( GetIsObjectValid( oUniforme ) )
        AssignCommand( npc, ActionEquipItem( oUniforme, INVENTORY_SLOT_CHEST ) );
    AssignCommand( npc, ActionMoveToObject( pc, TRUE, 3.0 ) );
    AssignCommand( npc, DelayCommand( 0.5, QST_cicloLlamado( sId ) ) );
    QST_dbg( pc, "mensajero: destino " + GetName( dest ) );
    return TRUE;
}

string QST_msjTextoOferta( object npc, string sTrato );
string QST_msjTextoOferta( object npc, string sTrato ) {
    int nDist = GetLocalInt( npc, "QSTdist" );
    string sCamino = GetLocalString( npc, "QSTcamino" );
    string sTexto = "He oído hablar de ti, " + sTrato + ". Traigo una correspondencia importante que debe llegar a manos del " +
        GetLocalString( npc, "QSTmsjNombre" ) + ", en " + GetName( GetLocalObject( npc, "QSTarea" ) ) +
        ". El santo y seña es: \"" + GetLocalString( npc, "QSTmsjSena" ) + "\". Pídeselo antes de entregar nada.";
    if( nDist > 0 && sCamino != "" )
        sTexto += "\n\nQueda a " + IntToString( nDist ) + ( nDist == 1 ? " zona" : " zonas" ) + " de aquí: " + sCamino + ".";
    return sTexto + "\n\nTienes " + QST_minutos( QST_msjPlazo( npc ) ) + " minutos. No la pierdas ni se la confíes a nadie.";
}

int QST_msjPlazo( object npc ) {
    int nExtra = GetLocalInt( npc, "QSTdist" ) - QST_MSJ_DIST;
    return QST_MSJ_PLAZO + ( nExtra > 0 ? nExtra * QST_MSJ_PLAZO_EXTRA : 0 );
}

// Criatura sin rutinas propias: solo conversa (qst_onconv).
void QST_msjSinIA( object o ) {
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_NOTICE, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DISTURBED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_END_COMBATROUND, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_RESTED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_USER_DEFINED_EVENT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DEATH, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetPlotFlag( o, TRUE );
    SetActionMode( o, ACTION_MODE_DETECT, FALSE ); // (12/2026) las copias de guardias en modo detectar caminaban
    AssignCommand( o, ClearAllActions( TRUE ) );
}

///////////////////////////////// aceptar //////////////////////////////////////////

void QST_msjAceptar( object pc, object npc ) {
    string sId = GetLocalString( npc, "QSTid" );
    object holder = CreateObject( OBJECT_TYPE_PLACEABLE, QST_MSJ_PLACA, GetLocation( npc ) );
    object oCarta = CreateItemOnObject( QST_MSJ_RESREF, pc, 1, QST_MSJ_ITEM );
    if( !GetIsObjectValid( holder ) || !GetIsObjectValid( oCarta ) ) {
        if( GetIsObjectValid( holder ) )
            DestroyObject( holder );
        SendMessageToPC( pc, "No se pudo entregar la correspondencia: necesitas lugar en el inventario." );
        QST_cancelarOferta( npc, TRUE, FALSE );
        return;
    }
    string sNombre = GetLocalString( npc, "QSTmsjNombre" );
    object dest = GetLocalObject( npc, "QSTarea" );
    SetName( oCarta, "Correspondencia importante" );
    SetDescription( oCarta, "Correspondencia lacrada para el " + sNombre + ", en " + GetName( dest ) + ". Santo y seña: \"" +
        GetLocalString( npc, "QSTmsjSena" ) + "\".", TRUE );
    SetItemCursedFlag( oCarta, FALSE ); // se puede soltar o dar (con las consecuencias)
    SetLocalObject( oCarta, "QSTmsjDueno", pc );
    SetLocalString( oCarta, "QSTmsjId", sId );

    int nPlazo = QST_msjPlazo( npc );
    int nSlot = GetLocalInt( npc, "QSTslot" );
    SetLocalString( holder, "QSTid", sId );
    SetLocalInt( holder, "QSTtipo", 4 );
    SetLocalInt( holder, "QSTestado", 3 );
    SetLocalObject( holder, "QSTpj", pc );
    SetLocalObject( holder, "QSTdueno", pc );
    SetLocalObject( holder, "QSTarea", dest );
    SetLocalInt( holder, "QSTslot", nSlot );
    SetLocalInt( holder, "QSTxp", GetLocalInt( npc, "QSTxp" ) );
    SetLocalInt( holder, "QSTcr", GetLocalInt( npc, "QSTcr" ) );
    SetLocalInt( holder, "QSTdist", GetLocalInt( npc, "QSTdist" ) );
    SetLocalInt( holder, "QSTfin", QST_ahora() + nPlazo );
    SetLocalString( holder, "QSTmsjNombre", sNombre );
    SetLocalString( holder, "QSTmsjSena", GetLocalString( npc, "QSTmsjSena" ) );
    SetLocalString( holder, "QSTmsjFalsa", GetLocalString( npc, "QSTmsjFalsa" ) );
    SetLocalObject( holder, "QSTmsjCarta", oCarta );
    SetLocalString( holder, "QSTmsjVisto", "|" + GetResRef( GetArea( pc ) ) + "|" );
    SetLocalInt( holder, "QSTmsjNormales", 2 );
    SetLocalInt( holder, "QSTmsjJefes", 1 );
    QST_slotRegistrar( nSlot, holder, 1, dest, 0 );
    RUTA_abrir( GetArea( pc ), dest, nPlazo + 600 ); // (12/2026) puertas abiertas en el camino

    SetLocalString( pc, "QSTid", sId );
    SetLocalInt( pc, "QSTest", 1 );
    SetLocalObject( pc, "QSTnpc", holder );
    SetLocalInt( pc, "QSTslot", nSlot );
    SetLocalInt( pc, "QSTtipo", 4 );
    DeleteLocalObject( pc, "QSTnpcPend" );
    DeleteLocalInt( pc, "QSTsorteoOk" );
    QST_setReloj( pc, -Random( QST_ESPERA_AZAR + 1 ), TRUE );

    int nTok = QST_TOKEN_BASE + nSlot * 10;
    SetCustomToken( nTok + 2, sNombre );
    SetCustomToken( nTok + 3, GetName( dest ) + QST_rutaDiario( npc ) );
    SetCustomToken( nTok + 6, GetLocalString( npc, "QSTmsjSena" ) );
    QST_tokenTiempo( holder );
    QST_diarioSlot( pc, 1 );
    SetLocalInt( pc, "QSTdiarioMin", ( nPlazo + 59 ) / 60 + 1 );
    SendMessageToPC( pc, "Misión: entrega la correspondencia al " + sNombre + " en " + GetName( dest ) + QST_rutaDiario( npc ) +
        ". Santo y seña: \"" + GetLocalString( npc, "QSTmsjSena" ) + "\". Tienes " + QST_minutos( nPlazo ) +
        " minutos. El encargo es personal: tu grupo puede acompañarte, pero la recompensa es para ti." );
    AssignCommand( npc, SpeakString( "Que los caminos te sean leves. Recuerda: \"" + GetLocalString( npc, "QSTmsjSena" ) + "\"." ) );

    // el mensajero se va (ya no tiene la ranura)
    DeleteLocalString( npc, "QSTid" );
    DeleteLocalInt( npc, "QSTestado" );
    DeleteLocalObject( npc, "QSTpj" );
    DeleteLocalInt( npc, "QSTtipo" );
    DeleteLocalInt( npc, "QSTslot" );
    DelayCommand( 3.0, QST_escDespedir( npc ) );

    AssignCommand( holder, DelayCommand( 30.0, QST_cicloMision( sId ) ) );
    AssignCommand( holder, DelayCommand( 3.0, QST_msjPulso( sId ) ) );
}

///////////////////////////////// destinatario /////////////////////////////////////

int QST_msjEsGuardia( object o );
int QST_msjEsGuardia( object o ) {
    return GetObjectType( o ) == OBJECT_TYPE_CREATURE && !GetIsPC( o ) && !GetIsDead( o )
        && GetTag( o ) != "QSTmsjDest" && GetTag( o ) != "QSTmsjGuardia" && GetTag( o ) != "QSTmsjAsesino"
        && ( GetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT ) == "dw_weaponcheck" || FindSubString( GetResRef( o ), "guard" ) >= 0 );
}

// un guardia del area para copiar (de preferencia hombre, por el nombre)
object QST_msjGuardiaModelo( object area );
object QST_msjGuardiaModelo( object area ) {
    object oAlguno = OBJECT_INVALID;
    object oElegido = OBJECT_INVALID;
    int nVistos = 0;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        // (12/2026) hay guardias colocados como inmoviles (velocidad 1): la copia no podia caminar
        if( QST_msjEsGuardia( o ) && GetMovementRate( o ) != 1 ) {
            oAlguno = o;
            if( GetGender( o ) == GENDER_MALE ) {
                nVistos++;
                if( Random( nVistos ) == 0 )
                    oElegido = o;
            }
        }
        o = GetNextObjectInArea( area );
    }
    return GetIsObjectValid( oElegido ) ? oElegido : oAlguno;
}

object QST_msjCrearGuardia( object area, location lUbic, string sTag );
object QST_msjCrearGuardia( object area, location lUbic, string sTag ) {
    object oModelo = QST_msjGuardiaModelo( area );
    object o = OBJECT_INVALID;
    if( GetIsObjectValid( oModelo ) )
        o = CopyObject( oModelo, lUbic, OBJECT_INVALID, sTag );
    if( !GetIsObjectValid( o ) ) // ningun guardia del area puede moverse
        o = CreateObject( OBJECT_TYPE_CREATURE, "mbenguard06lsm", lUbic, FALSE, sTag );
    if( GetIsObjectValid( o ) )
        QST_msjSinIA( o );
    return o;
}

// Crea al destinatario (o al impostor) lejos del PJ; camina hacia el.
object QST_msjCrearDestinatario( object holder, object pc, int bImpostor, float fDist );
object QST_msjCrearDestinatario( object holder, object pc, int bImpostor, float fDist ) {
    object npc = QST_msjCrearGuardia( GetArea( pc ), QST_ubicCerca( GetLocation( pc ), fDist, IntToFloat( Random( 360 ) ) ), "QSTmsjDest" );
    if( !GetIsObjectValid( npc ) )
        return OBJECT_INVALID;
    SetName( npc, GetLocalString( holder, "QSTmsjNombre" ) );
    SetLocalObject( npc, "QSTmsjH", holder );
    SetLocalInt( npc, "QSTmsjFalso", bImpostor );
    SetLocalFloat( npc, "QSTmsjDist", 1000.0 );
    AssignCommand( npc, ActionForceMoveToObject( pc, FALSE, 2.0, 30.0 ) );
    return npc;
}

// el destinatario se acerca al PJ llamando su atencion; si se traba, se lo mueve
void QST_msjAcercar( object npc, object pc );
void QST_msjAcercar( object npc, object pc ) {
    if( GetLocalInt( npc, "QSTmsjFlecha" ) || GetArea( npc ) != GetArea( pc ) || IsInConversation( npc ) )
        return;
    float fDist = GetDistanceBetween( npc, pc );
    int nPulso = GetLocalInt( npc, "QSTpulso" ) + 1;
    SetLocalInt( npc, "QSTpulso", nPulso );
    if( fDist <= 4.0 ) {
        if( !GetLocalInt( npc, "QSTmsjLlego" ) ) {
            SetLocalInt( npc, "QSTmsjLlego", TRUE );
            AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
        }
    }
    else {
        AssignCommand( npc, ClearAllActions( TRUE ) );
        AssignCommand( npc, ActionForceMoveToObject( pc, FALSE, 2.0, 10.0 ) );
        // trabado: 4 pulsos sin acercarse
        if( fDist > GetLocalFloat( npc, "QSTmsjDist" ) - 0.5 ) {
            int nTrab = GetLocalInt( npc, "QSTmsjTrabado" ) + 1;
            SetLocalInt( npc, "QSTmsjTrabado", nTrab );
            if( nTrab >= 4 ) {
                DeleteLocalInt( npc, "QSTmsjTrabado" );
                AssignCommand( npc, ClearAllActions( TRUE ) );
                AssignCommand( npc, ActionJumpToLocation( QST_ubicCerca( GetLocation( pc ), 4.0, IntToFloat( Random( 360 ) ) ) ) );
            }
        }
        else
            DeleteLocalInt( npc, "QSTmsjTrabado" );
    }
    SetLocalFloat( npc, "QSTmsjDist", fDist );
    if( nPulso % 3 == 1 )
        AssignCommand( npc, SpeakString( fDist <= 4.0 ? "¿Traes algo para mí?" : "¡Eh! ¡Aquí! Creo que me buscas a mí." ) );
}

// El destinatario verdadero manda arrestar al impostor: guardias del area lo rodean y se van con el.
void QST_msjRetirar( object o );
void QST_msjRetirar( object o ) {
    if( !GetIsObjectValid( o ) )
        return;
    SetPlotFlag( o, FALSE );
    AssignCommand( o, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    DestroyObject( o );
}

// lo que grita el impostor cuando lo arrestan: ruegos y enojo
string QST_msjRuego();
string QST_msjRuego() {
    switch( Random( 8 ) ) {
        case 0: return "¡NO! ¡Por favor, no!";
        case 1: return "¡No, no, no! ¡Es un error, lo juro!";
        case 2: return "¡Piedad! ¡Me obligaron a hacerlo!";
        case 3: return "¡Suéltenme! ¡Tengo familia, por favor!";
        case 4: return "¡Malditos sean! ¡Quítenme las manos de encima!";
        case 5: return "¡Esto no queda así! ¡Me las vas a pagar!";
        case 6: return "¡Imbéciles! ¡No saben con quién se están metiendo!";
    }
    return "¡Por un puñado de monedas... NO! ¡Déjenme ir!";
}

void QST_msjArrestar( object real, object impostor );
void QST_msjArrestar( object real, object impostor ) {
    AssignCommand( real, SpeakString( "¡Guardias! ¡Arresten a ese impostor!" ) );
    object area = GetArea( impostor );
    int i;
    for( i = 0; i < 3; i++ ) {
        object g = QST_msjCrearGuardia( area, QST_ubicCerca( GetLocation( impostor ), 10.0, IntToFloat( i * 120 + Random( 60 ) ) ), "QSTmsjGuardia" );
        if( !GetIsObjectValid( g ) )
            continue;
        AssignCommand( g, ActionForceMoveToObject( impostor, TRUE, 1.5, 6.0 ) );
        if( i == 0 )
            DelayCommand( 2.0, AssignCommand( g, SpeakString( "¡Quieto! Vienes con nosotros." ) ) );
        AssignCommand( g, DelayCommand( 7.0, QST_msjRetirar( g ) ) );
    }
    AssignCommand( impostor, ClearAllActions( TRUE ) );
    DelayCommand( 3.5, AssignCommand( impostor, SpeakString( QST_msjRuego() ) ) );
    DeleteLocalObject( impostor, "QSTmsjH" ); // ya no atiende
    AssignCommand( impostor, DelayCommand( 7.0, QST_msjRetirar( impostor ) ) );
}

// (12/2026) El jefe de la emboscada provoca al PJ por su nombre, una frase cada 9 s y en orden, hasta que empieza la pelea.
void QST_msjProvocar( object area, object pc );
void QST_msjProvocar( object area, object pc ) {
    object jefe = GetLocalObject( area, "QSTjefe" );
    if( !GetIsObjectValid( jefe ) || GetIsDead( jefe ) || GetArea( jefe ) != area || GetLocalInt( jefe, "QSTmsjCallado" ) )
        return;
    if( GetIsInCombat( jefe ) || GetIsInCombat( pc ) ) {
        SetLocalInt( jefe, "QSTmsjCallado", TRUE );
        return;
    }
    int nPulso = GetLocalInt( jefe, "QSTmsjPulsos" );
    SetLocalInt( jefe, "QSTmsjPulsos", nPulso + 1 );
    if( nPulso % 3 != 0 )
        return;
    string sNombre = GetName( pc );
    string s;
    switch( ( nPulso / 3 ) % 8 ) {
        case 0: s = "¡" + sNombre + "! Sabemos que estás por aquí."; break;
        case 1: s = "No puedes escaparte, " + sNombre + ". Tenemos vigilado el camino."; break;
        case 2: s = "¿Te escondes, " + sNombre + "? Creía que los mensajeros tenían más agallas."; break;
        case 3: s = "Entrega la carta, " + sNombre + ", y quizá te dejemos las dos piernas."; break;
        case 4: s = sNombre + "... cuanto más me hagas buscarte, peor lo vas a pasar."; break;
        case 5: s = "¡Sal y pelea, " + sNombre + "! ¿O solo sabes correr?"; break;
        case 6: s = "Dicen que eres alguien importante, " + sNombre + ". Yo solo veo a un cobarde."; break;
        default: s = "Se me acaba la paciencia, " + sNombre + ". ¡Da la cara!";
    }
    AssignCommand( jefe, SpeakString( s ) );
    if( GetDistanceBetween( jefe, pc ) > 20.0 ) // más lejos no se le oye hablar
        FloatingTextStringOnCreature( "Oyes gritar a lo lejos: " + s, pc, FALSE );
}

// Ciclo de la mision (OBJECT_SELF = la placa), cada 3 s: destinatarios y emboscada.
void QST_msjPulso( string sId ) {
    object holder = OBJECT_SELF;
    if( GetLocalString( holder, "QSTid" ) != sId )
        return;
    object pc = GetLocalObject( holder, "QSTdueno" );
    object dest = GetLocalObject( holder, "QSTarea" );
    if( GetIsObjectValid( pc ) && !GetIsDead( pc ) ) {
        object area = GetArea( pc );
        if( GetLocalObject( holder, "QSTmsjJefeArea" ) == area ) {
            QST_msjCruzarEmboscada( area, pc );
            QST_msjProvocar( area, pc );
        }
        if( area == dest && QST_msjTieneCarta( pc ) ) {
            object primero = GetLocalObject( holder, "QSTmsjPrimero" );
            object real = GetLocalObject( holder, "QSTmsjReal" );
            if( !GetIsObjectValid( primero ) && !GetIsObjectValid( real ) ) {
                if( GetLocalInt( holder, "QSTmsjSorteado" ) ) { // se fue y volvio, o lo arrestaron: el verdadero
                    SetLocalObject( holder, "QSTmsjReal", QST_msjCrearDestinatario( holder, pc, FALSE, 22.0 ) );
                }
                else {
                    int bImp = Random( 100 ) < QST_MSJ_PROB_IMPOSTOR;
                    primero = QST_msjCrearDestinatario( holder, pc, bImp, 18.0 );
                    if( GetIsObjectValid( primero ) ) {
                        SetLocalInt( holder, "QSTmsjSorteado", TRUE );
                        SetLocalObject( holder, bImp ? "QSTmsjPrimero" : "QSTmsjReal", primero );
                        if( bImp && d20() + GetSkillRank( SKILL_SPOT, pc ) >= QST_MSJ_AVISTAR + GetLocalInt( holder, "QSTcr" ) ) // tirada oculta: si se ve, delata al impostor
                            FloatingTextStringOnCreature( "Notas claramente que esa no es la persona que buscas.", pc, FALSE );
                    }
                }
            }
            else {
                // respondio mal el santo y sena: recien ahora aparece el verdadero, mas lejos
                if( GetIsObjectValid( primero ) && !GetIsObjectValid( real ) && GetLocalInt( holder, "QSTmsjDescubierto" ) ) {
                    real = QST_msjCrearDestinatario( holder, pc, FALSE, 35.0 );
                    SetLocalObject( holder, "QSTmsjReal", real );
                }
                if( GetIsObjectValid( real ) ) {
                    QST_msjAcercar( real, pc );
                    if( GetIsObjectValid( primero ) && GetArea( real ) == area && GetDistanceBetween( real, pc ) <= 8.0 ) {
                        QST_msjArrestar( real, primero );
                        DeleteLocalObject( holder, "QSTmsjPrimero" );
                    }
                }
                else if( GetIsObjectValid( primero ) )
                    QST_msjAcercar( primero, pc );
            }
        }
    }
    DelayCommand( 3.0, QST_msjPulso( sId ) );
}

// Dialogo con un destinatario (lo llama QST_onConversacion).
void QST_msjConversar( object pc, object npc );
void QST_msjConversar( object pc, object npc ) {
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, ActionStartConversation( pc, "qst_msj", TRUE, FALSE ) );
}

// Al terminar la mision (entregada o fallida).
void QST_msjRetirarArqueros( object holder );
void QST_msjLimpiar( object holder ) {
    QST_msjBorrarCarta( holder );
    QST_msjRetirarArqueros( holder );
    object o = GetLocalObject( holder, "QSTmsjPrimero" );
    if( GetIsObjectValid( o ) )
        AssignCommand( o, DelayCommand( 10.0, QST_escDespedir( o ) ) ); // en el NPC: la placa desaparece antes
    o = GetLocalObject( holder, "QSTmsjReal" );
    if( GetIsObjectValid( o ) )
        AssignCommand( o, DelayCommand( 10.0, QST_escDespedir( o ) ) );
    DestroyObject( holder, 2.0 );
}

///////////////////////////////// entrega y resultado //////////////////////////////

void QST_msjSqlTabla();
void QST_msjSqlTabla() {
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_msj (clave TEXT PRIMARY KEY, exito INTEGER, xp INTEGER, desde INTEGER, nombre TEXT, lugar TEXT);" );
    SqlStep( q );
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_msj_cr (clave TEXT PRIMARY KEY, cr INTEGER);" ) );
}

// entrada 4 de "rdo_mision": entregada la carta, falta el mensajero con la respuesta (la 2 o la 3 la reemplazan)
void QST_msjDiarioEspera( object pc );
void QST_msjDiarioEspera( object pc ) {
    AddJournalQuestEntry( QST_DIARIO, 4, pc, FALSE, FALSE, TRUE );
}

void QST_msjEntregar( object pc, object npc ) {
    if( GetLocalInt( npc, "QSTmsjFlecha" ) ) // la flecha ya esta en el aire
        return;
    object holder = GetLocalObject( npc, "QSTmsjH" );
    if( !GetIsObjectValid( holder ) || GetLocalObject( holder, "QSTdueno" ) != pc || !QST_msjTieneCarta( pc ) )
        return;
    int bExito = !GetLocalInt( npc, "QSTmsjFalso" );
    int nXp = GetLocalInt( holder, "QSTxp" );
    QST_msjSqlTabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_msj(clave, exito, xp, desde, nombre, lugar) VALUES(@c, @e, @x, @d, @n, @l);" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    SqlBindInt( q, "@e", bExito );
    SqlBindInt( q, "@x", nXp );
    SqlBindInt( q, "@d", QST_ahora() );
    SqlBindString( q, "@n", GetLocalString( holder, "QSTmsjNombre" ) );
    SqlBindString( q, "@l", GetName( GetLocalObject( holder, "QSTarea" ) ) );
    SqlStep( q );
    sqlquery qc = SqlPrepareQueryCampaign( QST_DB, "INSERT OR REPLACE INTO qst_msj_cr(clave, cr) VALUES(@c, @r);" );
    SqlBindString( qc, "@c", QST_clave( pc ) );
    SqlBindInt( qc, "@r", GetLocalInt( holder, "QSTcr" ) ); // para el regateo al cobrar
    SqlStep( qc );
    SetLocalInt( pc, "QSTmsjRes", TRUE );
    int nSlot = GetLocalInt( pc, "QSTslot" );
    if( nSlot > 0 )
        RemoveJournalQuestEntry( QST_DIARIO + IntToString( nSlot ), pc, FALSE, FALSE );
    SendMessageToPC( pc, "Has entregado la correspondencia." );
    QST_salirMiembro( pc, FALSE );
    QST_terminar( holder, FALSE );
    QST_msjDiarioEspera( pc );
}

void QST_msjVentana( object pc, object npc, string sTexto );
void QST_msjVentana( object pc, object npc, string sTexto ) {
    QST_cerrarVentanas( pc );
    json jFila1 = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 440.0, 220.0 ) ) );
    json jBotones = JsonArrayInsert( JsonArrayInsert( JsonArray(), NuiSpacer() ), QST_boton( "qst_msj_ok", "Cerrar", 120.0 ) );
    json jRaiz = NuiCol( JsonArrayInsert( JsonArrayInsert( JsonArray(), jFila1 ), NuiRow( jBotones ) ) );
    NuiCreate( pc, NuiWindow( jRaiz, JsonString( "Mensajero" ), NuiRect( -1.0, -1.0, 620.0, 340.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_msj_res" );
    RDO_gestoHablar( npc, pc, "qst_msj_res" );
}

// CD del regateo: 10 + CR de la mision entregada
int QST_msjCd( object pc );
int QST_msjCd( object pc ) {
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT cr FROM qst_msj_cr WHERE clave = @c;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    return 10 + ( SqlStep( q ) ? SqlGetInt( q, 0 ) : GetHitDice( pc ) );
}

void QST_msjBorrarResultado( object pc );
void QST_msjBorrarResultado( object pc ) {
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "DELETE FROM qst_msj WHERE clave = @c;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    SqlStep( q );
    DeleteLocalInt( pc, "QSTmsjRes" );
}

// Exito: ventana con el regateo; se paga al elegir (QST_msjCobrar). Fracaso: se resuelve aqui. TRUE si ya no queda nada.
int QST_msjResultadoDar( object pc, object npc );
int QST_msjResultadoDar( object pc, object npc ) {
    QST_msjSqlTabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT exito, xp, nombre, lugar FROM qst_msj WHERE clave = @c;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    if( !SqlStep( q ) )
        return TRUE;
    int bExito = SqlGetInt( q, 0 );
    int nXp = SqlGetInt( q, 1 );
    string sNombre = SqlGetString( q, 2 );
    string sLugar = SqlGetString( q, 3 );
    string sDice;
    if( bExito ) {
        sDice = GetName( pc ) + ", el " + sNombre + " recibió la correspondencia. Te envía su más sincero agradecimiento: " +
            "en " + sLugar + " no olvidarán lo que hiciste. Aquí tienes tu recompensa.";
        QST_cerrarVentanas( pc );
        json col = JsonArrayInsert( JsonArray(), NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sDice, 410.0, 200.0 ) ) ) );
        col = QST_botonesRegateo( col, "qst_msjp_", QST_msjCd( pc ) );
        SetLocalObject( pc, "QSTmsjPaga", npc );
        NuiCreate( pc, NuiWindow( NuiCol( col ), JsonString( "Mensajero" ), NuiRect( -1.0, -1.0, 580.0, 440.0 ),
            JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_msj_res" );
        RDO_gestoHablar( npc, pc, "qst_msj_res" );
        return FALSE;
    }
    QST_msjBorrarResultado( pc );
    sDice = GetName( pc ) + ", hablé con el " + sNombre + " y no recibió nada. ¿Qué pasó?";
    QST_msjVentana( pc, npc, sDice );
    SendMessageToPC( pc, "Mensajero: " + sDice );
    QST_diario( pc, 3 );
    SendMessageToPC( pc, "Misión fallida." );
    QST_sumarFama( pc, -nXp );
    return TRUE;
}

void QST_msjResultadoIrse( object npc, int nIntento = 0 );

// Eleccion en la ventana del resultado: 0 gracias, 1 persuadir, 2 enganar, 3 intimidar
void QST_msjCobrar( object pc, int nOpcion );
void QST_msjCobrar( object pc, int nOpcion ) {
    QST_msjSqlTabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT xp FROM qst_msj WHERE clave = @c AND exito = 1;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    if( !SqlStep( q ) )
        return;
    int nXp = SqlGetInt( q, 0 );
    int nCd = QST_msjCd( pc );
    QST_msjBorrarResultado( pc );
    int nBono = QST_regatear( pc, nOpcion, nCd, nXp );
    Experience_dar( pc, nXp );
    int nOro = QST_oroDeXp( nXp ); // (12/2026) sin escalar por nivel
    nOro += nOro * nBono / 100;
    GiveGoldToCreature( pc, nOro );
    CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
    SendMessageToPC( pc, "Recompensa de la misión: " + IntToString( nXp ) + " de experiencia y " + IntToString( nOro ) + " de oro." );
    QST_diario( pc, 2 );
    QST_sumarFama( pc, nXp );
    QST_sumarFama( pc, GetLocalInt( pc, "QSTregFama" ) );
    object npc = GetLocalObject( pc, "QSTmsjPaga" );
    DeleteLocalObject( pc, "QSTmsjPaga" );
    if( GetIsObjectValid( npc ) ) {
        SetLocalInt( npc, "QSTmsjDado", TRUE );
        AssignCommand( npc, SpeakString( GetLocalString( pc, "QSTregDice" ) ) );
        DeleteLocalObject( pc, "QSTmsjPortador" );
        DelayCommand( 4.0, QST_msjResultadoIrse( npc ) );
    }
}

// (12/2026) Se va cuando el PJ cierra el cuadro o se aleja; como maximo espera un minuto.
void QST_msjResultadoIrse( object npc, int nIntento = 0 ) {
    if( !GetIsObjectValid( npc ) )
        return;
    if( nIntento < 120 && RDO_hablando( npc ) ) {
        DelayCommand( 0.5, QST_msjResultadoIrse( npc, nIntento + 1 ) );
        return;
    }
    QST_escDespedir( npc );
}

// Espera el clic unos 2 minutos; si el PJ no le habla o se va, se marcha (queda pendiente: vendra otro)
void QST_msjResultadoEsperar( object npc, object pc, int nPulso );
void QST_msjResultadoEsperar( object npc, object pc, int nPulso ) {
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "QSTmsjDado" ) )
        return;
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != GetArea( npc ) || GetIsDead( pc ) || nPulso >= 40 ) {
        DeleteLocalObject( pc, "QSTmsjPortador" );
        QST_escDespedir( npc );
        return;
    }
    DelayCommand( 3.0, QST_msjResultadoEsperar( npc, pc, nPulso + 1 ) );
}

// Clic en el mensajero del resultado (qst_msj_hab)
void QST_msjResultadoHablar( object pc, object npc );
void QST_msjResultadoHablar( object pc, object npc ) {
    object oPara = GetLocalObject( npc, "QSTmsjPara" );
    if( !GetIsPC( pc ) || GetLocalInt( npc, "QSTmsjDado" ) )
        return;
    if( pc != oPara ) {
        AssignCommand( npc, SpeakString( "Busco a " + GetName( oPara ) + "." ) );
        return;
    }
    AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
    if( !QST_msjResultadoDar( pc, npc ) )
        return; // espera a que elija como cobrar; puede volver a hablarle
    SetLocalInt( npc, "QSTmsjDado", TRUE );
    DeleteLocalObject( pc, "QSTmsjPortador" );
    DelayCommand( 4.0, QST_msjResultadoIrse( npc ) );
}

// El mensajero del resultado corre hacia el PJ y, al llegar (o si no puede), le pide que le hable.
void QST_msjResultadoPulso( object npc, object pc, int nPulso );
void QST_msjResultadoPulso( object npc, object pc, int nPulso ) {
    if( !GetIsObjectValid( npc ) )
        return;
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != GetArea( npc ) || GetIsDead( pc ) ) {
        DeleteLocalObject( pc, "QSTmsjPortador" ); // queda pendiente: vendra otro
        QST_escDespedir( npc );
        return;
    }
    if( GetDistanceBetween( npc, pc ) <= 4.0 || nPulso >= 10 ) {
        AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
        // la ventana solo con clic (qst_msj_hab)
        SetLocalObject( npc, "QSTmsjPara", pc );
        SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_msj_hab" );
        AssignCommand( npc, SpeakString( GetName( pc ) + ", traigo la respuesta a tu correspondencia. Habla conmigo." ) );
        DelayCommand( 3.0, QST_msjResultadoEsperar( npc, pc, 0 ) );
        return;
    }
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, ActionForceMoveToObject( pc, TRUE, 2.0, 10.0 ) );
    DelayCommand( 3.0, QST_msjResultadoPulso( npc, pc, nPulso + 1 ) );
}

// Chequeo de 30 s con un resultado pendiente: a los 3 minutos, en un area CR 0 con gente, el sorteo normal de ofertas.
void QST_msjResultado( object pc );
void QST_msjResultado( object pc ) {
    if( GetIsObjectValid( GetLocalObject( pc, "QSTmsjPortador" ) ) || GetLocalInt( GetArea( pc ), RS_crArea_PN ) != 0 )
        return;
    QST_msjSqlTabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT desde FROM qst_msj WHERE clave = @c;" );
    SqlBindString( q, "@c", QST_clave( pc ) );
    if( !SqlStep( q ) ) {
        DeleteLocalInt( pc, "QSTmsjRes" );
        return;
    }
    if( QST_ahora() - SqlGetInt( q, 0 ) < QST_MSJ_DEMORA )
        return;
    if( !QST_esDebug( pc ) && Random( 100 ) >= QST_PROB_BUSCAR )
        return;
    if( !GetIsObjectValid( QST_buscarNpc( pc ) ) )
        return;
    object npc = QST_msjCrearEmpleado( pc, 14.0, "QSTmsjNoticia" ); // (12/2026) con uniforme, como los que dan el encargo
    if( !GetIsObjectValid( npc ) )
        return;
    SetName( npc, "Mensajero" );
    QST_msjSinIA( npc );
    SetEventScript( npc, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "" );
    object oUniforme = GetItemPossessedBy( npc, "rdo_ropa_pony" );
    if( GetIsObjectValid( oUniforme ) )
        AssignCommand( npc, ActionEquipItem( oUniforme, INVENTORY_SLOT_CHEST ) );
    SetLocalObject( pc, "QSTmsjPortador", npc );
    AssignCommand( npc, SpeakString( "¡" + GetName( pc ) + "! ¡Tengo noticias para ti!" ) );
    AssignCommand( npc, DelayCommand( 2.0, QST_msjResultadoPulso( npc, pc, 0 ) ) );
}

// Cada 6 s por PJ: correspondencia perdida, entregada a otro o a un seguidor, y resultado pendiente al volver a entrar.
void QST_msjPulsoPj( object pc );
void QST_msjPulsoPj( object pc ) {
    if( GetIsDM( pc ) )
        return;
    if( GetLocalString( pc, "QSTmsjCargado" ) != ObjectToString( pc ) ) {
        SetLocalString( pc, "QSTmsjCargado", ObjectToString( pc ) );
        QST_msjSqlTabla();
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT 1 FROM qst_msj WHERE clave = @c;" );
        SqlBindString( q, "@c", QST_clave( pc ) );
        if( SqlStep( q ) ) {
            SetLocalInt( pc, "QSTmsjRes", TRUE );
            QST_msjDiarioEspera( pc ); // el diario no sobrevive a una reconexion
        }
    }
    // correspondencia de una mision que ya termino (o de una sesion anterior): desaparece
    object oCarta = GetItemPossessedBy( pc, QST_MSJ_ITEM );
    // quien se desconecta y vuelve es otro objeto: la carta y la mision siguen siendo suyas
    if( GetIsObjectValid( oCarta ) && GetLocalInt( pc, "QSTtipo" ) == 4 && !GetIsObjectValid( GetLocalObject( oCarta, "QSTmsjDueno" ) )
        && GetLocalString( oCarta, "QSTmsjId" ) == GetLocalString( pc, "QSTid" ) ) {
        SetLocalObject( oCarta, "QSTmsjDueno", pc );
        SetLocalObject( GetLocalObject( pc, "QSTnpc" ), "QSTdueno", pc );
        SetLocalObject( GetLocalObject( pc, "QSTnpc" ), "QSTmsjCarta", oCarta );
    }
    if( GetIsObjectValid( oCarta ) && !QST_msjCartaVigente( oCarta ) ) {
        SetPlotFlag( oCarta, FALSE );
        DestroyObject( oCarta );
    }
    if( GetLocalInt( pc, "QSTtipo" ) != 4 )
        return;
    object holder = GetLocalObject( pc, "QSTnpc" );
    object area = GetArea( pc );
    if( !GetIsObjectValid( holder ) || !GetIsObjectValid( area ) )
        return;
    object oAnterior = GetLocalObject( pc, "QSTmsjMapa" );
    SetLocalObject( pc, "QSTmsjMapa", area );
    if( QST_msjTieneCarta( pc ) || !GetIsObjectValid( oAnterior ) || oAnterior == area )
        return;
    // cambio de mapa sin la correspondencia
    oCarta = GetLocalObject( holder, "QSTmsjCarta" );
    QST_fallarMision( holder, GetIsObjectValid( GetItemPossessor( oCarta ) )
        ? "Miras en tus bolsillos y parece que no encuentras la mensajería que te dieron."
        : "Has dejado atrás la correspondencia: se ha perdido." );
}

///////////////////////////////// los asesinos ///////////////////////////////////////
// (12/2026) Con el santo y seña correcto, esperar no es seguro: si en QST_MSJ_ESPERA segundos no se entrego, dos
// arqueros que nadie ve, en alto, le tiran al destinatario hasta que una flecha envenenada lo alcanza; muere y la mision
// falla. Son dos y con bono de ataque para que un 1 en la tirada no lo salve. OBJECT_SELF = la placa.

void QST_msjRetirarArqueros( object holder );
void QST_msjRetirarArqueros( object holder ) {
    int i;
    for( i = 0; i < 2; i++ )
        QST_msjRetirar( GetLocalObject( holder, "QSTmsjArq" + IntToString( i ) ) );
}

// un punto con linea de tiro hasta el objetivo, lo mas lejos posible
location QST_msjPuestoTiro( object npc, int nAngBase );
location QST_msjPuestoTiro( object npc, int nAngBase ) {
    vector vAlto = Vector( 0.0, 0.0, 1.5 );
    float fDist;
    int i;
    for( fDist = 18.0; fDist >= 6.0; fDist -= 4.0 ) {
        for( i = 0; i < 8; i++ ) {
            location l = QST_ubicCerca( GetLocation( npc ), fDist, IntToFloat( ( nAngBase + i * 45 ) % 360 ) );
            if( LineOfSightVector( GetPositionFromLocation( l ) + vAlto, GetPosition( npc ) + vAlto ) )
                return l;
        }
    }
    return QST_ubicCerca( GetLocation( npc ), 3.0, IntToFloat( nAngBase ) );
}

object QST_msjCrearArquero( object npc, int nAngBase );
object QST_msjCrearArquero( object npc, int nAngBase ) {
    object o = CreateObject( OBJECT_TYPE_CREATURE, "mbenguard06lsm", QST_msjPuestoTiro( npc, nAngBase ), FALSE, "QSTmsjAsesino" );
    if( !GetIsObjectValid( o ) )
        return OBJECT_INVALID;
    QST_msjSinIA( o );
    SetName( o, " " );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ) ), o );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneGhost() ), o );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneImmobilize() ), o );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectAttackIncrease( 20 ) ), o );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectDamageIncrease( DAMAGE_BONUS_20, DAMAGE_TYPE_PIERCING ) ), o );
    SetObjectVisualTransform( o, OBJECT_VISUAL_TRANSFORM_TRANSLATE_Z, 15.0 );
    object oArco = CreateItemOnObject( "nw_wbwln001", o );
    object oFlechas = CreateItemOnObject( "nw_wamar001", o, 99 );
    SetDroppableFlag( oArco, FALSE );
    SetDroppableFlag( oFlechas, FALSE );
    AssignCommand( o, ActionEquipItem( oArco, INVENTORY_SLOT_RIGHTHAND ) );
    AssignCommand( o, ActionEquipItem( oFlechas, INVENTORY_SLOT_ARROWS ) );
    SetIsTemporaryEnemy( npc, o ); // enemistad solo entre el arquero y el destinatario
    return o;
}

void QST_msjImpacto( object npc, string sId );
void QST_msjImpacto( object npc, string sId ) {
    object holder = OBJECT_SELF;
    if( GetLocalString( holder, "QSTid" ) != sId || !GetIsObjectValid( npc ) )
        return;
    string sNombre = GetName( npc );
    if( !GetIsDead( npc ) ) {
        AssignCommand( npc, ClearAllActions( TRUE ) );
        AssignCommand( npc, SpeakString( "¡Agh...! Ve... neno..." ) );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_POISON_L ), npc );
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectSavingThrowDecrease( SAVING_THROW_FORT, 20 ) ), npc );
        // el veneno no se deja a la tirada: muere siempre
        DelayCommand( 1.0, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDeath(), npc ) );
    }
    DelayCommand( 2.0, QST_fallarMision( holder, "Una flecha envenenada, caída casi del cielo, mata al " + sNombre +
        " antes de que le entregues la correspondencia." ) );
}

// cada segundo: siguen tirando hasta que le pegan (a los 30 s cae igual, por si no tienen como tirar)
void QST_msjTiroteo( object npc, string sId, int nVida, int nSeg );
void QST_msjTiroteo( object npc, string sId, int nVida, int nSeg ) {
    object holder = OBJECT_SELF;
    if( GetLocalString( holder, "QSTid" ) != sId || !GetIsObjectValid( npc ) ) {
        QST_msjRetirarArqueros( holder );
        return;
    }
    if( GetIsDead( npc ) || GetCurrentHitPoints( npc ) < nVida || nSeg >= 30 ) {
        QST_msjRetirarArqueros( holder );
        QST_msjImpacto( npc, sId );
        return;
    }
    int i;
    for( i = 0; i < 2; i++ ) {
        object o = GetLocalObject( holder, "QSTmsjArq" + IntToString( i ) );
        if( GetIsObjectValid( o ) && GetCurrentAction( o ) != ACTION_ATTACKOBJECT )
            AssignCommand( o, ActionAttack( npc ) );
    }
    DelayCommand( 1.0, QST_msjTiroteo( npc, sId, nVida, nSeg + 1 ) );
}

void QST_msjDisparar( object npc, string sId );
void QST_msjDisparar( object npc, string sId ) {
    object holder = OBJECT_SELF;
    if( GetLocalString( holder, "QSTid" ) != sId || !GetIsObjectValid( npc ) )
        return;
    object pc = GetLocalObject( holder, "QSTdueno" );
    // que ocurra a la vista: si el PJ no esta, esta caido o no tiene la carta, se espera
    if( !GetIsObjectValid( pc ) || GetIsDead( pc ) || GetArea( pc ) != GetArea( npc ) || !QST_msjTieneCarta( pc ) ) {
        DelayCommand( 3.0, QST_msjDisparar( npc, sId ) );
        return;
    }
    SetLocalInt( npc, "QSTmsjFlecha", TRUE ); // ya no se puede entregar
    SetPlotFlag( npc, FALSE );
    SetImmortal( npc, FALSE );
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, SetIsDestroyable( FALSE, FALSE, FALSE ) ); // el cuerpo queda hasta que se limpie la mision
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneImmobilize() ), npc );
    int nAng = Random( 360 );
    SetLocalObject( holder, "QSTmsjArq0", QST_msjCrearArquero( npc, nAng ) );
    SetLocalObject( holder, "QSTmsjArq1", QST_msjCrearArquero( npc, ( nAng + 120 ) % 360 ) );
    DelayCommand( 1.0, QST_msjTiroteo( npc, sId, GetCurrentHitPoints( npc ), 0 ) );
}

// arranca el reloj (una vez por destinatario verdadero)
void QST_msjEsperar( object npc );
void QST_msjEsperar( object npc ) {
    object holder = GetLocalObject( npc, "QSTmsjH" );
    if( !GetIsObjectValid( holder ) || GetLocalInt( npc, "QSTmsjReloj" ) )
        return;
    SetLocalInt( npc, "QSTmsjReloj", TRUE );
    AssignCommand( holder, DelayCommand( QST_MSJ_ESPERA, QST_msjDisparar( npc, GetLocalString( holder, "QSTid" ) ) ) );
}

///////////////////////////////// emboscadas ///////////////////////////////////////

// Deja el area como estaba cuando quede vacia: primero el encuentro del jefe (si lo hubo) y despues el SGE y CR propios.
void QST_msjRestaurar( object area, string sId );
void QST_msjRestaurar( object area, string sId ) {
    if( Area_isAPjInside( area ) ) {
        AssignCommand( area, DelayCommand( 30.0, QST_msjRestaurar( area, sId ) ) );
        return;
    }
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, FALSE );
    DeleteLocalInt( area, "QSTmsjSalidaOk" );
    DeleteLocalInt( area, "QSTmsjPuntos" );
    DeleteLocalInt( area, "QSTmsjAvanza" );
    DeleteLocalInt( area, "QSTmsjCarta" );
    DeleteLocalLocation( area, "QSTmsjEntrada" );
    QST_cazaRestaurarArea( area );
}

// Viaje del mercenario herido (qst_ase_inc): el grupo del jefe se va acercando al PJ (sin atacar por orden: al verlo pelean solos).
void QST_msjAvanzarEmboscada( object area, object pc ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        // (12/2026) esperan en su puesto y recien avanzan cuando el PJ esta a 30 m
        if( GetIsObjectValid( c ) && !GetIsDead( c ) && !GetIsInCombat( c ) && GetArea( c ) == area
            && ( !GetLocalInt( area, "QSTmsjSalidaOk" ) || GetDistanceBetween( c, pc ) <= 30.0 )
            && GetDistanceBetween( c, pc ) > 8.0 && GetCurrentAction( c ) != ACTION_MOVETOPOINT )
            AssignCommand( c, ActionMoveToObject( pc, FALSE, 6.0 ) );
    }
}

// Solo la mision de la carta: el grupo del jefe sale a cruzar al PJ. Camina hasta el lugar por donde entro al mapa (QSTmsjEntrada), no lo
// persigue. Al verlo pelean solos.
void QST_msjCruzarEmboscada( object area, object pc ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    location lEntrada = GetLocalLocation( area, "QSTmsjEntrada" );
    if( GetAreaFromLocation( lEntrada ) != area )
        return;
    if( !GetLocalInt( area, "QSTmsjAvanza" ) ) {
        // (12/2026) si esperan junto a la salida, arranca todo el grupo cuando el PJ esta a 30 m de alguno
        int bArranca = !GetLocalInt( area, "QSTmsjSalidaOk" );
        for( i = 0; i < n && !bArranca; i++ ) {
            object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
            bArranca = GetIsObjectValid( c ) && !GetIsDead( c ) && GetArea( c ) == area && GetDistanceBetween( c, pc ) <= 30.0;
        }
        if( !bArranca )
            return;
        SetLocalInt( area, "QSTmsjAvanza", TRUE );
    }
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) || GetIsInCombat( c ) || GetArea( c ) != area || GetLocalInt( c, "QSTllego" ) )
            continue;
        if( GetDistanceBetweenLocations( GetLocation( c ), lEntrada ) <= 6.0 )
            SetLocalInt( c, "QSTllego", TRUE ); // se queda ahi
        else if( GetCurrentAction( c ) != ACTION_MOVETOPOINT )
            AssignCommand( c, ActionMoveToLocation( lEntrada, FALSE ) );
    }
}

// (12/2026) Los bandidos esperan en el camino: marca el area con el punto junto a la transicion hacia el mapa siguiente
// de la ruta (8 m hacia el PJ). Lo usan QST_prepararZona, QST_gruposExtra y el spawn inicial del RandomSpawn.
void QST_msjMarcarSalida( object pc, object area, object destino );
void QST_msjMarcarSalida( object pc, object area, object destino ) {
    DeleteLocalInt( area, "QSTmsjSalidaOk" );
    DeleteLocalInt( area, "QSTmsjPuntos" );
    DeleteLocalInt( area, "QSTmsjAvanza" );
    SetLocalLocation( area, "QSTmsjEntrada", GetLocation( pc ) ); // por donde entro: hacia ahi camina el grupo del jefe
    sqlquery q = SqlPrepareQueryObject( GetModule(),
        "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
    SqlBindString( q, "@dest", GetResRef( destino ) );
    SqlBindString( q, "@cur", GetResRef( area ) );
    SqlBindInt( q, "@max", QST_MSJ_DIST_MAX );
    if( !SqlStep( q ) )
        return;
    string sSiguiente = SqlGetString( q, 0 );
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( ( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER )
            && GetResRef( GetArea( GetTransitionTarget( o ) ) ) == sSiguiente ) {
            vector vSal = GetPosition( o );
            vector vDir = GetPosition( pc ) - vSal;
            float fDist = VectorMagnitude( vDir );
            if( fDist < 35.0 )
                return; // la salida esta junto al PJ: que caigan como siempre
            SetLocalLocation( area, "QSTmsjSalida", Location( area, vSal + VectorNormalize( vDir ) * 8.0, 0.0 ) );
            SetLocalInt( area, "QSTmsjSalidaOk", TRUE );
            QST_dbg( pc, "emboscada: junto a la salida hacia " + sSiguiente );
            return;
        }
        o = GetNextObjectInArea( area );
    }
}

// El PJ con correspondencia entra a un mapa (lo llama rs_onenter antes del spawn; OBJECT_SELF = el area).
void QST_msjAlEntrar( object pc, object area );
void QST_msjAlEntrar( object pc, object area ) {
    object holder = GetLocalObject( pc, "QSTnpc" );
    if( !GetIsObjectValid( holder ) || GetLocalInt( pc, "QSTtipo" ) != 4 || !QST_msjTieneCarta( pc ) )
        return;
    string sRef = "|" + GetResRef( area ) + "|";
    string sVisto = GetLocalString( holder, "QSTmsjVisto" );
    if( FindSubString( sVisto, sRef ) >= 0 )
        return; // cada mapa cuenta una vez
    SetLocalString( holder, "QSTmsjVisto", sVisto + sRef );
    int nNorm = GetLocalInt( holder, "QSTmsjNormales" );
    int nJefe = GetLocalInt( holder, "QSTmsjJefes" );
    if( nNorm + nJefe <= 0 || area == GetLocalObject( holder, "QSTarea" ) || GetLocalInt( area, RS_crArea_PN ) <= 0
        || GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO || !QST_areaLibre( area ) )
        return;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) { // solo en mapas sin otros jugadores (el grupo puede acompañar)
        if( GetArea( m ) == area && !GetIsDM( m ) && !GetFactionEqual( m, pc ) )
            return;
        m = GetNextPC();
    }
    if( Random( 100 ) >= QST_MSJ_PROB_EMBOSCADA )
        return;
    int bJefe = Random( nNorm + nJefe ) < nJefe;
    int nCr = GetLocalInt( holder, "QSTcr" );
    string sId = GetLocalString( holder, "QSTid" );
    QST_msjMarcarSalida( pc, area, GetLocalObject( holder, "QSTarea" ) );
    SetLocalInt( area, "QSTmsjCarta", TRUE ); // los grupos comunes caminan (rs_vagar_inc)
    QST_cazaAlterarArea( area, 0, QST_ESC_SGE ); // SGE de bandidos, con el CR de la mision
    SetLocalInt( area, RS_crArea_PN, nCr );
    if( bJefe ) {
        SetLocalInt( area, "QSTforzarGrupo", TRUE );
        object oJefe = QST_prepararZona( area, sId, QST_ESC_SGE ); // CR + 2, todos con la marca Boss
        DeleteLocalInt( area, "QSTforzarGrupo" );
        if( GetIsObjectValid( oJefe ) ) {
            DeleteLocalString( oJefe, "QSTid" ); // no es un jefe de mision: matarlo no cumple nada
            // grupos adicionales con el CR de la mision
            SetLocalInt( area, RS_crArea_PN, nCr );
            QST_gruposExtra( area, QST_ESC_SGE, GetLocation( oJefe ) );
            SetLocalInt( area, RS_crArea_PN, nCr + QST_SUBA_CR );
            SetLocalObject( holder, "QSTmsjJefeArea", area );
            SetLocalInt( holder, "QSTmsjJefes", nJefe - 1 );
        }
        else
            QST_deshacerZona( area, TRUE );
    }
    else
        SetLocalInt( holder, "QSTmsjNormales", nNorm - 1 );
    AssignCommand( area, DelayCommand( 60.0, QST_msjRestaurar( area, sId ) ) );
}
