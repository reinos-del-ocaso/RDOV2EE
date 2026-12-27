//::////////////////////////////////////////////////////////////////////////////
// (12/2026) Guardias que piden un clerigo para los NPC caidos en la ciudad.
// Con OBJECT_SELF = criatura (desde x2_def_ondeath): guarda el cuerpo y lo anota.
// Con OBJECT_SELF = area: avanza el pedido (uno por area). El guardia corre a la
// transicion, vuelve a los 3 minutos con un clerigo de la ciudad, este revive a
// todos los caidos y se va. Solo hay pasos mientras dura un pedido.
//::////////////////////////////////////////////////////////////////////////////

const float RDO_CL_PASO     = 3.0;
const float RDO_CL_AUSENCIA = 180.0;

const int RDO_CL_LIBRE  = 0;
const int RDO_CL_BUSCA  = 1;
const int RDO_CL_VA     = 2;
const int RDO_CL_FUERA  = 3;
const int RDO_CL_REVIVE = 4;
const int RDO_CL_SEVA   = 5;

string RDO_ciudadGuardia( object o ) {
    if( !GetIsObjectValid( o ) || GetIsPC( o ) || GetIsObjectValid( GetMaster( o ) ) || GetLocalInt( o, "RDOclTemp" ) )
        return "";
    string s = GetLocalString( o, "RDOciudad" );
    if( s != "" )
        return s;
    string sTag = GetStringLowerCase( GetTag( o ) );
    if( FindSubString( sTag, "benguard" ) == 0 || FindSubString( sTag, "guardiadebenzor" ) == 0 )
        return "benz";
    if( FindSubString( sTag, "broguard" ) == 0 || FindSubString( sTag, "brosnaguard" ) == 0 || FindSubString( sTag, "guardiabro" ) == 0 )
        return "bro";
    if( FindSubString( sTag, "tobguard" ) == 0 || FindSubString( sTag, "guardtob" ) == 0 || FindSubString( sTag, "tobajuezguard" ) == 0 || FindSubString( sTag, "tobaroguard" ) == 0 )
        return "tob";
    if( FindSubString( sTag, "briaguard" ) == 0 )
        return "bria";
    if( FindSubString( sTag, "trommelguard" ) == 0 || FindSubString( sTag, "tromguard" ) == 0 )
        return "trom";
    if( FindSubString( sTag, "ornalguard" ) == 0 || FindSubString( sTag, "ornaljail" ) == 0 || FindSubString( sTag, "ornalcomm" ) == 0 )
        return "ornal";
    if( FindSubString( sTag, "lastrest" ) == 0 )
        return "trom";
    return "";
}

// Ciudad del area segun sus guardias (vivos o caidos); "" si no tiene.
string RDO_ciudadArea( object oArea ) {
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE ) {
            string s = RDO_ciudadGuardia( o );
            if( s != "" )
                return s;
        }
        o = GetNextObjectInArea( oArea );
    }
    return "";
}

// Para interiores sin guardias (tiendas, templos): la ciudad por el nombre del area.
string RDO_ciudadPorNombre( object oArea ) {
    string s = GetName( oArea );
    if( FindSubString( s, "Brosna" ) >= 0 )
        return "bro";
    if( FindSubString( s, "Tobaro" ) >= 0 )
        return "tob";
    if( FindSubString( s, "Bria" ) >= 0 )
        return "bria";
    if( FindSubString( s, "Mror" ) >= 0 )
        return "mror";
    if( FindSubString( s, "Darak" ) >= 0 )
        return "darak";
    return "benz"; // clerigo de Ilmater
}

int RDO_merecePedido( object o ) {
    if( GetIsPC( o ) || GetIsDM( o ) || GetIsDMPossessed( o ) || GetIsObjectValid( GetMaster( o ) ) )
        return FALSE;
    if( GetLocalInt( o, "RDOclTemp" ) || GetLocalInt( o, "merc" ) )
        return FALSE;
    // lo generado por los SGE no es gente del lugar (salvo los guardias)
    if( GetLocalFloat( o, "RSfae" ) > 0.0 && GetLocalString( o, "RDOciudad" ) == "" )
        return FALSE;
    int nRaza = GetRacialType( o );
    if( nRaza == RACIAL_TYPE_ANIMAL || nRaza == RACIAL_TYPE_VERMIN || nRaza == RACIAL_TYPE_UNDEAD || nRaza == RACIAL_TYPE_CONSTRUCT )
        return FALSE;
    return GetStandardFactionReputation( STANDARD_FACTION_DEFENDER, o ) >= 50;
}

