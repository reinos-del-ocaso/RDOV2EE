// qst_ase_inc - El mercenario herido (12/2026). Incluido al final de qst_inc, despues de qst_mer_inc.
//
// 2 % al entrar a un area con spawn, vacia y que NO sea camino: el area queda sin spawn y, a unos 30 m, 3 o 4 bandidos rodean a un
// mercenario derribado (de rodillas, muy malherido) entre los cuerpos de sus companeros. Cuando un PJ los percibe empieza la charla
// entre ellos; a los 30 s lo matan y se van. Si un PJ se acerca, el jefe lo frena con una ventana: persuadir, enganar, intimidar
// (d20 + habilidad contra 10 + CR), atacar o irse. Exito: se van; por 10 o mas: ademas dejan oro (tope 500, no escala). Fallo:
// ultima advertencia, solo queda atacar o irse. Fallo por 10 o mas: matan al herido y despues atacan. En la pelea lo ignoran.
// Salvado, pide que lo lleven a la ciudad mas cercana: 300 XP por mapa a cada miembro presente y un hito permanente
// (rdo_hito_inc). En el viaje puede haber emboscadas de bandidos, como las del mensajero.
// Enfriamiento: una semana real por personaje desde que empieza la escena (si nunca la vieron, no cuenta).
// Debug (qst_debug + qst_debug_forzar tipo 8): sale siempre, sin enfriamiento.
#include "rdo_hito_inc"

const int   ASE_PROB        = 2;
const int   ASE_ENFRIA      = 604800; // una semana real
const int   ASE_CR_MIN      = 5;      // los bandidos mas flojos son CR 3: por debajo, 3 juntos serian demasiado
const int   ASE_SEG_MATAN   = 30;     // segundos desde que los perciben hasta que lo matan
const int   ASE_SEG_PAUSA   = 45;     // con la ventana abierta el tiempo se detiene, como mucho esto
const float ASE_DIST_ALTO   = 10.0;   // a esta distancia frenan al PJ
const int   ASE_ORO_MAX     = 500;
const int   ASE_XP_MAPA     = 300;
const int   ASE_VACIO       = 180;    // segundos sin PJ en el area antes de retirar la escena
const float ASE_PULSO_VIAJE = 2.0;
const int   ASE_PROB_EMBOSCADA = 20;  // por mapa vacio del viaje, como el mensajero
const int   ASE_FASE_ESPERA  = 1;
const int   ASE_FASE_CHARLA  = 2;
const int   ASE_FASE_PELEA   = 3;
const int   ASE_FASE_SALVADO = 4;
const int   ASE_FASE_FIN     = 5;

// Ciudades y aldeas donde queda a salvo (ademas de las areas con QSTciudad). A diferencia del nino perdido, las posadas no cuentan.
const string ASE_CIUDADES =
    "|ornalpen|colinabria|area072|area125|benzormercad|bencityse1|bencityne1|bencityno1|broantiguo|bromerca|brotemple|broolddok" +
    "|bronewdok|bropuertaocc|tobdistfortaleza|tobdisttemple|tobdistnorthgate|shaazarak|";

int ASE_esCiudad( object a );
int ASE_esCiudad( object a ) {
    return GetLocalInt( a, "QSTciudad" ) || FindSubString( ASE_CIUDADES, "|" + GetResRef( a ) + "|" ) >= 0;
}

// La ciudad mas cercana por el grafo; la distancia queda en "ASEdist" del modulo.
object ASE_ciudadCercana( object origen );
object ASE_ciudadCercana( object origen ) {
    object oMod = GetModule();
    SetLocalInt( oMod, "ASEdist", 0 );
    if( !GetLocalInt( oMod, "QSTgrafoListo" ) )
        return OBJECT_INVALID;
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT ref, MIN(d) AS dd FROM r GROUP BY ref ORDER BY dd;" );
    SqlBindString( q, "@o", GetResRef( origen ) );
    SqlBindInt( q, "@max", QST_MSJ_DIST_MAX );
    while( SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( a ) && a != origen && ASE_esCiudad( a ) ) {
            SetLocalInt( oMod, "ASEdist", SqlGetInt( q, 1 ) );
            return a;
        }
    }
    return OBJECT_INVALID;
}

/////////////////////////////// persistencia ///////////////////////////////////

void ASE_tabla();
void ASE_tabla() {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_ase(clave TEXT PRIMARY KEY, hasta INTEGER NOT NULL DEFAULT 0);" ) );
}

// TRUE si algun PJ del grupo ya vio la escena hace menos de una semana.
int ASE_enfriado( object pc );
int ASE_enfriado( object pc ) {
    ASE_tabla();
    int nAhora = QST_ahora();
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT hasta FROM qst_ase WHERE clave = @k;" );
        SqlBindString( q, "@k", QST_clave( m ) );
        if( SqlStep( q ) && SqlGetInt( q, 0 ) > nAhora )
            return TRUE;
        m = GetNextFactionMember( pc, TRUE );
    }
    return FALSE;
}

void ASE_enfriar( object area );
void ASE_enfriar( object area ) {
    ASE_tabla();
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && !GetIsDM( m ) ) {
            sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT INTO qst_ase(clave, hasta) VALUES(@k, @h) ON CONFLICT(clave) DO UPDATE SET hasta = @h;" );
            SqlBindString( q, "@k", QST_clave( m ) );
            SqlBindInt( q, "@h", QST_ahora() + ASE_ENFRIA );
            SqlStep( q );
        }
        m = GetNextPC();
    }
}

/////////////////////////////// textos /////////////////////////////////////////

// Frase n (0 a 5) de la charla nVar. El primer caracter dice quien habla: L el jefe, H el herido.
string ASE_frase( int nVar, int n );
string ASE_frase( int nVar, int n ) {
    if( nVar == 0 ) {
        switch( n ) {
            case 0: return "LHasta aquí llegaste. ¿De verdad creíste que no íbamos a encontrarte?";
            case 1: return "HMis compañeros... los habéis matado a todos...";
            case 2: return "LLe pusieron precio a tu cabeza, y ellos se pusieron en medio. Así es este oficio.";
            case 3: return "HQuien os paga... hará lo mismo con vosotros. Lo sabéis.";
            case 4: return "LPuede ser. Pero hoy quien está de rodillas eres tú.";
        }
        return "L¿Unas últimas palabras? ¿No? Mejor. Acabemos con esto.";
    }
    if( nVar == 1 ) {
        switch( n ) {
            case 0: return "LTe avisamos. Te dijimos que esto iba a pasar si seguías haciendo preguntas.";
            case 1: return "HYo solo... cumplía con mi trabajo...";
            case 2: return "LY nosotros con el nuestro. Tres días siguiéndote el rastro. ¡Tres!";
            case 3: return "HOs daré lo que llevo... todo... dejadme ir...";
            case 4: return "LNo vinimos por tu bolsa. Vinimos por ti.";
        }
        return "LNada personal. Bueno... un poco sí.";
    }
    switch( n ) {
        case 0: return "L¡Mirad quién dejó de correr por fin!";
        case 1: return "HSabía... que nunca debí aceptar aquel contrato...";
        case 2: return "LSabías demasiado, ese fue el problema. Y lo contaste, que fue peor.";
        case 3: return "HNo le dije nada a nadie... lo juro...";
        case 4: return "LEso ya no importa. Nos pagan por el silencio, y el tuyo sale barato.";
    }
    return "LCierra los ojos, que es más fácil.";
}

/////////////////////////////// escena /////////////////////////////////////////

