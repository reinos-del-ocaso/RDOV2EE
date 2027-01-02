// qst_cul_inc - El ritual de los sectarios (12/2026). Incluido al final de qst_inc, después de qst_tes_inc. Prefijo CUL_.
//
// 1 % al entrar a un mapa exterior con spawn (mismas condiciones que el grupo de mercenarios), una vez por semana real por PJ.
// Cinco sectarios en pentagrama, del nivel del PJ que lo dispara (el nivel queda fijo). Cuando alguien se acerca, se lanzan
// Rayo de energía negativa en estrella, de a uno (lanzamiento real: se puede contrarrestar); cada haz queda encendido.
// El hechizo no hace nada (rdo_spellhook lo corta). Si alguien los ataca, hechiza o corta un rayo, o si el ritual falla
// solo (10 %), explotan y queda un amuleto. Si lo completan, sale un demonio (CR nivel+2) o un portal que arrastra al infierno.
// Infierno (área rdo_infierno): oleadas de demonios. Si las dos primeras caen en menos de 60 s, la tercera es el jefe y al morir
// el portal se abre (se puede salir o seguir hasta la quinta). Tras la quinta, el portal los devuelve. El botín de todo lo
// que se mata se junta y aparece en un cofre al volver.
// Variables por PJ (campaña rdo_culto): "culto" = vio el ritual terminar o cortarse, "interrumpio" = lo cortó.
// Debug: /quest 13 (sub 1 el ritual falla, 2 sale demonio, 3 sale portal, 4 da un amuleto).

#include "rdo_lugar_inc"

const int    CUL_PROB    = 1;
const int    CUL_ENFRIA  = 604800;  // una semana real
const int    CUL_FALLA   = 10;      // % de que el ritual falle solo
const float  CUL_RADIO   = 4.0;    // la estrella queda a 7,6 m: dentro del alcance del rayo
const float  CUL_VER     = 22.0;    // empieza cuando alguien está así de cerca
const int    CUL_ESPERA  = 8;       // segundos de cántico antes del primer rayo
const int    CUL_PLAZO_RITUAL = 45; // desde el cántico; si no se completó (dura unos 28 s), mueren
const int    CUL_RAPIDA  = 60;      // una oleada "rápida" cae antes de esto
const int    CUL_SIGUE   = 10;      // pausa entre oleadas
const int    CUL_PLAZO   = 150;     // si no limpian la oleada, llega la siguiente
const string CUL_DB      = "rdo_culto";
const string CUL_AREA    = "rdo_infierno";
const float  CUL_DESNIVEL = 0.2;   // diferencia de altura máxima entre los sectarios y el centro (m)
const int    CUL_LIMITE  = 720;    // a los 12 minutos de entrar, el portal los expulsa y se limpia el infierno

// ---------------------------------------------------------------- común

object CUL_infierno() {
    return GetObjectByTag( CUL_AREA );
}

int CUL_ocupado() {
    object h = CUL_infierno();
    return !GetIsObjectValid( h ) || GetLocalString( h, "INFid" ) != "";
}

void CUL_marcar( object pc, string sVar ) {
    if( GetIsPC( pc ) && !GetIsDM( pc ) )
        SetCampaignInt( CUL_DB, sVar, TRUE, pc );
}

void CUL_marcarCercanos( object area, location l ) {
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && GetDistanceBetweenLocations( GetLocation( m ), l ) < 45.0 )
            CUL_marcar( m, "culto" );
        m = GetNextPC();
    }
}

int CUL_nivel( object pc ) {
    int n = QST_nivelPj( pc );
    return n < 1 ? 1 : ( n > 40 ? 40 : n );
}

object CUL_crear( object area, int nTipo, int nCr, int nMin, int nMax, location l ) {
    SetLocalInt( area, "CULtipo", nTipo );
    SetLocalInt( area, "CULcr", nCr );
    SetLocalInt( area, "CULmin", nMin );
    SetLocalInt( area, "CULmax", nMax );
    SetLocalLocation( area, "CULloc", l );
    DeleteLocalObject( area, "CULnuevo" );
    ExecuteScript( "qst_cul_spawn", area );
    object e = GetLocalObject( area, "CULnuevo" );
    if( !GetIsObjectValid( e ) ) {
        WriteTimestampedLogEntry( "QST: culto: no salio una criatura de CR " + IntToString( nMin ) + "-" + IntToString( nMax ) );
        return e;
    }
    SetLootable( e, FALSE );
    TakeGoldFromCreature( GetGold( e ), e, TRUE );
    object i = GetFirstItemInInventory( e );
    while( GetIsObjectValid( i ) ) {
        SetDroppableFlag( i, FALSE );
        i = GetNextItemInInventory( e );
    }
    int s;
    for( s = 0; s < NUM_INVENTORY_SLOTS; s++ ) {
        object eq = GetItemInSlot( s, e );
        if( GetIsObjectValid( eq ) )
            SetDroppableFlag( eq, FALSE );
    }
    return e;
}

location CUL_punto( location lCentro, float fDist, float fAng ) {
    location l = QST_ubicCerca( lCentro, fDist, fAng );
    vector v = GetPositionFromLocation( l );
    v.z = GetGroundHeight( l );
    return Location( GetAreaFromLocation( l ), v, fAng + 180.0 );
}

void CUL_vfx( int nVfx, location l ) {
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( nVfx ), l );
}

void CUL_amuleto( location l, int nNivel ) {
    object a = CreateObject( OBJECT_TYPE_ITEM, "amuleto_culto", l );
    if( !GetIsObjectValid( a ) )
        return;
    SetLocalInt( a, "CULnivel", nNivel );
    SetIdentified( a, TRUE );
}

// ---------------------------------------------------------------- la escena exterior

object CUL_sectario( object area, int i ) {
    return GetLocalObject( area, "CULs" + IntToString( i ) );
}

