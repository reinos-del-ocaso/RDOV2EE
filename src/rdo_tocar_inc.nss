// rdo_tocar_inc - (12/2026) Actuación en una taberna: solo, en dueto o en duelo (rdo_tocar y rdo_tocar_nui).
#include "qst_inc"
#include "mercenario_inc"
#include "nw_inc_nui"
#include "rdo_nom_inc"

const string TOC_DB        = "rdo_tocar";
const int    TOC_ESPERA    = 86400;
const int    TOC_FAMA_DESDE = 500;   // cada moneda por encima de esto es un punto de fama
const int    TOC_FAMA_MAX   = 10000; // puntos con los que se llega a fama de nivel 5: tocando no se pasa de ahí
const int    TOC_DURA       = 120;   // segundos que dura la actuación
const int    TOC_PUBLICO    = 6;     // mercenarios que llegan como mucho
const int    TOC_CADA       = 15;    // segundos entre uno y otro
const string TOC_FX         = "TOCfx";
const int    TOC_SOLO       = 0;
const int    TOC_DUETO      = 1;   // grupo (dueto, trío o banda): se suman las tiradas y se reparte según la habilidad de cada uno
const int    TOC_DUELO      = 2;   // apuesta entre dos: gana quien se lleve más rondas
const int    TOC_MAX        = 8;   // músicos como mucho en un grupo
const int    TOC_RONDA      = 10;  // segundos entre una ronda del duelo y la siguiente (12 rondas)

// el PNJ más cercano: quien cuenta lo que vio (la fama respeta el disfraz)
object TOC_testigo( object pc ) {
    int i = 1;
    object c = GetNearestObject( OBJECT_TYPE_CREATURE, pc, i );
    while( GetIsObjectValid( c ) ) {
        if( !GetIsPC( c ) && !GetIsDead( c ) && !GetIsObjectValid( GetMaster( c ) ) )
            return c;
        c = GetNearestObject( OBJECT_TYPE_CREATURE, pc, ++i );
    }
    return OBJECT_INVALID;
}

// lo que suena según el instrumento
string TOC_sonido( string sResRef ) {
    if( sResRef == "ips_tambourine" )
        return "as_cv_drums1";
    if( sResRef == "ips_pipes" )
        return "as_cv_flute1";
    return "as_cv_lute1";
}

// el público: mercenarios de taberna del nivel del bardo (los que hay: 4, 6, 8, 11 o 14)
void TOC_llega( object pc, object area, string sPub, int n ) {
    object camino = GetNearestObjectByTag( MercSpawn_ENTRADA_WAYPOINT_TAG, pc );
    location l = GetIsObjectValid( camino ) ? GetLocation( camino ) : GetLocation( pc );
    int nNivel = GetHitDice( pc );
    int nGrupo = nNivel >= 13 ? 4 : ( nNivel >= 10 ? 3 : ( nNivel >= 8 ? 2 : ( nNivel >= 6 ? 1 : 0 ) ) );
    if( GetIsObjectValid( GetLocalObject( area, sPub + IntToString( n ) ) ) )
        return; // al pasar a dueto o duelo el acto recomienza: el que ya vino se queda
    object m = Mercenario_generar( l, nGrupo, OBJECT_INVALID );
    if( GetIsObjectValid( m ) )
        SetLocalObject( area, sPub + IntToString( n ), m );
}

void TOC_destruir( object m ) {
    if( GetIsObjectValid( m ) && !GetIsObjectValid( GetMaster( m ) ) ) {
        AssignCommand( m, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( m );
    }
}

// se van por la puerta; al que hayan contratado se lo deja
void TOC_seVan( object area, string sPub, float fEspera ) {
    int i;
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        string sK = sPub + IntToString( i );
        object m = GetLocalObject( area, sK );
        DeleteLocalObject( area, sK );
        if( !GetIsObjectValid( m ) )
            continue;
        if( GetIsObjectValid( GetMaster( m ) ) ) {
            DeleteLocalInt( m, Mercenario_estaCaminando_VN );
            continue;
        }
        object camino = GetNearestObjectByTag( MercSpawn_ENTRADA_WAYPOINT_TAG, m );
        DelayCommand( fEspera, AssignCommand( m, ClearAllActions( TRUE ) ) );
        if( GetIsObjectValid( camino ) )
            DelayCommand( fEspera + 0.1, AssignCommand( m, ActionMoveToObject( camino, FALSE, 1.0 ) ) );
        DelayCommand( fEspera + 10.0, TOC_destruir( m ) );
    }
}

