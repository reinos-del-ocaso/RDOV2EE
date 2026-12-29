// rdo_ia_inc - (12/2026) Comun a los perfiles de IA (rdo_ia_melee / rdo_ia_rango / rdo_ia_caster).
// Reemplazan a j_ai_detercombat en la criatura que los tiene puestos (ver rdo_ia_perfil).

// a veces, al atacar: grito si habla, rugido si no
void IA_grito() {
    if( Random( 8 ) || GetLocalInt( OBJECT_SELF, "RDOgrito" ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOgrito", TRUE );
    DelayCommand( 24.0, DeleteLocalInt( OBJECT_SELF, "RDOgrito" ) );
    if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) >= 8 )
        SpeakString( Random( 2 ) ? "¡A por ellos!" : "¡No dejen a ninguno!" );
    else
        PlayVoiceChat( Random( 2 ) ? VOICE_CHAT_BATTLECRY1 : VOICE_CHAT_BATTLECRY2 );
}

// TRUE si hay que dejarlo seguir con lo que hace (los eventos llaman muchas veces por ronda)
int IA_ocupado() {
    if( !GetCommandable() || GetIsDead( OBJECT_SELF ) )
        return TRUE;
    int a = GetCurrentAction();
    if( GetLocalInt( OBJECT_SELF, "RDOiaEsp" ) && ( a == ACTION_ATTACKOBJECT || a == ACTION_CASTSPELL || a == ACTION_MOVETOPOINT ) )
        return TRUE;
    SetLocalInt( OBJECT_SELF, "RDOiaEsp", TRUE );
    DelayCommand( 5.0, DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" ) );
    return FALSE;
}

object IA_enemigo( int n ) {
    return GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, n,
                               CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN );
}

// alguien pegado a mi que me tiene de blanco
object IA_amenaza() {
    int n;
    for( n = 1; n <= 3; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 3.0 )
            break;
        if( !GetIsDead( o ) && GetAttackTarget( o ) == OBJECT_SELF )
            return o;
    }
    return OBJECT_INVALID;
}

// por pesos: distancia (mucho), mas herido, menos armadura, el que me ataca y azar. Solo los 5 mas cercanos.
object IA_blanco() {
    object oMejor = OBJECT_INVALID, oAmenaza = IA_amenaza();
    // trabado: moverse regala un ataque; cuanto mas probable que pegue, mas seguido se queda
    int bQuieto = GetIsObjectValid( oAmenaza ) &&
                  Random( 20 ) < GetBaseAttackBonus( oAmenaza ) + 21 - GetAC( OBJECT_SELF );
    int bTonto = GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 2;
    int n, nMejor = -100000;
    for( n = 1; n <= 5; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) )
            break;
        float d = GetDistanceToObject( o );
        if( GetIsDead( o ) || ( bQuieto && d > 3.0 ) )
            continue;
        if( bTonto )
            return o;
        int nPuntos = 100 - FloatToInt( d * 6.0 )
                      + ( 100 - 100 * GetCurrentHitPoints( o ) / ( GetMaxHitPoints( o ) + 1 ) ) * 3 / 10
                      + ( 20 - GetAC( o ) ) * 3 / 2
                      + ( GetAttackTarget( o ) == OBJECT_SELF ? 15 : 0 )
                      + Random( 15 );
        if( nPuntos > nMejor ) {
            nMejor = nPuntos;
            oMejor = o;
        }
    }
    return oMejor;
}

// pocion de curacion con menos del 40%: TRUE si la usa
int IA_pocion() {
    if( GetCurrentHitPoints() * 10 >= GetMaxHitPoints() * 4 )
        return FALSE;
    talent t = GetCreatureTalentBest( TALENT_CATEGORY_BENEFICIAL_HEALING_POTION, 20 );
    if( !GetIsTalentValid( t ) )
        return FALSE;
    ClearAllActions();
    ActionUseTalentOnObject( t, OBJECT_SELF );
    return TRUE;
}

int IA_trabado() {
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_ENTANGLE || GetEffectType( e ) == EFFECT_TYPE_CUTSCENEIMMOBILIZE )
            return TRUE;
        e = GetNextEffect( OBJECT_SELF );
    }
    return FALSE;
}

void IA_pegar( object o ) {
    ClearAllActions();
    ActionEquipMostDamagingMelee( o );
    ActionAttack( o );
}

void IA_disparar( object o ) {
    ClearAllActions();
    ActionEquipMostDamagingRanged( o );
    ActionAttack( o );
}
