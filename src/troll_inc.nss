// Trolls (12/2026): regeneracion al estilo D&D.
// - El troll es inmortal mientras su regeneracion esta activa: si lo "matan" queda tirado con 1 HP y en el
//   siguiente heartbeat se levanta curado.
// - El dano de acido o fuego pausa la regeneracion: el troll deja de ser inmortal hasta que pasa un heartbeat
//   completo sin ese dano. Solo en ese lapso puede morir de verdad (y da XP y botin como cualquier criatura).
// - La pausa dura lo que en D&D 3.5/Pathfinder: el acido o el fuego cortan la regeneracion durante la ronda
//   siguiente al ataque (aca, el resto del heartbeat en curso y uno completo mas).
// - Los efectos de muerte instantanea (Dedo de la muerte, Matar a los vivos, Palabra de poder: matar, etc.) lo
//   matan igual: el hook de hechizos del modulo (rdo_spellhook) le saca la inmortalidad justo antes.
// - El aporte de cada uno al combate lo sigue llevando el sistema de premios (nw_c2_default6), con el tope de
//   dano en los HP maximos: regenerar no permite "farmear" XP pegandole a un troll sin fuego.
// Variables locales: trollPausa (heartbeats que faltan para reanudar), trollCaido (esta tirado).

const int   TROLL_REGEN_POR_RONDA = 5;   // HP por heartbeat
const int   TROLL_PAUSA_HEARTBEATS = 2;  // al recibir acido/fuego: el que corre y uno completo mas
const int   TROLL_RONDAS_CAIDO = 2;      // heartbeats que pasa tirado (derribo + paralisis) antes de levantarse

// Tirado: derribo (EffectKnockdown, una ronda) y, ya en el piso, paralisis de escena hasta que se levanta. La
// paralisis congela la pose de caido y frena tambien las acciones que fuerza el motor (ataques de oportunidad).
void Troll_paralizarCaido( object oTroll );
void Troll_paralizarCaido( object oTroll ) {
    if( !GetLocalInt( oTroll, "trollCaido" ) || GetIsDead( oTroll ) )
        return;
    effect eCaido = TagEffect( SupernaturalEffect( EffectCutsceneParalyze() ), "TrollCaido" );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, eCaido, oTroll );
}

void Troll_levantar() {
    object oSelf = OBJECT_SELF;
    DeleteLocalInt( oSelf, "trollCaido" );
    effect e = GetFirstEffect( oSelf );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "TrollCaido" )
            RemoveEffect( oSelf, e );
        e = GetNextEffect( oSelf );
    }
    FloatingTextStringOnCreature( "*" + GetName( oSelf ) + " se levanta con las heridas cerradas*", oSelf, FALSE );
}

void Troll_caer() {
    object oSelf = OBJECT_SELF;
    if( GetLocalInt( oSelf, "trollCaido" ) )
        return;
    SetLocalInt( oSelf, "trollCaido", TROLL_RONDAS_CAIDO );
    AssignCommand( oSelf, ClearAllActions( TRUE ) );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, SupernaturalEffect( EffectKnockdown() ), oSelf, 6.0 );
    DelayCommand( 1.5, Troll_paralizarCaido( oSelf ) ); // ya en el piso
    FloatingTextStringOnCreature( "*" + GetName( oSelf ) + " cae, pero sus heridas empiezan a cerrarse*", oSelf, FALSE );
}

void Troll_onSpawn() {
    SetLocalInt( OBJECT_SELF, "esTroll", TRUE );
    SetImmortal( OBJECT_SELF, TRUE );
}

// Hechizos de muerte instantanea (los efectos de muerte no son dano: la regeneracion no los frena).
int Troll_esHechizoDeMuerte( int nSpell );
int Troll_esHechizoDeMuerte( int nSpell ) {
    return nSpell == SPELL_FINGER_OF_DEATH || nSpell == SPELL_SLAY_LIVING || nSpell == SPELL_POWER_WORD_KILL
        || nSpell == SPELL_WAIL_OF_THE_BANSHEE || nSpell == SPELL_CIRCLE_OF_DEATH || nSpell == SPELL_DESTRUCTION
        || nSpell == SPELL_IMPLOSION || nSpell == SPELL_WEIRD || nSpell == SPELL_PHANTASMAL_KILLER
        || nSpell == SPELLABILITY_GAZE_DEATH || nSpell == SPELLABILITY_BOLT_DEATH;
}

