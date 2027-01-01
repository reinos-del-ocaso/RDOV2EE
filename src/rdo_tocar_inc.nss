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
const int    TOC_DUETO      = 1;   // se suman las tiradas y se reparte según la habilidad de cada uno
const int    TOC_DUELO      = 2;   // apuesta: el de mayor tirada se lleva las apuestas y todo lo recaudado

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
    DeleteLocalObject( pc, "TOClider" );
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

void TOC_opinan( object pc, object area, string sPub, string sFrases ) {
    int i, n = 0;
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        object m = GetLocalObject( area, sPub + IntToString( i ) );
        if( GetIsObjectValid( m ) && !GetIsObjectValid( GetMaster( m ) ) ) {
            DelayCommand( 0.5 + 1.2 * IntToFloat( n ), TOC_dice( m, sFrases ) );
            n++;
        }
    }
    int nCerca = 0;
    for( i = 1; nCerca < 3; i++ ) {
        object c = GetNearestObject( OBJECT_TYPE_CREATURE, pc, i );
        if( !GetIsObjectValid( c ) || GetDistanceBetween( pc, c ) > 15.0 )
            break;
        if( GetIsPC( c ) || GetIsDead( c ) || GetIsObjectValid( GetMaster( c ) ) || GetIsEnemy( pc, c ) )
            continue;
        DelayCommand( 1.0 + 1.5 * IntToFloat( nCerca ), TOC_dice( c, sFrases ) );
        nCerca++;
    }
}