void TOC_limpiarFx( object pc ) {
    effect e = GetFirstEffect( pc );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == TOC_FX )
            RemoveEffect( pc, e );
        e = GetNextEffect( pc );
    }
}

void TOC_cerrarVentanas( object pc ) {
    if( !GetIsObjectValid( pc ) )
        return;
    int t = NuiFindWindow( pc, "toc_ofrece" );
    if( t )
        NuiDestroy( pc, t );
    t = NuiFindWindow( pc, "toc_acepta" );
    if( t )
        NuiDestroy( pc, t );
}

// el bardo deja de actuar (termine como termine)
void TOC_suelta( object pc ) {
    if( !GetIsObjectValid( pc ) )
        return;
    TOC_limpiarFx( pc );
    TOC_cerrarVentanas( pc );
    DeleteLocalInt( pc, "TOChasta" );
    DeleteLocalString( pc, "TOCacto" );
    DeleteLocalObject( pc, "TOCpedido" );
}

void TOC_abucheanPublico( object area, string sPub ) {
    int i;
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        object m = GetLocalObject( area, sPub + IntToString( i ) );
        if( GetIsObjectValid( m ) && !GetIsObjectValid( GetMaster( m ) ) ) {
            AssignCommand( m, SpeakString( QST_alAzar( "¡Buuu!|¿Y eso es todo?|¡Menuda estafa!|¡Vaya bardo!" ) ) );
            AssignCommand( m, PlaySound( "as_pl_comlaugho" + IntToString( 1 + Random( 3 ) ) ) );
        }
    }
}

// dejó la actuación: se movió, pelea, lanza conjuros, descansa, murió o se fue
int TOC_dejo( object pc, object area, vector vIni ) {
    int nHace = GetCurrentAction( pc );
    return !GetIsObjectValid( pc ) || GetArea( pc ) != area || GetIsDead( pc ) || GetIsInCombat( pc )
        || VectorMagnitude( GetPosition( pc ) - vIni ) > 1.0
        || nHace == ACTION_CASTSPELL || nHace == ACTION_ITEMCASTSPELL || nHace == ACTION_REST;
}

void TOC_abandona( object pc ) {
    if( !GetIsObjectValid( pc ) )
        return;
    FloatingTextStringOnCreature( "Dejas la actuación a medias: te abuchean.", pc, FALSE );
    TOC_suelta( pc );
}

// la espera corre solo para quien cumplió el acto
void TOC_cumplio( object pc, object area ) {
    SetCampaignInt( TOC_DB, "t_" + GetResRef( area ), QST_ahora() + TOC_ESPERA, pc );
}

int TOC_tirada( object pc ) {
    int nDado = d20();
    int nRango = GetSkillRank( SKILL_PERFORM, pc );
    if( GetLocalInt( pc, "PRBactivo" ) )
        SendMessageToPC( pc, "[prueba] Interpretar: " + IntToString( nDado ) + " + " + IntToString( nRango ) );
    return nDado + nRango;
}

// 1d100 de propinas por cada punto sobre 10
int TOC_propinas( int nTotal ) {
    int i, nOro = 0;
    for( i = 10; i < nTotal; i++ )
        nOro += d100();
    return nOro;
}

// propinas: oro, balanza y fama (lo que pase de TOC_FAMA_DESDE)
void TOC_pagar( object pc, object npc, int nOro ) {
    if( nOro <= 0 || !GetIsObjectValid( pc ) )
        return;
    GiveGoldToCreature( pc, nOro );
    CIB_registrarAdquiridoFueraDeTrueque( GetName( pc, TRUE ), nOro );
    int nFama = nOro - TOC_FAMA_DESDE;
    if( nFama > TOC_FAMA_MAX - QST_getFama( pc ) )
        nFama = TOC_FAMA_MAX - QST_getFama( pc );
    if( nFama > 0 ) {
        SendMessageToPC( pc, "Se hablará de tu actuación." );
        if( GetIsObjectValid( npc ) )
            QST_famaEntrega( pc, npc, nFama );
        else
            QST_sumarFama( pc, nFama );
    }
}

