// qst_amb_inc - Mercader ambulante (12/2026). Incluido al final de qst_inc. Diseno: doc "Eventos de ruta: carreta rota y mercader ambulante".
//
// Al entrar a un area vacia con RDOcamino, o con "Ruta" o "Camino" en el nombre (RS_onPcEntersArea -> qst_nino_enter), 2 %: el area queda sin spawn y
// aparece un mercader parado en el camino con su carreta (zep_wagon001) y dos caballos (caballo90), como el sistema de carretas, y al
// menos 4 mercenarios (los blueprints party* de las posadas, del nivel mas cercano al CR del mapa) en la faccion de los mercaderes. Los mercenarios
// no dan XP, oro ni botin. El mercader vende entre 5 y 10 objetos de CR = nivel del PJ que lo encontro + 2 al 400 % (tienda creada desde "armaduras",
// con los scripts amb_tienda_open/close: mismas reglas que las tiendas de ciudad) y no compra nada. Si alguien ataca al mercader o a un
// mercenario, el mercader tira algo al piso, sale humo y se va con la carreta y los caballos; los mercenarios se vuelven hostiles.
// Debug (qst_debug + qst_debug_forzar tipo 6): sale siempre en mapas de ruta.

#include "location_tools"

const int    CAR_UNO_DE        = 4;     // de cada 4 mercaderes ambulantes, uno sale con la carreta rota
const int    CAR_NIVEL_MAX     = 10;    // la carreta rota solo sale a PJs de este nivel o menos
const int    AMB_PROB            = 2;
const float  AMB_DESNIVEL        = 0.75; // diferencia de altura maxima entre carreta, mercader y caballos
const string AMB_MERCADER        = "vendedor";
const string AMB_CARRETA         = "zep_wagon001";
const string AMB_CABALLO         = "caballo90";
const string AMB_TIENDA_BASE     = "armaduras"; // MarkUp 400
const int    AMB_MERCENARIOS     = 4;
const float  AMB_PULSO           = 2.0;
const int    AMB_VIDA            = 1800;        // segundos que se queda si nadie lo molesta

// Ruta: camino entre ciudades (variable de area RDOcamino) o "ruta"/"camino" en el nombre.
int AMB_esRuta( object area );
int AMB_esRuta( object area ) {
    if( GetLocalInt( area, "RDOcamino" ) )
        return TRUE;
    string s = GetStringLowerCase( GetName( area ) );
    return FindSubString( s, "ruta" ) != -1 || FindSubString( s, "camino" ) != -1;
}

// Depuracion: al log del servidor y a todos los PJs con CD key en qst_debug.
void AMB_log( object area, string sMsg );
void AMB_log( object area, string sMsg ) {
    sMsg = "mercader ambulante [" + GetName( area ) + "]: " + sMsg;
    WriteTimestampedLogEntry( "QST: " + sMsg );
    object p = GetFirstPC();
    while( GetIsObjectValid( p ) ) {
        QST_dbg( p, sMsg );
        p = GetNextPC();
    }
}

void AMB_sinIA( object o, string sConv );
void AMB_sinIA( object o, string sConv ) {
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_NOTICE, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DISTURBED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_END_COMBATROUND, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_RESTED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_USER_DEFINED_EVENT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DEATH, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, sConv );
    AssignCommand( o, ClearAllActions( TRUE ) );
}

// TRUE si alguien de un grupo de PJ ataco o dano a 'o'.
int AMB_atacado( object o );
int AMB_atacado( object o ) {
    object a = GetLastAttacker( o );
    object d = GetLastDamager( o );
    return ( GetIsObjectValid( a ) && GetIsPC( GetFactionLeader( a ) ) ) || ( GetIsObjectValid( d ) && GetIsPC( GetFactionLeader( d ) ) )
        || GetCurrentHitPoints( o ) < GetMaxHitPoints( o );
}

