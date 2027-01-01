// rdo_tocar - Actuación en una taberna (12/2026). OBJECT_SELF = el PJ que usó el instrumento (mod_onactivate).
// Una vez cada 24 horas reales por taberna y personaje. La actuación dura 2 minutos con público (mercenarios
// del nivel del bardo, hasta 14) que escucha sin opinar. Al terminar, d20 + Interpretar, oculta:
// menos de 10 abucheos; por cada punto por encima de 10, 1d100 de oro de propinas; además, fama igual al oro que pase de 500, hasta llegar a fama de nivel 5.
// Si el bardo se mueve, pelea, lanza conjuros, descansa o se va, lo abuchean, se van y no cobra (ni se gasta la espera).
// En modo de prueba (/prueba) no hay espera y se muestra la tirada.
#include "qst_inc"
#include "mercenario_inc"

const string TOC_DB        = "rdo_tocar";
const int    TOC_ESPERA    = 86400;
const int    TOC_FAMA_DESDE = 500;   // cada moneda por encima de esto es un punto de fama
const int    TOC_FAMA_MAX   = 10000; // puntos con los que se llega a fama de nivel 5: tocando no se pasa de ahí
const int    TOC_DURA       = 120;   // segundos que dura la actuación
const int    TOC_PUBLICO    = 6;     // mercenarios que llegan como mucho
const int    TOC_CADA       = 15;    // segundos entre uno y otro
const string TOC_FX         = "TOCfx";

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

void TOC_interrumpida( object pc, object area, string sPub ) {
    TOC_limpiarFx( pc );
    DeleteLocalInt( pc, "TOChasta" );
    int i;
    for( i = 0; i < TOC_PUBLICO; i++ ) {
        object m = GetLocalObject( area, sPub + IntToString( i ) );
        if( GetIsObjectValid( m ) && !GetIsObjectValid( GetMaster( m ) ) ) {
            AssignCommand( m, SpeakString( QST_alAzar( "¡Buuu!|¿Y eso es todo?|¡Menuda estafa!|¡Vaya bardo!" ) ) );
            AssignCommand( m, PlaySound( "as_pl_comlaugho" + IntToString( 1 + Random( 3 ) ) ) );
        }
    }
    TOC_seVan( area, sPub, 2.5 );
    if( GetIsObjectValid( pc ) )
        FloatingTextStringOnCreature( "Dejas la actuación a medias: te abuchean.", pc, FALSE );
}

void TOC_resultado( object pc, object area, int nTotal ) {
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != area || GetIsDead( pc ) )
        return;
    object npc = TOC_testigo( pc );
    string s;
    int nOro = 0;
    if( nTotal < 10 ) {
        s = QST_alAzar( "¡Fuera de aquí!|¡Mis oídos! ¡Que alguien lo calle!|¡Buuu! ¡Vuelve cuando aprendas!" );
        if( GetIsObjectValid( npc ) )
            AssignCommand( npc, SpeakString( s ) );
        AssignCommand( pc, PlaySound( "as_pl_comlaugho" + IntToString( 1 + Random( 3 ) ) ) );
        FloatingTextStringOnCreature( "Te abuchean.", pc, FALSE );
        AssignCommand( pc, ActionPlayAnimation( ANIMATION_FIREFORGET_HEAD_TURN_LEFT ) );
        return;
    }
    int i;
    for( i = 10; i < nTotal; i++ )
        nOro += d100();
    if( !nOro ) {
        FloatingTextStringOnCreature( "Nadie te presta demasiada atención.", pc, FALSE );
        return;
    }
    s = nTotal < 20 ? "Algunos parroquianos te tiran unas monedas"
        : ( nTotal < 30 ? "La taberna aplaude y las propinas llueven" : "La taberna entera se pone de pie y te colman de propinas" );
    AssignCommand( pc, PlaySound( "as_pl_tavclap1" ) );
    if( GetIsObjectValid( npc ) )
        AssignCommand( npc, ActionPlayAnimation( ANIMATION_FIREFORGET_VICTORY1 ) );
    FloatingTextStringOnCreature( s + " (" + IntToString( nOro ) + " po).", pc, FALSE );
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

