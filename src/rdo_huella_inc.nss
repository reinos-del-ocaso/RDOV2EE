// (12/2026) Rastreo de jugadores.
// - Cada PJ deja un punto por pulso (6 s) si se movio 2 metros o mas; se guardan los ultimos HUE_MAX en una tabla en memoria del modulo
//   (se vacia al reiniciar). No dejan rastro: quien vuela, el druida con Pisada sin rastro en areas naturales ni las areas sin terreno.
// - Buscar huellas (dote 27152 o /huellas): 1d20 + Supervivencia contra la dificultad del terreno (rdo_terreno_inc) con estos ajustes:
//   +3 de noche, +3 si llueve o nieva (al aire libre), +5 si iba en sigilo, -3 si iba en grupo, -2 si sangraba, y el tamano (HUE_ajusteTamano).
//   Sin la dote Rastrear solo se siguen rastros de dificultad 10 o menos (explorador: siempre la tiene).
// - La misma tirada encuentra los grupos de criaturas del area (HUE_criaturas): una ventana dice hacia donde esta cada uno y que es.
//   Los humanoides siempre salen como humanoides; a las demas criaturas se las reconoce con 1d20 + el Saber que
//   corresponde a su tipo (HUE_saber) contra 10 + CR, si tiene al menos un rango.
// - Si acierta ve las huellas en el piso solo el (NWNX Visibility); sin ese plugin recibe unicamente el texto con el rumbo.
#include "rdo_terreno_inc"
#include "rdo_const_skill"
#include "prc_feat_const"
#include "prc_class_const"
#include "Fly_inc"
#include "nwnx_core"
#include "nwnx_visibility"
#include "nw_inc_nui"
#include "prc_inc_racial"

const int   HUE_DOTE     = 27152;
const int   HUE_MAX      = 240;   // puntos por personaje: 24 minutos de marcha
const float HUE_RADIO    = 15.0;  // hasta donde busca alrededor
const float HUE_PASO     = 3.0;   // metros entre huellas
const int   HUE_PIES     = 26;    // huellas que se muestran
const float HUE_DURA     = 60.0;
const float HUE_SALTO    = 60.0;  // dos puntos seguidos mas lejos que esto: se teletransporto

void HUE_tabla();
void HUE_tabla() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "HUEtabla" ) )
        return;
    SetLocalInt( oMod, "HUEtabla", TRUE );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS huella(n INTEGER PRIMARY KEY AUTOINCREMENT, pj TEXT, area TEXT, x REAL, y REAL, z REAL, " +
        "t INTEGER, sig INTEGER, her INTEGER, tam INTEGER, grupo INTEGER, raza INTEGER);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE INDEX IF NOT EXISTS huella_area ON huella(area);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE INDEX IF NOT EXISTS huella_pj ON huella(pj, n);" ) );
}

int HUE_ahora();
int HUE_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

string HUE_clave( object pc );
string HUE_clave( object pc ) {
    return GetPCPublicCDKey( pc ) + "|" + GetName( pc, TRUE );
}

int HUE_grupo( object pc );
int HUE_grupo( object pc ) {
    int n = 0;
    object area = GetArea( pc );
    object o = GetFirstFactionMember( pc, FALSE );
    while( GetIsObjectValid( o ) ) {
        if( GetArea( o ) == area && GetDistanceBetween( o, pc ) <= 20.0 )
            n++;
        o = GetNextFactionMember( pc, FALSE );
    }
    return n < 1 ? 1 : n;
}