void CUL_limpiar( object area ) {
    int i;
    for( i = 0; i < 5; i++ ) {
        ASE_borrar( CUL_sectario( area, i ) );
        DeleteLocalObject( area, "CULs" + IntToString( i ) );
    }
    DeleteLocalInt( area, "CULfase" );
    DeleteLocalInt( area, "CULpaso" );
    DeleteLocalInt( area, "CULroto" );
    DeleteLocalInt( area, "CULt" );
    DeleteLocalInt( area, "CULsolo" );
    DeleteLocalInt( area, "CULsub" );
    DeleteLocalInt( area, "CULedad" );
    DeleteLocalString( area, "CULid" );
}

void CUL_liberarZona( object area, string sId ) {
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, TRUE );
}

void CUL_explotar( object area ) {
    location c = GetLocalLocation( area, "CULcentro" );
    CUL_vfx( VFX_FNF_LOS_EVIL_20, c );
    int i;
    for( i = 0; i < 5; i++ ) {
        object s = CUL_sectario( area, i );
        if( !GetIsObjectValid( s ) || GetIsDead( s ) )
            continue;
        location l = GetLocation( s );
        CUL_vfx( VFX_COM_CHUNK_RED_LARGE, l );
        CUL_vfx( VFX_COM_CHUNK_BONE_MEDIUM, l );
        SetPlotFlag( s, FALSE );
        SetImmortal( s, FALSE );
        AssignCommand( s, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, SupernaturalEffect( EffectDeath( TRUE, FALSE ) ), s );
        DestroyObject( s, 2.0 );
    }
    CUL_amuleto( c, GetLocalInt( area, "CULnivel" ) );
}

// el ritual se corta (culpable puede no ser válido: falló solo)
void CUL_fallar( object area, object culpable ) {
    if( GetLocalInt( area, "CULfase" ) >= 4 )
        return;
    SetLocalInt( area, "CULfase", 4 );
    string sId = GetLocalString( area, "CULid" );
    location c = GetLocalLocation( area, "CULcentro" );
    CUL_marcarCercanos( area, c );
    if( GetIsObjectValid( culpable ) ) {
        while( GetIsObjectValid( GetMaster( culpable ) ) )
            culpable = GetMaster( culpable );
        CUL_marcar( culpable, "culto" );
        CUL_marcar( culpable, "interrumpio" );
    }
    int i;
    for( i = 0; i < 5; i++ ) {
        object s = CUL_sectario( area, i );
        if( GetIsObjectValid( s ) && !GetIsDead( s ) ) {
            AssignCommand( s, ClearAllActions( TRUE ) );
            AssignCommand( s, SpeakString( QST_alAzar( "¡AAAAH! ¡Algo va mal!|¡No! ¡El círculo se rompe!|¡Detenedlo! ¡Me quema!|¡AAAGH!" ) ) );
        }
    }
    DelayCommand( 1.5, CUL_explotar( area ) );
    AssignCommand( area, DelayCommand( 60.0, CUL_liberarZona( area, sId ) ) );
}

// ---- portal o demonio

void CUL_infPulso( string sId );
void CUL_arrastrar( object area, location lPortal, int nNivel, object oSolo, object oLector = OBJECT_INVALID );

void CUL_portalFuera( object area, location c, int nNivel, object oSolo, object oLector = OBJECT_INVALID ) {
    object p = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_portal", c, FALSE, "CULportalFuera" );
    SetPlotFlag( p, TRUE );
    SetUseableFlag( p, FALSE );
    DelayCommand( 2.0, AssignCommand( p, SpeakString( "*El portal es inestable, parece que está juntando energía.*" ) ) );
    DelayCommand( 6.0, CUL_arrastrar( area, c, nNivel, oSolo, oLector ) );
    DestroyObject( p, 10.0 );
}

void CUL_completar( object area ) {
    SetLocalInt( area, "CULfase", 4 );
    string sId = GetLocalString( area, "CULid" );
    location c = GetLocalLocation( area, "CULcentro" );
    int nNivel = GetLocalInt( area, "CULnivel" );
    int nSub = GetLocalInt( area, "CULsub" );
    CUL_marcarCercanos( area, c );
    CUL_vfx( VFX_FNF_LOS_EVIL_20, c );
    CUL_vfx( VFX_FNF_SUMMON_GATE, c );
    int i;
    for( i = 0; i < 5; i++ ) {
        object s = CUL_sectario( area, i );
        if( GetIsObjectValid( s ) ) {
            SetPlotFlag( s, FALSE );
            DestroyObject( s, 0.5 );
        }
    }
    int bPortal = nSub == 3 || ( nSub != 2 && Random( 2 ) );
    if( bPortal && CUL_ocupado() )
        bPortal = FALSE;
    if( bPortal ) {
        DelayCommand( NIN_SEG_DEMONIO, CUL_portalFuera( area, c, nNivel, OBJECT_INVALID ) );
        AssignCommand( area, DelayCommand( 30.0, CUL_liberarZona( area, sId ) ) );
    } else
        DelayCommand( NIN_SEG_DEMONIO, ExecuteScript( "qst_cul_demonio", area ) );
}

// (script qst_cul_demonio) el demonio que sale afuera: botín normal de jefe
void CUL_demonio( object area ) {
    location c = GetLocalLocation( area, "CULcentro" );
    int nNivel = GetLocalInt( area, "CULnivel" );
    int nCr = nNivel + 2 > 40 ? 40 : nNivel + 2;
    object d = CUL_crear( area, 1, nNivel, nCr, nCr, c );
    if( !GetIsObjectValid( d ) )
        return;
    CUL_vfx( VFX_FNF_SMOKE_PUFF, c );
    SetLocalInt( d, "Boss", 1 );
    ChangeToStandardFaction( d, STANDARD_FACTION_HOSTILE );
    SetLocalObject( area, "CULdemonio", d );
    SetLocalInt( area, "CULfase", 5 );
}

// ---- pulso de la escena

void CUL_rayo( object area, int nPaso ) {
    // estrella: 0, 2, 4, 1, 3 y vuelve a 0
    object s = CUL_sectario( area, ( nPaso * 2 ) % 5 );
    object t = CUL_sectario( area, ( nPaso * 2 + 2 ) % 5 );
    DeleteLocalInt( s, "CULlanzo" );
    AssignCommand( s, ClearAllActions( TRUE ) );
    AssignCommand( s, ActionCastSpellAtObject( SPELL_NEGATIVE_ENERGY_RAY, t, METAMAGIC_ANY, TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, FALSE ) );
}