// El mercader se va: tira algo al piso, humo, y desaparece con la carreta, los caballos y la tienda. Con bTraicion los
// mercenarios se vuelven hostiles; si no, solo dejan de estar exentos de la limpieza del area.
void AMB_irse( object npc, int bTraicion );
void AMB_irse( object npc, int bTraicion ) {
    if( GetLocalInt( npc, "AMByendo" ) )
        return;
    SetLocalInt( npc, "AMByendo", TRUE );
    object area = GetArea( npc );
    string sId = GetLocalString( npc, "AMBid" );
    if( bTraicion ) {
        AssignCommand( npc, SpeakString( "¡Traidores! ¡A ellos, muchachos!" ) );
        int n = GetLocalInt( area, "QSTcN" );
        int i;
        for( i = 0; i < n; i++ ) {
            object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
            if( !GetIsObjectValid( c ) || GetIsDead( c ) )
                continue;
            ChangeToStandardFaction( c, STANDARD_FACTION_HOSTILE );
            AssignCommand( c, ClearAllActions( TRUE ) );
            object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, c );
            if( GetIsObjectValid( pc ) )
                AssignCommand( c, ActionAttack( pc ) );
        }
    }
    else {
        if( !GetLocalInt( npc, "AMBsinDespedida" ) ) // (12/2026) la carreta rota usa sus propias frases
            AssignCommand( npc, SpeakString( "Bueno, el camino me espera. ¡Buen viaje!" ) );
        // sin traición, los mercenarios se van con la carreta
        if( GetLocalString( area, "QSTid" ) == sId ) {
            int m = GetLocalInt( area, "QSTcN" );
            int k;
            for( k = 0; k < m; k++ ) {
                object merc = GetLocalObject( area, "QSTc" + IntToString( k ) );
                if( !GetIsObjectValid( merc ) || GetIsDead( merc ) )
                    continue;
                SetPlotFlag( merc, FALSE );
                SetImmortal( merc, FALSE );
                AssignCommand( merc, ClearAllActions( TRUE ) );
                AssignCommand( merc, SetIsDestroyable( TRUE, FALSE, FALSE ) );
                DelayCommand( 1.4, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( merc ) ) );
                DestroyObject( merc, 1.8 );
            }
        }
    }
    AssignCommand( npc, ClearAllActions( TRUE ) );
    AssignCommand( npc, ActionPlayAnimation( ANIMATION_LOOPING_GET_LOW, 1.0, 1.0 ) );
    object oCarreta = GetLocalObject( npc, "AMBcarreta" );
    object oCab1 = GetLocalObject( npc, "AMBcaballo1" );
    object oCab2 = GetLocalObject( npc, "AMBcaballo2" );
    object oTienda = GetLocalObject( npc, "AMBtienda" );
    location l = GetLocation( npc );
    DelayCommand( 1.0, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), l ) );
    DelayCommand( 1.2, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( oCarreta ) ) );
    DelayCommand( 1.3, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( oCab1 ) ) );
    DelayCommand( 1.4, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), GetLocation( oCab2 ) ) );
    DelayCommand( 1.5, ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_DISPEL_DISJUNCTION ), l ) );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && GetLocalObject( c, "QSTnpcVentana" ) == npc ) {
            int nTok = NuiFindWindow( c, "qst_amb" );
            if( nTok != 0 ) NuiDestroy( c, nTok );
        }
        c = GetNextPC();
    }
    SetPlotFlag( npc, FALSE );
    SetPlotFlag( oCarreta, FALSE );
    SetPlotFlag( oCab1, FALSE );
    SetPlotFlag( oCab2, FALSE );
    AssignCommand( npc, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    AssignCommand( oCab1, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    AssignCommand( oCab2, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    DestroyObject( npc, 1.8 );
    DestroyObject( oCarreta, 1.8 );
    DestroyObject( oCab1, 1.8 );
    DestroyObject( oCab2, 1.8 );
    DestroyObject( oTienda, 1.8 );
    DeleteLocalObject( area, "AMBnpc" );
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, FALSE ); // el area vuelve a su spawn (si hubo traicion, los mercenarios quedan peleando)
}

void AMB_pulso( string sId );
void AMB_pulso( string sId ) {
    object npc = OBJECT_SELF;
    if( GetLocalString( npc, "AMBid" ) != sId || GetLocalInt( npc, "AMByendo" ) )
        return;
    object area = GetArea( npc );
    // ataque al mercader o a un mercenario
    int bAtaque = AMB_atacado( npc );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n && !bAtaque; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && ( GetIsDead( c ) || AMB_atacado( c ) ) )
            bAtaque = TRUE;
    }
    if( bAtaque ) {
        AMB_log( area, "se va: atacaron al mercader o a un mercenario" );
        AMB_irse( npc, TRUE );
        return;
    }
    // se va solo si pasa su tiempo o el area queda vacia un rato
    int nVacio = Area_isAPjInside( area ) ? 0 : GetLocalInt( npc, "AMBvacio" ) + 1;
    SetLocalInt( npc, "AMBvacio", nVacio );
    if( QST_ahora() > GetLocalInt( npc, "AMBhasta" ) || nVacio > 90 ) { // 3 minutos sin nadie
        AMB_log( area, nVacio > 90 ? "se va: 3 minutos sin PJs en el area" : "se va: cumplio su tiempo" );
        AMB_irse( npc, FALSE );
        return;
    }
    DelayCommand( AMB_PULSO, AMB_pulso( sId ) );
}

