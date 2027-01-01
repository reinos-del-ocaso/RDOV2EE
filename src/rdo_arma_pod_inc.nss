// (12/2026) Poderes del arma inteligente equipada. Se miran en el latido del PJ (cada 6 s), sin eventos de golpe.
// Cada poder se recarga a los 30 minutos reales (es del portador: cambiar de arma no lo reinicia).
// Nivel 2: invisibilidad con la vida al 30% o menos y Ver invisibilidad si hay cerca una criatura invisible, Clariaudiencia y clarividencia si hay alguien escondido, y desarma una trampa cercana y remueve parálisis y miedo. Nivel 3 (ademas): la invisibilidad es mayor, piel pétrea con la
// vida a la mitad o menos, celeridad contra un rival más fuerte, curar en masa con la vida al 20% o menos y una mejora
// de Fuerza, Destreza o Constitucion (la de su caracteristica mas alta, al entrar a un area con CR; las tres comparten la recarga). Todos los niveles: Curar heridas leves al agonizar, y comenta
// si alguien del grupo tiene el alineamiento opuesto (bueno/malvado). Avisa de no muertos, ajenos y
// eventos de tablon. En la mision del nino ver qst_nino_inc.
// Requiere ips_property_inc.
#include "rdo_nom_inc"
#include "qst_inc"
#include "rdo_arma_q_inc"

const int ARMA_INTEL_RECARGA = 1800;     // segundos

// Nivel de lanzador del arma: el nivel de fama del portador (mínimo 1); el tope es el del conjuro en las reglas
int ArmaIntel_nivelLanzador( object oPC, int nTope = 40 ) {
    int n = QST_nivelFama( QST_getFama( oPC ) );
    if( n < 1 )
        n = 1;
    return n < nTope ? n : nTope;
}

// Una de tres frases al azar
string ArmaIntel_frase( string sUna, string sDos, string sTres ) {
    int n = Random( 3 );
    return n == 0 ? sUna : ( n == 1 ? sDos : sTres );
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
        + ArmaIntel_frase( "¡Levántate! Todavía no hemos terminado.", "Hoy no te mueres. No mientras yo esté aquí.", "Cierren filas y respiren. Yo los remiendo." );
    FloatingTextStringOnCreature( sFrase, oPC, FALSE );
    SendMessageToPC( oPC, sFrase );
}

// Desde el nivel 1: el arma detecta en el grupo el alineamiento opuesto al del portador y lo comenta (solo lo oye él).
// Un portador neutral no tiene opuesto.
void ArmaIntel_alineamiento( object oPC, object oArma ) {
    int nMio = GetAlignmentGoodEvil( oPC );
    object oArea = GetArea( oPC );
    if( nMio == ALIGNMENT_NEUTRAL || !GetIsObjectValid( oArea ) || !ArmaIntel_listo( oPC, "ALIN" ) )
        return;
    int nOpuesto = nMio == ALIGNMENT_GOOD ? ALIGNMENT_EVIL : ALIGNMENT_GOOD;
    object oOtro = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( oOtro ) ) {
        if( oOtro != oPC && !GetIsDM( oOtro ) && GetArea( oOtro ) == oArea && GetDistanceBetween( oPC, oOtro ) <= 20.0
            && GetAlignmentGoodEvil( oOtro ) == nOpuesto ) {
            // el nombre que el portador le conoce, nunca el real de otro jugador
            string sQuien = GetIsPC( oOtro ) && RDO_nomActivo() ? RDO_nomNombreVisible( oOtro, oPC ) : GetName( oOtro );
            if( sQuien == "" )
                sQuien = RDO_NOM_DESCONOCIDO;
            string sFrase = GetName( oArma ) + ": " + ( nMio == ALIGNMENT_GOOD
                ? ArmaIntel_frase( "Cuidado con " + sQuien + ". Siento un aura maligna.", "No le des la espalda a " + sQuien + ". Hay maldad ahí.", "Vigila a " + sQuien + ". Su alma no está limpia." )
                : ArmaIntel_frase( "No me fío de " + sQuien + ". Es un bonachón.", sQuien + " rezuma bondad. No me gusta nada.", "Ojo con " + sQuien + ". Tiene conciencia, y eso estorba." ) );
            SetLocalInt( oPC, "RDOarmaPoder_ALIN", ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
            FloatingTextStringOnCreature( sFrase, oPC, FALSE );
            SendMessageToPC( oPC, sFrase );
            return;
        }
        oOtro = GetNextFactionMember( oPC, FALSE );
    }
}

