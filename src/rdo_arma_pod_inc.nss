// (12/2026) Poderes del arma inteligente equipada. Se miran en el latido del PJ (cada 6 s), sin eventos de golpe.
// Cada poder se recarga a los 30 minutos reales (es del portador: cambiar de arma no lo reinicia).
// Nivel 2: invisibilidad con la vida al 30% o menos. Nivel 3 (ademas): la invisibilidad es mayor, piel pétrea con la
// vida a la mitad o menos, celeridad contra un rival más fuerte, curar en masa con la vida al 20% o menos y una mejora
// de Fuerza, Destreza o Constitucion (la de su caracteristica mas alta, al entrar a un area con CR; las tres comparten la recarga). Nivel 1: sin poderes.
// Requiere ips_property_inc.

const int ARMA_INTEL_RECARGA = 1800;     // segundos

// El arma lanza con el nivel del portador; el tope es el del conjuro en las reglas
int ArmaIntel_nivelLanzador( object oPC, int nTope = 40 ) {
    int n = GetHitDice( oPC );
    return n < nTope ? n : nTope;
}

// Una de dos frases al azar
string ArmaIntel_frase( string sUna, string sOtra ) {
    return Random( 2 ) ? sUna : sOtra;
}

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

// La mejora de la característica más alta del portador (Fuerza, Destreza o Constitución).
// Si empatan Fuerza y Destreza, decide el arma.
int ArmaIntel_mejorBono( object oPC, object oArma ) {
    int nBono = ABILITY_STRENGTH;
    int nMax = GetAbilityScore( oPC, ABILITY_STRENGTH );
    int nDes = GetAbilityScore( oPC, ABILITY_DEXTERITY );
    if( nDes > nMax || ( nDes == nMax && GetWeaponRanged( oArma ) ) ) {
        nBono = ABILITY_DEXTERITY;
        nMax = nDes;
    }
    if( GetAbilityScore( oPC, ABILITY_CONSTITUTION ) > nMax )
        nBono = ABILITY_CONSTITUTION;
    return nBono;
}

// Curar en masa: el portador y su grupo a 10 metros
void ArmaIntel_curarEnMasa( object oPC, object oArma ) {
    SetLocalInt( oPC, "RDOarmaPoder_CURAR", ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
    object oAliado = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( oAliado ) ) {
        if( !GetIsDead( oAliado ) && GetArea( oAliado ) == GetArea( oPC ) && GetDistanceBetween( oPC, oAliado ) <= 10.0 ) {
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( ArmaIntel_nivelLanzador( oPC, 25 ) * 10 ), oAliado );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_HEALING_G ), oAliado );
        }
        oAliado = GetNextFactionMember( oPC, FALSE );
    }
    string sFrase = GetName( oArma ) + ": "
        + ArmaIntel_frase( "¡Levántate! Todavía no hemos terminado.", "Hoy no te mueres. No mientras yo esté aquí." );
    FloatingTextStringOnCreature( sFrase, oPC, FALSE );
    SendMessageToPC( oPC, sFrase );
}