void ASE_sinBotin( object c );
void ASE_sinBotin( object c ) {
    SetLootable( c, FALSE );
    SetLocalInt( c, "SPCsinPremio", TRUE );
    TakeGoldFromCreature( GetGold( c ), c, TRUE );
    object it = GetFirstItemInInventory( c );
    while( GetIsObjectValid( it ) ) {
        SetDroppableFlag( it, FALSE );
        it = GetNextItemInInventory( c );
    }
    int n;
    for( n = 0; n < NUM_INVENTORY_SLOTS; n++ ) {
        object e = GetItemInSlot( n, c );
        if( GetIsObjectValid( e ) )
            SetDroppableFlag( e, FALSE );
    }
}

void ASE_borrar( object o );
void ASE_borrar( object o ) {
    if( !GetIsObjectValid( o ) )
        return;
    SetPlotFlag( o, FALSE );
    SetImmortal( o, FALSE );
    AssignCommand( o, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    DestroyObject( o, 0.3 );
}

// TRUE si el punto esta dentro del area, es caminable y no difiere mas de fDesnivel de la altura fBase.
int ASE_puntoBueno( location l, float fBase, float fDesnivel );
int ASE_puntoBueno( location l, float fBase, float fDesnivel ) {
    object area = GetAreaFromLocation( l );
    vector v = GetPositionFromLocation( l );
    if( v.x < 5.0 || v.y < 5.0 || v.x > GetAreaSize( AREA_WIDTH, area ) * 10.0 - 5.0 || v.y > GetAreaSize( AREA_HEIGHT, area ) * 10.0 - 5.0 )
        return FALSE;
    if( Get2DAString( "surfacemat", "Walk", GetSurfaceMaterial( l ) ) != "1" )
        return FALSE;
    return fabs( GetGroundHeight( l ) - fBase ) <= fDesnivel;
}

// Centro de la escena: a 25-40 m de quien entra, hacia adentro del mapa, con todo el lugar parejo. Primero los que tienen linea de vision;
// bajo techo, solo esos (podria quedar del otro lado de una pared). Deja "ASElugar" en el area; FALSE si no hay.
int ASE_buscarLugar( object area, object pc );
int ASE_buscarLugar( object area, object pc ) {
    location lPc = GetLocation( pc );
    vector vPc = GetPosition( pc );
    float fPc = GetGroundHeight( lPc );
    vector vCentro = Vector( GetAreaSize( AREA_WIDTH, area ) * 5.0, GetAreaSize( AREA_HEIGHT, area ) * 5.0, vPc.z );
    float fBase = VectorToAngle( vCentro - vPc );
    vector vOjos = Vector( 0.0, 0.0, 1.5 );
    int nPasadas = GetIsAreaInterior( area ) ? 1 : 2;
    int p;
    int d;
    int a;
    int k;
    for( p = 0; p < nPasadas; p++ ) {
        for( d = 0; d < 4; d++ ) {
            float fDist = d == 0 ? 30.0 : ( d == 1 ? 35.0 : ( d == 2 ? 25.0 : 40.0 ) );
            for( a = 0; a < 9; a++ ) {
                float fAng = fBase + IntToFloat( ( a + 1 ) / 2 * 20 ) * ( a % 2 == 0 ? 1.0 : -1.0 );
                location l = QST_ubicCerca( lPc, fDist, fAng );
                float fSuelo = GetGroundHeight( l );
                if( !ASE_puntoBueno( l, fPc, 2.0 ) )
                    continue;
                vector v = GetPositionFromLocation( l );
                v.z = fSuelo;
                if( p == 0 && !LineOfSightVector( Vector( vPc.x, vPc.y, fPc ) + vOjos, v + vOjos ) )
                    continue;
                int bOk = TRUE;
                for( k = 0; k < 8 && bOk; k++ )
                    bOk = ASE_puntoBueno( QST_ubicCerca( l, 2.5, IntToFloat( k * 45 ) ), fSuelo, AMB_DESNIVEL )
                        && ASE_puntoBueno( QST_ubicCerca( l, 5.5, IntToFloat( k * 45 ) ), fSuelo, AMB_DESNIVEL );
                if( !bOk )
                    continue;
                SetLocalLocation( area, "ASElugar", Location( area, v, fAng + 180.0 ) );
                return TRUE;
            }
        }
    }
    return FALSE;
}

// Punto alrededor del centro, apoyado en el suelo y mirando hacia el.
location ASE_alrededor( location lCentro, float fDist, float fAng );
location ASE_alrededor( location lCentro, float fDist, float fAng ) {
    location l = QST_ubicCerca( lCentro, fDist, fAng );
    vector v = GetPositionFromLocation( l );
    v.z = GetGroundHeight( l );
    return Location( GetAreaFromLocation( l ), v, fAng + 180.0 );
}

// Derriba al mercenario: es el derribo del juego (cae hacia adelante y queda de rodillas), sostenido.
void ASE_derribar( object h );
void ASE_derribar( object h ) {
    int bPlot = GetPlotFlag( h );
    SetPlotFlag( h, FALSE ); // el derribo no se puede aplicar a una criatura plot
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectKnockdown() ), "ASEderribo" ), h, 3600.0 );
    SetPlotFlag( h, bPlot );
}

// Respaldo si es inmune al derribo: la misma pose, con la animacion de meditar reemplazada.
void ASE_posar( object h );
void ASE_posar( object h ) {
    ReplaceObjectAnimation( h, "kneel", "kdfnt" );
    ReplaceObjectAnimation( h, "meditate", "kdfntps" );
    AssignCommand( h, PlayAnimation( ANIMATION_LOOPING_MEDITATE, 1.0, 3600.0 ) );
}

int ASE_derribado( object h );
int ASE_derribado( object h ) {
    effect e = GetFirstEffect( h );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "ASEderribo" )
            return TRUE;
        e = GetNextEffect( h );
    }
    return FALSE;
}

void ASE_levantar( object h );
void ASE_levantar( object h ) {
    effect e = GetFirstEffect( h );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "ASEderribo" )
            RemoveEffect( h, e );
        e = GetNextEffect( h );
    }
    ReplaceObjectAnimation( h, "kneel" );
    ReplaceObjectAnimation( h, "meditate" );
    AssignCommand( h, ClearAllActions( TRUE ) );
}

// Vida actual del herido, en % de la maxima (al menos 1).
void ASE_fijarVida( object h, int nPorciento );
void ASE_fijarVida( object h, int nPorciento ) {
    int n = GetMaxHitPoints( h ) * nPorciento / 100;
    SetCurrentHitPoints( h, n < 1 ? 1 : n );
}

object ASE_lider( object area );
object ASE_lider( object area ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( GetIsObjectValid( c ) && !GetIsDead( c ) )
            return c; // si cae el primero, habla el siguiente
    }
    return OBJECT_INVALID;
}

// Retira la escena: el area vuelve a la normalidad cuando no quede ningun PJ (corre en el area).
void ASE_limpiarCuerpos( object area, string sId );
void ASE_limpiarCuerpos( object area, string sId ) {
    if( GetLocalString( area, "ASEid" ) != sId )
        return;
    if( Area_isAPjInside( area ) ) {
        DelayCommand( 15.0, ASE_limpiarCuerpos( area, sId ) );
        return;
    }
    int i;
    for( i = 0; i < 6; i++ ) {
        ASE_borrar( GetLocalObject( area, "ASEm" + IntToString( i ) ) );
        DeleteLocalObject( area, "ASEm" + IntToString( i ) );
    }
    DeleteLocalString( area, "ASEid" );
    DeleteLocalObject( area, "ASEherido" );
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, TRUE );
}