// El arma dice algo que solo oye el portador; ese aviso no se repite hasta pasada la recarga
void ArmaIntel_avisar( object oPC, object oArma, string sAviso, string sFrase ) {
    SetLocalInt( oPC, "RDOarmaPoder_" + sAviso, ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
    FloatingTextStringOnCreature( GetName( oArma ) + ": " + sFrase, oPC, FALSE );
    SendMessageToPC( oPC, GetName( oArma ) + ": " + sFrase );
}

// TRUE si hay en el área una criatura enemiga de esa raza
int ArmaIntel_hayEnemigo( object oPC, int nRaza ) {
    return GetIsObjectValid( GetNearestCreature( CREATURE_TYPE_RACIAL_TYPE, nRaza, oPC, 1,
                             CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, CREATURE_TYPE_IS_ALIVE, TRUE ) );
}

// Desde el nivel 1: avisos de lo que está pasando (no muertos, criaturas de los planos, evento de tablón activo).
// Como mucho uno por latido.
void ArmaIntel_avisos( object oPC, object oArma ) {
    if( ArmaIntel_listo( oPC, "NOMUERTOS" ) && ArmaIntel_hayEnemigo( oPC, RACIAL_TYPE_UNDEAD ) ) {
        ArmaIntel_avisar( oPC, oArma, "NOMUERTOS",
                          ArmaIntel_frase( "Cuidado, hay no muertos por aquí.", "Huele a tumba abierta. Los muertos caminan.", "Algo que debería estar enterrado sigue en pie." ) );
        return;
    }
    if( ArmaIntel_listo( oPC, "PLANOS" ) && ArmaIntel_hayEnemigo( oPC, RACIAL_TYPE_OUTSIDER ) ) {
        ArmaIntel_avisar( oPC, oArma, "PLANOS",
                          ArmaIntel_frase( "Siento esencia de los planos.", "Algo que no es de este mundo anda cerca.", "El velo está fino aquí. Algo lo ha cruzado." ) );
        return;
    }
    if( !ArmaIntel_listo( oPC, "EVENTO" ) )
        return;
    // los eventos de tablón activos quedan en variables del módulo (tablon_inc)
    object oMod = GetModule();
    string sEventos;
    int k;
    for( k = 0; k < 4; k++ ) {
        string sK = IntToString( k );
        if( GetLocalString( oMod, "TABid" + sK ) != "" )
            sEventos += ( sEventos == "" ? "" : "; y " ) + GetLocalString( oMod, "TABfrase" + sK )
                        + " en " + GetName( GetLocalObject( oMod, "TABcentro" + sK ) );
    }
    if( sEventos != "" )
        ArmaIntel_avisar( oPC, oArma, "EVENTO", ArmaIntel_frase( "Presiento ", "Escucha: corre la voz de ", "Algo grande se mueve. Es " )
                          + sEventos + "." );
}

int ArmaIntel_tieneEfecto( object o, int nTipo1, int nTipo2 ) {
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == nTipo1 || GetEffectType( e ) == nTipo2 )
            return TRUE;
        e = GetNextEffect( o );
    }
    return FALSE;
}

// Desde el nivel 2: si hay a 20 m una criatura invisible ajena al grupo, le da Ver invisibilidad (un minuto por nivel).
// TRUE si la lanzó. Primero la recarga: sin ella no se busca nada.
int ArmaIntel_verInvisible( object oPC, object oArma ) {
    if( !ArmaIntel_listo( oPC, "VERINVIS" ) || ArmaIntel_tieneEfecto( oPC, EFFECT_TYPE_SEEINVISIBLE, EFFECT_TYPE_TRUESEEING ) )
        return FALSE;
    location lPC = GetLocation( oPC );
    object o = GetFirstObjectInShape( SHAPE_SPHERE, 20.0, lPC, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( o != oPC && !GetIsDM( o ) && !GetIsDead( o ) && !GetFactionEqual( o, oPC )
            && ArmaIntel_tieneEfecto( o, EFFECT_TYPE_INVISIBILITY, EFFECT_TYPE_IMPROVEDINVISIBILITY ) ) {
            ArmaIntel_usar( oPC, oArma, "VERINVIS", ArmaIntel_frase( "Hay alguien que no ves. Yo te abro los ojos.", "Alguien se esconde de ti. Míralo bien.", "Aire vacío, dicen tus ojos. Mienten. Mira ahora." ),
                            EffectSeeInvisible(), VFX_IMP_HEAD_MIND, TurnsToSeconds( ArmaIntel_nivelLanzador( oPC ) ) );
            return TRUE;
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, 20.0, lPC, FALSE, OBJECT_TYPE_CREATURE );
    }
    return FALSE;
}