// Pulso del PJ (heartbeat_inc)
void HUE_pulso( object pc );
void HUE_pulso( object pc ) {
    object area = GetArea( pc );
    if( !GetIsObjectValid( area ) || GetIsDM( pc ) || GetIsDead( pc ) || RDO_terrenoCd( RDO_terreno( area ) ) == 0 )
        return;
    location lugar = GetLocation( pc );
    location ultimo = GetLocalLocation( pc, "HUEult" );
    if( GetAreaFromLocation( ultimo ) == area && GetDistanceBetweenLocations( ultimo, lugar ) < 2.0 )
        return;
    SetLocalLocation( pc, "HUEult", lugar );
    if( Fly_GetIsHovering( pc ) || ( GetHasFeat( FEAT_TRACKLESS_STEP, pc ) && GetIsAreaNatural( area ) ) )
        return;
    HUE_tabla();
    string sPj = HUE_clave( pc );
    SetLocalObject( GetModule(), "HUE_" + sPj, pc );
    vector v = GetPositionFromLocation( lugar );
    sqlquery q = SqlPrepareQueryObject( GetModule(), "INSERT INTO huella(pj, area, x, y, z, t, sig, her, tam, grupo, raza) " +
        "VALUES(@p, @a, @x, @y, @z, CAST(strftime('%s','now') AS INTEGER), @s, @h, @c, @g, @r);" );
    SqlBindString( q, "@p", sPj );
    SqlBindString( q, "@a", ObjectToString( area ) );
    SqlBindFloat( q, "@x", v.x );
    SqlBindFloat( q, "@y", v.y );
    SqlBindFloat( q, "@z", v.z );
    SqlBindInt( q, "@s", GetStealthMode( pc ) == STEALTH_MODE_ACTIVATED );
    SqlBindInt( q, "@h", GetCurrentHitPoints( pc ) * 4 < GetMaxHitPoints( pc ) );
    SqlBindInt( q, "@c", GetCreatureSize( pc ) );
    SqlBindInt( q, "@g", HUE_grupo( pc ) );
    SqlBindInt( q, "@r", GetRacialType( pc ) );
    SqlStep( q );
    q = SqlPrepareQueryObject( GetModule(), "DELETE FROM huella WHERE pj = @p AND n <= (SELECT n FROM huella WHERE pj = @p ORDER BY n DESC LIMIT 1 OFFSET @m);" );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@m", HUE_MAX );
    SqlStep( q );
}

int HUE_ajusteTamano( int nTam );
int HUE_ajusteTamano( int nTam ) {
    switch( nTam ) {
        case CREATURE_SIZE_TINY:  return 2;
        case CREATURE_SIZE_SMALL: return 1;
        case CREATURE_SIZE_LARGE: return -1;
        case CREATURE_SIZE_HUGE:  return -2;
        case 6:                   return -4; // gargantuesco (PRC)
        case 7:                   return -8; // colosal (PRC)
    }
    return 0;
}

string HUE_rumbo( vector v );
string HUE_rumbo( vector v ) {
    int n = FloatToInt( ( VectorToAngle( v ) + 22.5 ) / 45.0 ) % 8;
    switch( n ) {
        case 0: return "el este";
        case 1: return "el noreste";
        case 2: return "el norte";
        case 3: return "el noroeste";
        case 4: return "el oeste";
        case 5: return "el suroeste";
        case 6: return "el sur";
    }
    return "el sureste";
}

void HUE_borrarPies( object pc );
void HUE_borrarPies( object pc ) {
    int i;
    for( i = 0; i < HUE_PIES; i++ ) {
        DestroyObject( GetLocalObject( pc, "HUEpie" + IntToString( i ) ) );
        DeleteLocalObject( pc, "HUEpie" + IntToString( i ) );
    }
}

void HUE_pie( object pc, object area, vector v, float fMira, int nTam, int i );
void HUE_pie( object pc, object area, vector v, float fMira, int nTam, int i ) {
    string sRef = nTam <= CREATURE_SIZE_SMALL ? "huella2" : ( nTam >= CREATURE_SIZE_LARGE ? "huella3" : "huella1" );
    object o = CreateObject( OBJECT_TYPE_PLACEABLE, sRef, Location( area, v, fMira ), FALSE, "HUEpie" );
    if( !GetIsObjectValid( o ) )
        return;
    NWNX_Visibility_SetVisibilityOverride( OBJECT_INVALID, o, NWNX_VISIBILITY_HIDDEN );
    NWNX_Visibility_SetVisibilityOverride( pc, o, NWNX_VISIBILITY_VISIBLE );
    SetLocalObject( pc, "HUEpie" + IntToString( i ), o );
    DestroyObject( o, HUE_DURA );
}

