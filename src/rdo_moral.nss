// rdo_moral - (12/2026) Moral de los enemigos. OBJECT_SELF = la criatura que acaba de morir (lo llama nw_c2_default7).
// Cada criatura tiene un contador de moral (RDO_MORAL_BASE). Cada baja aliada que ve lo gasta: 1 si era mas debil, 2 si era
// igual o mas fuerte, 4 si era el lider. Sin moral, tira contra miedo (CD 10 + la mitad del nivel del que mato); si falla,
// grita, corre y a los pocos segundos se va: se ejecuta su muerte normal (cuenta como vencido) sin cuerpo ni botin.
// El mas fuerte del grupo no tira. No tienen moral: alimanas, no muertos, constructos, cienos, plantas e inmunes al miedo.
// Las bajas pesan entre los de la misma raza, aunque sean de grupos distintos; la del lider, sobre todos sus aliados.
// Varias bajas juntas (una bola de fuego) dan una sola tirada, 1,5 s despues. Solo corre al morir alguien: no hay latidos.
#include "infamia_inc"

const float RDO_MORAL_RADIO = 30.0;
const int   RDO_MORAL_BASE  = 3;
const int   RDO_HUIDA_VIDA  = 30;   // (12/2026) por bajas casi solo huye el que esta por debajo de este % de vida
const float RDO_HUIDA_SEG   = 5.0;  // lo que corre antes de perderse; se lo puede matar mientras tanto

int RDO_poder( object o ) {
    return GetHitDice( o ) * 1000 + GetMaxHitPoints( o );
}

int RDO_sinMiedo( object o ) {
    int r = GetRacialType( o );
    int a = GetAppearanceType( o ); // treants y enredaderas cargados con otra raza: 1492, 1496, 1497
    return r == RACIAL_TYPE_VERMIN || r == RACIAL_TYPE_UNDEAD || r == RACIAL_TYPE_CONSTRUCT || r == RACIAL_TYPE_OOZE ||
        r == 52 /* planta (PRC) */ || a == 1492 || a == 1496 || a == 1497 || GetIsImmune( o, IMMUNITY_TYPE_FEAR );
}

int RDO_delGrupo( object o, object oMuerto, object oEnemigo ) {
    return o != oMuerto && !GetIsDead( o ) && !GetIsPC( o ) && !GetIsObjectValid( GetMaster( o ) ) &&
        GetFactionEqual( o, oMuerto ) &&
        ( GetRacialType( o ) == GetRacialType( oMuerto ) || GetLocalInt( oMuerto, "RDOeraLider" ) ) && GetIsEnemy( oEnemigo, o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO;
}

// (12/2026) lo que iba a soltar queda marcado para la bolsa (spc_cre_ondeath) y no cae con ella
void RDO_guardar( object oItem ) {
    if( GetIsObjectValid( oItem ) && GetDroppableFlag( oItem ) ) {
        SetLocalInt( oItem, "RDObotin", TRUE );
        SetDroppableFlag( oItem, FALSE );
    }
}

// se escapo: muerte normal a nombre de quien lo puso en fuga, sin dejar cuerpo ni cosas
void RDO_irse( object oEnemigo ) {
    if( GetIsDead( OBJECT_SELF ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOescapo", TRUE ); // nw_c2_default7: sin botin
    object oItem = GetFirstItemInInventory();
    while( GetIsObjectValid( oItem ) ) {
        RDO_guardar( oItem );
        oItem = GetNextItemInInventory();
    }
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ ) {
        oItem = GetItemInSlot( i );
        if( GetIsObjectValid( oItem ) )
            RDO_guardar( oItem );
    }
    SetLootable( OBJECT_SELF, FALSE );
    SetIsDestroyable( TRUE, FALSE, FALSE );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), OBJECT_SELF );
    object oMata = GetIsObjectValid( oEnemigo ) ? oEnemigo : OBJECT_SELF;
    object oYo = OBJECT_SELF; // dentro de AssignCommand, OBJECT_SELF es oMata: sin esto moria el jugador
    AssignCommand( oMata, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDeath( FALSE, FALSE ), oYo ) );
    DestroyObject( OBJECT_SELF, 2.0 );
}

// una sola tirada por todas las bajas acumuladas. OBJECT_SELF = quien duda
void RDO_tirarMoral( object oEnemigo, int bSinSalida = FALSE ) {
    DeleteLocalInt( OBJECT_SELF, "RDOmoralPend" );
    if( GetIsDead( OBJECT_SELF ) || GetLocalInt( OBJECT_SELF, "RDOhuyo" ) )
        return;
    if( WillSave( OBJECT_SELF, 10 + GetHitDice( oEnemigo ) / 2, SAVING_THROW_TYPE_FEAR, oEnemigo ) )
        return;
    // huir es raro: entero solo 1 de cada 10 se va. El que no tiene nada que hacer (quedarse es morir) no espera a estar mal
    if( !bSinSalida && GetCurrentHitPoints() * 100 > GetMaxHitPoints() * RDO_HUIDA_VIDA && d10() > 1 )
        return;
    SetLocalInt( OBJECT_SELF, "RDOhuyo", TRUE );
    SetLocalInt( OBJECT_SELF, "AI_TOGGLE", TRUE ); // apaga la IA de Jasperre
    SetLocalInt( OBJECT_SELF, "RDOvozTipo", 3 );
    ExecuteScript( "rdo_ia_voz", OBJECT_SELF );
    ClearAllActions( TRUE );
    ActionMoveAwayFromObject( oEnemigo, TRUE, 40.0 );
    DelayCommand( RDO_HUIDA_SEG, RDO_irse( oEnemigo ) );
}