void CUL_haz( object area, int nPaso ) {
    object s = CUL_sectario( area, ( nPaso * 2 ) % 5 );
    object t = CUL_sectario( area, ( nPaso * 2 + 2 ) % 5 );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, TagEffect( EffectBeam( VFX_BEAM_EVIL, s, BODY_NODE_HAND ), "CULhaz" ), t );
}

void CUL_pulso( string sId ) {
    object area = OBJECT_SELF;
    if( GetLocalString( area, "CULid" ) != sId )
        return;
    int nFase = GetLocalInt( area, "CULfase" );
    int bPjs = Area_isAPjInside( area );
    SetLocalInt( area, "CULsolo", bPjs ? 0 : GetLocalInt( area, "CULsolo" ) + 1 );
    if( GetLocalInt( area, "CULsolo" ) >= 60 || ( nFase >= 4 && GetLocalString( area, "QSTid" ) != sId ) ) {
        CUL_limpiar( area );
        CUL_liberarZona( area, sId );
        return;
    }
    if( nFase == 5 ) {
        object d = GetLocalObject( area, "CULdemonio" );
        if( !GetIsObjectValid( d ) || GetIsDead( d ) ) {
            SetLocalInt( area, "CULfase", 4 );
            AssignCommand( area, DelayCommand( 60.0, CUL_liberarZona( area, sId ) ) );
        }
    }
    if( nFase >= 1 && nFase <= 3 ) {
        location c = GetLocalLocation( area, "CULcentro" );
        SetLocalInt( area, "CULedad", GetLocalInt( area, "CULedad" ) + 1 );
        int i;
        for( i = 0; i < 5; i++ ) {
            object s = CUL_sectario( area, i );
            // los primeros segundos no cuentan: el spawn todavía ajusta la vida
            if( !GetIsObjectValid( s ) || GetIsDead( s ) || ( GetLocalInt( area, "CULedad" ) > 3 && GetCurrentHitPoints( s ) < GetLocalInt( s, "CULhp" ) ) )
                SetLocalInt( area, "CULroto", TRUE );
            SetLocalInt( s, "CULhp", GetCurrentHitPoints( s ) );
        }
        if( GetLocalInt( area, "CULroto" ) ) {
            CUL_fallar( area, GetLocalObject( area, "CULculpable" ) );
            DelayCommand( 1.0, CUL_pulso( sId ) );
            return;
        }
        // cualquier cosa que lo haya trabado: no se completó a tiempo
        if( nFase >= 2 && QST_ahora() > GetLocalInt( area, "CULplazo" ) ) {
            CUL_fallar( area, OBJECT_INVALID );
            DelayCommand( 1.0, CUL_pulso( sId ) );
            return;
        }
        int t = GetLocalInt( area, "CULt" ) + 1;
        if( nFase == 1 ) {
            object m = GetFirstPC();
            while( GetIsObjectValid( m ) ) {
                if( GetArea( m ) == area && !GetIsDM( m ) && !GetIsDead( m ) && GetDistanceBetweenLocations( GetLocation( m ), c ) <= CUL_VER ) {
                    SetLocalInt( area, "CULfase", 2 );
                    SetLocalInt( area, "CULplazo", QST_ahora() + CUL_PLAZO_RITUAL );
                    t = 0;
                    AssignCommand( CUL_sectario( area, 0 ), SpeakString( "*Los encapuchados empiezan un cántico grave, mirando al centro del círculo.*" ) );
                    break;
                }
                m = GetNextPC();
            }
        } else if( nFase == 2 && t >= CUL_ESPERA ) {
            SetLocalInt( area, "CULfase", 3 );
            SetLocalInt( area, "CULpaso", 0 );
            t = 0;
        } else if( nFase == 3 ) {
            int nPaso = GetLocalInt( area, "CULpaso" );
            if( t == 1 ) {
                if( nPaso == GetLocalInt( area, "CULfallaEn" ) ) {
                    CUL_fallar( area, OBJECT_INVALID );
                } else
                    CUL_rayo( area, nPaso );
            } else if( t == 4 ) {
                object s = CUL_sectario( area, ( nPaso * 2 ) % 5 );
                if( !GetLocalInt( s, "CULlanzo" ) ) { // contrarrestado o interrumpido
                    object m = GetFirstPC();
                    object culpable = OBJECT_INVALID;
                    while( GetIsObjectValid( m ) ) {
                        if( GetArea( m ) == area && GetActionMode( m, ACTION_MODE_COUNTERSPELL ) )
                            culpable = m;
                        m = GetNextPC();
                    }
                    WriteTimestampedLogEntry( "QST: culto: rayo sin lanzar en " + GetName( area ) );
                    CUL_fallar( area, culpable );
                } else {
                    CUL_haz( area, nPaso );
                    SetLocalInt( area, "CULpaso", nPaso + 1 );
                    t = 0;
                    if( nPaso + 1 >= 5 )
                        CUL_completar( area );
                }
            }
        }
        SetLocalInt( area, "CULt", t );
    }
    DelayCommand( 1.0, CUL_pulso( sId ) );
}

// (12/2026) giro del pentagrama con los cinco puntos a la altura del centro; -1 si el lugar no es parejo
float CUL_giro( location c ) {
    float fSuelo = GetGroundHeight( c );
    int r, i;
    for( r = 0; r < 9; r++ ) {
        int bOk = TRUE;
        for( i = 0; i < 5 && bOk; i++ )
            bOk = fabs( GetGroundHeight( CUL_punto( c, CUL_RADIO, IntToFloat( r * 8 + i * 72 ) ) ) - fSuelo ) <= CUL_DESNIVEL;
        if( bOk )
            return IntToFloat( r * 8 );
    }
    return -1.0;
}