// Muestra el rastro de sPj desde el punto n. Devuelve la frase con el rumbo y donde termina.
string HUE_mostrar( object pc, string sPj, int n, int nTam );
string HUE_mostrar( object pc, string sPj, int n, int nTam ) {
    object area = GetArea( pc );
    int bVer = NWNX_Core_PluginExists( "NWNX_Visibility" );
    HUE_borrarPies( pc );
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT area, x, y, z FROM huella WHERE pj = @p AND n >= @n ORDER BY n LIMIT 60;" );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@n", n );
    vector vIni;
    vector vAnt;
    int nPies = 0;
    int nPuntos = 0;
    float fResto = 0.0; // metros que faltan para la proxima huella
    string sFin = " y terminan cerca de aquí.";
    while( SqlStep( q ) ) {
        vector v = Vector( SqlGetFloat( q, 1 ), SqlGetFloat( q, 2 ), SqlGetFloat( q, 3 ) );
        if( SqlGetString( q, 0 ) != ObjectToString( area ) ) {
            sFin = " y salen de aquí hacia " + GetName( StringToObject( SqlGetString( q, 0 ) ) ) + ".";
            break;
        }
        if( nPuntos == 0 )
            vIni = v;
        else {
            vector vD = v - vAnt;
            float fLargo = VectorMagnitude( vD );
            if( fLargo > HUE_SALTO ) {
                sFin = " y se cortan de golpe.";
                break;
            }
            float f = fResto;
            while( f < fLargo && nPies < HUE_PIES ) {
                if( bVer )
                    HUE_pie( pc, area, vAnt + vD * ( f / fLargo ), VectorToAngle( vD ), nTam, nPies );
                nPies++;
                f += HUE_PASO;
            }
            fResto = f - fLargo;
        }
        vAnt = v;
        nPuntos++;
        if( nPies >= HUE_PIES ) {
            sFin = " y siguen más adelante.";
            break;
        }
    }
    if( VectorMagnitude( vAnt - vIni ) < 1.0 )
        return "Las huellas están aquí mismo" + sFin;
    return "Van hacia " + HUE_rumbo( vAnt - vIni ) + sFin;
}

// Humanoide: las razas de jugador y lo que el juego clasifica como humanoide. Los gigantes no.
int HUE_esHumanoide( int nRaza );
int HUE_esHumanoide( int nRaza ) {
    return nRaza <= RACIAL_TYPE_HUMAN || nRaza == RACIAL_TYPE_HUMANOID_GOBLINOID || nRaza == RACIAL_TYPE_HUMANOID_MONSTROUS
        || nRaza == RACIAL_TYPE_HUMANOID_ORC || nRaza == RACIAL_TYPE_HUMANOID_REPTILIAN || nRaza > RACIAL_TYPE_OOZE;
}

// Tipo de criatura (RACIAL_TYPE_*). Si la raza es humanoide pero tiene niveles de una clase de monstruo (un ogro con clase Gigante), manda la clase.
int HUE_tipo( object o );
int HUE_tipo( object o ) {
    int nRaza = MyPRCGetRacialType( o );
    if( !HUE_esHumanoide( nRaza ) )
        return nRaza;
    int i;
    for( i = 1; i <= 8; i++ ) {
        switch( GetClassByPosition( i, o ) ) {
            case CLASS_TYPE_ABERRATION:   return RACIAL_TYPE_ABERRATION;
            case CLASS_TYPE_ANIMAL:       return RACIAL_TYPE_ANIMAL;
            case CLASS_TYPE_BEAST:        return RACIAL_TYPE_BEAST;
            case CLASS_TYPE_CONSTRUCT:    return RACIAL_TYPE_CONSTRUCT;
            case CLASS_TYPE_DRAGON:       return RACIAL_TYPE_DRAGON;
            case CLASS_TYPE_ELEMENTAL:    return RACIAL_TYPE_ELEMENTAL;
            case CLASS_TYPE_FEY:          return RACIAL_TYPE_FEY;
            case CLASS_TYPE_GIANT:        return RACIAL_TYPE_GIANT;
            case CLASS_TYPE_MAGICAL_BEAST: return RACIAL_TYPE_MAGICAL_BEAST;
            case CLASS_TYPE_OOZE:         return RACIAL_TYPE_OOZE;
            case CLASS_TYPE_OUTSIDER:     return RACIAL_TYPE_OUTSIDER;
            case CLASS_TYPE_SHAPECHANGER: return RACIAL_TYPE_SHAPECHANGER;
            case CLASS_TYPE_UNDEAD:       return RACIAL_TYPE_UNDEAD;
            case CLASS_TYPE_VERMIN:       return RACIAL_TYPE_VERMIN;
        }
    }
    return nRaza;
}