void ASE_cerrar( object area, int bBorrarHerido );
void ASE_cerrar( object area, int bBorrarHerido ) {
    SetLocalInt( area, "ASEfase", ASE_FASE_FIN );
    SetLocalInt( area, "ASEfin", TRUE ); // corta el pulso
    if( bBorrarHerido ) {
        object h = GetLocalObject( area, "ASEherido" );
        if( GetIsObjectValid( h ) && !GetIsDead( h ) )
            ASE_borrar( h );
    }
    AssignCommand( area, ASE_limpiarCuerpos( area, GetLocalString( area, "ASEid" ) ) );
}

/////////////////////////////// desenlaces /////////////////////////////////////

void ASE_cerrarVentanas( object area );
void ASE_cerrarVentanas( object area ) {
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area ) {
            int nTok = NuiFindWindow( c, "qst_ase" );
            if( nTok != 0 )
                NuiDestroy( c, nTok );
        }
        c = GetNextPC();
    }
}

void ASE_rematar( object h );
void ASE_rematar( object h ) {
    if( !GetIsObjectValid( h ) || GetIsDead( h ) )
        return;
    SetPlotFlag( h, FALSE );
    SetImmortal( h, FALSE );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_COM_CHUNK_RED_SMALL ), h );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( GetMaxHitPoints( h ) * 2 + 50, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_PLUS_TWENTY ), h );
    DelayCommand( 0.2, ApplyEffectToObject( DURATION_TYPE_INSTANT, SupernaturalEffect( EffectDeath() ), h ) ); // no se deja al dano ni a la tirada
}

// El jefe le da el golpe final (la muerte llega con el golpe, a los 2 s).
void ASE_golpeFinal( object area );
void ASE_golpeFinal( object area ) {
    object h = GetLocalObject( area, "ASEherido" );
    object lider = ASE_lider( area );
    SetLocalInt( area, "ASEmuerto", TRUE );
    SetLocalObject( area, "ASEm5", h ); // el cuerpo queda como los demas
    AssignCommand( h, SetIsDestroyable( FALSE, FALSE, FALSE ) );
    if( GetIsObjectValid( lider ) ) {
        SetIsTemporaryEnemy( h, lider );
        AssignCommand( lider, ClearAllActions( TRUE ) );
        AssignCommand( lider, ActionAttack( h ) );
    }
    DelayCommand( 2.0, ASE_rematar( h ) );
}

// Se rompe el trato: los bandidos atacan al grupo y no le prestan atencion al herido.
void ASE_atacar( object area );
void ASE_atacar( object area ) {
    object h = GetLocalObject( area, "ASEherido" );
    object pc = GetLocalObject( area, "ASEpj" );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        ChangeToStandardFaction( c, STANDARD_FACTION_HOSTILE );
        if( GetIsObjectValid( h ) && !GetIsDead( h ) ) {
            SetIsTemporaryFriend( h, c );
            SetIsTemporaryFriend( c, h );
        }
        AssignCommand( c, ClearAllActions( TRUE ) );
        object oObj = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, c, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
        if( !GetIsObjectValid( oObj ) || GetDistanceBetween( oObj, c ) > 40.0 )
            oObj = pc;
        if( GetIsObjectValid( oObj ) && GetArea( oObj ) == area )
            RDO_pelear( c, oObj );
    }
}

// bMatanHerido (fallo critico): primero lo matan a el y despues atacan.
void ASE_pelea( object area, int bMatanHerido );
void ASE_pelea( object area, int bMatanHerido ) {
    if( GetLocalInt( area, "ASEfase" ) == ASE_FASE_PELEA )
        return;
    SetLocalInt( area, "ASEfase", ASE_FASE_PELEA );
    ASE_cerrarVentanas( area );
    if( bMatanHerido && !GetLocalInt( area, "ASEmuerto" ) ) {
        ASE_golpeFinal( area );
        AssignCommand( area, DelayCommand( 2.5, ASE_atacar( area ) ) );
    }
    else
        ASE_atacar( area );
}

// Los bandidos se van andando y desaparecen.
void ASE_seVan( object area );
void ASE_seVan( object area ) {
    object h = GetLocalObject( area, "ASEherido" );
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) || GetIsDead( c ) )
            continue;
        SetLootable( c, FALSE );
        AssignCommand( c, ClearAllActions( TRUE ) );
        AssignCommand( c, ActionMoveAwayFromObject( h, TRUE, 50.0 ) );
        AssignCommand( c, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( c, 10.0 );
    }
}

void ASE_abrirPedido( object pc, object h );

// Quedo vivo y sin bandidos: se levanta como puede y pide ayuda.
void ASE_salvado( object area );
void ASE_salvado( object area ) {
    object h = GetLocalObject( area, "ASEherido" );
    if( !GetIsObjectValid( h ) || GetIsDead( h ) ) {
        ASE_cerrar( area, FALSE );
        return;
    }
    SetLocalInt( area, "ASEfase", ASE_FASE_SALVADO );
    SetLocalInt( area, "ASEseg", 0 );
    ASE_levantar( h );
    ASE_fijarVida( h, 25 );
    SetName( h, GetLocalString( h, "ASEnombre" ) );
    object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, h, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( !GetIsObjectValid( pc ) )
        return;
    AssignCommand( h, DelayCommand( 2.0, SetFacingPoint( GetPosition( pc ) ) ) );
    AssignCommand( h, DelayCommand( 2.5, SpeakString( "Gracias... ya me daba por " + ( GetGender( h ) == GENDER_FEMALE ? "muerta" : "muerto" ) + "..." ) ) );
    // la ventana solo con clic (ASE_hablar)
    AssignCommand( h, DelayCommand( 5.0, SpeakString( "Acércate y háblame, por favor... necesito pedirte algo." ) ) );
}

/////////////////////////////// ventanas ///////////////////////////////////////