void RDO_siguiente( object oArea ) {
    DelayCommand( RDO_CL_PASO, ExecuteScript( "rdo_clerigo", oArea ) );
}

void RDO_estado( object oArea, int nEstado ) {
    SetLocalInt( oArea, "RDOclEstado", nEstado );
    SetLocalInt( oArea, "RDOclTick", 0 );
}

void RDO_anotar( object oCaido ) {
    object oArea = GetArea( oCaido );
    if( !GetIsObjectValid( oArea ) || !RDO_merecePedido( oCaido ) )
        return;
    string sCiudad = RDO_ciudadArea( oArea );
    if( sCiudad == "" ) {
        // sin guardias solo en interiores y en Darak Tokan: el clerigo aparecera solo a los 10 minutos
        if( !GetIsAreaInterior( oArea ) && GetResRef( oArea ) != "trondor" )
            return;
        sCiudad = RDO_ciudadPorNombre( oArea );
    }
    SetIsDestroyable( FALSE, TRUE, FALSE ); // OBJECT_SELF es el caido: queda el cuerpo
    if( GetLocalInt( oArea, "RDOclEstado" ) == RDO_CL_LIBRE )
        SetLocalString( oArea, "RDOclCiudad", sCiudad );
    DeleteLocalInt( oCaido, "RDOclIntentos" );
    int n = GetLocalInt( oArea, "RDOclN" ) + 1;
    SetLocalInt( oArea, "RDOclN", n );
    SetLocalObject( oArea, "RDOclM" + IntToString( n ), oCaido );
    if( GetLocalInt( oArea, "RDOclEstado" ) == RDO_CL_LIBRE ) {
        RDO_estado( oArea, RDO_CL_BUSCA );
        AssignCommand( GetModule(), DelayCommand( 10.0, ExecuteScript( "rdo_clerigo", oArea ) ) );
    }
}

// Compacta la lista y devuelve el caido mas cercano a oDesde.
object RDO_proximoCaido( object oArea, object oDesde ) {
    int n = GetLocalInt( oArea, "RDOclN" );
    int i, k = 0;
    object oMejor = OBJECT_INVALID;
    float fMejor = 10000.0;
    for( i = 1; i <= n; i++ ) {
        object o = GetLocalObject( oArea, "RDOclM" + IntToString( i ) );
        if( !GetIsObjectValid( o ) || !GetIsDead( o ) || GetArea( o ) != oArea
            || GetLocalInt( o, "RDOclIntentos" ) >= 3 ) // no se pudo revivir: se deja
            continue;
        SetLocalObject( oArea, "RDOclM" + IntToString( ++k ), o );
        float f = GetIsObjectValid( oDesde ) ? GetDistanceBetween( oDesde, o ) : 0.0;
        if( f < fMejor ) {
            fMejor = f;
            oMejor = o;
        }
    }
    SetLocalInt( oArea, "RDOclN", k );
    return oMejor;
}

object RDO_buscarGuardia( object oArea, object oCaido ) {
    object oMejor = OBJECT_INVALID;
    float fMejor = 100000.0;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_CREATURE && RDO_ciudadGuardia( o ) != "" && !GetIsDead( o )
            && !GetIsInCombat( o ) && GetMovementRate( o ) != 1 ) {
            float f = GetDistanceBetween( o, oCaido );
            // los de las murallas solo si no hay otro
            if( FindSubString( GetStringLowerCase( GetTag( o ) ), "wall" ) >= 0 )
                f += 1000.0;
            if( f < fMejor ) {
                fMejor = f;
                oMejor = o;
            }
        }
        o = GetNextObjectInArea( oArea );
    }
    return oMejor;
}

// Puerta o trigger con transicion mas cercano.
object RDO_transicion( object oArea, object oDesde ) {
    object oMejor = OBJECT_INVALID;
    float fMejor = 100000.0;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( ( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ) && GetIsObjectValid( GetTransitionTarget( o ) ) ) {
            float f = GetDistanceBetween( oDesde, o );
            if( f < fMejor ) {
                fMejor = f;
                oMejor = o;
            }
        }
        o = GetNextObjectInArea( oArea );
    }
    return oMejor;
}