// Modificador del Saber que corresponde a ese tipo de criatura, como en mesa. -1 si no tiene rangos: no puede reconocerla.
int HUE_saberDe( object pc, int nSkill );
int HUE_saberDe( object pc, int nSkill ) {
    return GetSkillRank( nSkill, pc, TRUE ) > 0 ? GetSkillRank( nSkill, pc ) : -1;
}

int HUE_saber( object pc, int nTipo );
int HUE_saber( object pc, int nTipo ) {
    switch( nTipo ) {
        case RACIAL_TYPE_UNDEAD:    return HUE_saberDe( pc, SKILL_LORE_RELIGION );
        case RACIAL_TYPE_OUTSIDER:
        case RACIAL_TYPE_ELEMENTAL: return HUE_saberDe( pc, SKILL_LORE_PLANES );
        case RACIAL_TYPE_ABERRATION:
        case RACIAL_TYPE_OOZE:      return HUE_saberDe( pc, SKILL_LORE_DUNGEONEERING );
        case RACIAL_TYPE_CONSTRUCT:
        case RACIAL_TYPE_DRAGON:    return HUE_saberDe( pc, SKILL_LORE_ARCANA );
        case RACIAL_TYPE_MAGICAL_BEAST: { // sirve naturaleza o arcano: el mejor
            int nNat = HUE_saberDe( pc, SKILL_LORE_NATURE );
            int nArc = HUE_saberDe( pc, SKILL_LORE_ARCANA );
            return nNat > nArc ? nNat : nArc;
        }
    }
    return HUE_saberDe( pc, SKILL_LORE_NATURE ); // animales, bestias, alimanas, gigantes, feericos, cambiaformas
}

string HUE_tamano( object o );
string HUE_tamano( object o ) {
    int n = PRCGetCreatureSize( o );
    if( n <= CREATURE_SIZE_SMALL )  return ", de tamaño pequeño";
    if( n == CREATURE_SIZE_MEDIUM ) return ", de tamaño mediano";
    if( n == CREATURE_SIZE_LARGE )  return ", de tamaño grande";
    if( n == CREATURE_SIZE_HUGE )   return ", de tamaño enorme";
    return ", de tamaño colosal";
}

// Que dejo las huellas, para la ventana: siempre dice si es un grupo y el tamano; el nombre de la criatura, solo si la tirada de Saber acierta.
// nVeces: cuantos son.
string HUE_queEs( object pc, object o, int nVeces );
string HUE_queEs( object pc, object o, int nVeces ) {
    int nTipo = HUE_tipo( o );
    int bGrupo = nVeces > 1;
    if( HUE_esHumanoide( nTipo ) )
        return ( bGrupo ? "Un grupo de humanoides" : "Un humanoide" ) + HUE_tamano( o );
    int nSaber = HUE_saber( pc, nTipo );
    if( nSaber >= 0 && d20() + nSaber >= 10 + FloatToInt( GetChallengeRating( o ) + 0.5 ) )
        return ( bGrupo ? "Un grupo: " : "" ) + GetName( o );
    if( nTipo == RACIAL_TYPE_ANIMAL )
        return ( bGrupo ? "Un grupo de animales" : "Un animal" ) + HUE_tamano( o );
    return ( bGrupo ? "Un grupo de criaturas que no reconoces" : "Una criatura que no reconoces" ) + HUE_tamano( o );
}