void ASE_mostrar( object pc, object npc, string sTexto, json jBotones );
void ASE_mostrar( object pc, object npc, string sTexto, json jBotones ) {
    QST_cerrarVentanas( pc );
    int nTok = NuiFindWindow( pc, "qst_ase" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    json jFila = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( npc ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArrayInsert( JsonArray(), jFila );
    int i;
    for( i = 0; i < JsonGetLength( jBotones ); i++ )
        jCol = JsonArrayInsert( jCol, JsonArrayGet( jBotones, i ) );
    float fAlto = 270.0 + 42.0 * IntToFloat( JsonGetLength( jBotones ) );
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( GetName( npc ) ), NuiRect( -1.0, -1.0, 580.0, fAlto ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE ), "qst_ase" );
    SetLocalObject( pc, "QSTnpcVentana", npc );
    RDO_gestoHablar( npc, pc, "qst_ase" );
}

// El jefe de los bandidos frena al PJ. Despues de un intento fallido solo queda atacar o irse.
void ASE_abrirAlto( object pc, object lider );
void ASE_abrirAlto( object pc, object lider ) {
    object area = GetArea( lider );
    int bUltima = GetLocalInt( area, "ASEultima" );
    json j = JsonArray();
    string sTexto = "Alto ahí. Espero que no intentes interceder: este blanco es nuestro.\n\nDa media vuelta y sigue tu camino, que contigo no tenemos nada.";
    if( bUltima )
        sTexto = "Te lo digo por última vez: esto no es asunto tuyo.\n\nVete ahora, o acabarás igual.";
    else {
        string sCd = IntToString( 10 + GetLocalInt( area, RS_crArea_PN ) );
        j = JsonArrayInsert( j, QST_boton( "qst_ase_persuadir", "[Persuadir, CD " + sCd + "] " + QST_alAzar( "Ya habéis ganado. No hace falta matar a nadie más." +
        "|Está vencido. Rematarlo no os da nada." +
        "|Dejadlo vivir y no habrá quien os persiga por esto." +
        "|Sea lo que sea que os deba, muerto no paga." ), 550.0 ) );
        j = JsonArrayInsert( j, QST_boton( "qst_ase_enganar", "[Engañar, CD " + sCd + "] " + QST_alAzar( "La guardia viene justo detrás de mí." +
        "|A ese lo busca el señor local. Vivo. Y sabe quiénes sois." +
        "|Os equivocáis de hombre: vuestro blanco huyó al sur." +
        "|Tiene la peste. Yo no me acercaría más." ), 550.0 ) );
        j = JsonArrayInsert( j, QST_boton( "qst_ase_intimidar", "[Intimidar, CD " + sCd + "] " + QST_alAzar( "Marchaos, o seréis los próximos en el suelo." +
        "|Dad un paso más hacia él y no daréis otro." +
        "|Sois pocos para lo que os espera si os quedáis." +
        "|Guardad el acero mientras aún tengáis manos." ), 550.0 ) );
    }
    j = JsonArrayInsert( j, QST_boton( "qst_ase_atacar", "[Atacar] No voy a permitirlo.", 550.0 ) );
    j = JsonArrayInsert( j, QST_boton( "qst_ase_irse", "No es asunto mío. Me voy.", 550.0 ) );
    SetLocalObject( area, "ASEpj", pc );
    ASE_mostrar( pc, lider, sTexto, j );
}

void ASE_abrirPedido( object pc, object h ) {
    if( !GetIsObjectValid( h ) || GetIsDead( h ) || GetArea( pc ) != GetArea( h ) || GetLocalInt( h, "ASEviaje" ) || GetLocalInt( h, "ASEfuera" ) )
        return;
    object ciudad = GetLocalObject( h, "ASEciudad" );
    string sTexto = "Me has salvado la vida... no sé cómo agradecértelo.\n\nMis compañeros están muertos y yo apenas me tengo en pie. " +
        "Si esos hombres vuelven, no podré defenderme.\n\n¿Me llevarías hasta la ciudad? La más cercana es " + GetName( ciudad ) +
        ". Ten cuidado: es posible que haya más esperándonos en el camino.";
    json j = JsonArrayInsert( JsonArray(), QST_boton( "qst_ase_llevar", "Ven conmigo. Te llevaré hasta la ciudad.", 550.0 ) );
    j = JsonArrayInsert( j, QST_boton( "qst_ase_dejar", "Lo siento, a partir de aquí tendrás que seguir por tu cuenta.", 550.0 ) );
    ASE_mostrar( pc, h, sTexto, j );
}

void ASE_negociar( object pc, object lider, int nSkill );
void ASE_negociar( object pc, object lider, int nSkill ) {
    object area = GetArea( lider );
    int nCd = 10 + GetLocalInt( area, RS_crArea_PN );
    int nDado = d20();
    int nTirada = nDado + GetSkillRank( nSkill, pc );
    int nMargen = nTirada - nCd;
    SendMessageToPC( pc, "Tirada: " + IntToString( nDado ) + " + " + IntToString( nTirada - nDado ) + " = " + IntToString( nTirada ) + " contra CD " + IntToString( nCd ) + "." );
    if( nMargen >= 0 ) {
        if( nMargen >= 10 ) {
            int nOro = ASE_ORO_MAX / 2 + Random( ASE_ORO_MAX / 2 + 1 );
            AssignCommand( lider, SpeakString( QST_alAzar( "¡Está bien, está bien! Toma, y tú no nos has visto. ¡Vámonos!" +
        "|Esto no vale mi cuello. Ten, por tu silencio. ¡Nos vamos!" +
        "|Tú ganas. Quédate esta bolsa y olvida nuestras caras." ) ) );
            GiveGoldToCreature( pc, nOro );
            CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
            SendMessageToPC( pc, "Los bandidos te dejan " + IntToString( nOro ) + " de oro antes de marcharse." );
        }
        else
            AssignCommand( lider, SpeakString( QST_alAzar( "Bah. No nos pagan lo suficiente para esto. ¡Vámonos!" +
        "|Déjalo, ya recibió su lección. En marcha." +
        "|Hoy es su día de suerte. Recoged, nos vamos." ) ) );
        ASE_cerrarVentanas( area );
        ASE_seVan( area );
        ASE_salvado( area );
        return;
    }
    if( nMargen <= -10 ) {
        AssignCommand( lider, SpeakString( QST_alAzar( "¿Me tomas por idiota? ¡Mira lo que has conseguido! ¡Y tú vas después!" +
        "|¿Creíste que me lo tragaría? ¡Acabadlo, y luego a este!" ) ) );
        ASE_pelea( area, TRUE );
        return;
    }
    SetLocalInt( area, "ASEultima", TRUE );
    if( GetLocalInt( area, "ASEseg" ) > ASE_SEG_MATAN - 10 )
        SetLocalInt( area, "ASEseg", ASE_SEG_MATAN - 10 ); // que quede tiempo de decidir
    AssignCommand( lider, SpeakString( QST_alAzar( "No me convences. Es la última vez que te lo digo: largo." +
        "|Palabras. Última advertencia: sigue tu camino." +
        "|No. Y no voy a repetirlo más: fuera de aquí." ) ) );
    ASE_abrirAlto( pc, lider );
}

/////////////////////////////// viaje //////////////////////////////////////////

int ASE_esMiembro( object h, object m );
int ASE_esMiembro( object h, object m ) {
    return FindSubString( GetLocalString( h, "ASEmiembros" ), "|" + QST_clave( m ) + "|" ) != -1;
}

void ASE_avisarMiembros( object h, string sChat, string sFlot );
void ASE_avisarMiembros( object h, string sChat, string sFlot ) {
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( ASE_esMiembro( h, c ) )
            QST_avisar( c, sChat, sFlot );
        c = GetNextPC();
    }
}

// Fin del viaje: suelta a los miembros. bDestruir: el mercenario desaparece.
void ASE_terminarViaje( object h, int bDestruir );
void ASE_terminarViaje( object h, int bDestruir ) {
    SetLocalInt( h, "ASEfuera", TRUE );
    DeleteLocalInt( h, "ASEviaje" ); // corta el pulso
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetLocalObject( c, "ASEherido" ) == h )
            DeleteLocalObject( c, "ASEherido" );
        c = GetNextPC();
    }
    object oMaestro = GetMaster( h );
    if( GetIsObjectValid( oMaestro ) )
        RemoveHenchman( oMaestro, h );
    if( bDestruir ) {
        SetPlotFlag( h, FALSE );
        AssignCommand( h, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( h, 6.0 );
    }
}

void ASE_llegar( object h );
void ASE_llegar( object h ) {
    object area = GetArea( h );
    int nXp = ASE_XP_MAPA * GetLocalInt( h, "ASEdist" );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && ASE_esMiembro( h, c ) ) {
            Experience_dar( c, nXp );
            RDO_hitoPoner( c, RDO_HITO_DETUVO_ASESINATO );
            QST_avisar( c, "Misión cumplida: " + GetName( h ) + " está a salvo en la ciudad. Recibes " + IntToString( nXp ) + " de experiencia.", "Misión cumplida" );
        }
        c = GetNextPC();
    }
    ASE_terminarViaje( h, FALSE );
    // (12/2026) cada miembro se queda con su recuerdo para volver a encontrarlo (qst_vie_inc)
    SetName( h, GetLocalString( h, "ASEnombre" ) );
    c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && ASE_esMiembro( h, c ) )
            VIE_guardar( c, h );
        c = GetNextPC();
    }
    VIE_preguntarNombre( h ); // pregunta el nombre y se va
}