// Le saca la inmortalidad hasta el proximo heartbeat (que la vuelve a poner si sigue vivo).
void Troll_abrirMuerte( object oTroll );
void Troll_abrirMuerte( object oTroll ) {
    SetImmortal( oTroll, FALSE );
    if( GetLocalInt( oTroll, "trollPausa" ) < 1 )
        SetLocalInt( oTroll, "trollPausa", 1 );
}

// Llamada desde el hook de hechizos del modulo, antes de que el hechizo haga efecto.
void Troll_onSpellHook();
void Troll_onSpellHook() {
    if( !Troll_esHechizoDeMuerte( GetSpellId() ) )
        return;
    object oObjetivo = GetSpellTargetObject();
    if( GetIsObjectValid( oObjetivo ) && GetLocalInt( oObjetivo, "esTroll" ) )
        Troll_abrirMuerte( oObjetivo );
    // hechizos de area: los trolls alrededor del punto
    location lPunto = GetIsObjectValid( oObjetivo ) ? GetLocation( oObjetivo ) : GetSpellTargetLocation();
    object o = GetFirstObjectInShape( SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lPunto, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( GetLocalInt( o, "esTroll" ) )
            Troll_abrirMuerte( o );
        o = GetNextObjectInShape( SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lPunto, FALSE, OBJECT_TYPE_CREATURE );
    }
}

void Troll_onDamaged() {
    object oSelf = OBJECT_SELF;
    int nFuegoAcido = GetDamageDealtByType( DAMAGE_TYPE_ACID ) + GetDamageDealtByType( DAMAGE_TYPE_FIRE );
    if( nFuegoAcido > 0 ) {
        SetLocalInt( oSelf, "trollPausa", TROLL_PAUSA_HEARTBEATS );
        SetImmortal( oSelf, FALSE );
        // golpe de gracia con fuego/acido sobre un troll ya tirado o a 1 HP: muere (el que lo hizo es el asesino)
        if( GetCurrentHitPoints( oSelf ) <= 1 ) {
            object oDanador = GetLastDamager();
            if( GetIsObjectValid( oDanador ) )
                AssignCommand( oDanador, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDeath(), oSelf ) );
            else
                ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDeath(), oSelf );
        }
    }
    else if( GetImmortal( oSelf ) && GetCurrentHitPoints( oSelf ) <= 1 )
        Troll_caer();
}

void Troll_onHeartbeat() {
    object oSelf = OBJECT_SELF;
    if( GetIsDead( oSelf ) )
        return;
    int nPausa = GetLocalInt( oSelf, "trollPausa" );
    if( nPausa > 0 ) {
        nPausa--;
        SetLocalInt( oSelf, "trollPausa", nPausa );
        if( nPausa > 0 )
            return; // la regeneracion sigue pausada (y el troll puede morir)
        DeleteLocalInt( oSelf, "trollPausa" );
    }
    // regeneracion activa
    SetImmortal( oSelf, TRUE );
    int nMax = GetMaxHitPoints( oSelf );
    int nActual = GetCurrentHitPoints( oSelf );
    if( nActual < nMax ) {
        int nCura = TROLL_REGEN_POR_RONDA;
        if( GetLocalInt( oSelf, "trollCaido" ) && nCura < nMax / 6 )
            nCura = nMax / 6; // al levantarse recupera al menos un sexto de su vida
        if( nCura > nMax - nActual )
            nCura = nMax - nActual;
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( nCura ), oSelf );
    }
    int nCaido = GetLocalInt( oSelf, "trollCaido" );
    if( nCaido > 0 ) {
        if( nCaido <= 1 )
            Troll_levantar();
        else
            SetLocalInt( oSelf, "trollCaido", nCaido - 1 );
    }
}
