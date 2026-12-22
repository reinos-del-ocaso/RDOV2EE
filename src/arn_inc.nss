/************************ Reto de la arena de Gloin ********************************
Autor: Claude para Reinos del Ocaso (12/2026).

Gloin (tag LastRestGLOIN, El Troll Ebrio - Arena) ofrece a los PJ de nivel 3 a 13 pelear contra UNA criatura de CR igual a
su nivel, sin decir cual. Cada personaje puede aceptar un reto cada 5 horas reales (base de campaña "rdo_arena").
El PJ apuesta contra Gloin el oro que pagaria una mision de jefe a su nivel: si gana recibe el doble y fama de jefe (sin la
XP de mision); si pierde (muere o se va) Gloin se queda el oro. Al morir en el reto revive sin penalidad.
La criatura se trata como jefe (vida maxima y botin de ultimo refuerzo); matarla da XP y botin por el sistema de premios
(x QST_FACTOR_PREMIO), y mientras dura el reto el area toma como CR el nivel del retador (despues se restaura).
Al empezar, el retador y la criatura aparecen dentro del recinto, las puertas se traban y los guardias vitorean desde afuera.
Todo camino de salida pasa por ARN_cerrar (abre las puertas). Si la criatura desaparece sin morir, o pasan 15 minutos, se
anula y se devuelve la apuesta.
Tras la muerte de la criatura o del retador la arena descansa 5 minutos para todos. La criatura que queda viva se va atrapada
en una red. Gloin y los guardias comentan el resultado segun la fama o la infamia del retador.
No hay golems, demonios, diablos, dragones ni humanoides. Para cambiar las criaturas editar ARN_lista.
Scripts: arn_load (al cargar el modulo), arn_gloin (dialogo de Gloin); la ventana se atiende desde qst_nui.
*********************************************************************************/

#include "nw_inc_nui"
#include "qst_inc"
#include "RS_sgeInterface"
#include "muerte_inc"

const int    ARN_NIVEL_MIN = 3;
const int    ARN_NIVEL_MAX = 13;
const int    ARN_ESPERA    = 18000; // 5 horas reales
const string ARN_VENTANA   = "arn_ventana";
const int    ARN_PAUSA      = 300;  // 5 minutos entre peleas desde la ultima muerte (para cualquier retador)
const int    ARN_PULSOS_MAX = 450;  // pulsos de 2 s: a los 15 minutos el reto se anula
const string ARN_TAG_PUERTA  = "FenceDoor";
const string ARN_TAG_GUARDIA = "LastRest3";

// Resrefs (separados y terminados en coma) de las criaturas de cada CR.
string ARN_lista( int nCr );
string ARN_lista( int nCr ) {
    switch( nCr ) {
        case 3: return "aguila,spid001,hellhound001,am002,zep_elemairs002,zep_elemfirem001,zep_elemearth003,zep_elemwater010,in017,in003,form_worker002,form_warrior001,as008,in001,pm001,leopardomoribund,pumamoribundo,hielo001,humo001,magma001,am004,as016,rat002,as115,";
        case 4: return "aranea001,zep_barghest001,as003,cieno001,cubo,zep_vines003,in006,as009,as001,as005,am003,am001,";
        case 5: return "pm002b,in008,zep_elemairs004,zep_elemfirel001,zep_elemearth004,zep_elemwater003,in005,zep_barghest002,as011,leonmoribundo,creature012,shmastif002,cieno002,hielo002,humo002,magma002,rata003,";
        case 6: return "espada1,zep_belker001,pm004,zep_vines004,in010,in023,willowisp001,pm005,as0017,as007,diresnake1,";
        case 7: return "invstalk001,in011,basilisk001,zep_bison001,zep_elemearth005,zep_elemwater008,vr_scblg_cr07,form_taskmast001,in013,huargo001,am003a,ps005,am001a,as021,cieno003,hielo003,humo003,magma003,as018,tigremoribundo,pm002,umberhulk001,";
        case 8: return "vr_spe_cr08,spidphase001,ps008,grayrend001,zep_elemfirel002,vr_scblg_cr08,pm006a,vr_antsld_cr08,as0016,am005,as0013,shmastif001,ps006,ps002,diresnake004,";
        case 9: return "vr_spg_cr09,vr_avg_cr09,zep_elemfirel003,zep_elemearth006,zep_elemwater011,in018,in021,vr_scblg_cr09,gorgon002,in007,vr_antgua_cr09,as015,cieno004,hielo004,humo004,magma004,as013,vr_trac_cr09,";
        case 10: return "vr_spf_cr10,as004,basilisk002,hookhorror1,am003a001,diresnake002,ps007,as0015,";
        case 11: return "vr_spe_cr11,zep_elemfirel004,zep_elemearth007,zep_elemwater006,in019,vr_scge_cr11,form_myrmarch001,vr_antqu_cr11,vr_antgua_cr11,huargo002,as017,leonfornido,as0018,cieno005,hielo005,humo005,magma005,diresnake003,as020,";
        case 12: return "aguila2,spidphase003,in012,pm006,ps013,as022,ps015,vr_trac_cr12,";
        case 13: return "beholder002,vr_btlbomb_cr13,vr_scblh_cr13,bisonlegend,";
    }
    return "";
}