// Clic en el mercader (qst_onconv): abre la tienda.
void AMB_hablar( object pc, object npc );
void AMB_hablar( object pc, object npc ) {
    if( GetLocalInt( npc, "AMByendo" ) )
        return;
    object oTienda = GetLocalObject( npc, "AMBtienda" );
    if( !GetIsObjectValid( oTienda ) )
        return;
    AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
    AssignCommand( npc, SpeakString( "¡Pase, pase! Lo mejor que se puede encontrar entre ciudad y ciudad. Eso sí, no compro nada." ) );
    SetStoreGold( oTienda, 0 );
    SetStoreMaxBuyPrice( oTienda, 0 );
    OpenStore( oTienda, pc );
}

// Arma el evento en 'area' para 'pc' que acaba de entrar. Devuelve TRUE si salio.
// Blueprint de un mercenario de posada (party<letra>00<n>, ver Mercenario_generar) del nivel mas cercano al CR.
// Grupos: 0 = nivel 4, 1 = nivel 6, 2 = nivel 8, 3 = nivel 11, 4 = nivel 14 o mas.
string AMB_resrefMercenario( int nCr );
string AMB_resrefMercenario( int nCr ) {
    int nGrupo = nCr <= 4 ? 0 : nCr <= 6 ? 1 : nCr <= 9 ? 2 : nCr <= 12 ? 3 : 4;
    int nLetra = Random( 5 );
    int nPorGrupo = nLetra == 0 || nLetra == 3 ? 20 : nLetra == 1 ? 16 : nLetra == 2 ? 18 : 12;
    return "party" + GetSubString( "abcde", nLetra, 1 ) + "00" + IntToString( 1 + Random( nPorGrupo ) + nGrupo * nPorGrupo );
}

// Marca el area como ocupada (sin spawn ni refuerzos) y crea los mercenarios; QST_deshacerZona la deja como estaba.
// Devuelve cuantos se crearon.
location AMB_enSuelo( location lPc, float fAdel, float fLado, float fGiro );
// bJunto (carreta rota): lPc es la carreta y nacen a su lado, no delante del PJ
int AMB_crearMercenarios( object area, string sId, location lPc, int nCr, int bJunto = FALSE );
int AMB_crearMercenarios( object area, string sId, location lPc, int nCr, int bJunto = FALSE ) {
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );
    int n = 0;
    int i;
    for( i = 0; i < AMB_MERCENARIOS; i++ ) {
        float fDist = 15.0 + 3.0 * IntToFloat( i );
        float fLado = i % 2 == 0 ? -3.0 : 4.0;
        string sRes = AMB_resrefMercenario( nCr );
        if( bJunto ) // carreta rota: cuerpo a cuerpo (party a = barbaros y guerreros, d = monjes, paladines y exploradores)
            sRes = "party" + ( Random( 2 ) ? "a" : "d" ) + GetSubString( sRes, 6, 10 );
        location lAqui = bJunto ? AMB_enSuelo( lPc, i < 2 ? 3.0 : -3.0, i % 2 == 0 ? 2.0 : -2.0, 0.0 )
            : Location_createRelative( lPc, fDist, fLado, 180.0 );
        object c = CreateObject( OBJECT_TYPE_CREATURE, sRes, lAqui, FALSE, RS_CRIATURA_TAG );
        if( !GetIsObjectValid( c ) ) {
            WriteTimestampedLogEntry( "QST: mercader ambulante: no existe el blueprint " + sRes );
            continue;
        }
        SetEventScript( c, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "amb_guardia" ); // no conversan ni se contratan
        SetLocalInt( c, RS_isCleanExempt_VN, TRUE );
        SetLocalInt( c, "INFcivil", TRUE ); // matarlo da infamia (grd_agresion)
        SetLootable( c, FALSE );
        object oArma = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, c );
        if( bJunto && GetWeaponRanged( oArma ) ) { // los exploradores con arco cambian a espada
            DestroyObject( oArma );
            object oEspada = CreateItemOnObject( "nw_wswls001", c );
            DelayCommand( 1.0, AssignCommand( c, ActionEquipItem( oEspada, INVENTORY_SLOT_RIGHTHAND ) ) );
        }
        SetLocalObject( area, "QSTc" + IntToString( n ), c );
        n++;
    }
    SetLocalInt( area, "QSTcN", n );
    return n;
}