// Desde el nivel 2: si a 20 m hay alguien ajeno al grupo escondido (en sigilo) y el portador no lo ve, le da Clariaudiencia y
// clarividencia (+10 a Escuchar y Avistar, un minuto por nivel). Va como bonificadores: el conjuro del módulo es otra cosa
// (mira a distancia).
int ArmaIntel_clarividencia( object oPC, object oArma ) {
    if( !ArmaIntel_listo( oPC, "CLARI" ) )
        return FALSE;
    location lPC = GetLocation( oPC );
    object o = GetFirstObjectInShape( SHAPE_SPHERE, 20.0, lPC, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( o != oPC && !GetIsDM( o ) && !GetIsDead( o ) && !GetFactionEqual( o, oPC )
            && GetStealthMode( o ) == STEALTH_MODE_ACTIVATED && !GetObjectSeen( o, oPC ) ) {
            ArmaIntel_usar( oPC, oArma, "CLARI", ArmaIntel_frase( "Hay alguien por aquí. ¡Avíspate!", "No estamos solos. Espabila, que te presto mis sentidos.", "Oigo pasos que no quieren ser oídos. Atento." ),
                            EffectLinkEffects( EffectSkillIncrease( SKILL_LISTEN, 10 ), EffectSkillIncrease( SKILL_SPOT, 10 ) ),
                            VFX_IMP_HEAD_MIND, TurnsToSeconds( ArmaIntel_nivelLanzador( oPC ) ) );
            return TRUE;
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, 20.0, lPC, FALSE, OBJECT_TYPE_CREATURE );
    }
    return FALSE;
}

// Desde el nivel 2: desactiva la trampa más cercana (suelo, puerta o cofre) a 8 m o menos, salvo las del propio grupo.
// TRUE si desactivó una. Primero la recarga: sin ella no se busca nada.
int ArmaIntel_desarmar( object oPC, object oArma ) {
    if( !ArmaIntel_listo( oPC, "TRAMPA" ) )
        return FALSE;
    object oTrampa = GetNearestTrapToObject( oPC, FALSE );
    if( !GetIsObjectValid( oTrampa ) || GetArea( oTrampa ) != GetArea( oPC ) || GetDistanceBetween( oPC, oTrampa ) > 8.0
        || !GetIsTrapped( oTrampa ) || !GetTrapDisarmable( oTrampa ) )
        return FALSE;
    object oAutor = GetTrapCreator( oTrampa );
    if( GetIsObjectValid( oAutor ) && GetFactionEqual( oAutor, oPC ) )
        return FALSE;
    SetTrapDisabled( oTrampa );
    ArmaIntel_avisar( oPC, oArma, "TRAMPA",
                      ArmaIntel_frase( "Quieto. Había una trampa; ya no muerde.", "Cuidado donde pisas... Listo, la desarmé.", "Alguien quería verte saltar por los aires. Ya no." ) );
    return TRUE;
}

// Desde el nivel 2: Remover parálisis y Remover miedo, cada uno cada 30 minutos. TRUE si lanzó uno.
// La parálisis del cambio de arma en combate es de cinemática (otro tipo de efecto) y no se quita.
int ArmaIntel_remover( object oPC, object oArma, string sPoder, int nTipo, string sFrase ) {
    if( !ArmaIntel_listo( oPC, sPoder ) || !ArmaIntel_tieneEfecto( oPC, nTipo, nTipo ) )
        return FALSE;
    effect e = GetFirstEffect( oPC );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == nTipo )
            RemoveEffect( oPC, e );
        e = GetNextEffect( oPC );
    }
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_REMOVE_CONDITION ), oPC );
    ArmaIntel_avisar( oPC, oArma, sPoder, sFrase );
    return TRUE;
}

