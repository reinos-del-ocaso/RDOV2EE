/************************ Guardias: multa por llevar el arma desenvainada ****************************
Autor: Claude para Reinos del Ocaso (12/2026). Reemplaza el "avisar tres veces y atacar" de dw_weaponcheck (heartbeat de los guardias).

FLUJO
 - Un guardia ve a un jugador con arma en la mano derecha (no baston magico). Solo UN guardia por jugador se encarga del caso (GRDcasoHasta en el PJ);
   los demas lo ignoran. Va hacia el jugador y abre la ventana NUI "grd_ventana".
 - Ofensas y perdones se guardan por jugador y por CIUDAD en la base de campaña "rdo_guardia" (tabla guardia_ofensa, tipo 0 = ofensa, 1 = perdon) con fecha
   real; se podan (mas de 30 dias) en el momento de consultarlas (GRD_contar). La ciudad sale del nombre del area ("Benzor - Distrito..." -> "Benzor").
 - Multa = 100 x (ofensas del ultimo mes en la ciudad + 1). CD de las tiradas = 5 + 2 x ofensas del mes.
 - Opciones: pagar (se vuelve a comprobar el oro al apretar), "No tengo dinero" (solo si no alcanza: aceptar la carcel 3 minutos o resistirse = atacan),
   Persuadir / Engañar / Intimidar, y con fama (QST_nivelFama) >= 5 y tirada de Saber local del guardia, Pedir perdon (guarda el arma; 3 por mes y ciudad).
   Fallo por menos de 5: sigue pudiendo pagar o reintentar; el segundo fallo o fallar por 5 o mas: "ultima vez, paga o te atacan"; fallar por 10 o mas: atacan.
   Cerrar la ventana sin elegir es resistirse: la primera vez es la ultima advertencia, la segunda atacan.
 - Fama >= 10: los guardias no molestan por el arma. Tras resolver un caso sin pelea hay 1 minuto de gracia.
 - Cada caso resuelto (pago, perdon, tirada exitosa, carcel o ataque) suma una ofensa. Al atacar, todos los guardias del area se vuelven enemigos 2 minutos.
 - La carcel usa Muerte_encarcelarPorMulta (script grd_carcel): condena propia de 3 minutos, sin quitar XP transitoria.
*********************************************************************************/

#include "nw_inc_nui"
#include "item_inc"
#include "qst_inc"
#include "infamia_inc"
#include "muerte_inc"

const float GRD_DISTANCIA_AVISO = 20.0;
const float GRD_ENOJO_SEG       = 120.0;
const int   GRD_MULTA_BASE      = 100;
const int   GRD_CD_BASE         = 5;
const int   GRD_CD_POR_OFENSA   = 2;
const int   GRD_CARCEL_MINUTOS  = 3;
const int   GRD_GRACIA_SEG      = 60;
const float GRD_HUIDA_SEG       = 5.0;  // (12/2026) cada tanto que el jugador huye sin que la ventana se abra, se anota una ofensa mas
const int   GRD_HUIDA_MAX       = 6;    // al llegar a este numero de tramos (30 s) la guardia ataca; antes, 5 ofensas extra
const float GRD_LLEGADA_DIST    = 7.0;  // a esta distancia del jugador se considera que el guardia llego y se abre la ventana
const float GRD_DECIDIR_SEG     = 60.0; // (12/2026) si la ventana lleva abierta mas de esto sin decidir, el guardia lo lleva a la carcel
const int   GRD_CASO_SEG        = 5;   // el guardia que lleva el caso (despues del "no lo repetire") lo reserva mientras camina hacia el jugador; si en 5 s no abre la ventana, otro puede tomarlo (en su siguiente latido)
const int   GRD_MES_SEG         = 2592000; // 30 dias
const int   GRD_PERDONES_MES    = 3;
const int   GRD_FAMA_RECONOCE   = 5;
const int   GRD_FAMA_RESPETO    = 10;
const string GRD_VENTANA        = "grd_ventana";
// Infamia (12/2026): GRDmodo 0 = arma desenvainada, 1 = reconocen al buscado (infamia 3+), 2 = cuerpo de un buscado cargado.
const int   GRD_INF_CD_BASE     = 15;
const int   GRD_INF_TIRADA_SEG  = 300; // cada guardia tira como mucho una vez cada 5 minutos
const float GRD_CUERPO_DIST     = 5.0;
const float GRD_DOBLE_SEG       = 900.0;
// Avisos por el arma (12/2026): como antes, cada guardia avisa en sus latidos (cada ~6 s): "baje su arma", "dije que bajara", "no lo repetire" (y camina hacia el jugador).
// Solo despues del "no lo repetire" actua UN guardia por jugador (el caso, GRD_CASO_SEG) y abre la ventana. Tras resolver, nadie lo molesta un rato (GRD_GRACIA_SEG).
const int    GRD_AVISO_VIGENCIA_SEG = 20; // si pasa mas de esto entre dos avisos del mismo guardia, vuelve a empezar
const string GRD_AVISO1         = "Por favor, baje su arma.";
const string GRD_AVISO2         = "Dije que bajara su arma.";
const string GRD_AVISO3         = "¡NO LO REPETIRÉ! ¡BAJE SU ARMA!";

// Segundos reales (reloj de SQLite).
int GRD_ahora();
int GRD_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// Ciudad del area: lo anterior a " - " en su nombre; "Bosques de X" -> "X".
string GRD_ciudad( object oArea );
string GRD_ciudad( object oArea ) {
    string s = GetName( oArea );
    int nPos = FindSubString( s, " - " );
    if( nPos > 0 )
        s = GetStringLeft( s, nPos );
    if( GetStringLeft( s, 11 ) == "Bosques de " )
        s = GetStringRight( s, GetStringLength( s ) - 11 );
    return s;
}

void GRD_crearTabla();
void GRD_crearTabla() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "GRDtabla" ) )
        return;
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "CREATE TABLE IF NOT EXISTS guardia_ofensa(clave TEXT, ciudad TEXT, tipo INTEGER, ts INTEGER);" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_guardia", "CREATE INDEX IF NOT EXISTS ix_guardia_ofensa ON guardia_ofensa(clave, ciudad);" );
    SqlStep( q );
    SetLocalInt( oMod, "GRDtabla", TRUE );
}

// Cantidad de ofensas (nTipo 0) o perdones (nTipo 1) del ultimo mes del jugador en la ciudad. Antes de contar borra las de mas de un mes.
int GRD_contar( object oPC, string sCiudad, int nTipo );
int GRD_contar( object oPC, string sCiudad, int nTipo ) {
    GRD_crearTabla();
    int nLimite = GRD_ahora() - GRD_MES_SEG;
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "DELETE FROM guardia_ofensa WHERE clave=@c AND ciudad=@u AND ts<@t;" );
    SqlBindString( q, "@c", QST_clave( oPC ) );
    SqlBindString( q, "@u", sCiudad );
    SqlBindInt( q, "@t", nLimite );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_guardia", "SELECT COUNT(*) FROM guardia_ofensa WHERE clave=@c AND ciudad=@u AND tipo=@k;" );
    SqlBindString( q, "@c", QST_clave( oPC ) );
    SqlBindString( q, "@u", sCiudad );
    SqlBindInt( q, "@k", nTipo );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// Anota una ofensa (0) o un perdon (1). No poda: la poda se hace al consultar.