// Punto a ( adelante, lado ) del PJ, apoyado en el suelo
location AMB_enSuelo( location lPc, float fAdel, float fLado, float fGiro );
location AMB_enSuelo( location lPc, float fAdel, float fLado, float fGiro ) {
    location l = Location_createRelative( lPc, fAdel, fLado, fGiro );
    vector v = GetPositionFromLocation( l );
    v.z = GetGroundHeight( l );
    return Location( GetAreaFromLocation( l ), v, GetFacingFromLocation( l ) );
}

// TRUE si la carreta, el mercader y los dos caballos quedan en suelo caminable y a la misma altura (desnivel max AMB_DESNIVEL)
int AMB_lugarBueno( location lPc, float fAdel, float fLado );
int AMB_lugarBueno( location lPc, float fAdel, float fLado ) {
    object area = GetAreaFromLocation( lPc );
    float fAncho = GetAreaSize( AREA_WIDTH, area ) * 10.0;
    float fAlto = GetAreaSize( AREA_HEIGHT, area ) * 10.0;
    float fBase = GetGroundHeight( Location_createRelative( lPc, 20.0 + fAdel, fLado, 0.0 ) );
    int i;
    for( i = 0; i < 4; i++ ) {
        float a = i == 0 ? 20.0 : ( i == 1 ? 17.0 : 26.0 );
        float t = i == 0 ? 0.0 : ( i == 1 ? 2.5 : ( i == 2 ? 1.0 : -1.0 ) );
        location l = Location_createRelative( lPc, a + fAdel, t + fLado, 0.0 );
        vector v = GetPositionFromLocation( l );
        if( v.x < 0.0 || v.y < 0.0 || v.x > fAncho || v.y > fAlto )
            return FALSE;
        if( Get2DAString( "surfacemat", "Walk", GetSurfaceMaterial( l ) ) != "1" )
            return FALSE;
        if( fabs( GetGroundHeight( l ) - fBase ) > AMB_DESNIVEL )
            return FALSE;
    }
    return TRUE;
}