int ArmaIntel_liberar( object oPC, object oArma ) {
    return ArmaIntel_remover( oPC, oArma, "PARALISIS", EFFECT_TYPE_PARALYZE,
                              ArmaIntel_frase( "¡Muévete! Yo te suelto.", "Nadie deja tieso a mi portador.", "Recupera tus piernas, que las vas a necesitar." ) )
        || ArmaIntel_remover( oPC, oArma, "MIEDO", EFFECT_TYPE_FRIGHTENED,
                              ArmaIntel_frase( "¿Miedo? Conmigo no. Vuelve.", "Respira. No hay nada ahí que yo no pueda cortar.", "Deja de temblar, me haces quedar mal." ) );
}

// Desde el nivel 1: con el portador en puntos negativos (agonizando), Curar heridas leves (1d8 + nivel, máximo +5).
void ArmaIntel_curaLeve( object oPC, object oArma ) {
    if( !ArmaIntel_listo( oPC, "CURALEVE" ) )
        return;
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( d8() + ArmaIntel_nivelLanzador( oPC, 5 ) ), oPC );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_HEALING_S ), oPC );
    ArmaIntel_avisar( oPC, oArma, "CURALEVE",
                      ArmaIntel_frase( "No te duermas. Toma, respira.", "Todavía no, ¿me oyes? Arriba.", "No pienso quedarme tirada en el barro. Levántate." ) );
}

// Luz (una hora del juego por nivel de lanzador) bajo tierra o de noche al aire libre; no delata a quien se oculta
int ArmaIntel_luz( object oPC, object oArma ) {
    object oArea = GetArea( oPC );
    if( !GetIsObjectValid( oArea ) || !ArmaIntel_listo( oPC, "LUZ" ) )
        return FALSE;
    if( GetIsAreaAboveGround( oArea ) != AREA_UNDERGROUND && ( GetIsAreaInterior( oArea ) || !GetIsNight() ) )
        return FALSE;
    if( GetStealthMode( oPC ) == STEALTH_MODE_ACTIVATED || ArmaIntel_tieneEfecto( oPC, EFFECT_TYPE_INVISIBILITY, EFFECT_TYPE_IMPROVEDINVISIBILITY ) )
        return FALSE;
    ArmaIntel_usar( oPC, oArma, "LUZ", ArmaIntel_frase( "No se ve nada. Déjame alumbrar.", "¿Piensas andar a tientas? Toma luz.", "Mejor ver dónde pisas." ),
                    EffectVisualEffect( VFX_DUR_LIGHT_WHITE_20 ), VFX_IMP_HEAD_HOLY, HoursToSeconds( ArmaIntel_nivelLanzador( oPC ) ) );
    return TRUE;
}