void ArmaIntel_heartbeatPJ( object oPC ) {
    // Sin la marca que pone rdo_arma_intel al equipar, no se revisa nada
    if( !GetLocalInt( oPC, "RDOarmaIntel" ) || GetIsDead( oPC ) || GetCurrentHitPoints( oPC ) <= 0 )
        return;

    int nRanura = INVENTORY_SLOT_RIGHTHAND;
    int nNivel = ArmaIntel_nivel( oPC, nRanura );
    if( ArmaIntel_nivel( oPC, INVENTORY_SLOT_LEFTHAND ) > nNivel ) {
        nRanura = INVENTORY_SLOT_LEFTHAND;
        nNivel = ArmaIntel_nivel( oPC, nRanura );
    }
    if( nNivel == 0 ) // ya no la lleva en las manos
        DeleteLocalInt( oPC, "RDOarmaIntel" );
    if( nNivel < 2 )
        return;
    object oArma = GetItemInSlot( nRanura, oPC );
    float fDura = RoundsToSeconds( ArmaIntel_nivelLanzador( oPC ) );

    // La mejora de característica se tira al entrar a un área con CR, sin esperar al combate
    object oArea = GetArea( oPC );
    if( nNivel >= 3 && GetIsObjectValid( oArea ) && oArea != GetLocalObject( oPC, "RDOarmaArea" ) ) {
        SetLocalObject( oPC, "RDOarmaArea", oArea );
        if( GetLocalInt( oArea, "Cr" ) > 0 && ArmaIntel_listo( oPC, "MEJORA" ) ) {
            ArmaIntel_usar( oPC, oArma, "MEJORA", ArmaIntel_frase( "Comienza la aventura. Toma mi fuerza.", "Aquí empieza lo bueno. No me hagas quedar mal." ),
                            EffectAbilityIncrease( ArmaIntel_mejorBono( oPC, oArma ), 4 ), VFX_IMP_IMPROVE_ABILITY_SCORE, fDura );
            return;
        }
    }
    if( !GetIsInCombat( oPC ) )
        return;

    // Un solo poder por asalto (este latido corre cada 6 s): después de usar uno se sale.
    // Primero lo más urgente (el umbral más bajo): curar al 20%, invisibilidad al 30% y piel pétrea al 50%.
    int nVida = GetCurrentHitPoints( oPC ) * 100 / GetMaxHitPoints( oPC );

    if( nNivel >= 3 && nVida <= 20 && ArmaIntel_listo( oPC, "CURAR" ) ) {
        ArmaIntel_curarEnMasa( oPC, oArma );
        return;
    }

    if( nVida <= 30 && ArmaIntel_listo( oPC, "INVIS" ) ) {
        ArmaIntel_usar( oPC, oArma, "INVIS", ArmaIntel_frase( "No, yo te cubro. Ahora no te ven.", "Desaparece. Ya me encargo de que no te encuentren." ),
                        EffectInvisibility( nNivel >= 3 ? INVISIBILITY_TYPE_IMPROVED : INVISIBILITY_TYPE_NORMAL ),
                        VFX_IMP_HEAD_MIND, fDura );
        return;
    }
    if( nNivel < 3 )
        return;

    if( nVida <= 50 && ArmaIntel_listo( oPC, "PIEL" ) ) {
        ArmaIntel_usar( oPC, oArma, "PIEL", ArmaIntel_frase( "No pienso perder a mi portador. ¡Piel de piedra!", "Aguanta, que te endurezco el pellejo." ),
            EffectLinkEffects( EffectDamageReduction( 10, DAMAGE_POWER_PLUS_FIVE, ArmaIntel_nivelLanzador( oPC, 15 ) * 10 ),
                               EffectVisualEffect( VFX_DUR_PROT_STONESKIN ) ),
            VFX_IMP_POLYMORPH, fDura );
        return;
    }

    // El rival solo se mira si la celeridad está disponible
    if( !ArmaIntel_listo( oPC, "CELERIDAD" ) )
        return;
    object oRival = GetAttackTarget( oPC );
    if( !GetIsObjectValid( oRival ) )
        return;
    // Más fuerte: su VD (o su nivel, si es otro jugador) supera el nivel del portador
    float fRival = GetIsPC( oRival ) ? IntToFloat( GetHitDice( oRival ) ) : GetChallengeRating( oRival );
    if( fRival > IntToFloat( GetHitDice( oPC ) ) )
        ArmaIntel_usar( oPC, oArma, "CELERIDAD", ArmaIntel_frase( "Eres demasiado lento para ese rival. Yo te ayudo.", "Muévete conmigo. Más rápido." ),
                        EffectHaste(), VFX_IMP_HASTE, fDura );
}