void CUL_montar( object pc, int nSub ) {
    object area = OBJECT_SELF;
    if( GetArea( pc ) != area || GetLocalString( area, "CULid" ) != "" || !QST_areaLibre( area ) )
        return;
    if( !ASE_buscarLugar( area, pc ) ) {
        QST_dbg( pc, "culto: no hay un lugar parejo para el pentagrama" );
        return;
    }
    location c = GetLocalLocation( area, "ASElugar" );
    float fGiro = CUL_giro( c );
    if( fGiro < 0.0 ) {
        QST_dbg( pc, "culto: el suelo no está a la misma altura para los cinco" );
        return;
    }
    // sin enemigos cerca: se meterían con los sectarios
    object e = GetFirstObjectInArea( area );
    while( GetIsObjectValid( e ) ) {
        if( GetObjectType( e ) == OBJECT_TYPE_CREATURE && !GetIsDead( e ) && GetIsEnemy( e, pc ) && GetDistanceBetweenLocations( GetLocation( e ), c ) < 30.0 )
            return;
        e = GetNextObjectInArea( area );
    }
    int nNivel = CUL_nivel( pc );
    if( !TES_tomarZona( area, nNivel ) )
        return;
    DeleteLocalString( area, "TESid" );
    string sId = GetLocalString( area, "QSTid" );
    SetLocalString( area, "CULid", sId );
    SetLocalLocation( area, "CULcentro", c );
    SetLocalInt( area, "CULnivel", nNivel );
    SetLocalInt( area, "CULsub", nSub );
    SetLocalInt( area, "CULfallaEn", nSub == 1 || ( nSub == 0 && Random( 100 ) < CUL_FALLA ) ? Random( 5 ) : -1 );
    DeleteLocalObject( area, "CULculpable" );
    int i;
    for( i = 0; i < 5; i++ ) {
        location l = CUL_punto( c, CUL_RADIO, fGiro + IntToFloat( i * 72 ) );
        object s = CUL_crear( area, 0, nNivel, nNivel, nNivel, l );
        if( !GetIsObjectValid( s ) ) {
            CUL_limpiar( area );
            CUL_liberarZona( area, sId );
            return;
        }
        SetLocalObject( area, "CULs" + IntToString( i ), s );
        SetLocalInt( s, "CULsectario", TRUE );
        SetLocalInt( s, "SPCsinPremio", TRUE );
        SetLocalInt( s, "SPCsinBotin", TRUE );
        SetLocalInt( s, RS_isCleanExempt_VN, TRUE );
        SetName( s, GetGender( s ) == GENDER_FEMALE ? "Sectaria" : "Sectario" );
        ChangeToStandardFaction( s, STANDARD_FACTION_MERCHANT );
        int nEv;
        for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
            SetEventScript( s, nEv, "" );
        SetEventScript( s, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "qst_cul_ev" );
        SetEventScript( s, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "qst_cul_ev" );
        SetEventScript( s, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "qst_cul_ev" );
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectDamageImmunityIncrease( DAMAGE_TYPE_NEGATIVE, 100 ) ), s );
        ApplyEffectToObject( DURATION_TYPE_PERMANENT, SupernaturalEffect( EffectImmunity( IMMUNITY_TYPE_NEGATIVE_LEVEL ) ), s );
        DelayCommand( 0.5, AssignCommand( s, ClearAllActions( TRUE ) ) );
        DelayCommand( 0.6, AssignCommand( s, JumpToLocation( l ) ) );
    }
    SetLocalInt( area, "CULfase", 1 );
    SetCampaignInt( CUL_DB, "espera", QST_ahora() + CUL_ENFRIA, pc );
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area )
            SetCampaignInt( CUL_DB, "espera", QST_ahora() + CUL_ENFRIA, m );
        m = GetNextFactionMember( pc, TRUE );
    }
    DelayCommand( 1.0, CUL_pulso( sId ) );
}

int CUL_areaSirve( object area ) {
    return GetLocalInt( area, RS_crArea_PN ) >= 1 && GetLocalString( area, RS_sge_PN ) != "" && !GetIsAreaInterior( area )
        && GetIsAreaAboveGround( area ) && !GetLocalInt( area, "QSTciudad" ) && !GetLocalInt( area, "seguro" )
        && GetLocalString( area, "QSTid" ) == "" && GetLocalString( area, "TABid" ) == "" && !GetLocalInt( area, "QSTsolo" )
        && !GetIsObjectValid( GetLocalObject( area, "MERlider" ) ) && !AMB_esRuta( area );
}

// Entrada de un PJ a un área con spawn (qst_nino_enter).
void CUL_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 13, 13 ) || !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDead( pc ) || !CUL_areaSirve( area ) )
        return;
    if( GetCampaignInt( CUL_DB, "espera", pc ) > QST_ahora() || Random( 100 ) >= CUL_PROB )
        return;
    CUL_montar( pc, 0 ); // antes del spawn del área: la zona queda sin enemigos
}

// ---------------------------------------------------------------- el infierno

// punto parejo lo más cerca posible del centro del área
location CUL_medio( object h ) {
    float fCx = GetAreaSize( AREA_WIDTH, h ) * 5.0, fCy = GetAreaSize( AREA_HEIGHT, h ) * 5.0;
    object wp = GetFirstObjectInArea( h );
    while( GetIsObjectValid( wp ) && GetObjectType( wp ) != OBJECT_TYPE_WAYPOINT )
        wp = GetNextObjectInArea( h );
    float fBase = GetIsObjectValid( wp ) ? GetGroundHeight( GetLocation( wp ) ) : 0.0;
    int d, a, k;
    for( d = 0; d <= 30; d += 2 ) {
        for( a = 0; a < 360; a += 30 ) {
            vector v = Vector( fCx + cos( IntToFloat( a ) ) * d, fCy + sin( IntToFloat( a ) ) * d, fBase );
            location l = Location( h, v, 0.0 );
            v.z = GetGroundHeight( l );
            int bOk = ASE_puntoBueno( l, v.z, 1.0 );
            for( k = 0; k < 8 && bOk; k++ )
                bOk = ASE_puntoBueno( QST_ubicCerca( l, 5.0, IntToFloat( k * 45 ) ), v.z, 1.0 );
            if( bOk )
                return Location( h, v, 0.0 );
        }
    }
    return GetIsObjectValid( wp ) ? GetLocation( wp ) : Location( h, Vector( fCx, fCy, 0.0 ), 0.0 );
}