string ARN_elegir( int nCr );
string ARN_elegir( int nCr ) {
    string s = ARN_lista( nCr );
    int n = 0;
    int p = FindSubString( s, "," );
    while( p >= 0 ) {
        n++;
        p = FindSubString( s, ",", p + 1 );
    }
    if( n == 0 )
        return "";
    int i = Random( n );
    int nIni = 0;
    while( i > 0 ) {
        nIni = FindSubString( s, ",", nIni ) + 1;
        i--;
    }
    return GetSubString( s, nIni, FindSubString( s, ",", nIni ) - nIni );
}

// Segundos que le faltan al PJ para poder aceptar otro reto.
int ARN_falta( object pc );
int ARN_falta( object pc ) {
    sqlquery q = SqlPrepareQueryCampaign( "rdo_arena", "CREATE TABLE IF NOT EXISTS reto (clave TEXT PRIMARY KEY, ts INTEGER);" );
    SqlStep( q );
    q = SqlPrepareQueryCampaign( "rdo_arena", "SELECT ts FROM reto WHERE clave = @k;" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    if( !SqlStep( q ) )
        return 0;
    int n = SqlGetInt( q, 0 ) + ARN_ESPERA - QST_ahora();
    return n > 0 ? n : 0;
}

void ARN_anotar( object pc );
void ARN_anotar( object pc ) {
    sqlquery q = SqlPrepareQueryCampaign( "rdo_arena", "REPLACE INTO reto (clave, ts) VALUES (@k, @t);" );
    SqlBindString( q, "@k", QST_clave( pc ) );
    SqlBindInt( q, "@t", QST_ahora() );
    SqlStep( q );
}

// Lo que se apuesta: el oro que paga una mision de jefe (con su XP media) a ese nivel.
int ARN_apuesta( object pc );
int ARN_apuesta( object pc ) {
    int nXp = ( QST_XP_MIN + QST_XP_MAX ) / 2;
    return FloatToInt( IntToFloat( nXp * QST_nivelPj( pc ) ) * RTG_TOKEN_VALUE_PER_CR / SPC_PREMIO_XP_NOMINAL );
}

// Texto de por que el PJ no puede retar ahora ("" si puede).
string ARN_impedimento( object pc, object gloin );
string ARN_impedimento( object pc, object gloin ) {
    int nNivel = QST_nivelPj( pc );
    if( nNivel < ARN_NIVEL_MIN )
        return "Todavía estás verde, muchacho. Vuelve cuando seas de nivel 3.";
    if( nNivel > ARN_NIVEL_MAX )
        return "No tengo nada en las jaulas que esté a tu altura.";
    if( GetLocalInt( GetArea( gloin ), "ARNactivo" ) )
        return "La arena está ocupada. Espera tu turno.";
    int n = GetLocalInt( GetArea( gloin ), "ARNlibre" ) - QST_ahora();
    if( n > 0 )
        return "Todavía estamos limpiando la arena. Vuelve en " + IntToString( ( n + 59 ) / 60 ) + " min.";
    n = ARN_falta( pc );
    if( n > 0 )
        return "Ya tuviste lo tuyo. Vuelve en " + IntToString( n / 3600 ) + " h " + IntToString( ( n % 3600 ) / 60 ) + " min.";
    if( GetGold( pc ) < ARN_apuesta( pc ) )
        return "Sin oro no hay apuesta. Necesitas " + IntToString( ARN_apuesta( pc ) ) + " monedas.";
    return "";
}

// La propuesta de Gloin cambia segun la fama. Usa el mismo reconocimiento que las misiones (nivel de fama y, si hay
// disfraz, la tirada contra el): sin reconocerte, o con poca fama, te habla como a un desconocido.
string ARN_propuesta( object pc, object gloin, int nOro );
string ARN_propuesta( object pc, object gloin, int nOro ) {
    int nForma = QST_formaDeLlamar( pc, gloin );
    int nFama = QST_nivelFama( QST_getFama( pc ) );
    string sQuien = QST_tratamiento( pc, nForma );
    string sOro = IntToString( nOro );
    if( nForma == 2 )
        return "¡" + sQuien + "! Qué honor para mi humilde arena. La posada entera va a querer verlo. Tengo en las jaulas algo digno de " +
            "vuestro nombre, y permitidme la sorpresa. ¿Hace una apuesta de " + sOro + " de oro? Si vencéis, os pago el doble; si caéis, " +
            "me los quedo y yo mismo os pongo en pie.";
    if( nForma == 1 )
        return "¡" + sQuien + "! He oído hablar de ti, y los muchachos también. Tengo una bestia a tu altura, pero cuál es no te lo digo. " +
            sOro + " de oro contra mí: ganas y te llevas el doble, caes y son míos, y te levanto.";
    if( nFama >= 2 && nFama < QST_FAMA_NOMBRE )
        return "Tú ya has repartido algún golpe, se te nota. ¿Quieres que la gente se aprenda tu nombre? Apuesta " + sOro +
            " de oro contra lo que guardo en las jaulas. Ganas y cobras el doble; caes y me los quedo, pero te levanto.";
    return "¿Tú? No me suena tu cara. Bueno, mi arena no pregunta nombres, solo oro. Pon " + sOro + " y suelto algo de tu talla. " +
        "Si sigues en pie te doy el doble; si no, me los quedo y te despierto de un cubetazo.";
}

void ARN_ventana( object pc, object gloin );
void ARN_ventana( object pc, object gloin ) {
    string sNo = ARN_impedimento( pc, gloin );
    if( sNo != "" ) {
        AssignCommand( gloin, SpeakString( sNo ) );
        return;
    }
    if( NuiFindWindow( pc, ARN_VENTANA ) != 0 )
        return;
    SetLocalObject( pc, "ARNgloin", gloin );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiText( JsonString( ARN_propuesta( pc, gloin, ARN_apuesta( pc ) ) ), FALSE ), 160.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiId( NuiButton( JsonString( "¡Suéltalo!" ) ), "arn_si" ), 34.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiId( NuiButton( JsonString( "Ahora no" ) ), "arn_no" ), 34.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Gloin" ), NuiRect( -1.0, -1.0, 420.0, 300.0 ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    NuiCreate( pc, jVentana, ARN_VENTANA );
}

// Traba (bCerrar) o abre las puertas del recinto.
void ARN_puertas( object oArea, int bCerrar );
void ARN_puertas( object oArea, int bCerrar ) {
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR && GetTag( o ) == ARN_TAG_PUERTA ) {
            if( bCerrar ) {
                AssignCommand( o, ActionCloseDoor( o ) );
                SetLockKeyRequired( o, TRUE );
                SetLocked( o, TRUE );
                SetPlotFlag( o, TRUE ); // que no la derriben
            }
            else {
                SetLockKeyRequired( o, FALSE );
                SetLocked( o, FALSE );
                AssignCommand( o, ActionOpenDoor( o ) );
            }
        }
        o = GetNextObjectInArea( oArea );
    }
}