void GRD_anotar( object oPC, string sCiudad, int nTipo );
void GRD_anotar( object oPC, string sCiudad, int nTipo ) {
    GRD_crearTabla();
    sqlquery q = SqlPrepareQueryCampaign( "rdo_guardia", "INSERT INTO guardia_ofensa(clave,ciudad,tipo,ts) VALUES(@c,@u,@k,@t);" );
    SqlBindString( q, "@c", QST_clave( oPC ) );
    SqlBindString( q, "@u", sCiudad );
    SqlBindInt( q, "@k", nTipo );
    SqlBindInt( q, "@t", GRD_ahora() );
    SqlStep( q );
}

// TRUE si oPC lleva un arma en la mano derecha (no baston magico ni items ZEP_).
int GRD_armaDesenvainada( object oPC );
int GRD_armaDesenvainada( object oPC ) {
    object oArma = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC );
    if( !GetIsObjectValid( oArma ) || GetBaseItemType( oArma ) == BASE_ITEM_MAGICSTAFF || GetStringLeft( GetTag( oArma ), 4 ) == "ZEP_" )
        return FALSE;
    // (12/2026) Item_GetIsMeleeWeapon no incluye la guadana ni el tridente: eran armas que los guardias ignoraban
    int nBase = GetBaseItemType( oArma );
    return Item_GetIsMeleeWeapon( oArma ) || Item_GetIsRangedWeapon( oArma ) || nBase == BASE_ITEM_SCYTHE || nBase == BASE_ITEM_TRIDENT;
}

void GRD_decir( object oGuardia, string sTexto );
void GRD_decir( object oGuardia, string sTexto ) {
    if( GetIsObjectValid( oGuardia ) )
        AssignCommand( oGuardia, SpeakString( sTexto ) );
}

// (12/2026) Guardias que no lograron llegar a ESTE jugador: la lista vive en el jugador y se borra al terminar su caso.
void GRD_olvidarTrabados( object oPC );
void GRD_olvidarTrabados( object oPC ) {
    int i = GetLocalInt( oPC, "GRDnTrab" );
    while( i > 0 )
        DeleteLocalObject( oPC, "GRDtrab" + IntToString( i-- ) );
    DeleteLocalInt( oPC, "GRDnTrab" );
}

void GRD_marcarTrabado( object oPC, object oGuardia );
void GRD_marcarTrabado( object oPC, object oGuardia ) {
    int n = GetLocalInt( oPC, "GRDnTrab" ) + 1;
    SetLocalInt( oPC, "GRDnTrab", n );
    SetLocalObject( oPC, "GRDtrab" + IntToString( n ), oGuardia );
}

// (12/2026) Puede ir a buscar a oPC: camina, no lo marcamos trabado para este jugador y no esta buscando a otro.
int GRD_puedeIr( object oGuardia, object oPC );
int GRD_puedeIr( object oGuardia, object oPC ) {
    if( GetIsDead( oGuardia ) || !QST_puedeCaminar( oGuardia ) || GetIsInCombat( oGuardia ) )
        return FALSE;
    int i = GetLocalInt( oPC, "GRDnTrab" );
    while( i > 0 )
        if( GetLocalObject( oPC, "GRDtrab" + IntToString( i-- ) ) == oGuardia )
            return FALSE;
    object oOtro = GetLocalObject( oGuardia, "GRDpersigue" );
    return !GetIsObjectValid( oOtro ) || oOtro == oPC || GetLocalObject( oOtro, "GRDguardia" ) != oGuardia
        || GetLocalInt( oOtro, "GRDcasoHasta" ) <= GRD_ahora();
}

// Guardia del area mas cercano a oPC que puede ir a buscarlo (OBJECT_INVALID si no hay).
object GRD_guardiaCercano( object oPC );
object GRD_guardiaCercano( object oPC ) {
    int n = 1;
    object o = GetNearestObject( OBJECT_TYPE_CREATURE, oPC, n );
    while( GetIsObjectValid( o ) ) {
        if( INF_esGuardia( o ) && GRD_puedeIr( o, oPC ) )
            return o;
        o = GetNearestObject( OBJECT_TYPE_CREATURE, oPC, ++n );
    }
    return OBJECT_INVALID;
}

// Borra el estado del caso del jugador (deja la gracia).
void GRD_liberar( object oPC );
void GRD_liberar( object oPC ) {
    DeleteLocalInt( oPC, "GRDcasoHasta" );
    DeleteLocalInt( oPC, "GRDtoken" );
    DeleteLocalInt( oPC, "GRDabierta" );
    DeleteLocalObject( oPC, "GRDguardia" );
    DeleteLocalInt( oPC, "GRDmodo" );
    DeleteLocalObject( oPC, "GRDcuerpo" );
    DeleteLocalInt( oPC, "GRDhuidaHasta" );
    DeleteLocalInt( oPC, "GRDforzar" );
    DeleteLocalLocation( oPC, "GRDhuidaPos" );
    DeleteLocalLocation( oPC, "GRDguardiaPos" );
    DeleteLocalInt( oPC, "GRDguardiaTs" );
    GRD_olvidarTrabados( oPC );
}

// Cierra la ventana sin disparar la logica de "cerro sin elegir".
void GRD_cerrarVentana( object oPC );
void GRD_cerrarVentana( object oPC ) {
    SetLocalInt( oPC, "GRDresuelto", TRUE );
    int nTok = NuiFindWindow( oPC, GRD_VENTANA );
    if( nTok != 0 )
        NuiDestroy( oPC, nTok );
}

// Texto de la ventana segun el estado.
string GRD_texto( object oPC );
string GRD_texto( object oPC ) {
    string sCiudad = GetLocalString( oPC, "GRDciudad" );
    int nMulta = GetLocalInt( oPC, "GRDmulta" );
    string s = GetLocalString( oPC, "GRDmsg" );
    int nModo = GetLocalInt( oPC, "GRDmodo" );
    if( nModo == 2 )
        return s;
    if( nModo == 1 ) {
        int nMin = INF_nivel( INF_get( oPC, INF_ciudadDeGuardia( GetLocalObject( oPC, "GRDguardia" ) ) ) );
        s += "\n\nSi te entregas pasarás " + IntToString( nMin ) + " minutos en la cárcel y tu infamia bajará un nivel al salir.";
        if( GetLocalInt( oPC, "GRDultima" ) )
            s += "\n\nEs tu última oportunidad: entrégate en paz o te atacamos.";
        else
            s += "\n\nO puedes intentar convencerme (la dificultad es " + IntToString( GetLocalInt( oPC, "GRDcd" ) ) + ").";
        return s;
    }
    if( GetLocalInt( oPC, "GRDcarcel" ) )
        return s + "\n\nEntonces no te queda más remedio: deberás pasar " + IntToString( GRD_CARCEL_MINUTOS ) + " minutos en la cárcel. ¿Aceptas, o te resistes?";
    s += "\n\nEsto es una multa de " + IntToString( nMulta ) + " monedas de oro. Llevas " + IntToString( GetLocalInt( oPC, "GRDofensas" ) )
      + " ofensa(s) en " + sCiudad + " en el último mes.";
    if( GetLocalInt( oPC, "GRDultima" ) )
        s += "\n\nEs la última vez: paga o me veré obligado a cobrarlo por la fuerza.";
    else
        s += "\n\nPuedes pagar, o intentar convencerme (la dificultad es " + IntToString( GetLocalInt( oPC, "GRDcd" ) ) + ").";
    return s;
}