location CUL_alrededorInf( location c, float fMin, float fMax ) {
    int i;
    for( i = 0; i < 20; i++ ) {
        location l = CUL_punto( c, fMin + IntToFloat( Random( FloatToInt( fMax - fMin ) + 1 ) ), IntToFloat( Random( 360 ) ) );
        if( ASE_puntoBueno( l, GetPositionFromLocation( c ).z, 1.0 ) )
            return l;
    }
    return CUL_punto( c, 2.0, IntToFloat( Random( 360 ) ) );
}

void CUL_aviso( object h, string s ) {
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == h ) {
            FloatingTextStringOnCreature( s, m, FALSE );
            SendMessageToPC( m, s );
        }
        m = GetNextPC();
    }
}

void CUL_volver( object pc ) {
    location l = GetCampaignLocation( CUL_DB, "vuelta", pc );
    if( !GetIsObjectValid( GetAreaFromLocation( l ) ) || GetAreaFromLocation( l ) == CUL_infierno() )
        l = GetStartingLocation();
    DeleteLocalLocation( pc, RDO_LUGAR_INF );
    AssignCommand( pc, ClearAllActions( TRUE ) );
    AssignCommand( pc, JumpToLocation( l ) );
    DelayCommand( 1.5, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_UNSUMMON ), pc ) );
}

void CUL_cofreCaducar( object c ) {
    if( !GetIsObjectValid( c ) )
        return;
    object i = GetFirstItemInInventory( c );
    while( GetIsObjectValid( i ) ) {
        DestroyObject( i );
        i = GetNextItemInInventory( c );
    }
    SetPlotFlag( c, FALSE );
    DestroyObject( c, 0.5 );
}

void CUL_liberarBotin( object c ) {
    object i = GetFirstItemInInventory( c );
    while( GetIsObjectValid( i ) ) {
        CIB_cancelarReserva( i );
        i = GetNextItemInInventory( c );
    }
}

// cofre humeante con todo lo que soltaron los demonios
void CUL_cofre( object saco, location l ) {
    if( !GetIsObjectValid( saco ) || !GetIsObjectValid( GetFirstItemInInventory( saco ) ) )
        return;
    object c = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_chest1", l, FALSE, "CULcofre" );
    SetPlotFlag( c, TRUE );
    SetUseableFlag( c, TRUE );
    SetName( c, "Cofre humeante" );
    SetLocalInt( c, "NW_DO_ONCE", TRUE );
    object i = GetFirstItemInInventory( saco );
    while( GetIsObjectValid( i ) ) {
        CopyItem( i, c, TRUE );
        DestroyObject( i );
        i = GetNextItemInInventory( saco );
    }
    CUL_vfx( VFX_FNF_SMOKE_PUFF, l );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, EffectVisualEffect( VFX_DUR_SMOKE ), c );
    AssignCommand( c, DelayCommand( 100.0, CUL_liberarBotin( c ) ) );
    AssignCommand( GetModule(), DelayCommand( 900.0, CUL_cofreCaducar( c ) ) );
}

void CUL_infFin( object h, int bEstallido ) {
    location lCofre = GetLocalLocation( h, "INFcofre" );
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == h && !GetIsDM( m ) && !GetIsDead( m ) ) {
            if( bEstallido ) {
                FloatingTextStringOnCreature( "¡El portal estalla y te arrastra de vuelta!", m, FALSE );
                SendMessageToPC( m, "¡El portal estalla y te arrastra de vuelta!" );
            }
            CUL_volver( m );
        }
        m = GetNextPC();
    }
    int i;
    for( i = 0; i < GetLocalInt( h, "INFn" ); i++ ) {
        ASE_borrar( GetLocalObject( h, "INFd" + IntToString( i ) ) );
        DeleteLocalObject( h, "INFd" + IntToString( i ) );
    }
    // los cuerpos y lo que haya quedado en el suelo vuelven con ellos
    object o = GetFirstObjectInArea( h );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_ITEM ) {
            CopyObject( o, lCofre, OBJECT_INVALID, "", TRUE );
            DestroyObject( o );
        }
        o = GetNextObjectInArea( h );
    }
    object saco = GetLocalObject( h, "INFsaco" );
    DelayCommand( 2.0, CUL_cofre( saco, lCofre ) );
    ASE_borrar( GetLocalObject( h, "INFportal" ) );
    DestroyObject( saco, 4.0 );
    DeleteLocalString( h, "INFid" );
    DeleteLocalInt( h, "INFoleada" );
    DeleteLocalInt( h, "INFn" );
    DeleteLocalInt( h, "INFt" );
    DeleteLocalInt( h, "INFlimpia" );
    DeleteLocalInt( h, "INFrapidas" );
    DeleteLocalInt( h, "INFjefe" );
    DeleteLocalInt( h, "INFabierto" );
    DeleteLocalInt( h, "INFseg" );
}

// la punta del mapa: se avanza desde el centro en línea recta mientras haya suelo, así se puede volver corriendo
location CUL_punta( location c ) {
    vector vC = GetPositionFromLocation( c );
    location lLejos = c, lElegida = c;
    float fLejos = 0.0;
    int i, nVistos = 0;
    for( i = 0; i < 24; i++ ) {
        float fAng = IntToFloat( i * 15 );
        location l = c;
        float d;
        for( d = 2.0; d < 90.0; d += 2.0 ) {
            location sig = QST_ubicCerca( c, d, fAng );
            if( !ASE_puntoBueno( sig, vC.z, 1.0 ) )
                break;
            l = sig;
        }
        d -= 2.0;
        if( d > fLejos ) {
            fLejos = d;
            lLejos = l;
        }
        if( d >= 20.0 && Random( ++nVistos ) == 0 )
            lElegida = l;
    }
    return nVistos ? lElegida : lLejos;
}

object CUL_presa( object h ) {
    int n = 0;
    object elegido = OBJECT_INVALID, m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == h && !GetIsDM( m ) && !GetIsDead( m ) && Random( ++n ) == 0 )
            elegido = m;
        m = GetNextPC();
    }
    return elegido;
}