void RDO_caminar( object oQuien, location lDestino ) {
    if( GetCurrentAction( oQuien ) == ACTION_MOVETOPOINT )
        return;
    AssignCommand( oQuien, ClearAllActions( TRUE ) );
    AssignCommand( oQuien, ActionForceMoveToLocation( lDestino, TRUE, 30.0 ) );
}

int RDO_llego( object oQuien, location lDestino ) {
    float f = GetDistanceBetweenLocations( GetLocation( oQuien ), lDestino );
    return f >= 0.0 && f < 3.0;
}

void RDO_ocultar( object oGuardia ) {
    effect e = EffectLinkEffects( EffectEthereal(), EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ) );
    e = EffectLinkEffects( e, EffectCutsceneGhost() );
    e = EffectLinkEffects( e, EffectCutsceneImmobilize() );
    AssignCommand( oGuardia, ClearAllActions( TRUE ) );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, TagEffect( SupernaturalEffect( e ), "RDOclFuera" ), oGuardia );
    SetLocalInt( oGuardia, "RDOclPlot", GetPlotFlag( oGuardia ) );
    SetPlotFlag( oGuardia, TRUE );
}

void RDO_mostrar( object oGuardia ) {
    effect e = GetFirstEffect( oGuardia );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOclFuera" )
            RemoveEffect( oGuardia, e );
        e = GetNextEffect( oGuardia );
    }
    SetPlotFlag( oGuardia, GetLocalInt( oGuardia, "RDOclPlot" ) );
}

// (12/2026) Corta la pelea de los NPC pacificos del area con 'o' (fuego amigo, una rencilla previa): sin esto los
// guardias le pegan sin parar al clerigo protegido, o vuelven a matar al que acaba de revivir.
void RDO_calmar( object oArea, object o ) {
    object c = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( c ) ) {
        if( c != o && GetObjectType( c ) == OBJECT_TYPE_CREATURE && !GetIsPC( c ) && !GetIsDead( c )
            && !GetIsObjectValid( GetMaster( c ) ) && !GetIsDMPossessed( c )
            && ( RDO_ciudadGuardia( c ) != "" || GetStandardFactionReputation( STANDARD_FACTION_DEFENDER, c ) >= 50 )
            && ( GetAttackTarget( c ) == o || GetIsEnemy( o, c ) || GetIsEnemy( c, o ) ) ) {
            ClearPersonalReputation( o, c );
            ClearPersonalReputation( c, o );
            SetIsTemporaryFriend( o, c, TRUE, 120.0 );
            SetIsTemporaryFriend( c, o, TRUE, 120.0 );
            if( GetAttackTarget( c ) == o )
                AssignCommand( c, ClearAllActions( TRUE ) );
        }
        c = GetNextObjectInArea( oArea );
    }
}

object RDO_crearClerigo( string sCiudad, location l ) {
    string sResref = "milmatercler08m", sNombre = "Clérigo de Ilmater";
    if( sCiudad == "bro" )
        sNombre = "Clérigo de Tyr";
    else if( sCiudad == "darak" )
        sNombre = "Clérigo de Gruumsh";
    else if( sCiudad == "tob" ) {
        sResref = "mtormcleric08m";
        sNombre = "Sacerdote de Torm";
    }
    else if( sCiudad == "bria" ) {
        sResref = "sacerdotedeyonda";
        sNombre = "Sacerdote de Yondalla";
    }
    else if( sCiudad == "mror" ) {
        sResref = "mwaukincler08m";
        sNombre = "Clérigo de Waukeen";
    }
    object o = CreateObject( OBJECT_TYPE_CREATURE, sResref, l );
    SetName( o, sNombre );
    SetLocalInt( o, "RDOclTemp", TRUE );
    SetLocalInt( o, "RDOrevivido", TRUE ); // sin premio
    SetPlotFlag( o, TRUE );                // no se lo puede atacar ni matar
    SetLootable( o, FALSE );
    // sin IA de combate: solo camina y revive (si peleaba, sus conjuros de area ponian a los guardias en su contra)
    int e;
    for( e = EVENT_SCRIPT_CREATURE_ON_HEARTBEAT; e <= EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR; e++ )
        if( e != EVENT_SCRIPT_CREATURE_ON_DEATH && e != EVENT_SCRIPT_CREATURE_ON_SPAWN_IN )
            SetEventScript( o, e, "" );
    return o;
}