int AMB_crear( object area, object pc );
int AMB_crear( object area, object pc ) {
    int nCr = GetLocalInt( area, RS_crArea_PN ); // CR real del mapa (sin el factor de transito)
    location lPc = GetLocation( pc );
    // buscar un lugar parejo delante de quien entra, corriendo el conjunto si hace falta
    float fAdel = 0.0;
    float fLado = 0.0;
    int bOk = FALSE;
    int k;
    for( k = 0; k < 15 && !bOk; k++ ) {
        int a = k / 3;
        fAdel = a == 0 ? 0.0 : ( a == 1 ? -4.0 : ( a == 2 ? 4.0 : ( a == 3 ? 8.0 : 12.0 ) ) );
        fLado = k % 3 == 0 ? 0.0 : ( k % 3 == 1 ? 3.0 : -3.0 );
        bOk = AMB_lugarBueno( lPc, fAdel, fLado );
    }
    if( !bOk ) {
        AMB_log( area, "NO sale, no hay un lugar parejo para la carreta y los caballos" );
        return FALSE;
    }
    location lCarreta = AMB_enSuelo( lPc, 20.0 + fAdel, fLado, 180.0 ); // en el camino, delante de quien entra; la carreta esta girada 180
    location lNpc = AMB_enSuelo( lPc, 17.0 + fAdel, 2.5 + fLado, 180.0 );
    string sId = "AMB" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    // mercenarios de posada, en la faccion de los mercaderes
    int n = AMB_crearMercenarios( area, sId, lPc, nCr );
    if( n < 3 ) {
        AMB_log( area, "NO sale, solo se crearon " + IntToString( n ) + " mercenarios (minimo 3)" );
        QST_deshacerZona( area, TRUE );
        return FALSE;
    }
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) )
            continue;
        ChangeToStandardFaction( c, STANDARD_FACTION_MERCHANT );
        AssignCommand( c, ClearAllActions( TRUE ) );
        SetName( c, GetGender( c ) == GENDER_FEMALE ? "Mercenaria" : "Mercenario" );
        // sin oro ni botin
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
    }
    // mercader, carreta, caballos y tienda
    object npc = CreateObject( OBJECT_TYPE_CREATURE, AMB_MERCADER, lNpc, FALSE, "AMBmercader" );
    object oCarreta = CreateObject( OBJECT_TYPE_PLACEABLE, AMB_CARRETA, lCarreta );
    object oCab1 = CreateObject( OBJECT_TYPE_CREATURE, AMB_CABALLO, AMB_enSuelo( lPc, 26.0 + fAdel, 1.0 + fLado, 0.0 ) );
    object oCab2 = CreateObject( OBJECT_TYPE_CREATURE, AMB_CABALLO, AMB_enSuelo( lPc, 26.0 + fAdel, -1.0 + fLado, 0.0 ) );
    object oTienda = CreateObject( OBJECT_TYPE_STORE, AMB_TIENDA_BASE, lNpc, FALSE, "AMBtienda" );
    if( !GetIsObjectValid( npc ) || !GetIsObjectValid( oTienda ) ) {
        AMB_log( area, "NO sale, fallo la creacion de: " + ( GetIsObjectValid( npc ) ? "" : "mercader (" + AMB_MERCADER + ") " ) + ( GetIsObjectValid( oTienda ) ? "" : "tienda (" + AMB_TIENDA_BASE + ")" ) );
        DestroyObject( npc );
        DestroyObject( oCarreta );
        DestroyObject( oCab1 );
        DestroyObject( oCab2 );
        DestroyObject( oTienda );
        QST_deshacerZona( area, TRUE );
        return FALSE;
    }
    SetName( npc, "Mercader ambulante" );
    AMB_sinIA( npc, "qst_onconv" );
    SetPlotFlag( npc, TRUE );
    SetLocalInt( npc, "AMBnpc", TRUE );
    SetLocalString( npc, "AMBid", sId );
    SetLocalInt( npc, "AMBhasta", QST_ahora() + AMB_VIDA );
    SetLocalObject( npc, "AMBcarreta", oCarreta );
    SetLocalObject( npc, "AMBcaballo1", oCab1 );
    SetLocalObject( npc, "AMBcaballo2", oCab2 );
    SetLocalObject( npc, "AMBtienda", oTienda );
    SetPlotFlag( oCarreta, TRUE );
    AMB_sinIA( oCab1, "" );
    AMB_sinIA( oCab2, "" );
    SetPlotFlag( oCab1, TRUE );
    SetPlotFlag( oCab2, TRUE );
    // tienda: mismas reglas que las de ciudad (amb_tienda_open/close), 5 a 10 objetos segun el nivel del PJ que lo encontro, no compra nada
    SetName( oTienda, "Mercader ambulante" );
    SetEventScript( oTienda, EVENT_SCRIPT_STORE_ON_OPEN, "amb_tienda_open" );
    SetEventScript( oTienda, EVENT_SCRIPT_STORE_ON_CLOSE, "amb_tienda_close" );
    int nNivel = QST_nivelPj( pc ); // nivel del PJ que lo encontro, con el ajuste de subraza
    SetLocalInt( oTienda, "AMBnivel", nNivel > 0 ? nNivel : 1 );
    SetLocalObject( oTienda, "AMBnpc", npc );
    ExecuteScript( "amb_tienda_stock", oTienda );
    SetStoreGold( oTienda, 0 );
    SetStoreMaxBuyPrice( oTienda, 0 );
    SetLocalObject( area, "AMBnpc", npc );
    AssignCommand( npc, SpeakString( "¡Eh, viajero! ¡Mercancía fina en mitad del camino!" ) );
    AssignCommand( npc, DelayCommand( AMB_PULSO, AMB_pulso( sId ) ) );
    vector v = GetPosition( npc );
    AMB_log( area, "SALE con " + IntToString( n ) + " mercenarios de CR " + IntToString( nCr ) + " en x " + IntToString( FloatToInt( v.x ) ) + " y " + IntToString( FloatToInt( v.y ) ) +
        ( GetIsObjectValid( oCarreta ) ? "" : "; OJO: no se creo la carreta" ) + ( GetIsObjectValid( oCab1 ) && GetIsObjectValid( oCab2 ) ? "" : "; OJO: faltan caballos" ) );
    return TRUE;
}