// Pone los textos y botones de la ventana segun el estado.
void GRD_refrescar( object oPC );
void GRD_refrescar( object oPC ) {
    int nTok = NuiFindWindow( oPC, GRD_VENTANA );
    if( nTok == 0 )
        return;
    int bCarcel = GetLocalInt( oPC, "GRDcarcel" );
    int bUltima = GetLocalInt( oPC, "GRDultima" );
    int nMulta = GetLocalInt( oPC, "GRDmulta" );
    NuiSetBind( oPC, nTok, "g_txt", JsonString( GRD_texto( oPC ) ) );
    NuiSetBind( oPC, nTok, "g_pagar_t", JsonString( "Pagar la multa (" + IntToString( nMulta ) + " oro)" ) );
    int nModo = GetLocalInt( oPC, "GRDmodo" );
    NuiSetBind( oPC, nTok, "g_pagar_v", JsonBool( nModo == 0 && !bCarcel ) );
    NuiSetBind( oPC, nTok, "g_sinoro_v", JsonBool( nModo == 0 && !bCarcel && GetGold( oPC ) < nMulta ) );
    NuiSetBind( oPC, nTok, "g_perdon_v", JsonBool( nModo == 0 && !bCarcel && !bUltima && GetLocalInt( oPC, "GRDperdon" ) ) );
    NuiSetBind( oPC, nTok, "g_hab_v", JsonBool( nModo != 2 && !bCarcel && !bUltima ) );
    NuiSetBind( oPC, nTok, "g_carcel_v", JsonBool( bCarcel || nModo == 1 ) );
    NuiSetBind( oPC, nTok, "g_ent_v", JsonBool( nModo == 2 ) );
}