// fin del acto: tiradas, reparto y espera
void TOC_final( object pc, object par, int nModo, int nApuesta, object area, string sPub ) {
    object npc = TOC_testigo( pc );
    int t1 = TOC_tirada( pc ), t2 = 0, nTotal = t1;
    TOC_cumplio( pc, area );
    if( nModo != TOC_SOLO ) {
        t2 = TOC_tirada( par );
        TOC_cumplio( par, area );
    }
    if( nModo == TOC_DUETO ) {
        nTotal = t1 + t2;
        int nOro = TOC_propinas( nTotal );
        int r1 = GetSkillRank( SKILL_PERFORM, pc ), r2 = GetSkillRank( SKILL_PERFORM, par );
        if( r1 < 1 ) r1 = 1;
        if( r2 < 1 ) r2 = 1;
        int n1 = nOro * r1 / ( r1 + r2 );
        TOC_reaccion( pc, npc, nTotal, n1 );
        TOC_reaccion( par, npc, nTotal, nOro - n1 );
        TOC_pagar( pc, npc, n1 );
        TOC_pagar( par, npc, nOro - n1 );
    } else if( nModo == TOC_DUELO ) {
        int o1 = TOC_propinas( t1 ), o2 = TOC_propinas( t2 );
        nTotal = t1 > t2 ? t1 : t2;
        if( t1 == t2 ) { // empate: cada uno con lo suyo y su apuesta
            TOC_reaccion( pc, npc, t1, o1 );
            TOC_reaccion( par, npc, t2, o2 );
            GiveGoldToCreature( pc, nApuesta );
            GiveGoldToCreature( par, nApuesta );
            TOC_pagar( pc, npc, o1 );
            TOC_pagar( par, npc, o2 );
            SendMessageToPC( pc, "Empate: cada uno recupera su apuesta." );
            SendMessageToPC( par, "Empate: cada uno recupera su apuesta." );
            TOC_opinan( pc, area, sPub, "¡Empate! ¡Que toquen otra!|¿Y ahora quién paga la ronda?|No sabría con cuál quedarme.|¡Así no vale, quiero un ganador!" );
        } else {
            object gana = t1 > t2 ? pc : par;
            object pierde = t1 > t2 ? par : pc;
            GiveGoldToCreature( gana, nApuesta * 2 ); // las apuestas no dan fama
            TOC_pagar( gana, npc, o1 + o2 );
            AssignCommand( gana, PlaySound( "as_pl_tavclap1" ) );
            FloatingTextStringOnCreature( "Ganas el duelo: te llevas las apuestas (" + IntToString( nApuesta * 2 ) + " po) y todas las propinas (" + IntToString( o1 + o2 ) + " po).", gana, FALSE );
            FloatingTextStringOnCreature( "Pierdes el duelo.", pierde, FALSE );
            TOC_opinan( gana, area, sPub, "¡Tenemos ganador!|¡Qué manera de tocar! ¡La victoria es tuya!|¡Lo sabía! ¡Págame esa cerveza!|¡Bravo! Eso sí es un bardo.|Quien perdió, que pague la ronda." );
            AssignCommand( pierde, ActionPlayAnimation( ANIMATION_LOOPING_PAUSE_TIRED, 1.0, 4.0 ) );
            AssignCommand( gana, ActionPlayAnimation( ANIMATION_FIREFORGET_VICTORY2 ) );
        }
    } else {
        int nOro = TOC_propinas( t1 );
        TOC_reaccion( pc, npc, t1, nOro );
        TOC_pagar( pc, npc, nOro );
    }
    int k;
    for( k = 0; k < TOC_PUBLICO; k++ ) {
        object o = GetLocalObject( area, sPub + IntToString( k ) );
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

// un pulso cada 3 segundos mientras dura la actuación. Todo el estado va en los parámetros: aguanta que uno se desconecte.
// nGen: si el acto recomenzó (pasó a dueto o duelo), la cadena vieja se apaga.
void TOC_pulso( object pc, object par, int nModo, int nApuesta, object area, string sPub, int nSeg, vector v1, vector v2, int nGen ) {
    if( GetLocalInt( area, sPub + "gen" ) != nGen )
        return;
    int bDejo1 = TOC_dejo( pc, area, v1 );
    int bDejo2 = nModo != TOC_SOLO && TOC_dejo( par, area, v2 );
    if( bDejo1 || bDejo2 ) {
        if( bDejo1 && ( nModo == TOC_SOLO || bDejo2 ) ) { // no queda nadie
            if( nModo == TOC_DUELO ) {
                if( GetIsObjectValid( pc ) ) GiveGoldToCreature( pc, nApuesta );
                if( GetIsObjectValid( par ) ) GiveGoldToCreature( par, nApuesta );
            }
            TOC_abandona( pc );
            if( nModo != TOC_SOLO )
                TOC_abandona( par );
            TOC_abucheanPublico( area, sPub );
            TOC_seVan( area, sPub, 2.5 );
            return;
        }
        // uno se fue: el otro sigue solo; en el duelo, el que abandona pierde su apuesta
        object queda = bDejo1 ? par : pc;
        TOC_abandona( bDejo1 ? pc : par );
        DeleteLocalObject( queda, "TOClider" );
        if( nModo == TOC_DUELO ) {
            GiveGoldToCreature( queda, nApuesta * 2 );
            FloatingTextStringOnCreature( "Tu rival abandona: te llevas las apuestas (" + IntToString( nApuesta * 2 ) + " po). Sigue tocando.", queda, FALSE );
        } else
            FloatingTextStringOnCreature( "Te quedas sin dúo: sigue tocando.", queda, FALSE );
        if( bDejo1 )
            v1 = v2;
        pc = queda;
        par = OBJECT_INVALID;
        nModo = TOC_SOLO;
    }
    if( nSeg >= TOC_DURA ) {
        AssignCommand( pc, PlayAnimation( ANIMATION_FIREFORGET_BOW ) );
        if( nModo != TOC_SOLO )
            AssignCommand( par, PlayAnimation( ANIMATION_FIREFORGET_BOW ) );
        TOC_final( pc, par, nModo, nApuesta, area, sPub );
        TOC_suelta( pc );
        TOC_suelta( par );
        TOC_seVan( area, sPub, 4.0 );
        return;
    }
    TOC_tocando( pc, nSeg );
    if( nModo != TOC_SOLO )
        TOC_tocando( par, nSeg + 6 );
    // llega gente
    if( nSeg % TOC_CADA == 0 && nSeg / TOC_CADA < TOC_PUBLICO )
        TOC_llega( pc, area, sPub, nSeg / TOC_CADA );
    // y escucha, sin opinar todavía
    int i;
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
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( pc, par, nModo, nApuesta, area, sPub, nSeg + 3, v1, v2, nGen ) ) );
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

// quien está actuando en el área (el que empezó), u OBJECT_INVALID
object TOC_actuando( object pc ) {
    object o = GetFirstPC();
    while( GetIsObjectValid( o ) ) {
        if( o != pc && GetArea( o ) == GetArea( pc ) && GetLocalInt( o, "TOChasta" ) > QST_ahora() )
            return GetIsObjectValid( GetLocalObject( o, "TOClider" ) ) ? GetLocalObject( o, "TOClider" ) : o;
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

// empieza (o recomienza, si pasa a dúo) el acto
void TOC_empezar( object pc, object par, int nModo, int nApuesta ) {
    object area = GetArea( pc );
    string sPub = "TOCpub" + ObjectToString( pc ) + "_";
    int nGen = GetLocalInt( area, sPub + "gen" ) + 1;
    SetLocalInt( area, sPub + "gen", nGen );
    TOC_ponerse( pc );
    vector v2;
    if( nModo != TOC_SOLO ) {
        TOC_ponerse( par );
        SetLocalObject( par, "TOClider", pc );
        v2 = GetPosition( par );
    }
    if( nModo == TOC_DUELO )
        TOC_opinan( pc, area, sPub, "¡Un duelo de bardos!|¡Hagan sitio, que esto promete!|¡Duelo! ¡Que suene la mejor cuerda!|¡Apuestas, señores, apuestas!|¡Tabernero, otra ronda, que esto va para largo!" );
    else if( nModo == TOC_DUETO )
        TOC_opinan( pc, area, sPub, "¡A dos voces! Esto no se ve todos los días.|¡Qué bien suenan juntos!|Arrímense, que tocan dos." );
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( pc, par, nModo, nApuesta, area, sPub, 0, GetPosition( pc ), v2, nGen ) ) );
}

json TOC_texto( string s ) {
    return NuiHeight( NuiText( JsonString( s ), FALSE, NUI_SCROLLBARS_NONE ), 60.0 );
}

void TOC_ventana( object pc, json jCol, string sTitulo, float fAlto, string sId ) {
    NuiCreate( pc, NuiWindow( NuiCol( jCol ), JsonString( sTitulo ), NuiRect( -1.0, -1.0, 460.0, fAlto ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) ), sId );
}

json TOC_boton( json jFila, string sTexto, string sId ) {
    return JsonArrayInsert( jFila, NuiId( NuiButton( JsonString( sTexto ) ), sId ) );
}

// al que quiere sumarse: dueto, duelo o nada
void TOC_ventanaOfrece( object pc, object lider ) {
    TOC_cerrarVentanas( pc );
    SetLocalObject( pc, "TOCofrece", lider );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, TOC_texto( TOC_nombre( lider, pc ) + " está actuando. ¿Le propones un dueto o un duelo de bardos?" ) );
    json jBot = JsonArray();
    jBot = TOC_boton( jBot, "Dueto", "toc_dueto" );
    jBot = TOC_boton( jBot, "Duelo", "toc_duelo" );
    jBot = TOC_boton( jBot, "Nada", "toc_nada" );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( pc, jCol, "Tocar juntos", 170.0, "toc_ofrece" );
}