// Los guardias se arriman al recinto y vitorean (bSigue), o vuelven a su ronda.
void ARN_publico( object oArea, int bSigue );
void ARN_publico( object oArea, int bSigue ) {
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && GetTag( o ) == ARN_TAG_GUARDIA ) {
            AssignCommand( o, ClearAllActions() );
            if( bSigue ) {
                int nGrito = Random( 3 );
                AssignCommand( o, ActionMoveToLocation( Location( oArea, Vector( 45.0, 45.0, 0.0 ), 0.0 ), TRUE ) );
                AssignCommand( o, ActionPlayAnimation( nGrito == 0 ? ANIMATION_FIREFORGET_VICTORY1 :
                    ( nGrito == 1 ? ANIMATION_FIREFORGET_VICTORY2 : ANIMATION_FIREFORGET_VICTORY3 ) ) );
                DelayCommand( 1.5, AssignCommand( o, PlayVoiceChat( VOICE_CHAT_CHEER ) ) );
            }
            else
                ExecuteScript( "nw_walk_wp", o );
        }
        o = GetNextObjectInArea( oArea );
    }
}

// Atrapa a la criatura que quedo viva y la retira, a la vista de los que miran.
void ARN_red( object c );
void ARN_red( object c ) {
    if( !GetIsObjectValid( c ) || GetIsDead( c ) )
        return;
    SetPlotFlag( c, TRUE ); // que no la maten ni dé premio mientras se la llevan
    AssignCommand( c, ClearAllActions( TRUE ) );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectCutsceneParalyze(), c );
    AssignCommand( c, SpeakString( "*una gran red cae sobre la criatura y es atrapada rápidamente*" ) );
    DestroyObject( c, 3.0 );
}

