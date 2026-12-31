// (12/2026) Poderes del arma inteligente equipada. Se miran en el latido del PJ (cada 6 s), sin eventos de golpe.
// Cada poder se recarga a los 30 minutos reales (es del portador: cambiar de arma no lo reinicia).
// Nivel 2: invisibilidad con la vida a un cuarto o menos. Nivel 3 (ademas): la invisibilidad es mayor, piel pétrea con la
// vida a la mitad o menos, celeridad si cuesta acertarle al rival, curar en masa con la vida al 30% o menos y una mejora
// de Fuerza, Destreza o Constitucion (la que mas le sirva; las tres comparten la recarga). Nivel 1: sin poderes.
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

// La mejora que mas le sirve al portador: Constitucion si esta muy golpeado; si no, la caracteristica con la que pega
int ArmaIntel_mejorBono( object oPC, object oArma ) {
    if( GetCurrentHitPoints( oPC ) * 2 <= GetMaxHitPoints( oPC ) )
        return ABILITY_CONSTITUTION;
    if( GetWeaponRanged( oArma )
        || GetAbilityModifier( ABILITY_DEXTERITY, oPC ) > GetAbilityModifier( ABILITY_STRENGTH, oPC ) )
        return ABILITY_DEXTERITY;
    return ABILITY_STRENGTH;
}

// Curar en masa: el portador y su grupo a 10 metros
void ArmaIntel_curarEnMasa( object oPC, object oArma ) {
    SetLocalInt( oPC, "RDOarmaPoder_CURAR", ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
    object oAliado = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( oAliado ) ) {
        if( !GetIsDead( oAliado ) && GetArea( oAliado ) == GetArea( oPC ) && GetDistanceBetween( oPC, oAliado ) <= 10.0 ) {
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( ARMA_INTEL_NIVEL_LANZADOR * 10 ), oAliado );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_HEALING_G ), oAliado );
        }
        oAliado = GetNextFactionMember( oPC, FALSE );
    }
    FloatingTextStringOnCreature( GetName( oArma ) + ": ¡Levántense! Todavía no hemos terminado.", oPC, FALSE );
    SendMessageToPC( oPC, GetName( oArma ) + ": ¡Levántense! Todavía no hemos terminado." );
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
    if( nNivel < 2 || !GetIsInCombat( oPC ) )
        return;
    object oArma = GetItemInSlot( nRanura, oPC );
    float fDura = RoundsToSeconds( ARMA_INTEL_NIVEL_LANZADOR );

    if( GetCurrentHitPoints( oPC ) * 4 <= GetMaxHitPoints( oPC ) && ArmaIntel_listo( oPC, "INVIS" ) ) {
        ArmaIntel_usar( oPC, oArma, "INVIS", "Desaparece. Ahora.",
                        EffectInvisibility( nNivel >= 3 ? INVISIBILITY_TYPE_IMPROVED : INVISIBILITY_TYPE_NORMAL ),
                        VFX_IMP_HEAD_MIND, fDura );
    }
    if( nNivel < 3 )
        return;

    if( GetCurrentHitPoints( oPC ) * 10 <= GetMaxHitPoints( oPC ) * 3 && ArmaIntel_listo( oPC, "CURAR" ) )
        ArmaIntel_curarEnMasa( oPC, oArma );

    if( ArmaIntel_listo( oPC, "MEJORA" ) )
        ArmaIntel_usar( oPC, oArma, "MEJORA", "Toma mi fuerza, la vas a necesitar.",
                        EffectAbilityIncrease( ArmaIntel_mejorBono( oPC, oArma ), 4 ), VFX_IMP_IMPROVE_ABILITY_SCORE, fDura );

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