object ASE_heredero( object h );
object ASE_heredero( object h ) {
    object oOtro = OBJECT_INVALID;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( !GetIsDM( c ) && !GetIsDead( c ) && ASE_esMiembro( h, c ) ) {
            SetLocalObject( c, "ASEherido", h ); // por si se reconecto
            if( GetArea( c ) == GetArea( h ) )
                return c;
            if( !GetIsObjectValid( oOtro ) )
                oOtro = c;
        }
        c = GetNextPC();
    }
    return oOtro;
}

void ASE_viajePulso( string sId );
void ASE_viajePulso( string sId ) {
    object h = OBJECT_SELF;
    if( GetLocalString( h, "ASEid" ) != sId || !GetLocalInt( h, "ASEviaje" ) || GetIsDead( h ) )
        return;
    DelayCommand( ASE_PULSO_VIAJE, ASE_viajePulso( sId ) );
    object area = GetArea( h );
    object pc = GetMaster( h );
    if( !GetIsObjectValid( pc ) ) {
        pc = ASE_heredero( h );
        if( !GetIsObjectValid( pc ) ) {
            int nSin = GetLocalInt( h, "ASEsinDueno" ) + 1;
            SetLocalInt( h, "ASEsinDueno", nSin );
            if( nSin > 150 ) // 5 minutos sin nadie del grupo
                ASE_terminarViaje( h, TRUE );
            return;
        }
        DeleteLocalInt( h, "ASEsinDueno" );
        AddHenchman( pc, h );
        SendMessageToPC( pc, "Ahora " + GetName( h ) + " te sigue a ti." );
    }
    if( !GetIsObjectValid( area ) )
        return;
    if( area != GetLocalObject( h, "ASEareaUlt" ) ) {
        SetLocalObject( h, "ASEareaUlt", area );
        SetLocalInt( h, "ASEcambio", QST_ahora() );
    }
    if( GetLocalInt( h, "ASEcambio" ) && QST_ahora() - GetLocalInt( h, "ASEcambio" ) >= 5 ) {
        DeleteLocalInt( h, "ASEcambio" );
        if( ASE_esCiudad( area ) ) {
            ASE_llegar( h );
            return;
        }
        if( GetLocalObject( h, "ASEemboscada" ) == area ) {
            DeleteLocalObject( h, "ASEemboscada" );
            AssignCommand( h, SpeakString( "¡Son ellos! Nos estaban esperando..." ) );
        }
    }
    if( GetLocalObject( h, "ASEjefeArea" ) == area && GetArea( pc ) == area )
        QST_msjAvanzarEmboscada( area, pc );
    if( QST_huirDeHostiles( h ) )
        return;
    if( GetArea( pc ) != area ) {
        int nLejos = GetLocalInt( h, "ASElejos" ) + 1;
        if( nLejos >= 2 ) {
            nLejos = 0;
            QST_escJuntoA( h, pc );
        }
        SetLocalInt( h, "ASElejos", nLejos );
        return;
    }
    DeleteLocalInt( h, "ASElejos" );
    if( GetDistanceBetween( h, pc ) > 4.0 && GetCurrentAction( h ) == ACTION_INVALID )
        AssignCommand( h, ActionMoveToObject( pc, TRUE, 2.5 ) );
}

void ASE_aceptar( object pc, object h );
void ASE_aceptar( object pc, object h ) {
    object area = GetArea( h );
    if( GetLocalInt( h, "ASEviaje" ) || GetLocalInt( h, "ASEfuera" ) || GetIsDead( h ) || GetArea( pc ) != area )
        return;
    string sMiembros = "|";
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && GetFactionEqual( c, pc ) ) {
            sMiembros += QST_clave( c ) + "|";
            SetLocalObject( c, "ASEherido", h );
        }
        c = GetNextPC();
    }
    SetLocalString( h, "ASEmiembros", sMiembros );
    SetLocalInt( h, "ASEviaje", TRUE );
    SetLocalObject( h, "ASEareaUlt", area );
    SetLocalInt( h, "ASEnormales", 2 );
    SetLocalInt( h, "ASEjefes", 1 );
    SetLocalString( h, "ASEvisto", "|" + GetResRef( area ) + "|" );
    SetPlotFlag( h, FALSE );
    AssignCommand( h, ClearAllActions( TRUE ) );
    AddHenchman( pc, h );
    AssignCommand( h, SpeakString( "Gracias... Vamos, antes de que vuelvan." ) );
    object ciudad = GetLocalObject( h, "ASEciudad" );
    QST_camino( area, ciudad, QST_MSJ_DIST_MAX );
    RUTA_abrir( area, ciudad, 3600 ); // (12/2026) puertas abiertas hasta la ciudad
    ASE_avisarMiembros( h, "Misión: lleva a " + GetName( h ) + " hasta la ciudad. La más cercana es " + GetName( ciudad ) +
        " (" + GetLocalString( GetModule(), "QSTcamino" ) + "). Si muere, la misión fracasa.", "Nueva misión" );
    AssignCommand( h, DelayCommand( ASE_PULSO_VIAJE, ASE_viajePulso( GetLocalString( h, "ASEid" ) ) ) );
    ASE_cerrar( area, FALSE );
}

void ASE_rechazar( object h );
void ASE_rechazar( object h ) {
    if( GetLocalInt( h, "ASEviaje" ) || GetLocalInt( h, "ASEfuera" ) || GetIsDead( h ) )
        return;
    SetLocalInt( h, "ASEfuera", TRUE );
    AssignCommand( h, ClearAllActions( TRUE ) );
    AssignCommand( h, SpeakString( "Ya has hecho bastante por mí. Intentaré llegar por mi cuenta." ) );
    AssignCommand( h, ActionMoveAwayFromLocation( GetLocation( h ), FALSE, 40.0 ) );
    AssignCommand( h, SetIsDestroyable( TRUE, FALSE, FALSE ) );
    DestroyObject( h, 15.0 );
    ASE_cerrar( GetArea( h ), FALSE );
}

// Muerte del mercenario durante el viaje (qst_ase_muerte). En la escena la maneja el pulso del area.
void ASE_onMuerte( object h );
void ASE_onMuerte( object h ) {
    if( !GetLocalInt( h, "ASEviaje" ) )
        return;
    ASE_avisarMiembros( h, GetName( h ) + " ha muerto. La misión ha fracasado.", "Misión fallida" );
    ASE_terminarViaje( h, FALSE );
    AssignCommand( GetModule(), DelayCommand( 60.0, ASE_borrar( h ) ) );
}

