//::///////////////////////////////////////////////
//:: Implosion
//:: NW_S0_Implosion.nss
//:://////////////////////////////////////////////
/*
    (12/2026) Como en mesa: dura mientras el conjurador se concentre, hasta 4 asaltos. Cada asalto muere una criatura
    corporea (Fortaleza niega, con resistencia a conjuros), y ninguna puede ser elegida dos veces.
    El primer asalto es la que se apunto; en los siguientes, el enemigo a la vista mas cercano dentro del alcance
    (corto: 8 m + 1,5 m cada 2 niveles).
    Del conjuro original del modulo: CD +3, salvacion contra muerte y dano suficiente para matar.
*/
#include "prc_inc_spells"
#include "prc_add_spell_dc"
#include "rdo_conc_inc"

int IMP_vale( object o, int nSeq, float fAlcance ) {
    return GetIsObjectValid( o ) && o != OBJECT_SELF && !GetIsDead( o ) && !GetIsIncorporeal( o ) &&
           GetLocalInt( o, "RDOimp" + ObjectToString( OBJECT_SELF ) ) != nSeq &&
           GetDistanceToObject( o ) <= fAlcance && LineOfSightObject( OBJECT_SELF, o ) &&
           spellsIsTarget( o, SPELL_TARGET_STANDARDHOSTILE, OBJECT_SELF );
}

// los que se eligen solos tienen que ser enemigos: nada de neutrales que pasaban
object IMP_siguiente( int nSeq, float fAlcance ) {
    int n = 1;
    object o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, OBJECT_SELF, n );
    while( GetIsObjectValid( o ) && GetDistanceToObject( o ) <= fAlcance ) {
        if( GetIsEnemy( o ) && IMP_vale( o, nSeq, fAlcance ) )
            return o;
        o = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, OBJECT_SELF, ++n );
    }
    return OBJECT_INVALID;
}

void IMP_matar( object o, int nSeq, int nDC, int nPenetra ) {
    if( !GetIsObjectValid( o ) )
        return;
    SetLocalInt( o, "RDOimp" + ObjectToString( OBJECT_SELF ), nSeq );
    SignalEvent( o, EventSpellCastAt( OBJECT_SELF, SPELL_IMPLOSION ) );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_IMPLOSION ), GetLocation( o ) );
    if( PRCDoResistSpell( OBJECT_SELF, o, nPenetra, 0.5 ) ||
        PRCMySavingThrow( SAVING_THROW_FORT, o, nDC, SAVING_THROW_TYPE_DEATH, OBJECT_SELF, 0.5 ) )
        return;
    DeathlessFrenzyCheck( o );
    DelayCommand( 0.5, SPApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( GetCurrentHitPoints( o ) + 11 ), o ) );
}

// corre en el conjurador cada segundo y medio; cada cuatro pulsos (un asalto) mata a otro
void IMP_vigilar( location lInicio, int nPulso, int nSeq, int nDC, int nPenetra, float fAlcance ) {
    if( GetLocalInt( OBJECT_SELF, "RDOimpSeq" ) != nSeq )
        return; // lanzo otra Implosion
    if( !RDO_concentrado( OBJECT_SELF, lInicio ) ) {
        FloatingTextStringOnCreature( "Pierdes la concentración y la implosión se detiene.", OBJECT_SELF, FALSE );
        return;
    }
    if( nPulso % 4 == 1 && GetIsPC( OBJECT_SELF ) ) // de rodillas, como en la Tormenta de venganza
        PlayAnimation( ANIMATION_LOOPING_MEDITATE, 1.0, 6.0 );
    if( nPulso % 4 == 0 )
        IMP_matar( IMP_siguiente( nSeq, fAlcance ), nSeq, nDC, nPenetra );
    if( nPulso < 12 )
        DelayCommand( 1.5, IMP_vigilar( lInicio, nPulso + 1, nSeq, nDC, nPenetra, fAlcance ) );
}

void main()
{
    if( !X2PreSpellCastCode() ) return;

    PRCSetSchool( SPELL_SCHOOL_EVOCATION );

    int nCasterLvl = PRCGetCasterLevel( OBJECT_SELF );
    object oTarget = PRCGetSpellTargetObject();
    float fAlcance = 8.0 + 1.5 * ( nCasterLvl / 2 );
    int nPenetra = nCasterLvl + SPGetPenetr();
    int nDC = PRCGetSaveDC( GetIsObjectValid( oTarget ) ? oTarget : OBJECT_SELF, OBJECT_SELF ) + 3;
    int nSeq = GetLocalInt( OBJECT_SELF, "RDOimpSeq" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOimpSeq", nSeq );

    // primer asalto: la criatura apuntada (o, si se apunto al suelo, el enemigo mas cercano)
    if( GetIsObjectValid( oTarget ) && GetObjectType( oTarget ) == OBJECT_TYPE_CREATURE ) {
        if( IMP_vale( oTarget, nSeq, fAlcance + 2.0 ) )
            IMP_matar( oTarget, nSeq, nDC, nPenetra );
    } else
        IMP_matar( IMP_siguiente( nSeq, fAlcance ), nSeq, nDC, nPenetra );

    location lInicio = GetLocation( OBJECT_SELF );
    // un conjuro hostil deja al PJ atacando solo, y eso cortaria la concentracion
    if( GetIsPC( OBJECT_SELF ) ) {
        DelayCommand( 0.2, ClearAllActions( TRUE ) );
        FloatingTextStringOnCreature( "Te concentras en la implosión: quédate quieto para que siga.", OBJECT_SELF, FALSE );
    }
    DelayCommand( 1.0, IMP_vigilar( lInicio, 1, nSeq, nDC, nPenetra, fAlcance ) );

    PRCSetSchool();
}