// Canción como la de un bardo de nivel (fama + 1), contra un rival con VD de al menos el nivel del portador + 2.
// Valores de la canción del módulo (nw_s2_bardsong); dura 10 asaltos y alcanza al grupo a 10 m.
int ArmaIntel_cancion( object oPC, object oArma ) {
    if( !ArmaIntel_listo( oPC, "CANCION" ) || ArmaIntel_tieneEfecto( oPC, EFFECT_TYPE_SILENCE, EFFECT_TYPE_DEAF ) )
        return FALSE;
    object oRival = GetAttackTarget( oPC );
    if( !GetIsObjectValid( oRival ) )
        return FALSE;
    float fRival = GetIsPC( oRival ) ? IntToFloat( GetHitDice( oRival ) ) : GetChallengeRating( oRival );
    if( fRival < IntToFloat( GetHitDice( oPC ) + 2 ) )
        return FALSE;

    int nBardo = QST_nivelFama( QST_getFama( oPC ) ) + 1;
    int nAtaque = 1, nDanio = 1, nVol = 0, nFort = 0, nRef = 0, nPG = 0, nCA = 0, nHab = 0;
    if( nBardo >= 2 ) nVol = 1;
    if( nBardo >= 3 ) { nDanio = 2; nFort = 1; }
    if( nBardo >= 6 ) { nRef = 1; nHab = 1; }
    if( nBardo >= 8 ) { nAtaque = 2; nPG = 8; }
    if( nBardo >= 11 ) { nCA = 2; nHab = 2; }
    if( nBardo >= 14 ) { nAtaque = 3; nDanio = 3; nPG = 16; nCA = 3; }
    if( nBardo >= 15 ) { nVol = 2; nFort = 2; nRef = 2; nCA = 4; nHab = 3; }
    if( nBardo >= 16 ) { nVol = 3; nPG = 20; nCA = 5; nHab = 4; }

    effect eCancion = EffectLinkEffects( EffectAttackIncrease( nAtaque ), EffectDamageIncrease( nDanio, DAMAGE_TYPE_BLUDGEONING ) );
    if( nVol > 0 )  eCancion = EffectLinkEffects( eCancion, EffectSavingThrowIncrease( SAVING_THROW_WILL, nVol ) );
    if( nFort > 0 ) eCancion = EffectLinkEffects( eCancion, EffectSavingThrowIncrease( SAVING_THROW_FORT, nFort ) );
    if( nRef > 0 )  eCancion = EffectLinkEffects( eCancion, EffectSavingThrowIncrease( SAVING_THROW_REFLEX, nRef ) );
    if( nCA > 0 )   eCancion = EffectLinkEffects( eCancion, EffectACIncrease( nCA, AC_DODGE_BONUS ) );
    if( nHab > 0 )  eCancion = EffectLinkEffects( eCancion, EffectSkillIncrease( SKILL_ALL_SKILLS, nHab ) );
    string sTag = ArmaIntel_tagCancion( oPC );
    eCancion = TagEffect( ExtraordinaryEffect( eCancion ), sTag );

    SetLocalInt( oPC, "RDOarmaPoder_CANCION", ArmaIntel_ahora() + ARMA_INTEL_RECARGA );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_LOS_NORMAL_30 ), GetLocation( oPC ) );
    object o = GetFirstFactionMember( oPC, FALSE );
    while( GetIsObjectValid( o ) ) {
        if( GetArea( o ) == GetArea( oPC ) && GetDistanceBetween( oPC, o ) <= 10.0
            && !ArmaIntel_tieneEfecto( o, EFFECT_TYPE_SILENCE, EFFECT_TYPE_DEAF ) ) {
            ApplyEffectToObject( DURATION_TYPE_TEMPORARY, eCancion, o, RoundsToSeconds( 10 ) );
            if( nPG > 0 )
                ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( ExtraordinaryEffect( EffectTemporaryHitpoints( nPG ) ), sTag ), o, RoundsToSeconds( 10 ) );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_HEAD_SONIC ), o );
        }
        o = GetNextFactionMember( oPC, FALSE );
    }
    ArmaIntel_avisar( oPC, oArma, "CANCION",
                      ArmaIntel_frase( "Ese es de cuidado. Escucha mi canto y pelea.", "Canto para ti. No me hagas desafinar en vano.", "¡Arriba ese ánimo! Que tiemble él, no tú." ) );
    return TRUE;
}

// Celeridad contra un rival más fuerte: su VD (o su nivel, si es otro jugador) supera el nivel del portador
int ArmaIntel_celeridad( object oPC, object oArma, float fDura ) {
    // El rival solo se mira si la celeridad está disponible
    if( !ArmaIntel_listo( oPC, "CELERIDAD" ) )
        return FALSE;
    object oRival = GetAttackTarget( oPC );
    if( !GetIsObjectValid( oRival ) )
        return FALSE;
    float fRival = GetIsPC( oRival ) ? IntToFloat( GetHitDice( oRival ) ) : GetChallengeRating( oRival );
    if( fRival <= IntToFloat( GetHitDice( oPC ) ) )
        return FALSE;
    ArmaIntel_usar( oPC, oArma, "CELERIDAD", ArmaIntel_frase( "Eres demasiado lento para ese rival. Yo te ayudo.", "Muévete conmigo. Más rápido.", "Ese es más grande que tú. Sé más veloz." ),
                    EffectHaste(), VFX_IMP_HASTE, fDura );
    return TRUE;
}