// (12/2026) Nivel de la party presente en el area segun el reparto de XP (SPC_calcularParty): los lugares hasta
// cuatro se llenan con fantasmas, asi que un PJ solo cuenta por debajo de su nivel. Referencia: el miembro mayor.
int CAR_nivelParty( object pc, object area );
int CAR_nivelParty( object pc, object area ) {
    int nMayor = QST_nivelPj( pc );
    object oMiembro = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( oMiembro ) ) {
        if( GetArea( oMiembro ) == area && QST_nivelPj( oMiembro ) > nMayor )
            nMayor = QST_nivelPj( oMiembro );
        oMiembro = GetNextFactionMember( pc, TRUE );
    }
    struct SPC_ResultadoParty party = SPC_calcularParty( pc, nMayor, area );
    return party.nivelParty < 1.0 ? nMayor : FloatToInt( party.nivelParty + 0.5 );
}

// Entrada de un PJ a un area con spawn (qst_nino_enter), antes del spawn. Devuelve TRUE si salio el mercader.
int AMB_onEnter( object area, object pc );
int AMB_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 6, 6 ) )
        return FALSE;
    if( GetIsDM( pc ) || GetIsDead( pc ) || !GetIsPC( pc ) )
        return FALSE;
    int bDbg = QST_esDebug( pc );
    int nTipo = 0;
    if( bDbg ) {
        QST_dbgLeer( pc );
        nTipo = GetLocalInt( pc, "QSTdbgTipo" );
    }
    string sPre = "mercader ambulante [" + GetName( area ) + "]: ";
    if( nTipo == 6 && GetLocalInt( pc, "QSTdbgSub" ) == 2 ) // carreta rota forzada (CAR_onEnter): nunca el mercader sano
        return FALSE;
    if( !AMB_esRuta( area ) ) {
        if( nTipo == 6 )
            QST_dbg( pc, sPre + "no sale, el area no es camino (RDOcamino) ni tiene 'ruta' o 'camino' en el nombre" );
        return FALSE;
    }
    if( nTipo != 6 ) {
        QST_dbg( pc, sPre + "sin forzar (tu tipo en qst_debug_forzar es " + IntToString( nTipo ) + ", para forzarlo es 6); se tira " + IntToString( AMB_PROB ) + "%" );
        if( Random( 100 ) >= AMB_PROB ) {
            QST_dbg( pc, sPre + "no salio el sorteo" );
            return FALSE;
        }
    }
    string sNo = "";
    if( GetLocalString( area, RS_sge_PN ) == "" ) sNo = "el area no tiene SGE";
    else if( GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) ) sNo = "es ciudad o lugar seguro";
    else if( GetLocalString( area, "QSTid" ) != "" ) sNo = "el area tiene otra mision o un mercader anterior (" + GetLocalString( area, "QSTid" ) + ")";
    else if( GetLocalInt( area, "QSTcazaAlt" ) ) sNo = "hay una caceria en el area";
    else if( GetLocalInt( area, "QSTescApag" ) ) sNo = "hay una escolta en el area";
    else if( GetLocalString( area, "TABid" ) != "" ) sNo = "hay un evento de tablon en el area";
    else if( GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) ) sNo = "esta el nino perdido";
    else if( GetIsObjectValid( GetLocalObject( area, "AMBnpc" ) ) ) sNo = "ya hay un mercader en el area";
    else if( GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO ) sNo = "el area no esta vacia (estado " + IntToString( GetLocalInt( area, RS_estado_VN ) ) + "); hay que esperar a que se limpie";
    if( sNo != "" ) {
        QST_dbg( pc, sPre + "no sale, " + sNo );
        return FALSE;
    }
    // (12/2026) subtipo: 1 de cada CAR_UNO_DE sale con la carreta rota (qst_car_inc); si no encuentra lugar, mercader normal.
    // Solo si el nivel de party (con fantasmas) no pasa de CAR_NIVEL_MAX.
    // /quest 6 [sub]: 1 mercader normal, 2 carreta rota (CAR_onEnter); sin sub, el sorteo de siempre
    int nSub = nTipo == 6 ? GetLocalInt( pc, "QSTdbgSub" ) : 0;
    if( nSub == 0 && CAR_nivelParty( pc, area ) <= CAR_NIVEL_MAX && Random( CAR_UNO_DE ) == 0 && CAR_crear( area, pc ) )
        return TRUE;
    return AMB_crear( area, pc );
}
