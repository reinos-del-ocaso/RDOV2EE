//::///////////////////////////////////////////////
//:: Storm of Vengeance: Heartbeat
//:: NW_S0_StormVenC.nss
//:://////////////////////////////////////////////
/*
    (12/2026) Un asalto de la Tormenta de venganza. Las fases estan explicadas en nw_s0_stormveng. Los efectos se suman de un asalto al
    siguiente. Una tirada de resistencia a conjuros por enemigo y asalto cubre acido, rayo y granizo; el viento afecta a todos.
*/
#include "prc_inc_spells"
#include "prc_add_spell_dc"

const int STV_RAYOS = 6;

void main()
{
    object oAoE = OBJECT_SELF;
    object oCaster = GetAreaOfEffectCreator();
    if( !GetIsObjectValid( oCaster ) || GetIsDead( oCaster ) )
    {
        DestroyObject( oAoE );
        return;
    }
    PRCSetSchool( SPELL_SCHOOL_CONJURATION );

    int nPulso = GetLocalInt( oAoE, "STVpulso" ) + 1; // 1 = segundo asalto
    SetLocalInt( oAoE, "STVpulso", nPulso );
    int nMeta = GetLocalInt( oAoE, "STVmeta" );
    int nPenetr = SPGetPenetrAOE( oCaster, PRCGetCasterLevel( oCaster ) );
    int nElec = ChangedElementalDamage( oCaster, DAMAGE_TYPE_ELECTRICAL );
    int nVaina = GetHasDescriptor( SPELL_STORM_OF_VENGEANCE, DESCRIPTOR_ACID ) && GetHasSpellEffect( SPELL_MESTILS_ACID_SHEATH, oCaster ); // +1 por dado de acido
    int nBlancos = 0;

    object oTarget = GetFirstInPersistentObject( oAoE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( oTarget ) )
    {
        if( oTarget != oCaster && spellsIsTarget( oTarget, SPELL_TARGET_SELECTIVEHOSTILE, oCaster ) )
        {
            SignalEvent( oTarget, EventSpellCastAt( oCaster, SPELL_STORM_OF_VENGEANCE ) );
            float fDelay = PRCGetRandomDelay( 0.3, 1.5 );
            if( !PRCDoResistSpell( oCaster, oTarget, nPenetr, fDelay ) )
            {
                // lluvia acida
                int nDamage = PRCMaximizeOrEmpower( 6, 1, nMeta ) + SpellDamagePerDice( oCaster, 1 ) + nVaina;
                DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_ACID_S ), oTarget ) );
                DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_INSTANT, PRCEffectDamage( oTarget, nDamage, DAMAGE_TYPE_ACID ), oTarget ) );
                // granizo
                if( nPulso >= 3 )
                {
                    nDamage = PRCMaximizeOrEmpower( 6, 5, nMeta ) + SpellDamagePerDice( oCaster, 5 );
                    DelayCommand( fDelay + 0.5, SPApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_FROST_S ), oTarget ) );
                    DelayCommand( fDelay + 0.5, SPApplyEffectToObject( DURATION_TYPE_INSTANT, PRCEffectDamage( oTarget, nDamage, DAMAGE_TYPE_BLUDGEONING ), oTarget ) );
                }
                SetLocalObject( oAoE, "STVb" + IntToString( nBlancos++ ), oTarget );
            }
        }
        // viento y oscuridad: a todos, menos a los aliados de un archimago con Dominio de las formas
        if( nPulso >= 4 && !GetIsDead( oTarget ) && !GetIsDM( oTarget )
            && ( oTarget == oCaster || !GetLocalInt( oCaster, "archmage_mastery_shaping" ) || GetIsReactionTypeHostile( oTarget, oCaster ) ) )
        {
            effect eViento = EffectLinkEffects( EffectConcealment( 50 ), EffectConcealment( 100, MISS_CHANCE_TYPE_VS_RANGED ) );
            eViento = EffectLinkEffects( eViento, EffectMovementSpeedDecrease( 75 ) );
            SPApplyEffectToObject( DURATION_TYPE_TEMPORARY, eViento, oTarget, RoundsToSeconds( 1 ), FALSE );
            SPApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectInvisibility( INVISIBILITY_TYPE_DARKNESS ), oTarget, RoundsToSeconds( 1 ), FALSE );
            if( oTarget == oCaster )
                SPApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectUltravision(), oCaster, RoundsToSeconds( 1 ), FALSE );
        }
        oTarget = GetNextInPersistentObject( oAoE, OBJECT_TYPE_CREATURE );
    }
    if( nPulso >= 4 )
        ApplyEffectAtLocation( DURATION_TYPE_TEMPORARY, EffectVisualEffect( VFX_DUR_DARKNESS ), GetLocation( oAoE ), RoundsToSeconds( 1 ) );

    // rayos: hasta 6, cada uno a un enemigo distinto, al azar
    int i;
    for( i = 0; nPulso >= 2 && i < STV_RAYOS && nBlancos > 0; i++ )
    {
        int n = Random( nBlancos );
        oTarget = GetLocalObject( oAoE, "STVb" + IntToString( n ) );
        nBlancos--;
        SetLocalObject( oAoE, "STVb" + IntToString( n ), GetLocalObject( oAoE, "STVb" + IntToString( nBlancos ) ) );
        int nDamage = PRCMaximizeOrEmpower( 6, 10, nMeta ) + SpellDamagePerDice( oCaster, 10 );
        nDamage = PRCGetReflexAdjustedDamage( nDamage, oTarget, PRCGetSaveDC( oTarget, oCaster, SPELL_STORM_OF_VENGEANCE ), SAVING_THROW_TYPE_ELECTRICITY, oCaster );
        float fDelay = 1.5 + 0.3 * IntToFloat( i );
        DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_LIGHTNING_M ), oTarget ) );
        if( nDamage > 0 )
            DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_INSTANT, PRCEffectDamage( oTarget, nDamage, nElec ), oTarget ) );
    }
    PRCSetSchool();
}