// (12/2026) lanzador sin conjuros (rdo_ia_caster lo llama estando vivo): cada turno asi gasta 1 de moral
void RDO_sinConjuros() {
    object oEnemigo = GetLocalObject( OBJECT_SELF, "RDOmoralEnemigo" );
    DeleteLocalObject( OBJECT_SELF, "RDOmoralEnemigo" );
    int bSinSalida = GetLocalInt( OBJECT_SELF, "RDOsinSalida" );
    DeleteLocalInt( OBJECT_SELF, "RDOsinSalida" );
    while( GetIsObjectValid( GetMaster( oEnemigo ) ) )
        oEnemigo = GetMaster( oEnemigo );
    if( !GetIsPC( oEnemigo ) || RDO_sinMiedo( OBJECT_SELF ) || GetPlotFlag( OBJECT_SELF ) || GetImmortal( OBJECT_SELF ) ||
        GetLocalInt( OBJECT_SELF, "merc" ) || GetLocalInt( OBJECT_SELF, "INFcivil" ) || INF_esGuardia( OBJECT_SELF ) )
        return;
    int nGastada = GetLocalInt( OBJECT_SELF, "RDOmoralGastada" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOmoralGastada", nGastada );
    if( nGastada % RDO_MORAL_BASE == 0 ) // una tirada cada 3, no en cada turno
        RDO_tirarMoral( oEnemigo, bSinSalida );
}

void main() {
    if( !GetIsDead( OBJECT_SELF ) ) {
        RDO_sinConjuros();
        return;
    }
    object oMuerto = OBJECT_SELF;
    object oEnemigo = GetLastKiller();
    while( GetIsObjectValid( GetMaster( oEnemigo ) ) )
        oEnemigo = GetMaster( oEnemigo );
    if( !GetIsPC( oEnemigo ) || GetIsPC( oMuerto ) || GetIsObjectValid( GetMaster( oMuerto ) ) )
        return;

    // el lider caido es el que superaba en dados de golpe a todos los que quedan; el mas fuerte vivo no chequea
    object oFuerte = OBJECT_INVALID;
    SetLocalInt( oMuerto, "RDOeraLider", TRUE ); // primero se mira a todos los aliados
    int nMaxHD = 0, n = 1;
    object o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO ) {
        if( RDO_delGrupo( o, oMuerto, oEnemigo ) ) {
            if( !GetIsObjectValid( oFuerte ) || RDO_poder( o ) > RDO_poder( oFuerte ) )
                oFuerte = o;
            if( GetHitDice( o ) > nMaxHD )
                nMaxHD = GetHitDice( o );
        }
        o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, ++n );
    }
    int bLider = nMaxHD > 0 && GetHitDice( oMuerto ) > nMaxHD;
    SetLocalInt( oMuerto, "RDOeraLider", bLider ); // si no lo era, solo pesa entre los de su raza

    n = 1;
    o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, n );
    while( GetIsObjectValid( o ) && GetDistanceBetween( o, oMuerto ) <= RDO_MORAL_RADIO ) {
        object c = o;
        o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, oMuerto, ++n );
        if( !RDO_delGrupo( c, oMuerto, oEnemigo ) || RDO_sinMiedo( c ) || GetPlotFlag( c ) || GetImmortal( c ) || GetLocalInt( c, "RDOhuyo" ) ||
            GetLocalInt( c, "merc" ) || GetLocalInt( c, "INFcivil" ) || INF_esGuardia( c ) )
            continue;
        int nPesa = bLider ? 4 : GetHitDice( oMuerto ) >= GetHitDice( c ) ? 2 : 1;
        if( GetLocalInt( oMuerto, "RDOescapo" ) ) { // ver huir: el jefe hunde, uno igual o mayor pesa, dos menores pesan 1
            if( bLider )
                nPesa = 5;
            else if( nPesa == 1 ) {
                int nChicos = GetLocalInt( c, "RDOvioHuir" ) + 1;
                SetLocalInt( c, "RDOvioHuir", nChicos );
                nPesa = nChicos % 2 ? 0 : 1;
            }
        }
        int nGastada = GetLocalInt( c, "RDOmoralGastada" ) + nPesa;
        SetLocalInt( c, "RDOmoralGastada", nGastada );
        if( nGastada < RDO_MORAL_BASE || ( c == oFuerte && !bLider ) )
            continue;
        if( !GetLocalInt( c, "RDOmoralPend" ) ) {
            SetLocalInt( c, "RDOmoralPend", TRUE );
            AssignCommand( c, DelayCommand( 1.5, RDO_tirarMoral( oEnemigo ) ) );
        }
    }
}