// Abre (o reabre) la ventana del caso.
void GRD_ventana( object oPC );
void GRD_ventana( object oPC ) {
    int nViejo = NuiFindWindow( oPC, GRD_VENTANA );
    if( nViejo != 0 ) {
        SetLocalInt( oPC, "GRDresuelto", TRUE );
        NuiDestroy( oPC, nViejo );
    }
    DeleteLocalInt( oPC, "GRDresuelto" );
    json jTxt = NuiHeight( NuiWidth( NuiText( NuiBind( "g_txt" ), TRUE, NUI_SCROLLBARS_NONE ), 550.0 ), 230.0 );
    json jFila1 = JsonArray();
    jFila1 = JsonArrayInsert( jFila1, NuiVisible( NuiHeight( NuiWidth( NuiId( NuiButton( NuiBind( "g_pagar_t" ) ), "g_pagar" ), 200.0 ), 34.0 ), NuiBind( "g_pagar_v" ) ) );
    jFila1 = JsonArrayInsert( jFila1, NuiVisible( NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "No tengo dinero" ) ), "g_sinoro" ), 150.0 ), 34.0 ), NuiBind( "g_sinoro_v" ) ) );
    jFila1 = JsonArrayInsert( jFila1, NuiVisible( NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Pedir perdón" ) ), "g_perdon" ), 130.0 ), 34.0 ), NuiBind( "g_perdon_v" ) ) );
    json jHab = JsonArray();
    jHab = JsonArrayInsert( jHab, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Persuadir" ) ), "g_persuadir" ), 120.0 ), 34.0 ) );
    jHab = JsonArrayInsert( jHab, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Engañar" ) ), "g_enganar" ), 120.0 ), 34.0 ) );
    jHab = JsonArrayInsert( jHab, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Intimidar" ) ), "g_intimidar" ), 120.0 ), 34.0 ) );
    json jCar = JsonArray();
    jCar = JsonArrayInsert( jCar, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Aceptar la cárcel" ) ), "g_aceptar" ), 180.0 ), 34.0 ) );
    jCar = JsonArrayInsert( jCar, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Resistirme" ) ), "g_resistir" ), 150.0 ), 34.0 ) );
    json jEnt = JsonArray();
    jEnt = JsonArrayInsert( jEnt, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Entregar el cuerpo" ) ), "g_entregar" ), 200.0 ), 34.0 ) );
    jEnt = JsonArrayInsert( jEnt, NuiHeight( NuiWidth( NuiId( NuiButton( JsonString( "Quedármelo" ) ), "g_noentregar" ), 150.0 ), 34.0 ) );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, jTxt );
    jCol = JsonArrayInsert( jCol, NuiRow( jFila1 ) );
    jCol = JsonArrayInsert( jCol, NuiVisible( NuiRow( jHab ), NuiBind( "g_hab_v" ) ) );
    jCol = JsonArrayInsert( jCol, NuiVisible( NuiRow( jCar ), NuiBind( "g_carcel_v" ) ) );
    jCol = JsonArrayInsert( jCol, NuiVisible( NuiRow( jEnt ), NuiBind( "g_ent_v" ) ) );
    json jRaiz = NuiGroup( NuiCol( jCol ), FALSE, NUI_SCROLLBARS_NONE );
    json jVentana = NuiWindow( jRaiz, JsonString( "Guardia de " + GetLocalString( oPC, "GRDciudad" ) ), NuiRect( -1.0, -1.0, 580.0, 450.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( oPC, jVentana, GRD_VENTANA );
    GRD_refrescar( oPC );
}

// El caso termino en paz (pago, perdon, tirada exitosa): suma la ofensa, da un minuto de gracia y cierra todo.
void GRD_resolverEnPaz( object oPC, string sDicho );
void GRD_resolverEnPaz( object oPC, string sDicho ) {
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    if( GetLocalInt( oPC, "GRDmodo" ) == 0 )
        GRD_anotar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
    SetLocalInt( oPC, "GRDgraciaHasta", GRD_ahora() + GRD_GRACIA_SEG );
    GRD_cerrarVentana( oPC );
    GRD_decir( oGuardia, sDicho );
    // (12/2026) al resolverse el incidente se desequipa el arma que lo causo
    if( GetLocalInt( oPC, "GRDmodo" ) == 0 && GRD_armaDesenvainada( oPC ) )
        AssignCommand( oPC, ActionUnequipItem( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC ) ) );
    GRD_liberar( oPC );
}

// Todos los guardias del area (la faccion del guardia) se vuelven enemigos del jugador un tiempo, y el que llevaba el caso ataca.
void GRD_atacar( object oPC, string sDicho );
void GRD_atacar( object oPC, string sDicho ) {
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    if( GetLocalInt( oPC, "GRDmodo" ) == 0 ) {
        // (12/2026) el incidente de esta pelea ya queda anotado: los golpes que sigan no suman otro (grd_agresion)
        SetLocalInt( oPC, "GRDagr" + GetLocalString( oPC, "GRDciudad" ), GRD_ahora() + FloatToInt( GRD_ENOJO_SEG ) );
        GRD_anotar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
    }
    else if( GetLocalInt( oPC, "GRDmodo" ) == 1 ) { // se resistio al arresto por infamia: si cae en manos de los guardias, la pena es el doble
        SetLocalInt( oPC, "INFdoble", TRUE );
        DelayCommand( GRD_DOBLE_SEG, DeleteLocalInt( oPC, "INFdoble" ) );
    }
    GRD_cerrarVentana( oPC );
    GRD_decir( oGuardia, sDicho );
    object oArea = GetArea( oPC );
    if( GetIsObjectValid( oGuardia ) ) {
        object oM = GetFirstFactionMember( oGuardia, FALSE );
        while( GetIsObjectValid( oM ) ) {
            if( GetArea( oM ) == oArea && !GetIsDead( oM ) )
                SetIsTemporaryEnemy( oPC, oM, TRUE, GRD_ENOJO_SEG );
            oM = GetNextFactionMember( oGuardia, FALSE );
        }
        AssignCommand( oGuardia, ActionAttack( oPC ) );
    }
    GRD_liberar( oPC );
}

// (12/2026) Pasado GRD_DECIDIR_SEG con la ventana abierta sin decidir: se anota la ofensa y el guardia lo lleva a la carcel.
void GRD_decisionTarde( object oPC, int nToken );
void GRD_decisionTarde( object oPC, int nToken ) {
    if( !GetIsObjectValid( oPC ) || GetLocalInt( oPC, "GRDtoken" ) != nToken || !GetLocalInt( oPC, "GRDabierta" ) || GetLocalInt( oPC, "GRDresuelto" ) )
        return;
    int nModo = GetLocalInt( oPC, "GRDmodo" );
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    if( nModo == 2 ) { // la oferta del cuerpo sin respuesta = quedarselo
        SetLocalInt( oPC, "GRDgraciaHasta", GRD_ahora() + 120 );
        GRD_cerrarVentana( oPC );
        GRD_liberar( oPC );
        return;
    }
    if( nModo == 0 )
        GRD_anotar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
    GRD_cerrarVentana( oPC );
    GRD_decir( oGuardia, "Se acabó mi paciencia. ¡Acompáñenme a la cárcel!" );
    SendMessageToPC( oPC, "Tardaste demasiado en decidir. La guardia te lleva a la cárcel." );
    GRD_liberar( oPC );
    Muerte_fijarCarcel( oPC, oGuardia );
    ExecuteScript( nModo == 1 ? "grd_carcinf" : "grd_carcel", oPC );
}

// (12/2026) Recalcula multa, dificultad y ofensas con las ofensas anotadas hasta ahora (las de la huida cuentan).
void GRD_recalcular( object oPC );
void GRD_recalcular( object oPC ) {
    int nOfensas = GRD_contar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
    SetLocalInt( oPC, "GRDofensas", nOfensas );
    SetLocalInt( oPC, "GRDmulta", GRD_MULTA_BASE * ( nOfensas + 1 ) );
    SetLocalInt( oPC, "GRDcd", GRD_CD_BASE + GRD_CD_POR_OFENSA * nOfensas );
}

// Prepara el estado de un caso nuevo y manda al guardia hacia el jugador.
void GRD_llegada( object oPC, object oGuardia, int nToken );
void GRD_llegada( object oPC, object oGuardia, int nToken ) {
    if( !GetIsObjectValid( oPC ) || GetLocalInt( oPC, "GRDtoken" ) != nToken || GetLocalInt( oPC, "GRDabierta" ) )
        return;
    int nModoLl = GetLocalInt( oPC, "GRDmodo" );
    object oCuerpoLl = GetLocalObject( oPC, "GRDcuerpo" );
    if( ( nModoLl == 0 && !GRD_armaDesenvainada( oPC ) ) || ( nModoLl == 2 && GetItemPossessor( oCuerpoLl ) != oPC ) ) { // la guardo (o soltó el cuerpo) mientras venia
        GRD_decir( oGuardia, "Gracias." );
        GRD_liberar( oPC );
        return;
    }
    // (12/2026) arma desenvainada: la ventana se abre solo cuando el guardia alcanzo al jugador; si huye, GRD_huida suma ofensas
    if( nModoLl == 0 ) {
        if( oGuardia != GetLocalObject( oPC, "GRDguardia" ) )
            return; // otro guardia lo relevo
        if( !GetIsObjectValid( oGuardia ) || GetArea( oGuardia ) != GetArea( oPC ) )
            return; // GRD_huida cierra el caso
        if( !GetLocalInt( oPC, "GRDforzar" ) && GetDistanceBetween( oGuardia, oPC ) > GRD_LLEGADA_DIST ) {
            QST_correrHacia( oGuardia, oPC, 3.0 );
            AssignCommand( oGuardia, ActionDoCommand( GRD_llegada( oPC, oGuardia, nToken ) ) );
            return;
        }
        GRD_recalcular( oPC );
    }
    SetLocalInt( oPC, "GRDabierta", TRUE );
    if( GetIsObjectValid( oGuardia ) && GetArea( oGuardia ) == GetArea( oPC ) ) {
        // (12/2026) al abrirse la ventana el guardia queda a su lado (si estaba a mas de 3 m)
        if( GetDistanceBetween( oGuardia, oPC ) > 3.0 && QST_puedeCaminar( oGuardia ) ) { // el guardia de puesto no se mueve de su lugar
            vector vP = GetPosition( oPC );
            vector vD = AngleToVector( GetFacing( oPC ) );
            location lLado = Location( GetArea( oPC ), Vector( vP.x + vD.x * 1.5, vP.y + vD.y * 1.5, vP.z ), GetFacing( oPC ) + 180.0 );
            AssignCommand( oGuardia, ClearAllActions( TRUE ) );
            AssignCommand( oGuardia, ActionJumpToLocation( lLado ) );
        }
        AssignCommand( oGuardia, ActionDoCommand( SetFacingPoint( GetPosition( oPC ) ) ) );
    }
    GRD_ventana( oPC );
    DelayCommand( GRD_DECIDIR_SEG, GRD_decisionTarde( oPC, nToken ) );
}

// (12/2026) Otro guardia toma la persecucion por arma desenvainada: mismo caso y misma cuenta de huida.
void GRD_relevar( object oNuevo, object oPC );
void GRD_relevar( object oNuevo, object oPC ) {
    object oViejo = GetLocalObject( oPC, "GRDguardia" );
    if( GetIsObjectValid( oViejo ) )
        AssignCommand( oViejo, ClearAllActions() );
    SetLocalObject( oPC, "GRDguardia", oNuevo );
    SetLocalLocation( oPC, "GRDguardiaPos", GetLocation( oNuevo ) );
    SetLocalInt( oPC, "GRDguardiaTs", GRD_ahora() );
    SetLocalObject( oNuevo, "GRDpersigue", oPC );
    SetLocalObject( oNuevo, "LastOffender", oPC );
    SetLocalInt( oNuevo, "OffenseCount", 3 );
    AssignCommand( oNuevo, ClearAllActions() );
    QST_correrHacia( oNuevo, oPC, 3.0 );
    AssignCommand( oNuevo, ActionDoCommand( GRD_llegada( oPC, oNuevo, GetLocalInt( oPC, "GRDtoken" ) ) ) );
}

// (12/2026) Cada GRD_HUIDA_SEG sin que la ventana se abra (el jugador huye) se anota una ofensa mas; al tramo GRD_HUIDA_MAX la guardia ataca.
void GRD_huida( object oPC, int nToken, int nN );
void GRD_huida( object oPC, int nToken, int nN ) {
    if( !GetIsObjectValid( oPC ) || GetLocalInt( oPC, "GRDtoken" ) != nToken || GetLocalInt( oPC, "GRDabierta" ) )
        return;
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    if( !GetIsObjectValid( oGuardia ) || GetIsDead( oGuardia ) || GetArea( oGuardia ) != GetArea( oPC ) ) { // el guardia ya no puede seguirlo: el caso termina con lo acumulado
        GRD_liberar( oPC );
        return;
    }
    if( !GRD_armaDesenvainada( oPC ) ) { // la guardo mientras huia
        GRD_decir( oGuardia, "Gracias." );
        GRD_liberar( oPC );
        return;
    }
    SetLocalInt( oPC, "GRDhuidaHasta", GRD_ahora() + 20 ); // el caso sigue vivo mientras dure la persecucion
    // (12/2026) guardia trabado: no cambio de posicion desde el chequeo anterior y todavia no llego. No es huida: se lo marca para este
    // jugador y va el guardia mas cercano a el. Si con uno que se mueve sigue sin llegar, ahi si es el jugador el que escapa.
    location lGuardia = GetLocation( oGuardia );
    location lGuardiaAnt = GetLocalLocation( oPC, "GRDguardiaPos" );
    if( GRD_ahora() - GetLocalInt( oPC, "GRDguardiaTs" ) >= 3 ) { // un relevo recien salido todavia no pudo moverse
        SetLocalLocation( oPC, "GRDguardiaPos", lGuardia );
        SetLocalInt( oPC, "GRDguardiaTs", GRD_ahora() );
        if( GetAreaFromLocation( lGuardiaAnt ) == GetArea( oGuardia ) && GetDistanceBetweenLocations( lGuardiaAnt, lGuardia ) < 1.0
                && GetDistanceBetween( oGuardia, oPC ) > GRD_LLEGADA_DIST ) {
            GRD_marcarTrabado( oPC, oGuardia );
            object oRelevo = GRD_guardiaCercano( oPC );
            if( GetIsObjectValid( oRelevo ) ) {
                GRD_relevar( oRelevo, oPC );
                DelayCommand( GRD_HUIDA_SEG, GRD_huida( oPC, nToken, nN ) );
            }
            else { // ningun guardia puede llegar: se abre la ventana sin sumar ofensas
                SetLocalInt( oPC, "GRDforzar", TRUE );
                GRD_llegada( oPC, oGuardia, nToken );
            }
            return;
        }
    }
    // el jugador esta quieto (AFK): no es huida; al segundo chequeo se abre la ventana igual
    location lPos = GetLocation( oPC );
    location lAnt = GetLocalLocation( oPC, "GRDhuidaPos" );
    SetLocalLocation( oPC, "GRDhuidaPos", lPos );
    if( GetAreaFromLocation( lAnt ) == GetArea( oPC ) && GetDistanceBetweenLocations( lAnt, lPos ) < 1.5 ) {
        if( nN > 1 ) {
            SetLocalInt( oPC, "GRDforzar", TRUE );
            GRD_llegada( oPC, oGuardia, nToken );
        } else {
            QST_correrHacia( oGuardia, oPC, 3.0 );
            DelayCommand( GRD_HUIDA_SEG, GRD_huida( oPC, nToken, nN + 1 ) );
        }
        return;
    }
    if( nN >= GRD_HUIDA_MAX ) {
        GRD_atacar( oPC, "¡Huye de la guardia! ¡DETÉNGANLO!" );
        return;
    }
    GRD_anotar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
    GRD_decir( oGuardia, "¡Alto! ¡Huir solo empeora las cosas!" );
    SendMessageToPC( oPC, "Huir de la guardia agrava tu ofensa." );
    QST_correrHacia( oGuardia, oPC, 3.0 );
    DelayCommand( GRD_HUIDA_SEG, GRD_huida( oPC, nToken, nN + 1 ) );
}

// Frases del guardia cuando reconoce al jugador (con fama).
string GRD_fraseReconoce( string sNombre, int nVez );
string GRD_fraseReconoce( string sNombre, int nVez ) {
    switch( nVez ) {
        case 0: return "Vamos, " + sNombre + ", ya deberías saber esto. Aquí no se anda con el arma en la mano.";
        case 1: return sNombre + "... tú, que eres conocido por aquí, no deberías darme este trabajo.";
        case 2: return "Te reconozco, " + sNombre + ". Alguien como tú debería dar el ejemplo.";
        case 3: return "Otra vez con el arma desenvainada, " + sNombre + ". Siempre lo mismo contigo.";
    }
    return "Eh, " + sNombre + ", sabes de sobra que aquí no se desenvaina. No me obligues.";
}

// Clave (CDKey|nombre) del dueño de un cuerpo: la guardada en el item o, en cuerpos viejos, la buscada por nombre en la tabla de infamia.
string GRD_claveCuerpo( object oItem );
string GRD_claveCuerpo( object oItem ) {
    string sClave = GetLocalString( oItem, "INFclave" );
    if( sClave == "" )
        sClave = INF_clavePorNombre( GetLocalString( oItem, Muerte_PJ_RELACIONADO_NOMBRE ) );
    return sClave;
}

// Dueño conectado de un cuerpo (OBJECT_INVALID si esta desconectado).
object GRD_duenoConectado( object oItem );
object GRD_duenoConectado( object oItem ) {
    object oPj = GetLocalObject( oItem, Muerte_PJ_RELACIONADO );
    if( GetIsObjectValid( oPj ) )
        return oPj;
    string sNombre = GetLocalString( oItem, Muerte_PJ_RELACIONADO_NOMBRE );
    object oP = GetFirstPC();
    while( GetIsObjectValid( oP ) ) {
        if( GetName( oP ) == sNombre )
            return oP;
        oP = GetNextPC();
    }
    return OBJECT_INVALID;
}

// Cuerpo (item "Cuerpo...") de un jugador buscado (infamia 3+) que oPC lleve encima. Si el dueño esta conectado debe estar en el plano de la fuga;
// si esta desconectado tambien vale (la pena queda pendiente). OBJECT_INVALID si no hay.
object GRD_cuerpoBuscado( object oPC, string sInfCiudad );
object GRD_cuerpoBuscado( object oPC, string sInfCiudad ) {
    object oItem = GetFirstItemInInventory( oPC );
    while( GetIsObjectValid( oItem ) ) {
        if( GetStringLeft( GetTag( oItem ), Muerte_PREFIJO_CADAVER_ITEM_LENGTH ) == Muerte_PREFIJO_CADAVER_ITEM ) {
            string sClave = GRD_claveCuerpo( oItem );
            object oPj = GRD_duenoConectado( oItem );
            if( sClave != "" && ( !GetIsObjectValid( oPj ) || GetTag( GetArea( oPj ) ) == "fugue" ) && INF_nivelPorClave( sClave, sInfCiudad ) >= INF_NIVEL_BUSCADO )
                return oItem;
        }
        oItem = GetNextItemInInventory( oPC );
    }
    return OBJECT_INVALID;
}

// Marca el caso (modo 0 arma, 1 infamia, 2 cuerpo) y manda al guardia hacia el jugador. Antes hay que haber puesto GRDmsg, GRDcd, GRDmulta, GRDofensas y GRDperdon.
void GRD_iniciar( object oGuardia, object oPC, int nModo, string sCiudad, int nAhora );
void GRD_iniciar( object oGuardia, object oPC, int nModo, string sCiudad, int nAhora ) {
    int nToken = GetLocalInt( GetModule(), "GRDtokens" ) + 1;
    SetLocalInt( GetModule(), "GRDtokens", nToken );
    SetLocalInt( oPC, "GRDtoken", nToken );
    SetLocalInt( oPC, "GRDcasoHasta", nAhora + GRD_CASO_SEG );
    SetLocalObject( oPC, "GRDguardia", oGuardia );
    SetLocalString( oPC, "GRDciudad", sCiudad );
    SetLocalInt( oPC, "GRDmodo", nModo );
    DeleteLocalInt( oPC, "GRDresuelto" );
    DeleteLocalInt( oPC, "GRDabierta" );
    DeleteLocalInt( oPC, "GRDfallos" );
    DeleteLocalInt( oPC, "GRDultima" );
    DeleteLocalInt( oPC, "GRDcarcel" );
    DeleteLocalInt( oPC, "GRDcerro" );
    GRD_olvidarTrabados( oPC );
    SetLocalObject( oGuardia, "GRDpersigue", oPC );
    // (12/2026) guardia de puesto con el jugador a su alcance: le habla desde su lugar. Si esta lejos, el primer chequeo lo releva
    if( nModo == 0 && !QST_puedeCaminar( oGuardia ) && GetDistanceBetween( oGuardia, oPC ) <= GRD_LLEGADA_DIST ) {
        SetLocalInt( oPC, "GRDforzar", TRUE );
        GRD_llegada( oPC, oGuardia, nToken );
        return;
    }
    AssignCommand( oGuardia, ClearAllActions() );
    QST_correrHacia( oGuardia, oPC, 3.0 );
    AssignCommand( oGuardia, ActionDoCommand( GRD_llegada( oPC, oGuardia, nToken ) ) );
    SetLocalLocation( oPC, "GRDguardiaPos", GetLocation( oGuardia ) );
    SetLocalInt( oPC, "GRDguardiaTs", nAhora );
    SetLocalLocation( oPC, "GRDhuidaPos", GetLocation( oPC ) );
    if( nModo == 0 ) { // (12/2026) arma desenvainada: sin plazo de 15 s; si huye, se suman ofensas cada 5 s
        SetLocalInt( oPC, "GRDhuidaHasta", nAhora + 40 );
        DelayCommand( GRD_HUIDA_SEG, GRD_huida( oPC, nToken, 1 ) );
    }
    else
        DelayCommand( 15.0, GRD_llegada( oPC, oGuardia, nToken ) ); // por si no llega (camino bloqueado)
}

// Heartbeat del guardia (llamado desde dw_weaponcheck con OBJECT_SELF = el guardia). oPC = jugador mas cercano.
// Un solo guardia por jugador toma el caso. Orden: cuerpo de un buscado, reconocer a un buscado (infamia), arma desenvainada.
void GRD_heartbeat( object oGuardia, object oPC );
void GRD_heartbeat( object oGuardia, object oPC ) {
    if( !GetIsObjectValid( oPC ) || GetIsDM( oPC ) || GetDistanceBetween( oGuardia, oPC ) >= GRD_DISTANCIA_AVISO
        || !GetObjectSeen( oPC, oGuardia ) || GetIsEnemy( oPC, oGuardia ) )
        return;
    int nAhora = GRD_ahora();
    if( GetLocalInt( oPC, "GRDgraciaHasta" ) > nAhora )
        return; // resolvio un caso hace poco: ningun guardia lo molesta (la gracia solo empieza al resolver con la ventana)
    if( GetLocalInt( oPC, "GRDabierta" ) ) {
        if( NuiFindWindow( oPC, GRD_VENTANA ) != 0 )
            return; // la ventana esta abierta: el caso sigue su curso
        GRD_liberar( oPC ); // la ventana ya no existe: caso huerfano
    }
    int bLibre = GetLocalInt( oPC, "GRDcasoHasta" ) <= nAhora; // FALSE si otro guardia ya lleva el caso (solo uno actua despues del "no lo repetire")
    string sCiudad = GRD_ciudad( GetArea( oGuardia ) );

    // 1) lleva el cuerpo de un buscado: ofrecer entregarlo
    if( bLibre && GetDistanceBetween( oGuardia, oPC ) <= GRD_CUERPO_DIST ) {
        object oCuerpo = GRD_cuerpoBuscado( oPC, INF_ciudadDeGuardia( oGuardia ) );
        if( GetIsObjectValid( oCuerpo ) ) {
            SetLocalObject( oPC, "GRDcuerpo", oCuerpo );
            SetLocalString( oPC, "GRDmsg", "Ese cuerpo es el de un criminal buscado por la guardia. Si lo entregas, cumplirá su condena en la cárcel, el doble de tiempo. ¿Lo entregas?" );
            GRD_iniciar( oGuardia, oPC, 2, sCiudad, nAhora );
            return;
        }
    }

    // 2) infamia nivel 3+: el guardia tira Saber local contra 20 - nivel de infamia (cada guardia, como mucho una vez cada 5 minutos)
    int nInf = INF_nivel( INF_get( oPC, INF_ciudadDeGuardia( oGuardia ) ) );
    if( bLibre && nInf >= INF_NIVEL_BUSCADO && GetLocalInt( oGuardia, "INFtiradaHasta" ) <= nAhora ) {
        SetLocalInt( oGuardia, "INFtiradaHasta", nAhora + GRD_INF_TIRADA_SEG );
        if( d20() + GetSkillRank( SKILL_LORE_LOCAL, oGuardia ) >= 20 - nInf ) {
            SetLocalInt( oPC, "GRDmulta", 0 );
            SetLocalInt( oPC, "GRDofensas", 0 );
            SetLocalInt( oPC, "GRDcd", GRD_INF_CD_BASE + nInf );
            SetLocalInt( oPC, "GRDperdon", FALSE );
            SetLocalString( oPC, "GRDmsg", "Oye... creo que sé quién eres. He visto reportes tuyos." );
            GRD_iniciar( oGuardia, oPC, 1, sCiudad, nAhora );
            return;
        }
    }

    // (12/2026) en areas con CR (peligrosas) nadie pide que bajes el arma
    if( GetLocalInt( GetArea( oPC ), "Cr" ) > 0 )
        return;

    // 3) arma desenvainada: como antes, cada guardia por su cuenta avisa en sus latidos (1 "baje su arma", 2 "dije que bajara", 3 "no lo repetire" y camina hacia
    // el jugador). Solo despues del "no lo repetire" actua UN guardia: el que primero llega al 4o latido abre la ventana; los demas esperan.
    if( !GRD_armaDesenvainada( oPC ) ) {
        if( GetLocalObject( oGuardia, "LastOffender" ) == oPC )
            GRD_decir( oGuardia, "Gracias." );
        DeleteLocalObject( oGuardia, "LastOffender" );
        DeleteLocalInt( oGuardia, "OffenseCount" );
        return;
    }
    int nNivelFama = QST_nivelFama( QST_getFama( oPC ) );
    if( nNivelFama >= GRD_FAMA_RESPETO )
        return; // te tienen mas miedo que otra cosa

    // (12/2026) ya hay un guardia yendo a buscarlo: desde el latido solo lo releva uno mas cercano (los trabados los ve GRD_huida)
    if( GetLocalInt( oPC, "GRDtoken" ) != 0 && GetLocalInt( oPC, "GRDmodo" ) == 0 && !GetLocalInt( oPC, "GRDabierta" ) && GetLocalInt( oPC, "GRDhuidaHasta" ) > nAhora ) {
        object oActual = GetLocalObject( oPC, "GRDguardia" );
        if( oGuardia != oActual && GRD_puedeIr( oGuardia, oPC ) && GetDistanceBetween( oGuardia, oPC ) + 1.0 < GetDistanceBetween( oActual, oPC ) )
            GRD_relevar( oGuardia, oPC );
        return;
    }

    int nAviso = 0;
    if( GetLocalObject( oGuardia, "LastOffender" ) == oPC && nAhora - GetLocalInt( oGuardia, "GRDavisoTs" ) <= GRD_AVISO_VIGENCIA_SEG )
        nAviso = GetLocalInt( oGuardia, "OffenseCount" ) + 1;
    SetLocalObject( oGuardia, "LastOffender", oPC );
    SetLocalInt( oGuardia, "OffenseCount", nAviso );
    SetLocalInt( oGuardia, "GRDavisoTs", nAhora );
    if( nAviso == 0 ) {
        GRD_decir( oGuardia, GRD_AVISO1 );
        return;
    }
    if( nAviso == 1 ) {
        GRD_decir( oGuardia, GRD_AVISO2 );
        return;
    }
    if( nAviso == 2 ) {
        GRD_decir( oGuardia, GRD_AVISO3 );
        QST_correrHacia( oGuardia, oPC, 3.0 );
        return;
    }
    if( !bLibre )
        return; // otro guardia ya lleva el caso
    SetLocalInt( oGuardia, "OffenseCount", 3 );
    int nOfensas = GRD_contar( oPC, sCiudad, 0 );
    SetLocalInt( oPC, "GRDofensas", nOfensas );
    SetLocalInt( oPC, "GRDmulta", GRD_MULTA_BASE * ( nOfensas + 1 ) );
    SetLocalInt( oPC, "GRDcd", GRD_CD_BASE + GRD_CD_POR_OFENSA * nOfensas );
    SetLocalInt( oPC, "GRDperdon", FALSE );
    string sMsg = "Le he dicho varias veces que baje esa arma, " + GetName( oPC ) + ".";
    // reconocimiento por fama: d20 + Saber local del guardia + nivel de fama contra 10 + Disfrazarse del jugador
    if( nNivelFama >= GRD_FAMA_RECONOCE && d20() + GetSkillRank( SKILL_LORE_LOCAL, oGuardia ) + nNivelFama >= 10 + GetSkillRank( SKILL_DISGUISE, oPC ) ) {
        if( GRD_contar( oPC, sCiudad, 1 ) < GRD_PERDONES_MES ) {
            SetLocalInt( oPC, "GRDperdon", TRUE );
            sMsg = GRD_fraseReconoce( GetName( oPC ), Random( 5 ) ) + " Puedes pedirme perdón y guardar eso, pero la ofensa queda anotada.";
        } else
            sMsg = "Es la tercera vez que te perdono este mes, " + GetName( oPC ) + ". No me dejas opción.";
    }
    SetLocalString( oPC, "GRDmsg", sMsg );
    GRD_iniciar( oGuardia, oPC, 0, sCiudad, nAhora );
}

// Entrega del cuerpo de un buscado al guardia: el dueño revive en la carcel y cumple el doble de la pena de su infamia (si esta desconectado, al entrar al fugue).
// Nadie cobra por entregarlo.
void GRD_entregarCuerpo( object oPC, object oGuardia );
void GRD_entregarCuerpo( object oPC, object oGuardia ) {
    object oItem = GetLocalObject( oPC, "GRDcuerpo" );
    if( !GetIsObjectValid( oItem ) || GetItemPossessor( oItem ) != oPC ) {
        GRD_decir( oGuardia, "¿Qué cuerpo? No veo nada." );
        return;
    }
    string sClave = GRD_claveCuerpo( oItem );
    object oPj = GRD_duenoConectado( oItem );
    string sInfCiudad = INF_ciudadDeGuardia( oGuardia );
    if( sClave == "" || INF_nivelPorClave( sClave, sInfCiudad ) < INF_NIVEL_BUSCADO || ( GetIsObjectValid( oPj ) && GetTag( GetArea( oPj ) ) != "fugue" ) ) {
        GRD_decir( oGuardia, "Ese cuerpo ya no nos sirve. Quédatelo." );
        return;
    }
    INF_guardarPena( sClave, 2 * INF_nivelPorClave( sClave, sInfCiudad ) + ( sInfCiudad == "bro" ? 1000 : ( sInfCiudad == "tob" ? 2000 : 0 ) ) );
    DestroyObject( oItem );
    if( GetIsObjectValid( oPj ) ) {
        Muerte_aplicarEntregaPendiente( oPj ); // conectado: revive ya en la carcel
    }
    GRD_decir( oGuardia, "Buen trabajo. De aquí nos encargamos nosotros." );
}

// Tirada de una habilidad social contra la CD del caso.
void GRD_tirada( object oPC, int nHabilidad, string sNombre );
void GRD_tirada( object oPC, int nHabilidad, string sNombre ) {
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    int nCd = GetLocalInt( oPC, "GRDcd" );
    int nRango = GetSkillRank( nHabilidad, oPC );
    int nD = d20();
    int nTotal = nD + nRango;
    SendMessageToPC( oPC, sNombre + ": " + IntToString( nD ) + " + " + IntToString( nRango ) + " = " + IntToString( nTotal ) + " contra " + IntToString( nCd ) + "." );
    if( nTotal >= nCd ) {
        GRD_resolverEnPaz( oPC, "Está bien... esta vez te creo. Pero guarda esa arma." );
        return;
    }
    int nMargen = nCd - nTotal;
    if( nMargen >= 10 ) {
        GRD_atacar( oPC, "¡Me estás tomando el pelo! ¡A él!" );
        return;
    }
    int nFallos = GetLocalInt( oPC, "GRDfallos" ) + 1;
    SetLocalInt( oPC, "GRDfallos", nFallos );
    if( GetLocalInt( oPC, "GRDmodo" ) == 1 ) { // infamia: un fallo no critico da una ultima oportunidad de entregarse en paz
        SetLocalInt( oPC, "GRDultima", TRUE );
        SetLocalString( oPC, "GRDmsg", "No me convences. Entrégate en paz, es tu última oportunidad." );
    } else if( nMargen >= 5 || nFallos >= 2 ) {
        SetLocalInt( oPC, "GRDultima", TRUE );
        SetLocalString( oPC, "GRDmsg", "No me convences. Te lo digo por última vez: paga o me veré obligado a cobrarlo por la fuerza." );
    } else
        SetLocalString( oPC, "GRDmsg", "No me convences. Lo más sencillo es que pagues la multa." );
    GRD_decir( oGuardia, GetLocalString( oPC, "GRDmsg" ) );
    GRD_refrescar( oPC );
}

// Eventos NUI de la ventana (los despacha qst_nui).
void GRD_onNui();
void GRD_onNui() {
    object oPC = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( oPC, nTok ) != GRD_VENTANA )
        return;
    string sTipo = NuiGetEventType();
    if( sTipo == "close" ) {
        if( GetLocalInt( oPC, "GRDresuelto" ) )
            return;
        // cerro la ventana sin elegir = se resiste: la primera vez es la ultima advertencia, la segunda atacan
        object oG = GetLocalObject( oPC, "GRDguardia" );
        if( GetLocalInt( oPC, "GRDmodo" ) == 2 ) { // cerrar la oferta del cuerpo = quedarselo
            SetLocalInt( oPC, "GRDgraciaHasta", GRD_ahora() + 120 );
            GRD_liberar( oPC );
            return;
        }
        if( GetLocalInt( oPC, "GRDultima" ) || GetLocalInt( oPC, "GRDcarcel" ) ) {
            GRD_atacar( oPC, "¡Usted lo quiso así! ¡ATAQUEN!" );
            return;
        }
        SetLocalInt( oPC, "GRDultima", TRUE );
        SetLocalString( oPC, "GRDmsg", GetLocalInt( oPC, "GRDmodo" ) == 1 ? "No me ignores. Entrégate en paz, es tu última oportunidad." : "No me ignores. Paga o me veré obligado a cobrarlo por la fuerza." );
        GRD_decir( oG, GetLocalString( oPC, "GRDmsg" ) );
        DelayCommand( 1.0, GRD_ventana( oPC ) );
        return;
    }
    if( sTipo != "click" )
        return;
    string sElem = NuiGetEventElement();
    object oGuardia = GetLocalObject( oPC, "GRDguardia" );
    if( GetLocalInt( oPC, "GRDresuelto" ) )
        return;
    if( sElem == "g_pagar" ) {
        int nMulta = GetLocalInt( oPC, "GRDmulta" );
        int nOro = GetGold( oPC );
        if( nOro < nMulta ) { // se vuelve a comprobar el oro justo al apretar
            SetLocalString( oPC, "GRDmsg", "No tenías suficiente oro. Inténtalo de nuevo cuando lo tengas." );
            GRD_refrescar( oPC );
            return;
        }
        AssignCommand( oPC, TakeGoldFromCreature( nMulta, oPC, TRUE ) );
        // (12/2026) sin segunda comprobacion: el oro ya se verifico arriba y GetGold puede seguir mostrando el valor anterior justo despues de cobrar
        GRD_resolverEnPaz( oPC, "Gracias. Y la próxima vez, el arma envainada." );
    }
    else if( sElem == "g_sinoro" ) {
        if( GetGold( oPC ) >= GetLocalInt( oPC, "GRDmulta" ) ) {
            SetLocalString( oPC, "GRDmsg", "Sí tienes el oro. Paga la multa." );
            GRD_refrescar( oPC );
            return;
        }
        SetLocalInt( oPC, "GRDcarcel", TRUE );
        SetLocalString( oPC, "GRDmsg", "¿Sin dinero?" );
        GRD_decir( oGuardia, "Entonces deberás ir a la cárcel." );
        GRD_refrescar( oPC );
    }
    else if( sElem == "g_aceptar" ) {
        int nModoAc = GetLocalInt( oPC, "GRDmodo" );
        if( nModoAc == 0 )
            GRD_anotar( oPC, GetLocalString( oPC, "GRDciudad" ), 0 );
        GRD_cerrarVentana( oPC );
        GRD_decir( oGuardia, nModoAc == 1 ? "Acompáñenme. Tiempo en el calabozo te hará pensar." : "Acompáñenme. Tres minutos en el calabozo te harán pensar." );
        GRD_liberar( oPC );
        Muerte_fijarCarcel( oPC, oGuardia );
        ExecuteScript( nModoAc == 1 ? "grd_carcinf" : "grd_carcel", oPC );
    }
    else if( sElem == "g_entregar" ) {
        GRD_cerrarVentana( oPC );
        GRD_entregarCuerpo( oPC, oGuardia );
        SetLocalInt( oPC, "GRDgraciaHasta", GRD_ahora() + GRD_GRACIA_SEG );
        GRD_liberar( oPC );
    }
    else if( sElem == "g_noentregar" ) {
        GRD_cerrarVentana( oPC );
        SetLocalInt( oPC, "GRDgraciaHasta", GRD_ahora() + 120 );
        GRD_liberar( oPC );
    }
    else if( sElem == "g_resistir" )
        GRD_atacar( oPC, "¡Usted lo quiso así! ¡ATAQUEN!" );
    else if( sElem == "g_persuadir" )
        GRD_tirada( oPC, SKILL_PERSUADE, "Persuadir" );
    else if( sElem == "g_enganar" )
        GRD_tirada( oPC, SKILL_BLUFF, "Engañar" );
    else if( sElem == "g_intimidar" )
        GRD_tirada( oPC, SKILL_INTIMIDATE, "Intimidar" );
    else if( sElem == "g_perdon" ) {
        if( !GetLocalInt( oPC, "GRDperdon" ) )
            return;
        string sCiudad = GetLocalString( oPC, "GRDciudad" );
        if( GRD_contar( oPC, sCiudad, 1 ) >= GRD_PERDONES_MES ) {
            SetLocalInt( oPC, "GRDperdon", FALSE );
            SetLocalString( oPC, "GRDmsg", "Ya es la tercera vez este mes. No tengo opción." );
            GRD_refrescar( oPC );
            return;
        }
        GRD_anotar( oPC, sCiudad, 1 );
        object oArma = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, oPC );
        if( GetIsObjectValid( oArma ) )
            AssignCommand( oPC, ActionUnequipItem( oArma ) );
        GRD_resolverEnPaz( oPC, "Gracias, " + GetName( oPC ) + ". Que no vuelva a pasar." );
    }
}