// Entrada a un mapa (qst_nino_enter, antes del spawn). TRUE si el PJ esta llevando al mercenario: no salen otros encuentros. Mismas reglas
// que las emboscadas del mensajero: 20 % por mapa nuevo y vacio, hasta 2 grupos normales y 1 con jefe, y sueltan el area al vaciarse.
int ASE_alEntrar( object area, object pc );
int ASE_alEntrar( object area, object pc ) {
    object h = GetLocalObject( pc, "ASEherido" );
    if( !GetIsObjectValid( h ) || !GetLocalInt( h, "ASEviaje" ) )
        return FALSE;
    string sRef = "|" + GetResRef( area ) + "|";
    string sVisto = GetLocalString( h, "ASEvisto" );
    if( FindSubString( sVisto, sRef ) >= 0 )
        return TRUE;
    SetLocalString( h, "ASEvisto", sVisto + sRef );
    int nNorm = GetLocalInt( h, "ASEnormales" );
    int nJefe = GetLocalInt( h, "ASEjefes" );
    if( nNorm + nJefe <= 0 || GetLocalInt( area, RS_crArea_PN ) <= 0 || QST_crEfectivo( area ) < 3 || GetLocalString( area, RS_sge_PN ) == ""
        || ASE_esCiudad( area ) || GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO || !QST_areaLibre( area )
        || GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) )
        return TRUE;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && !GetIsDM( m ) && !GetFactionEqual( m, pc ) )
            return TRUE;
        m = GetNextPC();
    }
    if( Random( 100 ) >= ASE_PROB_EMBOSCADA )
        return TRUE;
    string sId = GetLocalString( h, "ASEid" );
    int bJefe = Random( nNorm + nJefe ) < nJefe;
    QST_msjMarcarSalida( pc, area, GetLocalObject( h, "ASEciudad" ) );
    QST_cazaAlterarArea( area, 0, QST_ESC_SGE ); // bandidos, con el CR efectivo del mapa
    if( bJefe ) {
        SetLocalInt( area, "QSTforzarGrupo", TRUE );
        object oJefe = QST_prepararZona( area, sId, QST_ESC_SGE );
        DeleteLocalInt( area, "QSTforzarGrupo" );
        if( GetIsObjectValid( oJefe ) ) {
            DeleteLocalString( oJefe, "QSTid" ); // no es un jefe de mision
            SetLocalObject( h, "ASEjefeArea", area );
            SetLocalInt( h, "ASEjefes", nJefe - 1 );
        }
        else
            QST_deshacerZona( area, TRUE );
    }
    else
        SetLocalInt( h, "ASEnormales", nNorm - 1 );
    SetLocalObject( h, "ASEemboscada", area );
    QST_dbg( pc, "mercenario herido: emboscada " + ( bJefe ? "con jefe" : "normal" ) );
    AssignCommand( area, DelayCommand( 60.0, QST_msjRestaurar( area, sId ) ) );
    return TRUE;
}

/////////////////////////////// eventos ////////////////////////////////////////

// Botones de la ventana qst_ase (npc = el jefe de los bandidos o el mercenario).
void ASE_onNui( object pc, object npc, string sElem );
void ASE_onNui( object pc, object npc, string sElem ) {
    if( !GetIsObjectValid( npc ) || GetIsDead( npc ) || GetIsDead( pc ) || GetArea( npc ) != GetArea( pc ) || !GetLocalInt( npc, "ASEnpc" ) )
        return;
    object area = GetArea( npc );
    if( sElem == "qst_ase_llevar" || sElem == "qst_ase_dejar" ) {
        if( npc != GetLocalObject( area, "ASEherido" ) || GetLocalInt( area, "ASEfase" ) != ASE_FASE_SALVADO )
            return;
        if( sElem == "qst_ase_llevar" ) ASE_aceptar( pc, npc );
        else ASE_rechazar( npc );
        return;
    }
    if( GetLocalInt( area, "ASEfase" ) != ASE_FASE_CHARLA )
        return;
    if( sElem == "qst_ase_atacar" ) {
        AssignCommand( npc, SpeakString( "Tú lo has querido. ¡A por " + ( GetGender( pc ) == GENDER_FEMALE ? "ella" : "él" ) + "!" ) );
        ASE_pelea( area, FALSE );
    }
    else if( sElem == "qst_ase_irse" )
        AssignCommand( npc, SpeakString( "Sabia decisión. Y ahora, a lo nuestro." ) );
    else if( !GetLocalInt( area, "ASEultima" ) ) {
        if( sElem == "qst_ase_persuadir" ) ASE_negociar( pc, npc, SKILL_PERSUADE );
        else if( sElem == "qst_ase_enganar" ) ASE_negociar( pc, npc, SKILL_BLUFF );
        else if( sElem == "qst_ase_intimidar" ) ASE_negociar( pc, npc, SKILL_INTIMIDATE );
    }
}

// Clic en un bandido o en el mercenario (qst_onconv).
void ASE_hablar( object pc, object npc );
void ASE_hablar( object pc, object npc ) {
    object area = GetArea( npc );
    int nFase = GetLocalInt( area, "ASEfase" );
    object h = GetLocalObject( npc, "HABpc" );
    if( h != pc && RDO_hablando( npc ) ) {
        SendMessageToPC( pc, GetName( npc ) + " está hablando con " + GetName( h ) + "." );
        return;
    }
    if( GetLocalInt( npc, "ASEviaje" ) )
        AssignCommand( npc, SpeakString( ASE_esMiembro( npc, pc ) ? "Sigamos... cuanto antes lleguemos a la ciudad, mejor." : "Ya me están ayudando, gracias." ) );
    else if( npc == GetLocalObject( area, "ASEherido" ) ) {
        if( nFase == ASE_FASE_SALVADO )
            ASE_abrirPedido( pc, npc );
        else
            AssignCommand( npc, SpeakString( "Ayuda... por favor..." ) );
    }
    else if( nFase == ASE_FASE_CHARLA ) {
        object lider = ASE_lider( area );
        if( npc == lider )
            ASE_abrirAlto( pc, lider );
        else
            AssignCommand( npc, SpeakString( "Lárgate. O habla con quien manda." ) );
    }
}

/////////////////////////////// pulso de la escena ////////////////////////////////

// TRUE si un PJ (o los suyos) ataco a algun bandido.
int ASE_agredidos( object area );
int ASE_agredidos( object area ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        if( !GetIsObjectValid( c ) )
            continue;
        if( GetIsDead( c ) || GetCurrentHitPoints( c ) < GetLocalInt( c, "ASEhp" ) )
            return TRUE;
        object a = GetLastAttacker( c );
        if( GetIsObjectValid( a ) && GetIsPC( GetFactionLeader( a ) ) )
            return TRUE;
    }
    return FALSE;
}

// La vida de los bandidos al empezar (en el primer pulso: el RandomSpawn la ajusta medio segundo despues de crearlos).
void ASE_anotarVida( object area );
void ASE_anotarVida( object area ) {
    int n = GetLocalInt( area, "QSTcN" );
    int i;
    for( i = 0; i < n; i++ ) {
        object c = GetLocalObject( area, "QSTc" + IntToString( i ) );
        SetLocalInt( c, "ASEhp", GetCurrentHitPoints( c ) );
    }
    SetLocalInt( area, "ASEvidaOk", TRUE );
}

int ASE_bandidosVivos( object area );
int ASE_bandidosVivos( object area ) {
    return GetIsObjectValid( ASE_lider( area ) );
}

// El primer PJ que percibe la escena, u OBJECT_INVALID.
object ASE_testigo( object area, object h );
object ASE_testigo( object area, object h ) {
    object lider = ASE_lider( area );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && !GetIsDead( c )
            && ( GetObjectSeen( h, c ) || GetObjectSeen( lider, c ) || GetDistanceBetween( c, h ) < 15.0 ) )
            return c;
        c = GetNextPC();
    }
    return OBJECT_INVALID;
}