// mientras corre no tiene IA: al llegar cerca (o si lo atacan, o se traba) recupera la suya y pelea
void CUL_llegar( object d ) {
    if( !GetLocalInt( d, "CULcorre" ) )
        return;
    DeleteLocalInt( d, "CULcorre" );
    int nEv;
    for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ )
        SetEventScript( d, nEv, GetLocalString( d, "CULev" + IntToString( nEv ) ) );
    AssignCommand( d, ClearAllActions( TRUE ) );
    object pc = GetLocalObject( d, "CULpresa" );
    if( GetIsObjectValid( pc ) && !GetIsDead( pc ) )
        RDO_pelear( d, pc );
}

void CUL_correr( object h, object d ) {
    object pc = GetLocalObject( d, "CULpresa" );
    if( !GetIsObjectValid( pc ) || GetIsDead( pc ) || GetArea( pc ) != h ) {
        pc = CUL_presa( h );
        SetLocalObject( d, "CULpresa", pc );
        if( !GetIsObjectValid( pc ) )
            return;
    }
    vector v = GetPosition( d );
    vector vAntes = Vector( GetLocalFloat( d, "CULx" ), GetLocalFloat( d, "CULy" ), v.z );
    int nQuieto = 0;
    if( VectorMagnitude( v - vAntes ) < 0.5 )
        nQuieto = GetLocalInt( d, "CULquieto" ) + 1;
    SetLocalFloat( d, "CULx", v.x );
    SetLocalFloat( d, "CULy", v.y );
    SetLocalInt( d, "CULquieto", nQuieto );
    if( GetDistanceBetween( d, pc ) <= 7.0 || GetIsInCombat( d ) || GetCurrentHitPoints( d ) < GetLocalInt( d, "CULhp" ) || nQuieto >= 5 ) {
        CUL_llegar( d );
        return;
    }
    SetLocalInt( d, "CULhp", GetCurrentHitPoints( d ) );
    if( GetCurrentAction( d ) != ACTION_MOVETOPOINT || nQuieto >= 2 ) {
        AssignCommand( d, ClearAllActions( TRUE ) );
        AssignCommand( d, ActionForceMoveToObject( pc, TRUE, 2.0, 30.0 ) );
    }
}

void CUL_infDemonio( object h, int nCr, int nMin, int nMax, int bJefe ) {
    location c = GetLocalLocation( h, "INFmedio" );
    location l = CUL_punta( c );
    object d = CUL_crear( h, 1, nCr, nMin, nMax, l );
    if( !GetIsObjectValid( d ) )
        return;
    SetLocalInt( d, "CULbicho", TRUE ); // su botín va al cofre (spc_cre_ondeath)
    SetLocalInt( d, RS_isCleanExempt_VN, TRUE );
    SetLocalLocation( d, "CULultima", l );
    if( bJefe ) {
        SetLocalInt( d, "Boss", 1 );
        SetName( d, "Señor del portal" );
    }
    ChangeToStandardFaction( d, STANDARD_FACTION_HOSTILE );
    int n = GetLocalInt( h, "INFn" );
    SetLocalObject( h, "INFd" + IntToString( n ), d );
    SetLocalInt( h, "INFn", n + 1 );
    // viene corriendo desde la punta hacia alguien
    int nEv;
    for( nEv = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; nEv <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; nEv++ ) {
        SetLocalString( d, "CULev" + IntToString( nEv ), GetEventScript( d, nEv ) );
        if( nEv != EVENT_SCRIPT_CREATURE_ON_DEATH && nEv != EVENT_SCRIPT_CREATURE_ON_DAMAGED )
            SetEventScript( d, nEv, "" );
    }
    SetLocalInt( d, "CULcorre", TRUE );
    SetLocalObject( d, "CULpresa", CUL_presa( h ) );
    SetLocalInt( d, "CULhp", GetCurrentHitPoints( d ) );
}

void CUL_oleada( object h ) {
    int n = GetLocalInt( h, "INFoleada" ) + 1;
    SetLocalInt( h, "INFoleada", n );
    SetLocalInt( h, "INFt", GetLocalInt( h, "INFseg" ) );
    SetLocalInt( h, "INFlimpia", 0 );
    object p = GetLocalObject( h, "INFportal" );
    string sFrase = n == 1 ? "El portal tiembla, inestable."
        : n == 2 ? "El portal chisporrotea y se ensancha un poco más."
        : n == 3 ? "Un rugido llega desde dentro del portal."
        : n == 4 ? "El portal parece estar casi a su máximo poder."
        : "El portal vibra con violencia, está a punto de estallar.";
    AssignCommand( p, SpeakString( "*" + sFrase + "*" ) );
    CUL_aviso( h, sFrase );
    int nNivel = GetLocalInt( h, "INFnivel" );
    if( n == 3 && GetLocalInt( h, "INFrapidas" ) >= 2 ) {
        int nCr = nNivel + 2 > 40 ? 40 : nNivel + 2;
        SetLocalInt( h, "INFjefe", TRUE );
        CUL_infDemonio( h, nNivel, nCr, nCr, TRUE );
        return;
    }
    int i;
    for( i = 0; i < 3; i++ )
        CUL_infDemonio( h, nNivel, nNivel > 2 ? nNivel - 2 : 1, nNivel > 1 ? nNivel - 1 : 1, FALSE );
}

// el demonio muerto alimenta el portal
void CUL_alimentar( object h, location l ) {
    object p = GetLocalObject( h, "INFportal" );
    object o = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_invisobj", l );
    AssignCommand( o, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_MIRV ), p ) );
    DestroyObject( o, 4.0 );
    AssignCommand( p, DelayCommand( 1.0, SpeakString( "*El portal coge fuerzas.*" ) ) );
}

// el portal tira de los vivos y se limpia el infierno
void CUL_infExpulsar( object h ) {
    CUL_aviso( h, "El portal ruge y empieza a tirar de ti." );
    object r = GetFirstPC();
    while( GetIsObjectValid( r ) ) {
        if( GetArea( r ) == h && !GetIsDead( r ) )
            ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectBeam( VFX_BEAM_EVIL, GetLocalObject( h, "INFportal" ), BODY_NODE_CHEST ), r, 8.0 );
        r = GetNextPC();
    }
    AssignCommand( h, DelayCommand( 8.0, CUL_infFin( h, TRUE ) ) );
}