// un pulso cada 3 segundos mientras dura la actuación
void TOC_pulso( object pc, object area, string sPub, int nSeg, vector vIni ) {
    int nHace = GetCurrentAction( pc );
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != area || GetIsDead( pc ) || GetIsInCombat( pc )
        || VectorMagnitude( GetPosition( pc ) - vIni ) > 1.0
        || nHace == ACTION_CASTSPELL || nHace == ACTION_ITEMCASTSPELL || nHace == ACTION_REST ) {
        TOC_interrumpida( pc, area, sPub );
        return;
    }
    if( nSeg >= TOC_DURA ) {
        TOC_limpiarFx( pc );
        DeleteLocalInt( pc, "TOChasta" );
        SetCampaignInt( TOC_DB, "t_" + GetResRef( area ), QST_ahora() + TOC_ESPERA, pc ); // la espera corre solo si cumplió el acto
        int nDado = d20();
        int nRango = GetSkillRank( SKILL_PERFORM, pc );
        int nTotal = nDado + nRango;
        if( GetLocalInt( pc, "PRBactivo" ) )
            SendMessageToPC( pc, "[prueba] Interpretar: " + IntToString( nDado ) + " + " + IntToString( nRango ) );
        int k;
        for( k = 0; k < TOC_PUBLICO; k++ ) {
            object o = GetLocalObject( area, sPub + IntToString( k ) );
            if( !GetIsObjectValid( o ) || GetIsObjectValid( GetMaster( o ) ) )
                continue;
            if( nTotal < 10 ) {
                AssignCommand( o, SpeakString( QST_alAzar( "¡Buuu!|¿Y eso es todo?|¡Menuda estafa!|¡Vaya bardo!" ) ) );
                AssignCommand( o, PlaySound( "as_pl_comlaugho" + IntToString( 1 + Random( 3 ) ) ) );
            } else
                AssignCommand( o, PlayAnimation( ANIMATION_FIREFORGET_VICTORY1 ) );
        }
        AssignCommand( pc, PlayAnimation( ANIMATION_FIREFORGET_BOW ) );
        TOC_resultado( pc, area, nTotal );
        TOC_seVan( area, sPub, 4.0 );
        return;
    }
    // el bardo: gestos, música, notas y luces
    int nGesto = Random( 4 );
    AssignCommand( pc, PlayAnimation( nGesto == 0 ? ANIMATION_LOOPING_TALK_LAUGHING
        : ( nGesto == 1 ? ANIMATION_LOOPING_TALK_FORCEFUL
        : ( nGesto == 2 ? ANIMATION_LOOPING_CONJURE1 : ANIMATION_LOOPING_TALK_PLEADING ) ), 1.0, 2.5 ) );
    int nLuz = Random( 3 );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( nLuz == 0 ? VFX_IMP_HEAD_SONIC
        : ( nLuz == 1 ? VFX_IMP_HEAD_HOLY : VFX_IMP_HEAD_NATURE ) ), pc );
    if( nSeg % 12 == 0 )
        AssignCommand( pc, PlaySound( TOC_sonido( GetLocalString( pc, "TOCinstr" ) ) ) );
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
            AssignCommand( m, SpeakString( QST_alAzar( "A ver qué tal toca...|¿Quién es?|Déjame escuchar.|Hazme sitio, que no veo.|Esa tonada me suena...|Veamos cómo termina." ) ) );
    }
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( pc, area, sPub, nSeg + 3, vIni ) ) );
}

void main() {
    object pc = OBJECT_SELF;
    object area = GetArea( pc );
    int bPrueba = GetLocalInt( pc, "PRBactivo" );
    if( !GetLocalInt( area, MercSpawn_isActive_VN ) ) {
        FloatingTextStringOnCreature( "Aquí no hay público para actuar; prueba en una taberna.", pc, FALSE );
        return;
    }
    if( GetIsInCombat( pc ) ) {
        FloatingTextStringOnCreature( "No es momento de ponerse a tocar.", pc, FALSE );
        return;
    }
    if( !GetHasSkill( SKILL_PERFORM, pc ) ) {
        FloatingTextStringOnCreature( "No sabes tocar lo suficiente como para hacerlo en público.", pc, FALSE );
        return;
    }
    if( GetLocalInt( pc, "TOChasta" ) > QST_ahora() ) {
        FloatingTextStringOnCreature( "Ya estás actuando.", pc, FALSE );
        return;
    }
    string sVar = "t_" + GetResRef( area );
    if( !bPrueba && GetCampaignInt( TOC_DB, sVar, pc ) > QST_ahora() ) {
        FloatingTextStringOnCreature( "Hace poco que te vieron actuar aquí; tendrás que esperar.", pc, FALSE );
        return;
    }
    FloatingTextStringOnCreature( "Empiezas a tocar.", pc, FALSE );
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, PlaySound( TOC_sonido( GetLocalString( pc, "TOCinstr" ) ) ) );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_LOOPING_TALK_LAUGHING, 1.0, 6.0 ) );
    SetLocalInt( pc, "TOChasta", QST_ahora() + TOC_DURA + 5 );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectVisualEffect( VFX_DUR_BARD_SONG ) ), TOC_FX ), pc, IntToFloat( TOC_DURA ) );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( EffectVisualEffect( VFX_DUR_LIGHT_YELLOW_10 ) ), TOC_FX ), pc, IntToFloat( TOC_DURA ) );
    AssignCommand( area, DelayCommand( 3.0, TOC_pulso( pc, area, "TOCpub" + ObjectToString( pc ) + "_", 0, GetPosition( pc ) ) ) );
}