// duelo elegido: cuánto se apuesta
void TOC_ventanaApuesta( object pc ) {
    TOC_cerrarVentanas( pc );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, TOC_texto( "¿Cuánto oro apuestas? La otra persona tiene que poner lo mismo." ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiTextEdit( JsonString( "cantidad" ), NuiBind( "apuesta" ), 7, FALSE ), 32.0 ) );
    json jBot = JsonArray();
    jBot = TOC_boton( jBot, "Retar", "toc_retar" );
    jBot = TOC_boton( jBot, "Nada", "toc_nada" );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( pc, jCol, "Duelo de bardos", 210.0, "toc_ofrece" );
    NuiSetBind( pc, NuiFindWindow( pc, "toc_ofrece" ), "apuesta", JsonString( "" ) );
}

// al que ya estaba tocando: acepta o no
void TOC_ventanaAcepta( object lider, object pc, int nModo, int nApuesta ) {
    TOC_cerrarVentanas( lider );
    SetLocalObject( lider, "TOCpedido", pc );
    SetLocalInt( lider, "TOCpedModo", nModo );
    SetLocalInt( lider, "TOCpedApuesta", nApuesta );
    json jCol = JsonArray();
    jCol = JsonArrayInsert( jCol, TOC_texto( nModo == TOC_DUETO
        ? TOC_nombre( pc, lider ) + " quiere hacer un dueto contigo: se suman las tiradas y las propinas se reparten según la habilidad de cada uno."
        : TOC_nombre( pc, lider ) + " te reta a un duelo de bardos: " + IntToString( nApuesta ) + " po cada uno. Quien toque mejor se lleva las apuestas y todas las propinas." ) );
    json jBot = JsonArray();
    jBot = JsonArrayInsert( jBot, NuiId( NuiButton( JsonString( "Acepto" ) ), "toc_acepto" ) );
    jBot = JsonArrayInsert( jBot, NuiId( NuiButton( JsonString( "No" ) ), "toc_rechazo" ) );
    jCol = JsonArrayInsert( jCol, NuiHeight( NuiRow( jBot ), 35.0 ) );
    TOC_ventana( lider, jCol, nModo == TOC_DUETO ? "Un dueto" : "Duelo de bardos", 180.0, "toc_acepta" );
}