// la reacción de la taberna; nTotal es la mejor tirada (o la suma, en dueto)
void TOC_reaccion( object pc, object npc, int nTotal, int nOro ) {
    if( nTotal < 10 ) {
        string s = QST_alAzar( "¡Fuera de aquí!|¡Mis oídos! ¡Que alguien lo calle!|¡Buuu! ¡Vuelve cuando aprendas!" );
        if( GetIsObjectValid( npc ) )
            AssignCommand( npc, SpeakString( s ) );
        AssignCommand( pc, PlaySound( "as_pl_comlaugho" + IntToString( 1 + Random( 3 ) ) ) );
        FloatingTextStringOnCreature( "Te abuchean.", pc, FALSE );
        AssignCommand( pc, ActionPlayAnimation( ANIMATION_FIREFORGET_HEAD_TURN_LEFT ) );
        return;
    }
    if( !nOro ) {
        FloatingTextStringOnCreature( "Nadie te presta demasiada atención.", pc, FALSE );
        return;
    }
    string s = nTotal < 20 ? "Algunos parroquianos tiran unas monedas"
        : ( nTotal < 30 ? "La taberna aplaude y las propinas llueven" : "La taberna entera se pone de pie y llueven las propinas" );
    AssignCommand( pc, PlaySound( "as_pl_tavclap1" ) );
    if( GetIsObjectValid( npc ) )
        AssignCommand( npc, ActionPlayAnimation( ANIMATION_FIREFORGET_VICTORY1 ) );
    FloatingTextStringOnCreature( s + " (" + IntToString( nOro ) + " po).", pc, FALSE );
}

// el nombre con el que oObs conoce a pc (disfraces y desconocidos)
string TOC_nombre( object pc, object oObs ) {
    string s = RDO_nomActivo() ? RDO_nomNombreVisible( pc, oObs ) : GetName( pc );
    return s == "" ? RDO_NOM_DESCONOCIDO : s;
}

// los PNJ opinan del duelo: el público que llegó y hasta tres que ya estaban cerca, escalonados
void TOC_dice( object m, string sFrases ) {
    if( GetIsObjectValid( m ) && !GetIsDead( m ) && !IsInConversation( m ) )
        AssignCommand( m, SpeakString( QST_alAzar( sFrases ) ) );
}

void TOC_opinan( object pc, object area, string sPub, string sFrases, int nMax = TOC_PUBLICO ) {
    int i, n = 0, nDesde = Random( TOC_PUBLICO );
    for( i = 0; i < TOC_PUBLICO && n < nMax; i++ ) {
        object m = GetLocalObject( area, sPub + IntToString( ( i + nDesde ) % TOC_PUBLICO ) );
        if( GetIsObjectValid( m ) && !GetIsObjectValid( GetMaster( m ) ) ) {
            DelayCommand( 0.5 + 1.2 * IntToFloat( n ), TOC_dice( m, sFrases ) );
            n++;
        }
    }
    int nCerca = 0, nTope = nMax < 3 ? 1 : 3;
    for( i = 1; nCerca < nTope; i++ ) {
        object c = GetNearestObject( OBJECT_TYPE_CREATURE, pc, i );
        if( !GetIsObjectValid( c ) || GetDistanceBetween( pc, c ) > 15.0 )
            break;
        if( GetIsPC( c ) || GetIsDead( c ) || GetIsObjectValid( GetMaster( c ) ) || GetIsEnemy( pc, c ) )
            continue;
        DelayCommand( 1.0 + 1.5 * IntToFloat( nCerca ), TOC_dice( c, sFrases ) );
        nCerca++;
    }
}

// los músicos del acto sPub (estado en el área)
object TOC_musico( object area, string sPub, int i ) {
    return GetLocalObject( area, sPub + "m" + IntToString( i ) );
}

void TOC_anotar( object area, string sPub, int i, object pc ) {
    SetLocalObject( area, sPub + "m" + IntToString( i ), pc );
    SetLocalLocation( area, sPub + "v" + IntToString( i ), GetLocation( pc ) );
}

string TOC_formacion( int n ) {
    return n <= 2 ? "dueto" : ( n == 3 ? "trío" : "banda" );
}