int HUE_esDelSpawn( object o, object pc );
int HUE_esDelSpawn( object o, object pc ) {
    return !GetIsPC( o ) && !GetIsDead( o ) && !GetIsDMPossessed( o ) && !GetIsObjectValid( GetMaster( o ) )
        && ( GetLocalFloat( o, "RSfae" ) > 0.0 || GetIsEnemy( pc, o ) ); // RSfae: criatura de un encuentro del RandomSpawn (rs_itf)
}

const int   HUE_GRUPOS    = 12;    // grupos que se miran como maximo
const float HUE_JUNTAS    = 25.0;  // criaturas a esta distancia son del mismo grupo

// Grupos de criaturas del area que la tirada alcanza a encontrar. Devuelve las filas de la ventana (json array de NuiRow).
json HUE_criaturas( object pc, int nTirada, int nCdBase, int bRastrear );
json HUE_criaturas( object pc, int nTirada, int nCdBase, int bRastrear ) {
    json jFilas = JsonArray();
    object area = GetArea( pc );
    int nG = 0;
    int i;
    object o = GetFirstObjectInArea( area, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( o ) ) {
        if( HUE_esDelSpawn( o, pc ) ) {
            for( i = 0; i < nG; i++ )
                if( GetDistanceBetween( o, GetLocalObject( pc, "HUEgA" + IntToString( i ) ) ) <= HUE_JUNTAS )
                    break;
            string s = IntToString( i );
            if( i == nG && nG < HUE_GRUPOS ) {
                nG++;
                SetLocalObject( pc, "HUEgA" + s, o ); // el primero que se encontro: da la posicion
                SetLocalObject( pc, "HUEgJ" + s, o ); // el de mas CR: da el tipo
                SetLocalInt( pc, "HUEgN" + s, 1 );
            }
            else if( i < nG ) {
                SetLocalInt( pc, "HUEgN" + s, GetLocalInt( pc, "HUEgN" + s ) + 1 );
                if( GetChallengeRating( o ) > GetChallengeRating( GetLocalObject( pc, "HUEgJ" + s ) ) )
                    SetLocalObject( pc, "HUEgJ" + s, o );
            }
        }
        o = GetNextObjectInArea( area, OBJECT_TYPE_CREATURE );
    }
    vector vYo = GetPosition( pc );
    for( i = 0; i < nG; i++ ) {
        string s = IntToString( i );
        object oLugar = GetLocalObject( pc, "HUEgA" + s );
        object oJefe = GetLocalObject( pc, "HUEgJ" + s );
        int n = GetLocalInt( pc, "HUEgN" + s );
        DeleteLocalObject( pc, "HUEgA" + s );
        DeleteLocalObject( pc, "HUEgJ" + s );
        DeleteLocalInt( pc, "HUEgN" + s );
        int nCd = nCdBase - ( n > 1 ? 3 : 0 ) + HUE_ajusteTamano( PRCGetCreatureSize( oJefe ) );
        if( nTirada < nCd || ( !bRastrear && nCd > 10 ) )
            continue;
        string sRumbo = HUE_rumbo( GetPosition( oLugar ) - vYo );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, NuiWidth( NuiLabel( JsonString( "Hacia " + sRumbo ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 150.0 ) );
        jFila = JsonArrayInsert( jFila, NuiLabel( JsonString( HUE_queEs( pc, oJefe, n ) ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ) );
        jFilas = JsonArrayInsert( jFilas, NuiHeight( NuiRow( jFila ), 26.0 ) );
    }
    return jFilas;
}

// Ventana con lo encontrado: arriba el rastro del jugador (si hay) y abajo los grupos de criaturas.
void HUE_ventana( object pc, string sTexto, json jFilas );
void HUE_ventana( object pc, string sTexto, json jFilas ) {
    int nVieja = NuiFindWindow( pc, "rdo_huellas" );
    if( nVieja != 0 )
        NuiDestroy( pc, nVieja );
    json jCol = JsonArray();
    float fAlto = 50.0;
    if( sTexto != "" ) {
        jCol = JsonArrayInsert( jCol, NuiHeight( NuiText( JsonString( sTexto ), FALSE, NUI_SCROLLBARS_AUTO ), 110.0 ) );
        fAlto += 118.0;
    }
    int n = JsonGetLength( jFilas );
    if( n > 0 ) {
        float fLista = 34.0 * IntToFloat( n > 7 ? 7 : n ) + 14.0;
        jCol = JsonArrayInsert( jCol, NuiHeight( NuiGroup( NuiCol( jFilas ), FALSE, NUI_SCROLLBARS_AUTO ), fLista ) );
        fAlto += fLista + 10.0;
    }
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Huellas" ), NuiRect( -1.0, -1.0, 600.0, fAlto ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    NuiCreate( pc, jVentana, "rdo_huellas" );
}

void HUE_resolver( object pc, location lInicio );
void HUE_resolver( object pc, location lInicio ) {
    if( !GetIsObjectValid( pc ) || GetIsDead( pc ) )
        return;
    object area = GetArea( pc );
    if( area != GetAreaFromLocation( lInicio ) || GetDistanceBetweenLocations( GetLocation( pc ), lInicio ) > 3.0 ) {
        FloatingTextStringOnCreature( "Te mueves y dejas de buscar huellas.", pc, FALSE );
        return;
    }
    int bOtro = GetLocalInt( pc, "HUEotro" );
    DeleteLocalInt( pc, "HUEotro" );
    int bRastrear = GetHasFeat( FEAT_TRACK, pc ) || GetLevelByClass( CLASS_TYPE_RANGER, pc ) > 0;
    int nDado = d20();
    int nSup = GetSkillRank( SKILL_SURVIVAL, pc );
    int nTirada = nDado + nSup;
    int nCdBase = RDO_terrenoCd( RDO_terreno( area ) );
    if( !GetIsAreaInterior( area ) && GetIsAreaAboveGround( area ) ) {
        if( GetIsNight() )
            nCdBase += 3;
        if( GetWeather( area ) != WEATHER_CLEAR )
            nCdBase += 3;
    }
    SendMessageToPC( pc, "Buscar huellas: " + IntToString( nDado ) + " + " + IntToString( nSup ) + " = " + IntToString( nTirada ) );

    string sSigue = GetLocalString( pc, "HUEsigue" );
    string sPj = "";
    int n, nTam, nGrupo, nRaza, nHerido, nEdad, nMargen;
    int nOtros = 0;
    if( nCdBase > 0 && GetIsObjectValid( area ) ) {
        HUE_tabla();
        vector v = GetPosition( pc );
        // de cada personaje, su paso mas reciente por aca
        sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT pj, MAX(n), sig, her, tam, grupo, raza, CAST(strftime('%s','now') AS INTEGER) - t FROM huella " +
            "WHERE area = @a AND pj <> @yo AND (x-@x)*(x-@x) + (y-@y)*(y-@y) < @d GROUP BY pj ORDER BY 2 DESC;" );
        SqlBindString( q, "@a", ObjectToString( area ) );
        SqlBindString( q, "@yo", HUE_clave( pc ) );
        SqlBindFloat( q, "@x", v.x );
        SqlBindFloat( q, "@y", v.y );
        SqlBindFloat( q, "@d", HUE_RADIO * HUE_RADIO );
        while( SqlStep( q ) ) {
            string s = SqlGetString( q, 0 );
            object oEl = GetLocalObject( GetModule(), "HUE_" + s );
            if( GetIsObjectValid( oEl ) && GetFactionEqual( oEl, pc ) )
                continue; // las de mi propio grupo no
            int nCd = nCdBase + ( SqlGetInt( q, 2 ) ? 5 : 0 ) - ( SqlGetInt( q, 3 ) ? 2 : 0 )
                + HUE_ajusteTamano( SqlGetInt( q, 4 ) ) - ( SqlGetInt( q, 5 ) > 1 ? 3 : 0 );
            if( nTirada < nCd || ( !bRastrear && nCd > 10 ) )
                continue;
            // sigue con el que ya venia siguiendo; con "/huellas otro", con cualquiera menos ese
            int bElegir = sPj == "" ? TRUE : ( bOtro ? sPj == sSigue : s == sSigue );
            if( sPj != "" )
                nOtros++;
            if( bElegir ) {
                sPj = s;
                n = SqlGetInt( q, 1 );
                nHerido = SqlGetInt( q, 3 );
                nTam = SqlGetInt( q, 4 );
                nGrupo = SqlGetInt( q, 5 );
                nRaza = SqlGetInt( q, 6 );
                nEdad = SqlGetInt( q, 7 );
                nMargen = nTirada - nCd;
            }
        }
    }
    json jFilas = nCdBase > 0 ? HUE_criaturas( pc, nTirada, nCdBase, bRastrear ) : JsonArray();
    if( sPj == "" && JsonGetLength( jFilas ) > 0 ) {
        SetLocalInt( pc, "HUEespera", HUE_ahora() + 30 );
        HUE_ventana( pc, "", jFilas );
        return;
    }
    if( sPj == "" ) {
        SetLocalInt( pc, "HUEespera", HUE_ahora() + 60 );
        FloatingTextStringOnCreature( "No encuentras ningún rastro que puedas seguir.", pc, FALSE );
        return;
    }
    SetLocalString( pc, "HUEsigue", sPj );
    SetLocalInt( pc, "HUEespera", HUE_ahora() + 6 );
    int nHoras = FloatToInt( IntToFloat( nEdad ) / HoursToSeconds( 1 ) );
    string sTexto = "Encuentras huellas de hace " + ( nHoras < 1 ? "menos de una hora" : ( nHoras == 1 ? "una hora" : "unas " + IntToString( nHoras ) + " horas" ) ) + ". ";
    sTexto += HUE_mostrar( pc, sPj, n, nTam );
    if( nMargen >= 5 ) {
        sTexto += " Son de alguien de tamaño " + ( nTam <= CREATURE_SIZE_SMALL ? "pequeño" : ( nTam >= CREATURE_SIZE_LARGE ? "grande" : "mediano" ) );
        sTexto += nGrupo > 1 ? ", en un grupo de unos " + IntToString( nGrupo ) + "." : ", que iba solo.";
    }
    if( nMargen >= 10 ) {
        string sRaza = GetStringByStrRef( StringToInt( Get2DAString( "racialtypes", "Name", nRaza ) ) );
        if( sRaza != "" )
            sTexto += " Raza: " + sRaza + ".";
    }
    if( nHerido )
        sTexto += " Hay gotas de sangre.";
    if( nOtros > 0 )
        sTexto += " También hay otros rastros: escribe /huellas otro para seguir uno distinto.";
    SendMessageToPC( pc, sTexto );
    HUE_ventana( pc, sTexto, jFilas );
}

void HUE_buscar( object pc );
void HUE_buscar( object pc ) {
    if( !GetIsObjectValid( GetArea( pc ) ) || GetIsDead( pc ) )
        return;
    if( GetIsInCombat( pc ) ) {
        FloatingTextStringOnCreature( "No puedes buscar huellas en combate.", pc, FALSE );
        return;
    }
    int nFalta = GetLocalInt( pc, "HUEespera" ) - HUE_ahora();
    if( nFalta > 0 && nFalta <= 60 ) {
        FloatingTextStringOnCreature( "Espera " + IntToString( nFalta ) + " segundos para volver a buscar huellas.", pc, FALSE );
        return;
    }
    if( RDO_terrenoCd( RDO_terreno( GetArea( pc ) ) ) == 0 ) {
        FloatingTextStringOnCreature( "Aquí no quedan huellas.", pc, FALSE );
        return;
    }
    SetLocalInt( pc, "HUEespera", HUE_ahora() + 4 );
    AssignCommand( pc, ClearAllActions() );
    AssignCommand( pc, PlayAnimation( ANIMATION_LOOPING_GET_LOW, 1.0, 3.0 ) );
    DelayCommand( 3.2, HUE_resolver( pc, GetLocation( pc ) ) );
}
