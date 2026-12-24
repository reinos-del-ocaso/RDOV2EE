// NWNX_ON_INPUT_CAST_SPELL_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien lanza. Ver rdo_arcana_cst. (12/2026)
#include "nwnx_events"
#include "rdo_arcana_cst"
#include "prc_alterations"
#include "prc_inc_spells"

// Gasta el espacio del conjuro que se convierte en fuego arcano.
void GastarConjuro( object oPC, int nClase, int nSpell, int nMeta ) {
    if( nClase != CLASS_TYPE_WIZARD ) {
        DecrementRemainingSpellUses( oPC, nSpell );
        return;
    }
    int nNivel, i;
    for( nNivel = 0; nNivel <= 9; nNivel++ )
        for( i = 0; i < GetMemorizedSpellCountByLevel( oPC, nClase, nNivel ); i++ )
            if( GetMemorizedSpellId( oPC, nClase, nNivel, i ) == nSpell
                && GetMemorizedSpellMetaMagic( oPC, nClase, nNivel, i ) == nMeta
                && GetMemorizedSpellReady( oPC, nClase, nNivel, i ) ) {
                SetMemorizedSpellReady( oPC, nClase, nNivel, i, FALSE );
                return;
            }
}

void main() {
    object oPC = OBJECT_SELF;
    int bFuego = GetLocalInt( oPC, RDO_FUEGO_VAR );
    int nSortilega = GetLocalInt( oPC, RDO_SLA_VAR );
    if( !bFuego && !nSortilega )
        return;
    if( StringToInt( NWNX_Events_GetEventData( "FEAT" ) ) >= 0 || StringToInt( NWNX_Events_GetEventData( "FAKE" ) ) )
        return;
    int nSpell = StringToInt( NWNX_Events_GetEventData( "SPELL_ID" ) );
    int nClase = GetClassByPosition( StringToInt( NWNX_Events_GetEventData( "MULTICLASS" ) ) + 1, oPC );
    if( nClase != CLASS_TYPE_WIZARD && nClase != CLASS_TYPE_SORCERER && nClase != CLASS_TYPE_BARD )
        return; // no es un conjuro arcano: sigue normal y el modo queda activado

    // Uno por asalto: al interceptarlo no se gasta accion y si no se podrian encadenar sin limite
    if( GetLocalInt( oPC, "RDOarcanaEspera" ) ) {
        NWNX_Events_SkipEvent();
        FloatingTextStringOnCreature( "Todavía no: un conjuro por asalto.", oPC, FALSE );
        return;
    }

    int nMeta = StringToInt( NWNX_Events_GetEventData( "META_TYPE" ) );
    object oTarget = StringToObject( NWNX_Events_GetEventData( "TARGET" ) );
    int nNivel = StringToInt( Get2DACache( "spells", nClase == CLASS_TYPE_BARD ? "Bard" : "Wiz_Sorc", nSpell ) );

    if( bFuego ) {
        if( !GetIsObjectValid( oTarget ) || oTarget == GetArea( oPC ) || oTarget == oPC ) {
            FloatingTextStringOnCreature( "El fuego arcano necesita una criatura o un objeto como objetivo.", oPC, FALSE );
            NWNX_Events_SkipEvent();
            return;
        }
        NWNX_Events_SkipEvent();
        if( !LineOfSightObject( oPC, oTarget ) ) {
            FloatingTextStringOnCreature( "No tenés línea de visión con el objetivo.", oPC, FALSE );
            return;
        }
        SetLocalInt( oPC, "RDOarcanaEspera", TRUE );
        DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOarcanaEspera" ) );
        GastarConjuro( oPC, nClase, nSpell, nMeta );
        int nCantidad;
        nCantidad = GetLevelByClass( CLASS_TYPE_ARCHMAGE, oPC );
        nCantidad += nNivel;
        if( !GetIsReactionTypeFriendly( oTarget, oPC ) ) {
            SignalEvent( oTarget, EventSpellCastAt( oPC, SPELL_MAGIC_MISSILE ) );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_MIRV ), oTarget );
            if( TouchAttackRanged( oTarget, TRUE ) ) {
                ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( d6( nCantidad ), DAMAGE_TYPE_MAGICAL ), oTarget );
                ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_MAGBLUE ), oTarget );
            }
        }
        return;
    }

    // Aptitud sortilega: el conjuro sale sin gastar espacio y gasta un uso de la dote
    NWNX_Events_SkipEvent();
    SetLocalInt( oPC, "RDOarcanaEspera", TRUE );
    DelayCommand( 6.0, DeleteLocalInt( oPC, "RDOarcanaEspera" ) );
    DecrementRemainingFeatUses( oPC, nSortilega );
    if( !GetHasFeat( nSortilega, oPC ) ) { // sin usos: se apaga sola
        DeleteLocalInt( oPC, RDO_SLA_VAR );
        FloatingTextStringOnCreature( "Aptitud sortílega: sin usos, desactivada.", oPC, FALSE );
    }
    int nNivelLanzador = GetPrCAdjustedCasterLevel( nClase, oPC, TRUE );
    int nAtributo = nClase == CLASS_TYPE_WIZARD ? ABILITY_INTELLIGENCE : ABILITY_CHARISMA;
    SetLocalInt( oPC, PRC_CASTERLEVEL_OVERRIDE, nNivelLanzador );
    SetLocalInt( oPC, PRC_CASTERCLASS_OVERRIDE, nClase );
    SetLocalInt( oPC, PRC_DC_BASE_OVERRIDE, 10 + nNivel + GetAbilityModifier( nAtributo, oPC ) );
    if( GetIsObjectValid( oTarget ) && oTarget != GetArea( oPC ) )
        AssignCommand( oPC, ActionCastSpellAtObject( nSpell, oTarget, nMeta, TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE ) );
    else
        AssignCommand( oPC, ActionCastSpellAtLocation( nSpell,
            Location( GetArea( oPC ), Vector( StringToFloat( NWNX_Events_GetEventData( "POS_X" ) ),
                                              StringToFloat( NWNX_Events_GetEventData( "POS_Y" ) ),
                                              StringToFloat( NWNX_Events_GetEventData( "POS_Z" ) ) ), 0.0 ),
            nMeta, TRUE, PROJECTILE_PATH_TYPE_DEFAULT, TRUE ) );
    DelayCommand( 1.5, DeleteLocalInt( oPC, PRC_CASTERLEVEL_OVERRIDE ) );
    DelayCommand( 1.5, DeleteLocalInt( oPC, PRC_CASTERCLASS_OVERRIDE ) );
    DelayCommand( 1.5, DeleteLocalInt( oPC, PRC_DC_BASE_OVERRIDE ) );
}