// una ronda del duelo: tirada oculta de los dos, un punto a la mejor y el público reacciona
void TOC_ronda( object area, string sPub, int nGen, int nRonda ) {
    if( GetLocalInt( area, sPub + "gen" ) != nGen || GetLocalInt( area, sPub + "modo" ) != TOC_DUELO )
        return;
    object a = TOC_musico( area, sPub, 0 ), b = TOC_musico( area, sPub, 1 );
    if( !GetIsObjectValid( a ) || !GetIsObjectValid( b ) )
        return;
    int t1 = TOC_tirada( a ), t2 = TOC_tirada( b );
    int p1 = GetLocalInt( area, sPub + "p0" ) + ( t1 > t2 ), p2 = GetLocalInt( area, sPub + "p1" ) + ( t2 > t1 );
    SetLocalInt( area, sPub + "p0", p1 );
    SetLocalInt( area, sPub + "p1", p2 );
    string sR = "Ronda " + IntToString( nRonda ) + ": ";
    FloatingTextStringOnCreature( sR + ( t1 == t2 ? "parejos" : ( t1 > t2 ? "es tuya" : "es de tu rival" ) ) + ". Vas " + IntToString( p1 ) + " a " + IntToString( p2 ) + ".", a, FALSE );
    FloatingTextStringOnCreature( sR + ( t1 == t2 ? "parejos" : ( t2 > t1 ? "es tuya" : "es de tu rival" ) ) + ". Vas " + IntToString( p2 ) + " a " + IntToString( p1 ) + ".", b, FALSE );
    TOC_opinan( a, area, sPub, t1 == t2
        ? "¡Parejos!|Ni para uno ni para otro.|¡No sabría decir cuál!|¡Otra, otra!"
        : ( t1 > t2 ? "¡Punto para quien estaba primero!|¡Así se defiende el sitio!|¡Contesta a eso, si puedes!|¡No hay quien mueva a la casa!"
                    : "¡Punto para quien retó!|¡Ojo, que el reto va en serio!|¡Eso no lo vi venir!|¡Qué descaro, y qué bien suena!" ), 2 );
}

// fin del duelo: gana quien sumó más rondas (si quedan iguales se desempata); lo recaudado sale de otra tirada oculta
void TOC_finalDuelo( object area, string sPub, int nApuesta, object npc ) {
    object a = TOC_musico( area, sPub, 0 ), b = TOC_musico( area, sPub, 1 );
    int p1 = GetLocalInt( area, sPub + "p0" ), p2 = GetLocalInt( area, sPub + "p1" );
    int nPa = p1, nPb = p2, i;
    for( i = 0; nPa == nPb && i < 50; i++ ) { // desempate
        int t1 = TOC_tirada( a ), t2 = TOC_tirada( b );
        nPa += t1 > t2;
        nPb += t2 > t1;
    }
    if( nPa == nPb )
        nPa += Random( 2 ) ? 1 : -1;
    object gana = nPa > nPb ? a : b;
    object pierde = nPa > nPb ? b : a;
    int n1 = TOC_tirada( a ), n2 = TOC_tirada( b ); // para las propinas: no tiene que ver con las rondas
    int nOro = TOC_propinas( n1 ) + TOC_propinas( n2 );
    string sMarcador = " (" + IntToString( nPa > nPb ? nPa : nPb ) + " a " + IntToString( nPa > nPb ? nPb : nPa ) + ")";
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( GetArea( o ) == area )
            SendMessageToPC( o, "El público declara ganador a " + ( o == gana ? GetName( gana ) : TOC_nombre( gana, o ) ) + sMarcador + "." );
        o = GetNextPC();
    }
    GiveGoldToCreature( gana, nApuesta * 2 ); // las apuestas no dan fama
    TOC_pagar( gana, npc, nOro );
    AssignCommand( gana, PlaySound( "as_pl_tavclap1" ) );
    FloatingTextStringOnCreature( "Ganas el duelo: te llevas las apuestas (" + IntToString( nApuesta * 2 ) + " po) y todas las propinas (" + IntToString( nOro ) + " po).", gana, FALSE );
    FloatingTextStringOnCreature( "Pierdes el duelo.", pierde, FALSE );
    TOC_opinan( gana, area, sPub, "¡Tenemos ganador!|¡Qué manera de tocar! ¡La victoria es tuya!|¡Lo sabía! ¡Págame esa cerveza!|¡Bravo! Eso sí es un bardo.|Quien perdió, que pague la ronda." );
    AssignCommand( pierde, ActionPlayAnimation( ANIMATION_LOOPING_PAUSE_TIRED, 1.0, 4.0 ) );
    AssignCommand( gana, ActionPlayAnimation( ANIMATION_FIREFORGET_VICTORY2 ) );
}