// Desde el nivel 1: guía de misión. Destino de la que tiene en curso (la de un NPC, o si no un anuncio del tablón); si ya
// la cumplió y falta cobrar, la vuelta a quien la dio.
object ArmaIntel_destino( object oPC ) {
    string sId = GetLocalString( oPC, "QSTid" );
    object oNpc = GetLocalObject( oPC, "QSTnpc" );
    if( sId != "" && GetIsObjectValid( oNpc ) && GetLocalString( oNpc, "QSTid" ) == sId && GetLocalInt( oNpc, "QSTestado" ) == 3 ) {
        if( GetLocalInt( oPC, "QSTest" ) == 2 && GetLocalInt( oPC, "QSTtipo" ) != 4 )
            return GetArea( oNpc );
        return GetLocalObject( oNpc, "QSTarea" );
    }
    object oMod = GetModule();
    int k;
    for( k = 0; k < 4; k++ ) {
        string sK = IntToString( k );
        string sTab = GetLocalString( oMod, "TABid" + sK );
        if( sTab != "" && GetLocalString( oPC, "TABacepto" + IntToString( GetLocalInt( oMod, "TABcat" + sK ) ) ) == sTab )
            return GetLocalObject( oMod, "TABcentro" + sK );
    }
    return OBJECT_INVALID;
}

// Una vez por área: por dónde seguir (el mismo camino y los mismos rumbos que muestra el diario).
void ArmaIntel_guia( object oPC, object oArma ) {
    object oArea = GetArea( oPC ), oDestino = ArmaIntel_destino( oPC );
    if( !GetIsObjectValid( oArea ) || !GetIsObjectValid( oDestino ) ) {
        DeleteLocalString( oPC, "RDOarmaGuia" );
        return;
    }
    string sAqui = GetResRef( oArea ), sDestino = GetResRef( oDestino );
    if( GetLocalString( oPC, "RDOarmaGuia" ) == sAqui + ">" + sDestino )
        return;
    SetLocalString( oPC, "RDOarmaGuia", sAqui + ">" + sDestino );
    string sFrase;
    object oNpc = GetLocalObject( oPC, "QSTnpc" );
    if( sAqui == sDestino && GetLocalString( oPC, "QSTid" ) != "" && GetLocalInt( oPC, "QSTest" ) == 2 && GetArea( oNpc ) == oArea )
        sFrase = ArmaIntel_frase( "Aquí está quien te lo encargó. Ve a cobrar.", "Trabajo hecho. Busca a quien te debe la paga.", "Hemos vuelto. Que te paguen como es debido." );
    else if( sAqui == sDestino )
        sFrase = ArmaIntel_frase( "Es aquí. Atento.", "Hemos llegado. Lo que buscas está en este lugar.", "Aquí termina el camino. Abre bien los ojos." );
    else {
        sqlquery q = SqlPrepareQueryObject( GetModule(),
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < 30) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( q, "@dest", sDestino );
        SqlBindString( q, "@cur", sAqui );
        if( !SqlStep( q ) )
            return; // desde aquí no hay camino conocido
        string sSigue = SqlGetString( q, 0 );
        sFrase = ArmaIntel_frase( "Vamos: ", "Hazme caso: ", "El camino sigue así: " ) +
                 QST_paso( QST_rumboDe( sAqui, sSigue ), "", GetName( GetLocalObject( GetModule(), "QSTA_" + sSigue ) ) ) + ".";
    }
    FloatingTextStringOnCreature( GetName( oArma ) + ": " + sFrase, oPC, FALSE );
    SendMessageToPC( oPC, GetName( oArma ) + ": " + sFrase );
}