// Una frase del publico. nInfame y sQuien ("" si no lo reconocen) salen de la reputacion del retador.
string ARN_frase( int bGano, int nInfame, string sQuien, int i );
string ARN_frase( int bGano, int nInfame, string sQuien, int i ) {
    if( bGano ) {
        if( nInfame ) {
            switch( i ) {
                case 0: return "Bah, ganó esa escoria. ¡Y yo que había apostado en contra!";
                case 1: return "Cobré mi apuesta, pero no pienso aplaudirle a alguien así.";
                case 2: return "Hasta los canallas tienen suerte. Ahí van mis monedas.";
            }
            return "¡Buuu! Que se lleve su oro y se largue.";
        }
        if( sQuien != "" ) {
            switch( i ) {
                case 0: return "¡" + sQuien + "! ¡" + sQuien + "! ¡Sabía que no me fallaría, gané la apuesta!";
                case 1: return "Aposté contra " + sQuien + "... en qué estaría pensando. Perdí la paga.";
                case 2: return "¡Esto se lo cuento a mis nietos: vi pelear a " + sQuien + "!";
            }
            return "¡Doblé mi dinero con " + sQuien + "! ¡La próxima ronda la pago yo!";
        }
        switch( i ) {
            case 0: return "¿Ganó? ¡Ganó! Me debes cinco monedas.";
            case 1: return "Adiós a mi paga. No daba un cobre por ese.";
            case 2: return "¡Ja! Yo fui el único que apostó por el nuevo.";
        }
        return "Anota esa cara, que va a dar que hablar.";
    }
    if( nInfame ) {
        switch( i ) {
            case 0: return "¡Se lo tenía merecido! Y encima gano la apuesta.";
            case 1: return "Nadie lo va a llorar. Paga, que aposté por la bestia.";
            case 2: return "Lástima de mis monedas; por él, ninguna.";
        }
        return "Que se quede ahí tirado un rato, que aprenda.";
    }
    if( sQuien != "" ) {
        switch( i ) {
            case 0: return "No puede ser... ¡había apostado todo por " + sQuien + "!";
            case 1: return "Hasta " + sQuien + " tiene un mal día. Yo cobro igual.";
            case 2: return "¡Ánimo, " + sQuien + "! La próxima será tuya.";
        }
        return "Aposté contra " + sQuien + " y gané. No se lo digan.";
    }
    switch( i ) {
        case 0: return "Te lo dije. Paga.";
        case 1: return "Ahí van mis monedas... qué pelea tan corta.";
        case 2: return "Otro que creyó que era fácil.";
    }
    return "¡Gané! La bestia nunca me falla.";
}