void RDO_revivir( object o ) {
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectResurrection(), o );
    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectHeal( GetMaxHitPoints( o ) ), o );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_RAISE_DEAD ), GetLocation( o ) );
    DelayCommand( 0.5, ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_HEALING_G ), o ) );
    AssignCommand( o, SetIsDestroyable( TRUE, TRUE, TRUE ) );
    SetLocalInt( o, "RDOrevivido", TRUE ); // no vuelve a dar premio
}

void RDO_paso( object oArea ) {
    int nEstado = GetLocalInt( oArea, "RDOclEstado" );
    if( nEstado == RDO_CL_LIBRE )
        return;
    int nTick = GetLocalInt( oArea, "RDOclTick" ) + 1;
    SetLocalInt( oArea, "RDOclTick", nTick );
    object oGuardia = GetLocalObject( oArea, "RDOclGuardia" );
    object oClerigo = GetLocalObject( oArea, "RDOclClerigo" );
    location lSalida = GetLocalLocation( oArea, "RDOclSalida" );
    int bGuardia = GetIsObjectValid( oGuardia ) && !GetIsDead( oGuardia );

    if( nEstado == RDO_CL_BUSCA ) {
        object oCaido = RDO_proximoCaido( oArea, OBJECT_INVALID );
        if( !GetIsObjectValid( oCaido ) ) {
            RDO_estado( oArea, RDO_CL_LIBRE );
            return;
        }
        oGuardia = RDO_buscarGuardia( oArea, oCaido );
        if( !GetIsObjectValid( oGuardia ) ) {
            if( nTick > 200 ) { // 10 minutos sin guardias: el clerigo aparece solo
                object oTrans = RDO_transicion( oArea, oCaido );
                lSalida = GetIsObjectValid( oTrans ) ? GetLocation( oTrans ) : GetLocation( oCaido );
                SetLocalLocation( oArea, "RDOclSalida", lSalida );
                DeleteLocalObject( oArea, "RDOclGuardia" );
                DeleteLocalObject( oArea, "RDOclLanza" );
                oClerigo = RDO_crearClerigo( GetLocalString( oArea, "RDOclCiudad" ), GetLocation( oCaido ) );
                ChangeFaction( oClerigo, oCaido ); // para que no choque con los locales
                ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SUMMON_MONSTER_1 ), GetLocation( oCaido ) );
                SetLocalObject( oArea, "RDOclClerigo", oClerigo );
                RDO_estado( oArea, RDO_CL_REVIVE );
            }
        }
        else {
            object oTrans = RDO_transicion( oArea, oGuardia );
            lSalida = GetIsObjectValid( oTrans ) ? GetLocation( oTrans ) : GetLocation( oGuardia );
            SetLocalObject( oArea, "RDOclGuardia", oGuardia );
            SetLocalLocation( oArea, "RDOclSalida", lSalida );
            SetLocalLocation( oArea, "RDOclPuesto", GetLocation( oGuardia ) );
            SetLocalString( oArea, "RDOclCiudad", RDO_ciudadGuardia( oGuardia ) );
            AssignCommand( oGuardia, ClearAllActions( TRUE ) );
            AssignCommand( oGuardia, SpeakString( "¡Busquen a un clérigo!" ) );
            DelayCommand( 0.5, RDO_caminar( oGuardia, lSalida ) );
            RDO_estado( oArea, RDO_CL_VA );
        }
    }
    else if( nEstado == RDO_CL_VA ) {
        if( !bGuardia )
            RDO_estado( oArea, RDO_CL_BUSCA );
        else if( GetIsInCombat( oGuardia ) )
            SetLocalInt( oArea, "RDOclTick", nTick - 1 );
        else if( RDO_llego( oGuardia, lSalida ) || nTick >= 15 ) {
            AssignCommand( oGuardia, SpeakString( "¡Un clérigo, rápido!" ) );
            DelayCommand( 1.0, RDO_ocultar( oGuardia ) );
            RDO_estado( oArea, RDO_CL_FUERA );
        }
        else
            RDO_caminar( oGuardia, lSalida );
    }
    else if( nEstado == RDO_CL_FUERA ) {
        if( !GetIsObjectValid( oGuardia ) )
            RDO_estado( oArea, RDO_CL_BUSCA );
        else if( IntToFloat( nTick ) * RDO_CL_PASO >= RDO_CL_AUSENCIA ) {
            AssignCommand( oGuardia, JumpToLocation( lSalida ) );
            RDO_mostrar( oGuardia );
            oClerigo = RDO_crearClerigo( GetLocalString( oArea, "RDOclCiudad" ), lSalida );
            ChangeFaction( oClerigo, oGuardia );
            SetLocalObject( oArea, "RDOclClerigo", oClerigo );
            object oCaido = RDO_proximoCaido( oArea, oClerigo );
            if( GetIsObjectValid( oCaido ) )
                DelayCommand( 1.0, RDO_caminar( oGuardia, GetLocation( oCaido ) ) );
            DeleteLocalObject( oArea, "RDOclLanza" );
            RDO_estado( oArea, RDO_CL_REVIVE );
        }
    }
    else if( nEstado == RDO_CL_REVIVE ) {
        if( !GetIsObjectValid( oClerigo ) || GetIsDead( oClerigo ) )
            RDO_estado( oArea, RDO_CL_BUSCA ); // cayo el clerigo: hay que ir por otro
        else { // aunque lo ataquen sigue: esta protegido, y esperar a que termine la pelea lo dejaba trabado
            RDO_calmar( oArea, oClerigo );
            object oCaido = GetLocalObject( oArea, "RDOclLanza" );
            if( GetIsObjectValid( oCaido ) ) {
                DeleteLocalObject( oArea, "RDOclLanza" );
                SetLocalInt( oCaido, "RDOclIntentos", GetLocalInt( oCaido, "RDOclIntentos" ) + 1 );
                RDO_revivir( oCaido );
                DelayCommand( 1.0, RDO_calmar( oArea, oCaido ) );
                SetLocalInt( oArea, "RDOclTick", 0 );
            }
            else {
                oCaido = RDO_proximoCaido( oArea, oClerigo );
                if( !GetIsObjectValid( oCaido ) ) {
                    if( bGuardia )
                        RDO_caminar( oGuardia, GetLocalLocation( oArea, "RDOclPuesto" ) );
                    RDO_estado( oArea, RDO_CL_SEVA );
                }
                else if( GetDistanceBetween( oClerigo, oCaido ) < 3.0 ) {
                    AssignCommand( oClerigo, ClearAllActions( TRUE ) );
                    AssignCommand( oClerigo, ActionCastFakeSpellAtObject( SPELL_RESURRECTION, oCaido ) );
                    SetLocalObject( oArea, "RDOclLanza", oCaido );
                }
                else if( nTick >= 10 ) {
                    AssignCommand( oClerigo, ClearAllActions( TRUE ) );
                    AssignCommand( oClerigo, JumpToObject( oCaido ) );
                }
                else
                    RDO_caminar( oClerigo, GetLocation( oCaido ) );
            }
        }
    }
    else if( nEstado == RDO_CL_SEVA ) {
        if( GetIsObjectValid( RDO_proximoCaido( oArea, OBJECT_INVALID ) ) && GetIsObjectValid( oClerigo ) && !GetIsDead( oClerigo ) )
            RDO_estado( oArea, RDO_CL_REVIVE ); // mientras este, atiende a los nuevos
        else if( !GetIsObjectValid( oClerigo ) || GetIsDead( oClerigo ) || RDO_llego( oClerigo, lSalida ) || nTick >= 15 ) {
            if( GetIsObjectValid( oClerigo ) && !GetIsDead( oClerigo ) )
                DestroyObject( oClerigo );
            RDO_estado( oArea, RDO_CL_BUSCA ); // si no quedan caidos, el paso siguiente cierra
        }
        else
            RDO_caminar( oClerigo, lSalida );
    }
    RDO_siguiente( oArea );
}

void main() {
    if( GetObjectType( OBJECT_SELF ) == OBJECT_TYPE_CREATURE )
        RDO_anotar( OBJECT_SELF );
    else
        RDO_paso( OBJECT_SELF );
}
