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

// datos del conjuro, precalculados al cargar el modulo (rdo_ia_carga)
int gDano10, gTope, gNeutral, gSalva, gArea, gMental, gFijo10, gNivel;

void IA_datos( int nSpell ) {
    object oMod = GetModule();
    string k = IntToString( nSpell );
    gDano10 = GetLocalInt( oMod, "IAd" + k );
    gTope = GetLocalInt( oMod, "IAt" + k );
    gNeutral = GetLocalInt( oMod, "IAn" + k );
    gSalva = GetLocalInt( oMod, "IAs" + k );
    gArea = GetLocalInt( oMod, "IAa" + k );
    gMental = GetLocalInt( oMod, "IAm" + k );
    gFijo10 = GetLocalInt( oMod, "IAf" + k );
    gNivel = GetLocalInt( oMod, "IAl" + k );
}

int IA_golpe( object o ) { return 5 + GetAbilityModifier( ABILITY_STRENGTH, o ); }
int IA_ataques( object o ) { int n = 1 + ( GetBaseAttackBonus( o ) - 1 ) / 5; return n > 4 ? 4 : n; }

// cuantos enemigos hay juntos en el blanco (hasta 4); 0 si alguno de mi bando quedaria dentro
int IA_grupo( object o ) {
    // La reputacion se mide contra o: sus "amigos" son otros enemigos mios y sus "enemigos" son mi bando.
    object oMio = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, o, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( GetDistanceToObject( o ) <= 6.0 || ( GetIsObjectValid( oMio ) && GetDistanceBetween( o, oMio ) <= 6.0 ) )
        return 0;
    int n;
    for( n = 1; n < 4; n++ ) {
        object c = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, o, n, CREATURE_TYPE_IS_ALIVE, TRUE );
        if( !GetIsObjectValid( c ) || GetDistanceBetween( o, c ) > 5.0 )
            break;
    }
    return n;
}

// Aptitudes sortilegas (aliento, escupitajo, aullido...). Se comparan con un turno de golpes; nunca con alguien encima,
// no mas de una vez cada 3 rondas y con azar: aunque rindan no siempre, y aunque no rindan alguna vez.
int IA_aptitud( object o ) {
    int n = GetSpellAbilityCount( OBJECT_SELF );
    if( !n || GetLocalInt( OBJECT_SELF, "RDOapt" ) || GetDistanceToObject( o ) <= 3.0 )
        return FALSE;
    int nHD = GetHitDice( OBJECT_SELF ), nVida = GetCurrentHitPoints( o ), nGrupo = IA_grupo( o );
    int i, nAntes = -1, nMejor = -1, nValorMejor = 0;
    for( i = 0; i < n; i++ ) {
        int nSpell = GetSpellAbilitySpell( OBJECT_SELF, i );
        if( nSpell < 0 || nSpell == nAntes )
            continue;
        nAntes = nSpell;
        IA_datos( nSpell );
        int nCuantos = gArea ? nGrupo : 1;
        if( !( gDano10 + gNeutral ) || !nCuantos || !GetHasSpell( nSpell ) || GetHasSpellEffect( nSpell, o ) )
            continue;
        int nFalla = 100;
        if( gSalva ) {
            int nSalva = gSalva == 1 ? GetFortitudeSavingThrow( o ) : gSalva == 2 ? GetReflexSavingThrow( o ) : GetWillSavingThrow( o );
            nFalla = ( 9 + nHD / 2 - nSalva ) * 5 + 5 * GetAbilityModifier( ABILITY_CONSTITUTION );
            nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        }
        int nDano = ( gDano10 * ( nHD < gTope ? nHD : gTope ) + gFijo10 ) / 10 * ( 100 + nFalla ) / 200;
        if( nDano > nVida )
            nDano = nVida;
        int nValor = ( nDano + nVida * gNeutral / 100 * nFalla / 100 ) * nCuantos;
        if( nValor > nValorMejor ) {
            nValorMejor = nValor;
            nMejor = nSpell;
        }
    }
    if( nMejor < 0 )
        return FALSE;
    // un turno de golpes (la mitad entra); si tiene que caminar hasta el, casi nada
    int nGolpes = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF ) / 2;
    if( GetDistanceToObject( o ) > 8.0 )
        nGolpes /= 4;
    if( Random( 100 ) >= ( nValorMejor > nGolpes ? 60 : 12 ) )
        return FALSE;
    SetLocalInt( OBJECT_SELF, "RDOapt", TRUE );
    DelayCommand( 18.0, DeleteLocalInt( OBJECT_SELF, "RDOapt" ) );
    ClearAllActions();
    ActionCastSpellAtObject( nMejor, o );
    return TRUE;
}