string ARN_fraseGloin( int bGano, int nInfame, string sQuien );
string ARN_fraseGloin( int bGano, int nInfame, string sQuien ) {
    int i = Random( 3 );
    if( bGano ) {
        if( nInfame )
            return i == 0 ? "Toma tu oro. No me gusta tu fama, pero una apuesta es una apuesta." :
                ( i == 1 ? "Ganaste. Cuenta las monedas fuera de mi posada." : "Hasta a los de tu calaña les pago. Toma." );
        if( sQuien != "" )
            return i == 0 ? "¡" + sQuien + "! Me has vaciado la bolsa, pero has llenado la posada. Toma." :
                ( i == 1 ? "Perder contra " + sQuien + " casi es un honor. Casi." : "¡Ronda para todos, que " + sQuien + " ha ganado!" );
        return i == 0 ? "¡Por las barbas de mi abuelo! Toma, te lo has ganado." :
            ( i == 1 ? "¿De dónde has salido tú? Toma tu oro." : "Me equivoqué contigo. Y me sale caro." );
    }
    if( nInfame )
        return i == 0 ? "La casa gana, y a nadie le va a pesar." :
            ( i == 1 ? "El oro se queda conmigo. No esperes consuelo." : "Levántate y vete antes de que alguien cobre tu recompensa." );
    if( sQuien != "" )
        return i == 0 ? "Lo siento, " + sQuien + ". El oro se queda conmigo." :
            ( i == 1 ? "Quién lo diría, " + sQuien + " en el suelo de mi arena." : "Otra vez será, " + sQuien + ". La casa gana." );
    return i == 0 ? "El oro se queda conmigo. Otra vez será." :
        ( i == 1 ? "Arriba, que de muerto no me sirves." : "Te lo advertí. La casa gana." );
}

// Gloin y los guardias comentan el resultado segun la reputacion del retador (infamia o fama reconocida).
void ARN_reaccion( object oArea, object pc, object gloin, int bGano );
void ARN_reaccion( object oArea, object pc, object gloin, int bGano ) {
    int nInfame = INF_nivel( INF_get( pc ) ) >= INF_NIVEL_BUSCADO;
    int nForma = QST_formaDeLlamar( pc, gloin );
    string sQuien = nForma > 0 ? QST_tratamiento( pc, nForma ) : "";
    AssignCommand( gloin, SpeakString( ARN_fraseGloin( bGano, nInfame, sQuien ) ) );
    int i = Random( 4 );
    float fEspera = 1.5;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && GetTag( o ) == ARN_TAG_GUARDIA ) {
            DelayCommand( fEspera, AssignCommand( o, SpeakString( ARN_frase( bGano, nInfame, sQuien, i ) ) ) );
            i = ( i + 1 ) % 4;
            fEspera += 1.5;
        }
        o = GetNextObjectInArea( oArea );
    }
}

// Cierra el reto y devuelve el area a como estaba.
void ARN_cerrar( object oArea );
void ARN_cerrar( object oArea ) {
    if( !GetLocalInt( oArea, "ARNactivo" ) )
        return;
    object pc = GetLocalObject( oArea, "ARNpj" );
    if( GetIsObjectValid( pc ) )
        DeleteLocalInt( pc, "ARNreto" );
    SetLocalInt( oArea, RS_crArea_PN, GetLocalInt( oArea, "ARNcrOrig" ) );
    SetLocalInt( oArea, RS_factorTransitoArea_PN, GetLocalInt( oArea, "ARNftaOrig" ) );
    DeleteLocalInt( oArea, "ARNactivo" );
    ARN_puertas( oArea, FALSE );
    ARN_publico( oArea, FALSE );
}