void CUL_infPulso( string sId ) {
    object h = OBJECT_SELF;
    if( GetLocalString( h, "INFid" ) != sId )
        return;
    int nSeg = GetLocalInt( h, "INFseg" ) + 1;
    SetLocalInt( h, "INFseg", nSeg );
    int bVivo = FALSE;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == h && !GetIsDM( m ) && !GetIsDead( m ) )
            bVivo = TRUE;
        m = GetNextPC();
    }
    int nVivos = 0, i;
    for( i = 0; i < GetLocalInt( h, "INFn" ); i++ ) {
        string v = "INFd" + IntToString( i );
        object d = GetLocalObject( h, v );
        if( GetIsObjectValid( d ) && !GetIsDead( d ) ) {
            SetLocalLocation( h, v + "l", GetLocation( d ) );
            nVivos++;
            if( GetLocalInt( d, "CULcorre" ) )
                CUL_correr( h, d );
        } else if( !GetLocalInt( h, v + "m" + sId ) ) {
            SetLocalInt( h, v + "m" + sId, TRUE );
            location l = GetLocalLocation( h, v + "l" );
            if( GetAreaFromLocation( l ) == h )
                CUL_alimentar( h, l );
        }
    }
    // (12/2026) límite total; antes solo se sale matando la última oleada o por el portal
    if( nSeg >= CUL_LIMITE ) {
        CUL_infExpulsar( h );
        return;
    }
    int n = GetLocalInt( h, "INFoleada" );
    if( n == 0 ) {
        if( nSeg >= 10 && bVivo )
            CUL_oleada( h );
    } else {
        int nDesde = nSeg - GetLocalInt( h, "INFt" );
        if( nVivos == 0 && !GetLocalInt( h, "INFlimpia" ) ) {
            SetLocalInt( h, "INFlimpia", nSeg );
            if( nDesde <= CUL_RAPIDA )
                SetLocalInt( h, "INFrapidas", GetLocalInt( h, "INFrapidas" ) + 1 );
            if( n == 3 && GetLocalInt( h, "INFjefe" ) ) {
                SetLocalInt( h, "INFabierto", TRUE );
                SetUseableFlag( GetLocalObject( h, "INFportal" ), TRUE );
                CUL_vfx( VFX_FNF_SUMMON_GATE, GetLocalLocation( h, "INFmedio" ) );
                CUL_aviso( h, "El portal se estabiliza y se abre del todo. Del otro lado se ve el camino de vuelta, pero todavía se siente calor y algo más se agita dentro." );
            }
            if( n >= 5 ) { // cayó la última oleada
                CUL_infExpulsar( h );
                return;
            }
        }
        int nLimpia = GetLocalInt( h, "INFlimpia" );
        if( n < 5 && ( ( nLimpia && nSeg - nLimpia >= CUL_SIGUE ) || nDesde >= CUL_PLAZO ) )
            CUL_oleada( h );
    }
    DelayCommand( 1.0, CUL_infPulso( sId ) );
}

void CUL_entrar( object pc, location c ) {
    if( !GetIsObjectValid( pc ) || GetIsDead( pc ) )
        return;
    AssignCommand( pc, ClearAllActions( TRUE ) );
    location l = CUL_alrededorInf( c, 2.0, 4.0 );
    SetLocalLocation( pc, RDO_LUGAR_INF, l );
    AssignCommand( pc, JumpToLocation( l ) );
}

// arrastra a todos los del área (o solo al grupo de oSolo que esté ahí) al infierno
void CUL_arrastrar( object area, location lPortal, int nNivel, object oSolo, object oLector = OBJECT_INVALID ) {
    object h = CUL_infierno();
    if( CUL_ocupado() ) {
        if( GetIsObjectValid( oLector ) ) { // (12/2026) otro grupo llegó antes: se devuelve el amuleto, sin perder lo que entendió
            object a = CreateItemOnObject( "amuleto_culto", oLector );
            SetLocalInt( a, "CULnivel", nNivel );
            SetLocalInt( a, "CULt_" + QST_clave( oLector ), 2 );
            SetIdentified( a, TRUE );
            FloatingTextStringOnCreature( "El portal no llega a formarse: el amuleto vuelve a tus manos. Inténtalo más tarde.", oLector, FALSE );
        }
        return;
    }
    string sId = "INF" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    location c = CUL_medio( h );
    int nVan = 0;
    object m = GetFirstPC();
    while( GetIsObjectValid( m ) ) {
        if( GetArea( m ) == area && !GetIsDM( m ) && !GetIsDead( m ) && ( !GetIsObjectValid( oSolo ) || GetFactionEqual( m, oSolo ) ) ) {
            SetCampaignLocation( CUL_DB, "vuelta", GetLocation( m ), m );
            // (12/2026) si se desconecta adentro, al volver aparece donde estaba antes de entrar
            SetLocalLocation( m, RDO_LUGAR_VN, GetLocation( m ) );
            RDO_lugarGuardar( m, GetLocation( m ) );
            object o = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_invisobj", lPortal );
            ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectBeam( VFX_BEAM_EVIL, o, BODY_NODE_CHEST ), m, 2.0 );
            DestroyObject( o, 3.0 );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_NEGATIVE_ENERGY ), m );
            DelayCommand( 2.0, CUL_entrar( m, c ) );
            nVan++;
        }
        m = GetNextPC();
    }
    if( !nVan )
        return;
    SetLocalString( h, "INFid", sId );
    SetLocalInt( h, "INFnivel", nNivel );
    SetLocalLocation( h, "INFcofre", lPortal );
    SetLocalLocation( h, "INFmedio", c );
    SetLocalInt( h, RS_crArea_PN, nNivel );
    SetLocalInt( h, "PRC_DISABLE_TELEPORTATION_IN_AREA", 3 );
    object p = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_portal", c, FALSE, "CULportal" );
    SetPlotFlag( p, TRUE );
    SetUseableFlag( p, FALSE );
    SetName( p, "Portal inestable" );
    SetEventScript( p, EVENT_SCRIPT_PLACEABLE_ON_USED, "qst_cul_portal" );
    SetLocalObject( h, "INFportal", p );
    object saco = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_chest1", Location( h, Vector( 1.0, 1.0, 0.0 ), 0.0 ), FALSE, "CULsaco" );
    SetPlotFlag( saco, TRUE );
    SetUseableFlag( saco, FALSE );
    SetLocalObject( h, "INFsaco", saco );
    DelayCommand( 5.0, AssignCommand( p, SpeakString( "*El portal es inestable, parece que está juntando energía.*" ) ) );
    AssignCommand( h, DelayCommand( 1.0, CUL_infPulso( sId ) ) );
}