// fin del acto: tiradas, reparto y espera
void TOC_final( object area, string sPub ) {
    int nModo = GetLocalInt( area, sPub + "modo" ), n = GetLocalInt( area, sPub + "n" );
    object pc = TOC_musico( area, sPub, 0 );
    object npc = TOC_testigo( pc );
    int i, nTotal = 0;
    for( i = 0; i < n; i++ )
        TOC_cumplio( TOC_musico( area, sPub, i ), area );
    if( nModo == TOC_DUELO ) {
        TOC_finalDuelo( area, sPub, GetLocalInt( area, sPub + "apuesta" ), npc );
        nTotal = 10; // el público festeja al ganador
    } else {
        int nRangos = 0;
        for( i = 0; i < n; i++ ) {
            object m = TOC_musico( area, sPub, i );
            nTotal += TOC_tirada( m );
            int r = GetSkillRank( SKILL_PERFORM, m );
            nRangos += r < 1 ? 1 : r;
        }
        int nOro = TOC_propinas( nTotal ), nResto = nOro;
        for( i = 0; i < n; i++ ) {
            object m = TOC_musico( area, sPub, i );
            int r = GetSkillRank( SKILL_PERFORM, m );
            int nParte = i == n - 1 ? nResto : nOro * ( r < 1 ? 1 : r ) / nRangos;
            nResto -= nParte;
            TOC_reaccion( m, npc, nTotal, nParte );
            TOC_pagar( m, npc, nParte );
        }
    }
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        object o = GetLocalObject( area, sPub + IntToString( i ) );
        if( !GetIsObjectValid( o ) || GetIsObjectValid( GetMaster( o ) ) || nTotal < 10 )
            continue;
        AssignCommand( o, PlayAnimation( ANIMATION_FIREFORGET_VICTORY1 ) );
    }
    if( nTotal < 10 )
        TOC_abucheanPublico( area, sPub );
}

// gestos, música, notas y luces
void TOC_tocando( object pc, int nSeg ) {
    int nGesto = Random( 4 );
    AssignCommand( pc, PlayAnimation( nGesto == 0 ? ANIMATION_LOOPING_TALK_LAUGHING
        : ( nGesto == 1 ? ANIMATION_LOOPING_TALK_FORCEFUL
        : ( nGesto == 2 ? ANIMATION_LOOPING_CONJURE1 : ANIMATION_LOOPING_TALK_PLEADING ) ), 1.0, 2.5 ) );
    int nLuz = Random( 3 );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( nLuz == 0 ? VFX_IMP_HEAD_SONIC
        : ( nLuz == 1 ? VFX_IMP_HEAD_HOLY : VFX_IMP_HEAD_NATURE ) ), pc );
    if( nSeg % 12 == 0 )
        AssignCommand( pc, PlaySound( TOC_sonido( GetLocalString( pc, "TOCinstr" ) ) ) );
}