// avisa a los de cerca (lo oyen tambien los que siguen con la IA de siempre), a lo sumo cada 30 s
void IA_pedirAyuda() {
    if( GetLocalInt( OBJECT_SELF, "RDOayuda" ) || GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 2 )
        return;
    SetLocalInt( OBJECT_SELF, "RDOayuda", TRUE );
    DelayCommand( 30.0, DeleteLocalInt( OBJECT_SELF, "RDOayuda" ) );
    SpeakString( "CALL_TO_ARMS", TALKVOLUME_SILENT_TALK );
}

// sin nadie a la vista: ir a donde lo oye o donde estaba la ultima vez, mirando lo invisible si puede
void IA_buscar() {
    // cerca (sin caminar casi) se le pega aunque no se lo vea, si sabe que esta: se lo avisaron, lo ataco o lo vio.
    // Vale para arqueros (disparan); el 50% de ocultacion lo pone el juego.
    object oInv = GetLocalObject( OBJECT_SELF, "RDOinv" );
    if( !GetIsObjectValid( oInv ) || GetIsDead( oInv ) ) {
        oInv = OBJECT_INVALID;
        if( GetLocalInt( OBJECT_SELF, "RDOvisto" ) )
            oInv = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                       CREATURE_TYPE_IS_ALIVE, TRUE );
    }
    if( GetIsObjectValid( oInv ) && GetDistanceToObject( oInv ) <= 5.0 ) {
        ClearAllActions();
        ActionAttack( oInv );
        SetLocalObject( OBJECT_SELF, "RDOavisoA", oInv );
        ExecuteScript( "rdo_ia_aviso", OBJECT_SELF ); // que vengan los demas
        return;
    }
    object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                   CREATURE_TYPE_PERCEPTION, PERCEPTION_HEARD );
    location l;
    if( GetIsObjectValid( o ) )
        l = GetLocation( o );
    else if( GetLocalInt( OBJECT_SELF, "RDOvisto" ) )
        l = GetLocalLocation( OBJECT_SELF, "RDOvistoLoc" );
    else
        return;
    DeleteLocalInt( OBJECT_SELF, "RDOvisto" ); // se va una vez; si no hay nada, deja de buscar
    ClearAllActions();
    // casi siempre ya lo tiene puesto (son buffs largos); si no, se lo echa antes de ir
    if( !GetHasSpellEffect( SPELL_TRUE_SEEING ) && !GetHasSpellEffect( SPELL_SEE_INVISIBILITY ) ) {
        if( GetHasSpell( SPELL_TRUE_SEEING ) )
            ActionCastSpellAtObject( SPELL_TRUE_SEEING, OBJECT_SELF );
        else if( GetHasSpell( SPELL_SEE_INVISIBILITY ) )
            ActionCastSpellAtObject( SPELL_SEE_INVISIBILITY, OBJECT_SELF );
        else if( GetHasSpell( SPELL_INVISIBILITY_PURGE ) )
            ActionCastSpellAtObject( SPELL_INVISIBILITY_PURGE, OBJECT_SELF );
    }
    ActionMoveToLocation( l, TRUE );
}

// deja anotado donde esta el blanco
void IA_anotar( object o ) {
    SetLocalInt( OBJECT_SELF, "RDOvisto", TRUE );
    SetLocalLocation( OBJECT_SELF, "RDOvistoLoc", GetLocation( o ) );
    IA_pedirAyuda();
    DeleteLocalObject( OBJECT_SELF, "RDOinv" ); // ya lo tengo a la vista
    // si lo veo y esta invisible, aviso a los mios donde esta
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        int t = GetEffectType( e );
        if( t == EFFECT_TYPE_INVISIBILITY || t == EFFECT_TYPE_IMPROVEDINVISIBILITY ) {
            SetLocalObject( OBJECT_SELF, "RDOavisoA", o );
            ExecuteScript( "rdo_ia_aviso", OBJECT_SELF );
            return;
        }
        e = GetNextEffect( o );
    }
}
