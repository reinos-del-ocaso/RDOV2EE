// (12/2026) Orc Warlord, "Gather Horde": en vez de los orcos de PRC (muy flojos) llegan mercenarios de taberna,
// dominados (EffectCutsceneDominated) para que no cuenten como mercenarios contratados.
// Gather Horde I: hasta 2 de la mitad del nivel del PJ. Gather Horde II: ademas, hasta 2 del 75%. Redondeo hacia arriba.
#include "prc_inc_util"
#include "VNNPC_inc"
#include "rdo_nwnx_inc"

const int HRD_BARBARO = 0;
const int HRD_GUERRERO = 1;
const int HRD_EXPLORADOR = 2;  // reemplaza al lanzahachas
const int HRD_CHAMAN = 3;      // clerigo o druida

const int HRD_POR_TRAMO = 2;
const string HRD_PCT_VN = "HRDpct"; // [int] 50 o 75: marca a la criatura y dice de que tramo es
const string HRD_TAG = "rdo_horda"; // distinto del tag de taberna: no se revive al descansar ni cuenta como mercenario

// cantidad de la horda del tramo nPct que sigue viva
int HRD_contar( object oPC, int nPct );
int HRD_contar( object oPC, int nPct ) {
    int nCantidad = 0;
    object o = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( o ) ) {
        if( GetLocalInt( o, HRD_PCT_VN ) == nPct && GetMaster( o ) == oPC && !GetIsDead( o ) )
            nCantidad++;
        o = GetNextFactionMember( oPC, FALSE );
    }
    return nCantidad;
}

// Blueprint de mercenario de esa clase con el mayor nivel que no pase de nNivel (minimo 4). Barbaros y exploradores
// salen de los que ya son semiorcos; guerreros y clerigos semiorcos no hay, asi que se convierten (HRD_volverSemiorco).
string HRD_resRef( int nClase, int nNivel );
string HRD_resRef( int nClase, int nNivel ) {
    int g = nNivel >= 14 ? 4 : nNivel >= 11 ? 3 : nNivel >= 8 ? 2 : nNivel >= 6 ? 1 : 0; // niveles 14/11/8/6/4

    if( nClase == HRD_CHAMAN )
        return "partyb00" + IntToString( g * 16 + 1 + Random( 16 ) );
    if( nClase == HRD_EXPLORADOR ) {
        int nBase = g == 0 ? 1 : g == 1 ? 21 : g * 20 + 9;
        return "partyd00" + IntToString( nBase + Random( 2 ) );
    }
    if( nClase == HRD_GUERRERO ) {
        if( g > 0 )
            return "partya00" + IntToString( g * 20 + 11 + Random( 10 ) );
        // en el primer grupo barbaros y guerreros estan mezclados
        return "partya00" + IntToString( StringToInt( GetSubString( "04 05 12 13 14 15 17 18 19 20", Random( 10 ) * 3, 2 ) ) );
    }
    if( nNivel >= 20 )
        return "partya0" + IntToString( 92 + Random( 4 ) );
    if( nNivel >= 17 )
        return "partya0" + IntToString( 88 + Random( 4 ) );
    if( g == 0 )
        return "partya00" + IntToString( StringToInt( GetSubString( "02 06 11 16", Random( 4 ) * 3, 2 ) ) );
    return "partya00" + IntToString( ( g == 1 ? 21 : g * 20 + 7 ) + Random( 4 ) );
}