// un pulso cada 3 segundos mientras dura la actuación. El estado (músicos, modo, puntos) va en el área bajo sPub:
// aguanta que cualquiera se vaya o se desconecte.
// nGen: si el acto recomenzó (se sumó alguien), la cadena vieja se apaga.
void TOC_pulso( object area, string sPub, int nGen, int nSeg ) {
    if( GetLocalInt( area, sPub + "gen" ) != nGen )
        return;
    int nModo = GetLocalInt( area, sPub + "modo" ), nApuesta = GetLocalInt( area, sPub + "apuesta" );
    int n = GetLocalInt( area, sPub + "n" ), i, nQuedan = 0;
    for( i = 0; i < n; i++ ) {
        object m = TOC_musico( area, sPub, i );
        location l = GetLocalLocation( area, sPub + "v" + IntToString( i ) );
        if( TOC_dejo( m, area, GetPositionFromLocation( l ) ) ) {
            TOC_abandona( m );
            continue;
        }
        SetLocalObject( area, sPub + "m" + IntToString( nQuedan ), m );
        SetLocalLocation( area, sPub + "v" + IntToString( nQuedan ), l );
        nQuedan++;
    }
    if( !nQuedan ) { // no queda nadie
        if( nModo == TOC_DUELO ) // se fueron los dos a la vez: cada uno recupera lo suyo
            for( i = 0; i < n; i++ )
                if( GetIsObjectValid( TOC_musico( area, sPub, i ) ) )
                    GiveGoldToCreature( TOC_musico( area, sPub, i ), nApuesta );
        SetLocalInt( area, sPub + "gen", nGen + 1 );
        TOC_abucheanPublico( area, sPub );
        TOC_seVan( area, sPub, 2.5 );
        return;
    }
    object pc = TOC_musico( area, sPub, 0 );
    if( nQuedan < n ) {
        SetLocalInt( area, sPub + "n", nQuedan );
        if( nQuedan == 1 ) {
            if( nModo == TOC_DUELO ) { // quien abandona pierde su apuesta
                GiveGoldToCreature( pc, nApuesta * 2 );
                FloatingTextStringOnCreature( "Tu rival abandona: te llevas las apuestas (" + IntToString( nApuesta * 2 ) + " po). Sigue tocando.", pc, FALSE );
            } else
                FloatingTextStringOnCreature( "Te quedas sin dúo: sigue tocando.", pc, FALSE );
            nModo = TOC_SOLO;
            SetLocalInt( area, sPub + "modo", nModo );
        } else
            for( i = 0; i < nQuedan; i++ )
                FloatingTextStringOnCreature( "Alguien deja el grupo: sigue el " + TOC_formacion( nQuedan ) + ".", TOC_musico( area, sPub, i ), FALSE );
        n = nQuedan;
    }
    if( nSeg >= TOC_DURA ) {
        for( i = 0; i < n; i++ )
            AssignCommand( TOC_musico( area, sPub, i ), PlayAnimation( ANIMATION_FIREFORGET_BOW ) );
        SetLocalInt( area, sPub + "gen", nGen + 1 );
        TOC_final( area, sPub );
        for( i = 0; i < n; i++ )
            TOC_suelta( TOC_musico( area, sPub, i ) );
        TOC_seVan( area, sPub, 4.0 );
        return;
    }
    for( i = 0; i < n; i++ )
        TOC_tocando( TOC_musico( area, sPub, i ), nSeg + 3 * i );
    // llega gente
    if( nSeg % TOC_CADA == 0 && nSeg / TOC_CADA < TOC_PUBLICO )
        TOC_llega( pc, area, sPub, nSeg / TOC_CADA );
    // y escucha; en el duelo opina en cada ronda (TOC_ronda)
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        object m = GetLocalObject( area, sPub + IntToString( i ) );
        if( !GetIsObjectValid( m ) || GetIsObjectValid( GetMaster( m ) ) || IsInConversation( m ) )
            continue;
        if( GetDistanceBetween( m, pc ) > 3.5 ) {
            AssignCommand( m, ClearAllActions() );
            AssignCommand( m, ActionMoveToObject( pc, FALSE, 2.0 + IntToFloat( i % 3 ) * 0.5 ) );
            continue;
        }
        AssignCommand( m, SetFacingPoint( GetPosition( pc ) ) );
        int r = Random( 12 );
        if( r < 2 )
            AssignCommand( m, PlayAnimation( r == 0 ? ANIMATION_FIREFORGET_HEAD_TURN_LEFT : ANIMATION_FIREFORGET_HEAD_TURN_RIGHT ) );
        else if( r == 2 )
            AssignCommand( m, PlayAnimation( ANIMATION_FIREFORGET_DRINK ) );
        else if( r == 3 && Random( 2 ) )
            AssignCommand( m, SpeakString( QST_alAzar( nModo == TOC_DUELO
                ? "¡Diez monedas por quien retó!|Yo apuesto por quien estaba primero.|¡No aflojes!|¡Contesta a esa!|Esto se pone bueno.|Nunca vi un duelo tan reñido."
                : "A ver qué tal toca...|¿Quién es?|Déjame escuchar.|Hazme sitio, que no veo.|Esa tonada me suena...|Veamos cómo termina." ) ) );
    }
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( area, sPub, nGen, nSeg + 3 ) ) );
}