// Anula el reto: retira la criatura y devuelve la apuesta.
void ARN_anular( object oArea );
void ARN_anular( object oArea ) {
    object pc = GetLocalObject( oArea, "ARNpj" );
    object c = GetLocalObject( oArea, "ARNboss" );
    ARN_red( c );
    if( GetIsObjectValid( pc ) ) {
        GiveGoldToCreature( pc, GetLocalInt( oArea, "ARNoro" ) );
        SendMessageToPC( pc, "Gloin anula el reto y te devuelve la apuesta." );
    }
    ARN_cerrar( oArea );
}

// Sigue la pelea: paga si la criatura cae; la retira si el retador se fue o cayo.
void ARN_vigilar( object oArea, int nSerie );
void ARN_vigilar( object oArea, int nSerie ) {
    if( !GetLocalInt( oArea, "ARNactivo" ) || GetLocalInt( oArea, "ARNserie" ) != nSerie )
        return;
    object pc = GetLocalObject( oArea, "ARNpj" );
    object c = GetLocalObject( oArea, "ARNboss" );
    object gloin = GetLocalObject( oArea, "ARNgloin" );
    int bPjEnPie = GetIsObjectValid( pc ) && !GetIsDead( pc ) && GetArea( pc ) == oArea;
    if( GetIsObjectValid( c ) && GetIsDead( c ) ) {
        if( bPjEnPie ) {
            int nApuesta = GetLocalInt( oArea, "ARNoro" );
            GiveGoldToCreature( pc, 2 * nApuesta );
            CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nApuesta );
            ARN_reaccion( oArea, pc, gloin, TRUE ); // antes de sumar la fama: hablan de quien era al entrar
            QST_sumarFama( pc, QST_XP_MIN + Random( QST_XP_MAX - QST_XP_MIN + 1 ) );
        }
        SetLocalInt( oArea, "ARNlibre", QST_ahora() + ARN_PAUSA );
        ARN_cerrar( oArea );
        return;
    }
    if( !bPjEnPie ) {
        ARN_red( c );
        if( GetIsObjectValid( pc ) )
            ARN_reaccion( oArea, pc, gloin, FALSE );
        SetLocalInt( oArea, "ARNlibre", QST_ahora() + ARN_PAUSA );
        ARN_cerrar( oArea );
        return;
    }
    int nPulso = GetLocalInt( oArea, "ARNpulso" ) + 1;
    SetLocalInt( oArea, "ARNpulso", nPulso );
    if( !GetIsObjectValid( c ) || nPulso >= ARN_PULSOS_MAX ) { // la criatura no esta o la pelea no termina
        ARN_anular( oArea );
        return;
    }
    if( nPulso % 3 == 0 )
        ARN_publico( oArea, TRUE );
    DelayCommand( 2.0, ARN_vigilar( oArea, nSerie ) );
}

// Muerte del retador (la llama mod_ondeath): TRUE si era un reto; revive sin penalidad y pierde la apuesta.
int ARN_onMuertePJ( object pc );
int ARN_onMuertePJ( object pc ) {
    if( !GetLocalInt( pc, "ARNreto" ) )
        return FALSE;
    DeleteLocalInt( pc, "ARNreto" ); // la variable se guarda en el .bic: se borra siempre
    object oArea = GetArea( pc );
    if( !GetLocalInt( oArea, "ARNactivo" ) || GetLocalObject( oArea, "ARNpj" ) != pc )
        return FALSE;
    object c = GetLocalObject( oArea, "ARNboss" );
    ARN_red( c );
    SetLocalInt( oArea, "ARNlibre", QST_ahora() + ARN_PAUSA );
    ARN_cerrar( oArea );
    Raise( pc );
    object gloin = GetLocalObject( oArea, "ARNgloin" );
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, JumpToLocation( GetLocation( gloin ) ) );
    ARN_reaccion( oArea, pc, gloin, FALSE );
    return TRUE;
}