// ---------------------------------------------------------------- el amuleto

int CUL_entiende( object amu, object pc ) {
    return GetLocalInt( amu, "CULt_" + QST_clave( pc ) ) == 2;
}

// al examinarlo (rdo_ev_exam): una tirada oculta de Saber (religión) por PJ; la descripción es la de quien mira
void CUL_examinar( object pc, object amu ) {
    string k = "CULt_" + QST_clave( pc );
    int nNivel = GetLocalInt( amu, "CULnivel" );
    if( !GetLocalInt( amu, k ) )
        SetLocalInt( amu, k, d20() + GetSkillRank( SKILL_LORE_RELIGION, pc ) >= nNivel ? 2 : 1 );
    if( GetLocalInt( pc, "PRBactivo" ) ) { // con /quest 13 la tirada sale siempre
        QST_dbgLeer( pc );
        if( GetLocalInt( pc, "QSTdbgTipo" ) == 13 )
            SetLocalInt( amu, k, 2 );
    }
    string s;
    if( CUL_entiende( amu, pc ) )
        s = "Un amuleto de metal ennegrecido, cubierto de runas. Crees que puedes leerlas, y tienes la impresión de que pronunciar las palabras podría abrir un portal (póntelo y usa su poder para leerlas).\n\nUn clérigo de Tyr quizá sepa más: podrías llevárselo al templo de Tyr.";
    else
        s = "Un extraño amuleto de metal ennegrecido, con marcas que no sabes interpretar.\n\nQuizá un clérigo de Tyr sepa más: podrías llevárselo al templo de Tyr.";
    SetDescription( amu, s, TRUE );
    SetDescription( amu, s, FALSE );
}

void CUL_leer( object pc, object amu ) {
    if( !CUL_entiende( amu, pc ) ) {
        SendMessageToPC( pc, "No sabes leer estas marcas." );
        return;
    }
    object area = GetArea( pc );
    if( GetLocalInt( area, RS_crArea_PN ) < 1 || GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) || area == CUL_infierno() ) {
        FloatingTextStringOnCreature( "Crees que no es el lugar apropiado para hacer esto.", pc, FALSE );
        return;
    }
    if( CUL_ocupado() || GetIsObjectValid( GetLocalObject( area, "CULleyendo" ) ) ) {
        FloatingTextStringOnCreature( "Lees las palabras, pero algo parece estar mal. Deberías intentarlo más tarde.", pc, FALSE );
        return;
    }
    int nNivel = GetLocalInt( amu, "CULnivel" );
    if( nNivel < 1 )
        nNivel = CUL_nivel( pc );
    DestroyObject( amu );
    AssignCommand( pc, ActionPlayAnimation( ANIMATION_LOOPING_CONJURE1, 1.0, 3.0 ) );
    location c = CUL_punto( GetLocation( pc ), 3.0, GetFacing( pc ) );
    SetLocalObject( area, "CULleyendo", pc );
    DelayCommand( 8.0, DeleteLocalObject( area, "CULleyendo" ) );
    CUL_vfx( VFX_FNF_SUMMON_GATE, c );
    DelayCommand( NIN_SEG_DEMONIO, CUL_portalFuera( area, c, nNivel, OBJECT_INVALID, pc ) );
}

// el clérigo de Tyr lo abre: manda al grupo que esté con él
void CUL_clerigo( object pc, object clerigo ) {
    object amu = GetItemPossessedBy( pc, "amuleto_culto" );
    if( !GetIsObjectValid( amu ) || CUL_ocupado() )
        return;
    int nNivel = GetLocalInt( amu, "CULnivel" );
    if( nNivel < 1 )
        nNivel = CUL_nivel( pc );
    DestroyObject( amu );
    location c = CUL_punto( GetLocation( pc ), 2.0, GetFacing( pc ) );
    CUL_vfx( VFX_FNF_SUMMON_GATE, c );
    CUL_arrastrar( GetArea( pc ), c, nNivel, pc );
}

// ---------------------------------------------------------------- latido (QST_heartbeatPJ)

void CUL_latido( object pc ) {
    if( GetIsDM( pc ) )
        return;
    // quedó dentro sin evento (desconexión o reinicio)
    if( GetArea( pc ) == CUL_infierno() && GetLocalString( CUL_infierno(), "INFid" ) == "" && !GetIsDead( pc ) ) {
        CUL_volver( pc );
        return;
    }
    if( !GetLocalInt( pc, "PRBactivo" ) )
        return;
    QST_dbgLeer( pc );
    if( GetLocalInt( pc, "QSTdbgTipo" ) != 13 ) {
        DeleteLocalString( pc, "CULdbg" );
        return;
    }
    int nSub = GetLocalInt( pc, "QSTdbgSub" );
    object area = GetArea( pc );
    if( nSub == 4 ) {
        if( !GetIsObjectValid( GetItemPossessedBy( pc, "amuleto_culto" ) ) ) {
            object a = CreateItemOnObject( "amuleto_culto", pc );
            SetLocalInt( a, "CULnivel", CUL_nivel( pc ) );
            SetIdentified( a, TRUE );
        }
    } else if( CUL_areaSirve( area ) && GetLocalString( pc, "CULdbg" ) != GetResRef( area ) ) {
        SetLocalString( pc, "CULdbg", GetResRef( area ) );
        AssignCommand( area, CUL_montar( pc, nSub ) );
    }
}