// por qué no puede actuar aquí ("" si puede)
string TOC_impedimento( object pc ) {
    object area = GetArea( pc );
    if( !GetLocalInt( area, MercSpawn_isActive_VN ) )
        return "Aquí no hay público para actuar; prueba en una taberna.";
    if( GetIsInCombat( pc ) || GetIsDead( pc ) )
        return "No es momento de ponerse a tocar.";
    if( !GetHasSkill( SKILL_PERFORM, pc ) )
        return "No sabes tocar lo suficiente como para hacerlo en público.";
    if( GetLocalInt( pc, "TOChasta" ) > QST_ahora() )
        return "Ya estás actuando.";
    if( !GetLocalInt( pc, "PRBactivo" ) && GetCampaignInt( TOC_DB, "t_" + GetResRef( area ), pc ) > QST_ahora() )
        return "Hace poco que te vieron actuar aquí; tendrás que esperar.";
    return "";
}

// alguien que está actuando en el área, u OBJECT_INVALID
object TOC_actuando( object pc ) {
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( o != pc && GetArea( o ) == GetArea( pc ) && GetLocalInt( o, "TOChasta" ) > QST_ahora() )
            return o;
        o = GetNextPC();
    }
    return OBJECT_INVALID;
}

void TOC_ponerse( object pc ) {
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, PlaySound( TOC_sonido( GetLocalString( pc, "TOCinstr" ) ) ) );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_LOOPING_TALK_LAUGHING, 1.0, 6.0 ) );
    TOC_limpiarFx( pc );
    SetLocalInt( pc, "TOChasta", QST_ahora() + TOC_DURA + 5 );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectVisualEffect( VFX_DUR_BARD_SONG ) ), TOC_FX ), pc, IntToFloat( TOC_DURA ) );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectVisualEffect( VFX_DUR_LIGHT_YELLOW_10 ) ), TOC_FX ), pc, IntToFloat( TOC_DURA ) );
}

// empieza el acto de pc, o lo recomienza sumando a otro (grupo o duelo)
void TOC_empezar( object pc, object otro, int nModo, int nApuesta ) {
    object area = GetArea( pc );
    string sPub = GetLocalString( pc, "TOCacto" );
    int n = GetLocalInt( area, sPub + "n" );
    if( !GetIsObjectValid( otro ) || sPub == "" ) {
        sPub = "TOCpub" + ObjectToString( pc ) + "_";
        TOC_anotar( area, sPub, 0, pc );
        n = 1;
    }
    if( GetIsObjectValid( otro ) && n < TOC_MAX )
        TOC_anotar( area, sPub, n++, otro );
    int nGen = GetLocalInt( area, sPub + "gen" ) + 1;
    SetLocalInt( area, sPub + "gen", nGen );
    SetLocalInt( area, sPub + "n", n );
    SetLocalInt( area, sPub + "modo", nModo );
    SetLocalInt( area, sPub + "apuesta", nApuesta );
    DeleteLocalInt( area, sPub + "p0" );
    DeleteLocalInt( area, sPub + "p1" );
    int i;
    for( i = 0; i < n; i++ ) {
        object m = TOC_musico( area, sPub, i );
        TOC_ponerse( m );
        SetLocalString( m, "TOCacto", sPub );
        SetLocalLocation( area, sPub + "v" + IntToString( i ), GetLocation( m ) );
    }
    if( nModo == TOC_DUELO ) {
        TOC_opinan( pc, area, sPub, "¡Un duelo de bardos!|¡Hagan sitio, que esto promete!|¡Duelo! ¡Que suene la mejor cuerda!|¡Apuestas, señores, apuestas!|¡Tabernero, otra ronda, que esto va para largo!" );
        for( i = 1; i * TOC_RONDA <= TOC_DURA; i++ )
            AssignCommand( area, DelayCommand( IntToFloat( i * TOC_RONDA ), TOC_ronda( area, sPub, nGen, i ) ) );
    } else if( nModo == TOC_DUETO )
        TOC_opinan( pc, area, sPub, n == 2 ? "¡A dos voces! Esto no se ve todos los días.|¡Qué bien suenan juntos!|Arrímense, que tocan dos."
            : ( n == 3 ? "¡Ahora son tres!|¡Un trío! Esto mejora.|Hagan sitio a otro instrumento." : "¡Se armó una banda!|¡Esto ya es una fiesta!|¡Corran las mesas, que hay banda!" ) );
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( area, sPub, nGen, 0 ) ) );
}