// Corre en el area, cada segundo.
void ASE_pulso( string sId );
void ASE_pulso( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "ASEid" ) != sId || GetLocalInt( area, "ASEfin" ) )
        return;
    DelayCommand( 1.0, ASE_pulso( sId ) );
    object h = GetLocalObject( area, "ASEherido" );
    int nFase = GetLocalInt( area, "ASEfase" );
    if( !GetLocalInt( area, "ASEvidaOk" ) )
        ASE_anotarVida( area );

    // sin nadie en el area un rato: se retira todo
    int nVacio = Area_isAPjInside( area ) ? 0 : GetLocalInt( area, "ASEvacio" ) + 1;
    SetLocalInt( area, "ASEvacio", nVacio );
    if( nVacio > ASE_VACIO ) {
        ASE_cerrar( area, TRUE );
        return;
    }

    if( nFase == ASE_FASE_ESPERA || nFase == ASE_FASE_CHARLA ) {
        if( !GetIsObjectValid( h ) || GetIsDead( h ) ) { // no deberia pasar: es plot
            ASE_seVan( area );
            ASE_cerrar( area, FALSE );
            return;
        }
        if( !ASE_derribado( h ) && !GetLocalInt( h, "ASEposado" ) ) {
            ASE_derribar( h );
            if( !ASE_derribado( h ) ) {
                SetLocalInt( h, "ASEposado", TRUE );
                ASE_posar( h );
            }
        }
        if( ASE_agredidos( area ) ) {
            if( nFase == ASE_FASE_ESPERA )
                ASE_enfriar( area );
            ASE_pelea( area, FALSE );
            return;
        }
    }

    if( nFase == ASE_FASE_ESPERA ) {
        object t = ASE_testigo( area, h );
        if( !GetIsObjectValid( t ) )
            return;
        SetLocalObject( area, "ASEpj", t );
        SetLocalInt( area, "ASEseg", 0 );
        nFase = ASE_FASE_CHARLA;
        SetLocalInt( area, "ASEfase", nFase );
        ASE_enfriar( area );
        QST_dbg( t, "mercenario herido: empieza la escena" );
    }

    if( nFase == ASE_FASE_CHARLA ) {
        object lider = ASE_lider( area );
        // con la ventana abierta el tiempo se detiene (hasta ASE_SEG_PAUSA)
        if( RDO_hablando( lider ) && GetLocalInt( area, "ASEpausa" ) < ASE_SEG_PAUSA ) {
            SetLocalInt( area, "ASEpausa", GetLocalInt( area, "ASEpausa" ) + 1 );
            return;
        }
        int nSeg = GetLocalInt( area, "ASEseg" );
        SetLocalInt( area, "ASEseg", nSeg + 1 );
        // alguien se acerca: lo frenan (una vez; despues hay que hablarle)
        if( !GetLocalInt( area, "ASEalto" ) ) {
            object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, lider, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
            if( GetIsObjectValid( pc ) && !GetIsDM( pc ) && GetDistanceBetween( pc, lider ) <= ASE_DIST_ALTO && !QST_oculto( pc ) ) {
                SetLocalInt( area, "ASEalto", TRUE );
                AssignCommand( lider, SpeakString( "¡Alto ahí! ¡Ven aquí y habla!" ) ); // la ventana solo con clic
                return;
            }
        }
        if( nSeg >= ASE_SEG_MATAN ) {
            ASE_cerrarVentanas( area );
            SetLocalInt( area, "ASEfase", ASE_FASE_FIN );
            SetLocalInt( area, "ASEseg", 0 );
            AssignCommand( lider, SpeakString( "Se acabó." ) );
            ASE_golpeFinal( area );
            return;
        }
        if( nSeg % 5 == 0 && nSeg < 30 ) {
            string s = ASE_frase( GetLocalInt( area, "ASEvar" ), nSeg / 5 );
            object o = GetStringLeft( s, 1 ) == "H" ? h : lider;
            AssignCommand( o, SpeakString( GetStringRight( s, GetStringLength( s ) - 1 ) ) );
            if( o == lider ) {
                AssignCommand( o, ClearAllActions() );
                AssignCommand( o, SetFacingPoint( GetPosition( h ) ) );
                AssignCommand( o, PlayAnimation( ANIMATION_LOOPING_TALK_FORCEFUL, 1.0, 4.0 ) );
            }
        }
        return;
    }

    if( nFase == ASE_FASE_PELEA ) {
        if( ASE_bandidosVivos( area ) )
            return;
        if( GetLocalInt( area, "ASEmuerto" ) || !GetIsObjectValid( h ) || GetIsDead( h ) )
            ASE_cerrar( area, FALSE );
        else
            ASE_salvado( area );
        return;
    }

    int nSeg = GetLocalInt( area, "ASEseg" ) + 1;
    SetLocalInt( area, "ASEseg", nSeg );
    if( nFase == ASE_FASE_SALVADO ) {
        if( !GetIsObjectValid( h ) || GetIsDead( h ) )
            ASE_cerrar( area, FALSE );
        else if( nSeg > 300 && !RDO_hablando( h ) )
            ASE_rechazar( h ); // nadie le contesto en 5 minutos
        else if( nSeg % 20 == 0 && !RDO_hablando( h ) )
            AssignCommand( h, SpeakString( "Por favor... no puedo llegar " + ( GetGender( h ) == GENDER_FEMALE ? "sola" : "solo" ) + " a la ciudad." ) );
        return;
    }

    // ASE_FASE_FIN: lo ejecutaron; se van, salvo que alguien los ataque
    if( nSeg < 4 )
        return;
    if( ASE_agredidos( area ) && ASE_bandidosVivos( area ) ) {
        ASE_pelea( area, FALSE );
        return;
    }
    if( nSeg == 4 ) {
        AssignCommand( ASE_lider( area ), SpeakString( "Trabajo hecho. Vámonos." ) );
    }
    if( nSeg == 6 ) {
        ASE_seVan( area );
        ASE_cerrar( area, FALSE );
    }
}

/////////////////////////////// aparicion //////////////////////////////////////

object ASE_crearMercenario( location l, int nCr );
object ASE_crearMercenario( location l, int nCr ) {
    object c = CreateObject( OBJECT_TYPE_CREATURE, AMB_resrefMercenario( nCr ), l, FALSE, "QSTase" );
    if( !GetIsObjectValid( c ) )
        return OBJECT_INVALID;
    AMB_sinIA( c, "" );
    ChangeToStandardFaction( c, STANDARD_FACTION_MERCHANT );
    ASE_sinBotin( c );
    return c;
}

void ASE_matarCompanero( object c );
void ASE_matarCompanero( object c ) {
    ApplyEffectToObject( DURATION_TYPE_INSTANT, SupernaturalEffect( EffectDeath() ), c );
}

