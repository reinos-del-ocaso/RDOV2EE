// rdo_tocar - Actuación en una taberna (12/2026). OBJECT_SELF = el PJ que usó el instrumento (mod_onactivate).
// Una vez cada 24 horas reales por taberna y personaje. d20 + Interpretar, oculta:
// menos de 10 abucheos; por cada punto por encima de 10, 1d100 de oro de propinas; además, fama igual al oro que pase de 500, hasta llegar a fama de nivel 5.
// En modo de prueba (/prueba) no hay espera y se muestra la tirada.
#include "qst_inc"

const string TOC_DB        = "rdo_tocar";
const int    TOC_ESPERA    = 86400;
const int    TOC_FAMA_DESDE = 500;   // cada moneda por encima de esto es un punto de fama
const int    TOC_FAMA_MAX   = 10000; // puntos con los que se llega a fama de nivel 5: tocando no se pasa de ahí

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
    string sVar = "t_" + GetResRef( area );
    if( !bPrueba && GetCampaignInt( TOC_DB, sVar, pc ) > QST_ahora() ) {
        FloatingTextStringOnCreature( "Hace poco que te vieron actuar aquí; tendrás que esperar.", pc, FALSE );
        return;
    }
    SetCampaignInt( TOC_DB, sVar, QST_ahora() + TOC_ESPERA, pc );
    int nDado = d20();
    int nRango = GetSkillRank( SKILL_PERFORM, pc );
    if( bPrueba )
        SendMessageToPC( pc, "[prueba] Interpretar: " + IntToString( nDado ) + " + " + IntToString( nRango ) );
    FloatingTextStringOnCreature( "Empiezas a tocar.", pc, FALSE );
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, PlaySound( TOC_sonido( GetLocalString( pc, "TOCinstr" ) ) ) );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_LOOPING_TALK_LAUGHING, 1.0, 6.0 ) );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectVisualEffect( VFX_DUR_BARD_SONG ), pc, 6.0 );
    AssignCommand( area, DelayCommand( 6.5, TOC_resultado( pc, area, nDado + nRango ) ) );
}