json TOC_texto( string s ) {
    return NuiHeight( NuiWidth( NuiText( JsonString( s ), FALSE, NUI_SCROLLBARS_NONE ), 430.0 ), 70.0 ); // 30 menos que la ventana
}

void TOC_ventana( object pc, json jCol, string sTitulo, float fAlto, string sId ) {
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( sTitulo ), NuiRect( -1.0, -1.0, 460.0, fAlto ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) ), sId );
}

json TOC_boton( json jFila, string sTexto, string sId ) {
    return JsonArrayInsert( jFila, NuiWidth( NuiId( NuiButton( JsonString( sTexto ) ), sId ), 135.0 ) ); // deja margen con el recuadro
}

// al que quiere sumarse a un acto de n músicos: con uno solo, dueto o duelo; con más, trío o banda
void TOC_ventanaOfrece( object pc, object primero, int n ) {
    TOC_cerrarVentanas( pc );
    SetLocalObject( pc, "TOCofrece", primero );
    string sForma = TOC_formacion( n + 1 );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, TOC_texto( n == 1 ? TOC_nombre( primero, pc ) + " está actuando. ¿Le propones un dueto o un duelo de bardos?"
        : "Ya hay " + IntToString( n ) + " tocando. ¿Les propones formar " + ( sForma == "trío" ? "un trío?" : "una banda?" ) ) );
    json jBot = JsonArray();
    jBot = TOC_boton( jBot, n == 1 ? "Dueto" : ( sForma == "trío" ? "Trío" : "Banda" ), "toc_dueto" );
    if( n == 1 )
        jBot = TOC_boton( jBot, "Duelo", "toc_duelo" );
    jBot = TOC_boton( jBot, "Nada", "toc_nada" );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( pc, jCol, "Tocar juntos", 185.0, "toc_ofrece" );
}

// duelo elegido: cuánto se apuesta
void TOC_ventanaApuesta( object pc ) {
    TOC_cerrarVentanas( pc );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, TOC_texto( "¿Cuánto oro apuestas? La otra persona tiene que poner lo mismo." ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiWidth( NuiTextEdit( JsonString( "cantidad" ), NuiBind( "apuesta" ), 7, FALSE ), 430.0 ), 32.0 ) );
    json jBot = JsonArray();
    jBot = TOC_boton( jBot, "Retar", "toc_retar" );
    jBot = TOC_boton( jBot, "Nada", "toc_nada" );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( pc, jCol, "Duelo de bardos", 210.0, "toc_ofrece" );
    NuiSetBind( pc, NuiFindWindow( pc, "toc_ofrece" ), "apuesta", JsonString( "" ) );
}

// al que ya estaba tocando: acepta o no
void TOC_ventanaAcepta( object lider, object pc, int nModo, int nApuesta, int n ) {
    TOC_cerrarVentanas( lider );
    SetLocalObject( lider, "TOCpedido", pc );
    SetLocalInt( lider, "TOCpedModo", nModo );
    SetLocalInt( lider, "TOCpedApuesta", nApuesta );
    json jCol = JsonArray();
    string sForma = TOC_formacion( n + 1 );
    jCol = JsonArrayInsert( jCol, TOC_texto( nModo == TOC_DUETO
        ? TOC_nombre( pc, lider ) + " quiere sumarse y formar " + ( sForma == "banda" ? "una banda" : "un " + sForma ) + ": se suman las tiradas y las propinas se reparten según la habilidad de cada uno."
        : TOC_nombre( pc, lider ) + " te reta a un duelo de bardos: " + IntToString( nApuesta ) + " po cada uno. Quien gane más rondas se lleva las apuestas y todas las propinas." ) );
    json jBot = JsonArray();
    jBot = JsonArrayInsert( jBot, NuiWidth( NuiId( NuiButton( JsonString( "Acepto" ) ), "toc_acepto" ), 200.0 ) );
    jBot = JsonArrayInsert( jBot, NuiWidth( NuiId( NuiButton( JsonString( "No" ) ), "toc_rechazo" ), 200.0 ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( lider, jCol, nModo == TOC_DUELO ? "Duelo de bardos" : ( sForma == "dueto" ? "Un dueto" : ( sForma == "trío" ? "Un trío" : "Una banda" ) ), 190.0, "toc_acepta" );
}