// Arma la escena. FALSE si algo no salio (el area queda como estaba).
int ASE_crear( object area, object pc );
int ASE_crear( object area, object pc ) {
    object ciudad = ASE_ciudadCercana( area );
    int nDist = GetLocalInt( GetModule(), "ASEdist" );
    if( !GetIsObjectValid( ciudad ) || nDist < 1 ) {
        QST_dbg( pc, "mercenario herido: no hay ciudad alcanzable" );
        return FALSE;
    }
    if( !ASE_buscarLugar( area, pc ) ) {
        QST_dbg( pc, "mercenario herido: no hay un lugar parejo" );
        return FALSE;
    }
    location lCentro = GetLocalLocation( area, "ASElugar" );
    int nCr = QST_crEfectivo( area );
    float fMira = GetFacingFromLocation( lCentro ) + 90.0; // de costado a quien entra: asi se ven los dos, el jefe y el herido
    lCentro = Location( area, GetPositionFromLocation( lCentro ), fMira );
    object h = ASE_crearMercenario( lCentro, nCr );
    if( !GetIsObjectValid( h ) )
        return FALSE;
    string sId = "ASE" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    // area ocupada y sin spawn, como el mercader ambulante: la devuelve QST_deshacerZona
    SetLocalString( area, "QSTid", sId );
    SetLocalInt( area, "QSTcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, "QSTftaOrig", GetLocalInt( area, RS_factorTransitoArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, nCr );
    SetLocalInt( area, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( area, "QSTpmcrOrig", GetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN ) );
    SetLocalInt( area, RS_porcentajeModificadorCantidadRefuerzos_PN, -100 );
    SetLocalString( area, "QSTsgeOrig", GetLocalString( area, RS_sge_PN ) );
    SetLocalInt( area, RS_estado_VN, RS_Estado_ACTIVO );

    // bandidos alrededor; el primero, delante del herido
    int nBandidos = 3 + Random( 2 );
    int i;
    SetLocalInt( area, "ASEbN", nBandidos );
    for( i = 0; i < nBandidos; i++ )
        SetLocalLocation( area, "ASEb" + IntToString( i ), ASE_alrededor( lCentro, i == 0 ? 2.0 : 2.8, fMira + IntToFloat( i * 360 / nBandidos ) ) );
    SetLocalInt( area, "QSTcN", 0 );
    ExecuteScript( "qst_ase_band", area );
    int nHechos = GetLocalInt( area, "QSTcN" );
    if( nHechos < 2 ) {
        ASE_borrar( h );
        QST_deshacerZona( area, TRUE ); // queda sin spawn hasta que salgan
        WriteTimestampedLogEntry( "QST: mercenario herido: no se pudieron crear los bandidos en " + GetName( area ) );
        return FALSE;
    }
    for( i = 0; i < nHechos; i++ ) {
        object b = GetLocalObject( area, "QSTc" + IntToString( i ) );
        SetName( b, i == 0 ? "Jefe bandido" : ( GetGender( b ) == GENDER_FEMALE ? "Bandida" : "Bandido" ) );
        if( i == 0 && GetGender( b ) == GENDER_FEMALE )
            SetName( b, "Jefa bandida" );
        SetLocalInt( b, "ASEnpc", TRUE );
        SetEventScript( b, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" ); // sin el dialogo de posada
        AssignCommand( b, ClearAllActions( TRUE ) );
        AssignCommand( b, SetFacingPoint( GetPositionFromLocation( lCentro ) ) );
    }

    // el herido
    int bMujer = GetGender( h ) == GENDER_FEMALE;
    SetLocalString( h, "ASEid", sId );
    SetLocalString( h, "ASEnombre", ( bMujer ? RandomName( NAME_FIRST_HUMAN_FEMALE ) : RandomName( NAME_FIRST_HUMAN_MALE ) ) + " " + RandomName( NAME_LAST_HUMAN ) );
    SetLocalInt( h, "TieneNombrePropio", TRUE );
    SetName( h, bMujer ? "Mercenaria malherida" : "Mercenario malherido" );
    SetLocalInt( h, "ASEnpc", TRUE );
    SetLocalInt( h, "INFcivil", TRUE ); // matarlo da infamia
    SetLocalInt( h, "ASEdist", nDist );
    SetLocalObject( h, "ASEciudad", ciudad );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetEventScript( h, EVENT_SCRIPT_CREATURE_ON_DEATH, "qst_ase_muerte" );
    ASE_fijarVida( h, 10 );
    ASE_derribar( h );
    SetPlotFlag( h, TRUE ); // hasta que se decida su suerte solo lo mata la escena

    // sus companeros, muertos alrededor
    for( i = 0; i < 6; i++ )
        DeleteLocalObject( area, "ASEm" + IntToString( i ) );
    int nMuertos = 3 + Random( 2 );
    for( i = 0; i < nMuertos; i++ ) {
        float fAng = fMira + 30.0 + IntToFloat( i * 360 / nMuertos + Random( 30 ) );
        location l = ASE_alrededor( lCentro, 4.5 + IntToFloat( Random( 11 ) ) / 10.0, fAng );
        object m = ASE_crearMercenario( l, nCr );
        if( !GetIsObjectValid( m ) )
            continue;
        SetName( m, GetGender( m ) == GENDER_FEMALE ? "Mercenaria muerta" : "Mercenario muerto" );
        AssignCommand( m, SetIsDestroyable( FALSE, FALSE, FALSE ) ); // el cuerpo queda; lo saca ASE_limpiarCuerpos
        AssignCommand( area, DelayCommand( 0.3, ASE_matarCompanero( m ) ) );
        SetLocalObject( area, "ASEm" + IntToString( i ), m );
    }

    SetLocalString( area, "ASEid", sId );
    SetLocalObject( area, "ASEherido", h );
    SetLocalInt( area, "ASEfase", ASE_FASE_ESPERA );
    SetLocalInt( area, "ASEvar", Random( 3 ) );
    DeleteLocalInt( area, "ASEfin" );
    DeleteLocalInt( area, "ASEseg" );
    DeleteLocalInt( area, "ASEpausa" );
    DeleteLocalInt( area, "ASEalto" );
    DeleteLocalInt( area, "ASEultima" );
    DeleteLocalInt( area, "ASEmuerto" );
    DeleteLocalInt( area, "ASEvacio" );
    DeleteLocalInt( area, "ASEvidaOk" );
    DeleteLocalObject( area, "ASEpj" );
    AssignCommand( area, DelayCommand( 2.0, ASE_pulso( sId ) ) );
    QST_dbg( pc, "mercenario herido: SALE, " + IntToString( nHechos ) + " bandidos, a " + FloatToString( GetDistanceBetweenLocations( GetLocation( pc ), lCentro ), 0, 0 ) +
        " m, ciudad " + GetName( ciudad ) + " a " + IntToString( nDist ) + " mapas" );
    return TRUE;
}

// Entrada de un PJ a un area con spawn (qst_nino_enter), antes de generar el spawn.
void ASE_onEnter( object area, object pc );
void ASE_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 8, 8 ) )
        return;
    if( !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDead( pc ) || AMB_esRuta( area ) )
        return;
    int bForzado = FALSE;
    if( QST_esDebug( pc ) ) {
        QST_dbgLeer( pc );
        bForzado = GetLocalInt( pc, "QSTdbgTipo" ) == 8;
    }
    int nSub = bForzado ? GetLocalInt( pc, "QSTdbgSub" ) : 0; // 1 herido, 2 y 3 reencuentro; 4 y 5 van por MER_ y EMB_
    if( nSub >= 4 )
        return;
    if( !bForzado && Random( 100 ) >= ASE_PROB )
        return;
    if( GetLocalString( area, RS_sge_PN ) == "" || GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) || GetLocalInt( area, "QSTsolo" )
        || GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO || QST_crEfectivo( area ) < ASE_CR_MIN || !QST_areaLibre( area )
        || GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) || GetIsObjectValid( GetLocalObject( area, "MERlider" ) )
        || GetLocalString( area, "ASEid" ) != "" ) {
        if( bForzado )
            QST_dbg( pc, "mercenario herido: el area no sirve (ocupada, activa, sin spawn o CR efectivo menor a " + IntToString( ASE_CR_MIN ) + ")" );
        return;
    }
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) { // solo en mapas sin otros grupos
        if( c != pc && GetArea( c ) == area && !GetIsDM( c ) && !GetFactionEqual( c, pc ) )
            return;
        c = GetNextPC();
    }
    if( ( nSub == 2 || nSub == 3 ) && !VIE_tieneAmigo( pc ) ) {
        QST_dbg( pc, "reencuentro: antes tenés que haber salvado a un mercenario (/quest 8 1)" );
        return;
    }
    if( nSub != 1 && VIE_tieneAmigo( pc ) ) { // (12/2026) quien ya salvó a uno lo puede reencontrar (qst_vie_inc)
        VIE_reencuentro( area, pc, bForzado );
        return;
    }
    if( !bForzado && ( ASE_enfriado( pc ) || VIE_grupoTieneAmigo( pc ) ) ) // con un salvado vivo en el grupo no hay otro rescate
        return;
    ASE_crear( area, pc );
}
