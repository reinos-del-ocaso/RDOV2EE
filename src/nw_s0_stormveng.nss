//::///////////////////////////////////////////////
//:: Storm of Vengeance (Tormenta de venganza)
//:: NW_S0_StormVeng.nss
//:://////////////////////////////////////////////
/*
    (12/2026) Vuelve la version propia del modulo (la de Land.mod, 2005), por fases como en mesa, ahora sobre las funciones de PRC.
    La tormenta queda centrada en el conjurador y dura mientras se concentre, hasta 10 asaltos:
      1        trueno: Fortaleza o sordera 1d4 x 10 asaltos
      2 en adelante: lluvia acida, 1d6 (sin salvacion)
      3 en adelante: 6 rayos, uno por enemigo, 10d6 (Reflejos mitad)
      4 en adelante: granizo, 5d6 contundente (sin salvacion)
      5 en adelante: viento y oscuridad: -75 % de velocidad, 50 % de ocultacion (100 % a distancia) para todos los que esten adentro
    Los asaltos 2 a 10 los hace el heartbeat del area (nw_s0_stormvenc). Disiparla o perder la concentracion la termina.
*/
#include "prc_inc_spells"
#include "prc_add_spell_dc"

// Moverse, atacar, lanzar otro conjuro o quedar incapacitado corta la concentracion. Solo PJs: la IA de los NPC actua en cada asalto.
int STV_concentrado( object oCaster, location lInicio );
int STV_concentrado( object oCaster, location lInicio )
{
    if( !GetIsObjectValid( oCaster ) || GetIsDead( oCaster ) || GetArea( oCaster ) != GetAreaFromLocation( lInicio ) )
        return FALSE;
    if( !GetIsPC( oCaster ) )
        return TRUE;
    if( GetDistanceBetweenLocations( GetLocation( oCaster ), lInicio ) > 1.0 )
        return FALSE;
    effect e = GetFirstEffect( oCaster );
    while( GetIsEffectValid( e ) )
    {
        switch( GetEffectType( e ) )
        {
            case EFFECT_TYPE_STUNNED:  case EFFECT_TYPE_PARALYZE: case EFFECT_TYPE_SLEEP:     case EFFECT_TYPE_FRIGHTENED:
            case EFFECT_TYPE_PETRIFY:  case EFFECT_TYPE_CONFUSED: case EFFECT_TYPE_DOMINATED: case EFFECT_TYPE_POLYMORPH:
                return FALSE;
        }
        e = GetNextEffect( oCaster );
    }
    switch( GetCurrentAction( oCaster ) )
    {
        case ACTION_MOVETOPOINT:  case ACTION_ATTACKOBJECT: case ACTION_CASTSPELL:    case ACTION_ITEMCASTSPELL:
        case ACTION_COUNTERSPELL: case ACTION_DISABLETRAP:  case ACTION_FLAGTRAP:     case ACTION_PICKPOCKET:
        case ACTION_TAUNT:        case ACTION_REST:         case ACTION_FOLLOW:       case ACTION_PICKUPITEM:
        case ACTION_OPENLOCK:     case ACTION_HEAL:         case ACTION_KIDAMAGE:     case ACTION_SMITEGOOD:
            return FALSE;
    }
    return TRUE;
}

// Corre en el conjurador cada segundo y medio
void STV_vigilar( object oAoE, location lInicio, int nPulso );
void STV_vigilar( object oAoE, location lInicio, int nPulso )
{
    if( !GetIsObjectValid( oAoE ) )
        return; // termino o la disiparon
    if( !STV_concentrado( OBJECT_SELF, lInicio ) )
    {
        DestroyObject( oAoE );
        FloatingTextStringOnCreature( "Pierdes la concentración y la tormenta se deshace.", OBJECT_SELF, FALSE );
        return;
    }
    if( nPulso % 4 == 0 && GetIsPC( OBJECT_SELF ) )
        PlayAnimation( ANIMATION_LOOPING_MEDITATE, 1.0, 6.0 );
    DelayCommand( 1.5, STV_vigilar( oAoE, lInicio, nPulso + 1 ) );
}

void main()
{
    if( !X2PreSpellCastCode() ) return;

    PRCSetSchool( SPELL_SCHOOL_CONJURATION );

    object oCaster = OBJECT_SELF;
    location lCentro = GetLocation( oCaster );
    int nCasterLvl = PRCGetCasterLevel( oCaster );
    int nMetaMagic = PRCGetMetaMagicFeat();

    // Asalto 1: el trueno
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_STORM ), lCentro );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_MYSTICAL_EXPLOSION ), lCentro );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SCREEN_SHAKE ), lCentro );
    effect eVis = EffectVisualEffect( VFX_IMP_BLIND_DEAF_M );
    object oTarget = GetFirstObjectInShape( SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lCentro, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( oTarget ) )
    {
        if( oTarget != oCaster && spellsIsTarget( oTarget, SPELL_TARGET_SELECTIVEHOSTILE, oCaster ) )
        {
            SignalEvent( oTarget, EventSpellCastAt( oCaster, SPELL_STORM_OF_VENGEANCE ) );
            float fDelay = GetDistanceBetweenLocations( lCentro, GetLocation( oTarget ) ) / 20.0;
            if( !PRCMySavingThrow( SAVING_THROW_FORT, oTarget, PRCGetSaveDC( oTarget, oCaster, SPELL_STORM_OF_VENGEANCE ), SAVING_THROW_TYPE_SONIC, oCaster, fDelay ) )
            {
                DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectDeaf(), oTarget, RoundsToSeconds( d4() * 10 ), TRUE, SPELL_STORM_OF_VENGEANCE, nCasterLvl ) );
                DelayCommand( fDelay, SPApplyEffectToObject( DURATION_TYPE_INSTANT, eVis, oTarget ) );
            }
        }
        oTarget = GetNextObjectInShape( SHAPE_SPHERE, RADIUS_SIZE_COLOSSAL, lCentro, FALSE, OBJECT_TYPE_CREATURE );
    }

    // Asaltos 2 a 10: 9 pulsos del area
    ApplyEffectAtLocation( DURATION_TYPE_TEMPORARY, EffectAreaOfEffect( AOE_PER_STORM ), lCentro, RoundsToSeconds( 9 ) + 2.1 );
    object oAoE = GetAreaOfEffectObject( lCentro, "VFX_PER_STORM" );
    SetAllAoEInts( SPELL_STORM_OF_VENGEANCE, oAoE, PRCGetSpellSaveDC( SPELL_STORM_OF_VENGEANCE, SPELL_SCHOOL_CONJURATION ), 0, nCasterLvl );
    SetLocalInt( oAoE, "STVmeta", nMetaMagic );
    DelayCommand( 1.0, STV_vigilar( oAoE, lCentro, 0 ) );

    PRCSetSchool();
}