// raza y aspecto de semiorco (cabezas, piel, pelo y retratos de los mercenarios semiorcos)
void HRD_volverSemiorco( object c );
void HRD_volverSemiorco( object c ) {
    if( GetRacialType( c ) == RACIAL_TYPE_HALFORC )
        return;
    int bMujer = GetGender( c ) == GENDER_FEMALE;
    if( RDO_nwnxCreature() )
        NWNX_Creature_SetRacialType( c, RACIAL_TYPE_HALFORC );
    SetCreatureAppearanceType( c, APPEARANCE_TYPE_HALF_ORC );
    SetCreatureBodyPart( CREATURE_PART_HEAD, bMujer ?
        StringToInt( GetSubString( "02 03 07 10 11 12", Random( 6 ) * 3, 2 ) ) :
        StringToInt( GetSubString( "17 20 21 22 24 30", Random( 6 ) * 3, 2 ) ), c );
    SetColor( c, COLOR_CHANNEL_SKIN, 34 + Random( 2 ) );
    SetColor( c, COLOR_CHANNEL_HAIR, Random( 2 ) ? 23 : 7 );
    SetPortraitId( c, bMujer ? ( Random( 2 ) ? 130 : 133 ) : ( Random( 2 ) ? 134 : 136 ) );
}

void HRD_limpiar( object c );
void HRD_limpiar( object c ) {
    SetLootable( c, FALSE );
    object oItem = GetFirstItemInInventory( c );
    while( GetIsObjectValid( oItem ) ) {
        SetDroppableFlag( oItem, FALSE );
        SetItemCursedFlag( oItem, TRUE );
        oItem = GetNextItemInInventory( c );
    }
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ ) {
        oItem = GetItemInSlot( i, c );
        SetDroppableFlag( oItem, FALSE );
        SetItemCursedFlag( oItem, TRUE );
    }
    TakeGoldFromCreature( GetGold( c ), c, TRUE );
}

// Llamar desde los scripts de Gather Horde. OBJECT_SELF = PJ.
void HRD_reclutar( int nClase );
void HRD_reclutar( int nClase ) {
    object oPC = OBJECT_SELF;
    if( GetPRCSwitch( PRC_ORC_WARLORD_COHORT ) ) {
        FloatingTextStringOnCreature( "Esta dote está deshabilitada.", oPC, FALSE );
        return;
    }
    int bHordaII = GetHasFeat( FEAT_GATHER_HORDE_II, oPC, TRUE ); // TRUE: aunque no le queden usos
    int nPct = 0;
    if( bHordaII && HRD_contar( oPC, 75 ) < HRD_POR_TRAMO )
        nPct = 75;
    else if( HRD_contar( oPC, 50 ) < HRD_POR_TRAMO )
        nPct = 50;
    if( nPct == 0 ) {
        SendMessageToPC( oPC, "Tu horda ya está completa." );
        IncrementRemainingFeatUses( oPC, bHordaII ? FEAT_GATHER_HORDE_II : FEAT_GATHER_HORDE_I );
        return;
    }

    int nNivel = ( GetHitDice( oPC ) * nPct + 99 ) / 100;
    location lDonde = GetSpellTargetLocation();
    string sResRef = HRD_resRef( nClase, nNivel );
    object c = CreateObject( OBJECT_TYPE_CREATURE, sResRef, lDonde, FALSE, HRD_TAG );
    if( !GetIsObjectValid( c ) ) {
        WriteTimestampedLogEntry( "Horda: no existe el blueprint " + sResRef );
        return;
    }
    while( GetHitDice( c ) < nNivel && LevelUpHenchman( c, CLASS_TYPE_INVALID, TRUE ) > 0 ) {}
    ForceRest( c );
    ChangeToStandardFaction( c, STANDARD_FACTION_COMMONER );
    HRD_volverSemiorco( c ); // antes del nombre, que depende de la raza
    SetName( c, VNNPC_generateName( c ) );
    SetLocalInt( c, HRD_PCT_VN, nPct );
    SetLocalInt( c, "merc", 1 );      // IA y dialogo de ordenes de los mercenarios
    SetLocalInt( c, "SPCsinPremio", TRUE );
    SetEventScript( c, EVENT_SCRIPT_CREATURE_ON_DEATH, "" ); // sin cuerpo para revivir
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectCutsceneDominated() ), c );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SUMMON_MONSTER_1 ), lDonde );
    DelayCommand( 1.0, HRD_limpiar( c ) );
    DelayCommand( 1.0, ExecuteScript( "nw_ch_ac9", c ) ); // ya dominado: escucha las ordenes
}