void ARN_soltar( object pc, object gloin );
void ARN_soltar( object pc, object gloin ) {
    string sNo = ARN_impedimento( pc, gloin );
    if( sNo != "" ) {
        AssignCommand( gloin, SpeakString( sNo ) );
        return;
    }
    object oArea = GetArea( gloin );
    int nNivel = QST_nivelPj( pc );
    // dentro del recinto, cada uno junto a una puerta
    location l = Location( oArea, Vector( 59.0, 45.0, 0.0 ), 180.0 );
    object c = RS_crearCriatura( ARN_elegir( nNivel ), l );
    if( !GetIsObjectValid( c ) ) {
        WriteTimestampedLogEntry( "ARENA: no se pudo crear la criatura de CR " + IntToString( nNivel ) );
        return;
    }
    ARN_anotar( pc );
    int nApuesta = ARN_apuesta( pc );
    TakeGoldFromCreature( nApuesta, pc, TRUE );
    // el area toma el CR del retador mientras dura
    SetLocalInt( oArea, "ARNcrOrig", GetLocalInt( oArea, RS_crArea_PN ) );
    SetLocalInt( oArea, "ARNftaOrig", GetLocalInt( oArea, RS_factorTransitoArea_PN ) );
    SetLocalInt( oArea, RS_crArea_PN, nNivel );
    SetLocalInt( oArea, RS_factorTransitoArea_PN, 0 );
    SetLocalInt( oArea, "ARNactivo", TRUE );
    SetLocalInt( oArea, "ARNserie", GetLocalInt( oArea, "ARNserie" ) + 1 );
    SetLocalInt( oArea, "ARNoro", nApuesta );
    SetLocalObject( oArea, "ARNpj", pc );
    SetLocalObject( oArea, "ARNgloin", gloin );
    SetLocalInt( pc, "ARNreto", TRUE );
    SetLocalInt( c, "Boss", 1 ); // antes de marcarla: vida completa
    struct RS_DatosSGE datos;
    datos.dificultadEncuentro = nNivel;
    datos.factorPremio = QST_FACTOR_PREMIO;
    datos.faccionId = STANDARD_FACTION_HOSTILE;
    datos.numeroEncuentroSucesivo = -1; // encuentro forzado
    RS_marcarCriatura( datos, c, 1.0 );
    SetLocalInt( c, RS_esUltimoRefuerzo_VN, TRUE ); // botin de jefe
    SetLocalInt( c, RS_isCleanExempt_VN, TRUE );
    SetLocalObject( oArea, "ARNboss", c );
    // que los presentes de la posada no se metan en la pelea ni sean atacados
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && o != c && !GetIsPC( o ) && !GetIsPC( GetMaster( o ) ) ) {
            SetIsTemporaryFriend( o, c );
            SetIsTemporaryFriend( c, o );
        }
        o = GetNextObjectInArea( oArea );
    }
    SetLocalInt( oArea, "ARNpulso", 0 );
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, JumpToLocation( Location( oArea, Vector( 31.0, 45.0, 0.0 ), 0.0 ) ) );
    ARN_puertas( oArea, TRUE );
    ARN_publico( oArea, TRUE );
    AssignCommand( gloin, SpeakString( "¡Abran la jaula!" ) );
    DelayCommand( 2.0, AssignCommand( c, ActionAttack( pc ) ) );
    DelayCommand( 2.0, ARN_vigilar( oArea, GetLocalInt( oArea, "ARNserie" ) ) );
}

void ARN_onNui();
void ARN_onNui() {
    object pc = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    if( NuiGetWindowId( pc, nTok ) != ARN_VENTANA || NuiGetEventType() != "click" )
        return;
    string sElem = NuiGetEventElement();
    object gloin = GetLocalObject( pc, "ARNgloin" );
    NuiDestroy( pc, nTok );
    if( sElem == "arn_si" && GetArea( pc ) == GetArea( gloin ) )
        ARN_soltar( pc, gloin );
}
