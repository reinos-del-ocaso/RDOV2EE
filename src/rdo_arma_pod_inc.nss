// (12/2026) Poderes del arma inteligente equipada. Se miran en el latido del PJ (cada 6 s), sin eventos de golpe.
// Cada poder se recarga a los 30 minutos reales (es del portador: cambiar de arma no lo reinicia).
// Por ahora solo el nivel 3: piel pétrea con la vida a la mitad o menos, y celeridad si cuesta acertarle al rival.
// Requiere ips_property_inc.

const int ARMA_INTEL_RECARGA = 1800;     // segundos
const int ARMA_INTEL_NIVEL_LANZADOR = 15;
const int ARMA_INTEL_DADO_DIFICIL = 12;  // celeridad: necesita sacar esto o más en el d20 para acertar

int ArmaIntel_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// Nivel (1 a 3) del arma inteligente que lleva en las manos; 0 si no lleva
int ArmaIntel_nivel( object oPC, int nRanura ) {
    object oArma = GetItemInSlot( nRanura, oPC );
    if( !GetIsObjectValid( oArma ) || !IPS_Item_getIsAdept( oArma ) )
        return 0;
    string sDesc = IPS_ItemProperty_getDescriptorAt( IPS_ItemProperty_Index_INTELLIGENT_WEAPON, oArma );
    return sDesc == "" ? 0 : 99 - StringToInt( GetSubString( sDesc, 2, 2 ) );
}

int ArmaIntel_listo( object oPC, string sPoder ) {
    return ArmaIntel_ahora() >= GetLocalInt( oPC, "RDOarmaPoder_" + sPoder );
}

void ArmaIntel_usar( object oPC, object oArma, string sPoder, string sFrase, effect eEfecto, int nVisual, float fDura ) {
    SetLocalInt( oPC, "RDOarmaPoder_" + sPoder, ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( eEfecto, "RDO_ARMA_" + sPoder ), oPC, fDura );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( nVisual ), oPC );
    FloatingTextStringOnCreature( GetName( oArma ) + ": " + sFrase, oPC, FALSE );
    SendMessageToPC( oPC, GetName( oArma ) + ": " + sFrase );
}

void ArmaIntel_heartbeatPJ( object oPC ) {
    if( GetIsDM( oPC ) || GetIsDead( oPC ) || GetCurrentHitPoints( oPC ) <= 0 )
        return;

    int nRanura = INVENTORY_SLOT_RIGHTHAND;
    int nNivel = ArmaIntel_nivel( oPC, nRanura );
    if( ArmaIntel_nivel( oPC, INVENTORY_SLOT_LEFTHAND ) > nNivel ) {
        nRanura = INVENTORY_SLOT_LEFTHAND;
        nNivel = ArmaIntel_nivel( oPC, nRanura );
    }
    if( nNivel < 3 || !GetIsInCombat( oPC ) )
        return;
    object oArma = GetItemInSlot( nRanura, oPC );
    float fDura = RoundsToSeconds( ARMA_INTEL_NIVEL_LANZADOR );

    if( GetCurrentHitPoints( oPC ) * 2 <= GetMaxHitPoints( oPC ) && ArmaIntel_listo( oPC, "PIEL" ) ) {
        ArmaIntel_usar( oPC, oArma, "PIEL", "No pienso perder a mi portador. ¡Piel de piedra!",
            EffectLinkEffects( EffectDamageReduction( 10, DAMAGE_POWER_PLUS_FIVE, ARMA_INTEL_NIVEL_LANZADOR * 10 ),
                               EffectVisualEffect( VFX_DUR_PROT_STONESKIN ) ),
            VFX_IMP_POLYMORPH, fDura );
    }

    object oRival = GetAttackTarget( oPC );
    if( !GetIsObjectValid( oRival ) || !ArmaIntel_listo( oPC, "CELERIDAD" ) )
        return;
    int nMod = GetAbilityModifier( ABILITY_STRENGTH, oPC );
    if( GetAbilityModifier( ABILITY_DEXTERITY, oPC ) > nMod )
        nMod = GetAbilityModifier( ABILITY_DEXTERITY, oPC );
    if( GetAC( oRival ) - ( GetBaseAttackBonus( oPC ) + nMod ) >= ARMA_INTEL_DADO_DIFICIL )
        ArmaIntel_usar( oPC, oArma, "CELERIDAD", "Eres demasiado lento para ese rival. Yo te ayudo.",
                        EffectHaste(), VFX_IMP_HASTE, fDura );
}