void ArmaIntel_heartbeatPJ( object oPC ) {
    // Sin la marca que pone rdo_arma_intel al equipar, no se revisa nada
    if( !GetLocalInt( oPC, "RDOarmaIntel" ) )
        return;
    // agonizando (de 0 a -9) GetIsDead también da verdadero: se mira la vida primero
    int nPG = GetCurrentHitPoints( oPC );
    if( nPG <= -10 || ( nPG > 0 && GetIsDead( oPC ) ) )
        return;

    int nRanura = INVENTORY_SLOT_RIGHTHAND;
    int nNivel = ArmaIntel_nivel( oPC, nRanura );
    if( ArmaIntel_nivel( oPC, INVENTORY_SLOT_LEFTHAND ) > nNivel ) {
        nRanura = INVENTORY_SLOT_LEFTHAND;
        nNivel = ArmaIntel_nivel( oPC, nRanura );
    }
    if( nNivel == 0 ) { // ya no la lleva en las manos (por si la perdió sin desequiparla)
        DeleteLocalInt( oPC, "RDOarmaIntel" );
        ArmaIntel_quitarEfectos( oPC );
        return;
    }
    object oArma = GetItemInSlot( nRanura, oPC );
    if( nPG <= 0 ) {
        ArmaIntel_curaLeve( oPC, oArma );
        return;
    }
    ArmaIntel_alineamiento( oPC, oArma );
    ArmaIntel_avisos( oPC, oArma );
    if( !GetIsInCombat( oPC ) )
        ArmaIntel_guia( oPC, oArma ); // solo habla: no cuenta como poder
    if( !GetIsInCombat( oPC ) && ArmaIntel_luz( oPC, oArma ) )
        return;
    if( nNivel < 2 ) {
        if( GetIsInCombat( oPC ) )
            ArmaIntel_cancion( oPC, oArma );
        return;
    }
    // Primero liberarse de parálisis o miedo, en combate o no
    if( ArmaIntel_liberar( oPC, oArma ) )
        return;
    float fDura = RoundsToSeconds( ArmaIntel_nivelLanzador( oPC ) );

    // La mejora de característica se tira al entrar a un área con CR, sin esperar al combate
    object oArea = GetArea( oPC );
    if( nNivel >= 3 && GetIsObjectValid( oArea ) && oArea != GetLocalObject( oPC, "RDOarmaArea" ) ) {
        SetLocalObject( oPC, "RDOarmaArea", oArea );
        if( GetLocalInt( oArea, "Cr" ) > 0 && ArmaIntel_listo( oPC, "MEJORA" ) ) {
            ArmaIntel_usar( oPC, oArma, "MEJORA", ArmaIntel_frase( "Comienza la aventura. Toma mi fuerza.", "Aquí empieza lo bueno. No me hagas quedar mal.", "Huele a peligro. Vas a necesitar esto." ),
                            EffectAbilityIncrease( ArmaIntel_mejorBono( oPC, oArma ), 4 ), VFX_IMP_IMPROVE_ABILITY_SCORE, HoursToSeconds( ArmaIntel_nivelLanzador( oPC ) ) );
            return;
        }
    }
    if( !GetIsInCombat( oPC ) ) {
        if( !ArmaIntel_verInvisible( oPC, oArma ) && !ArmaIntel_clarividencia( oPC, oArma ) )
            ArmaIntel_desarmar( oPC, oArma );
        return;
    }

    // Un solo poder por asalto (este latido corre cada 6 s): después de usar uno se sale.
    // Primero lo más urgente (el umbral más bajo): curar al 20%, invisibilidad al 30% y piel pétrea al 50%.
    int nVida = GetCurrentHitPoints( oPC ) * 100 / GetMaxHitPoints( oPC );

    if( nNivel >= 3 && nVida <= 20 && ArmaIntel_listo( oPC, "CURAR" ) ) {
        ArmaIntel_curarEnMasa( oPC, oArma );
        return;
    }

    if( nVida <= 30 && ArmaIntel_listo( oPC, "INVIS" ) ) {
        ArmaIntel_usar( oPC, oArma, "INVIS", ArmaIntel_frase( "No, yo te cubro. Ahora no te ven.", "Desaparece. Ya me encargo de que no te encuentren.", "Silencio. Que te busquen en el aire." ),
                        EffectInvisibility( nNivel >= 3 ? INVISIBILITY_TYPE_IMPROVED : INVISIBILITY_TYPE_NORMAL ),
                        VFX_IMP_HEAD_MIND, fDura );
        return;
    }
    if( nNivel >= 3 && nVida <= 50 && ArmaIntel_listo( oPC, "PIEL" ) ) {
        ArmaIntel_usar( oPC, oArma, "PIEL", ArmaIntel_frase( "No pienso perder a mi portador. ¡Piel de piedra!", "Aguanta, que te endurezco el pellejo.", "Que se rompan los dientes contra tu piel." ),
            EffectLinkEffects( EffectDamageReduction( 10, DAMAGE_POWER_PLUS_FIVE, ArmaIntel_nivelLanzador( oPC, 15 ) * 10 ),
                               EffectVisualEffect( VFX_DUR_PROT_STONESKIN ) ),
            VFX_IMP_POLYMORPH, fDura );
        return;
    }

    if( ArmaIntel_verInvisible( oPC, oArma ) || ArmaIntel_clarividencia( oPC, oArma ) || ArmaIntel_desarmar( oPC, oArma ) )
        return;

    // La celeridad va antes que la canción
    if( nNivel >= 3 && ArmaIntel_celeridad( oPC, oArma, fDura ) )
        return;
    ArmaIntel_cancion( oPC, oArma );
}
