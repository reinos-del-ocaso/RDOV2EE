// (12/2026) Rastreo de jugadores.
// - Cada PJ deja un punto por pulso (6 s) si se movio 2 metros o mas; se guardan los ultimos HUE_MAX en una tabla en memoria del modulo
//   (se vacia al reiniciar). No dejan rastro: quien vuela, el druida con Pisada sin rastro en areas naturales ni las areas sin terreno.
// - Buscar huellas (dote 27152 o /huellas): 1d20 + Supervivencia contra la dificultad del terreno (rdo_terreno_inc) con estos ajustes: +3 de noche,
//   +3 si nieva (al aire libre), lo que corresponda por la lluvia (HUE_lluvia: segun el terreno y si el rastro es de antes, durante o despues), -3 si es un grupo y el tamano (HUE_ajusteTamano). Sin la dote Rastrear solo se siguen rastros de
//   dificultad 10 o menos (explorador: siempre la tiene). Una ventana lista lo encontrado con esa unica tirada:
//   * Grupos de criaturas del area (HUE_criaturas): rumbo, si es un grupo y tamano. Los humanoides siempre salen como humanoides; a las demas
//     se las reconoce con 1d20 + el Saber que corresponde a su tipo (HUE_saber) contra 10 + CR, si tiene al menos un rango.
//   * Debajo, el rastro de jugador mas fresco que pase cerca (HUE_jugadores); nunca el propio, y solo de quien no esta en el area, esta a 90 m o mas,
//     o va escondido. Dice raza y tipo de armadura. Si iba en sigilo, se suma a la dificultad su tirada
//     de Esconderse y no se sabe quien era. -2 si sangraba.
// - Boton Seguir: muestra las huellas en el piso solo a el (NWNX Visibility; sin ese plugin no se ven) y lo hace caminar de punto en punto. Un clic
//   para moverse lo corta. Si el rastro pasa a otra area, la tiene que cruzar antes de un minuto.
// - Una sola tirada por cada paso de alguien por un area (columna vis; tabla huella_tirada): si falla, no la puede repetir aunque salga y vuelva a
//   entrar o se desconecte. Tira de nuevo recien cuando encuentra su rastro en otra area, o si el otro volvio a pasar por esta.
// - Boton Mirar (criaturas): cierra la ventana, el PJ gira hacia el grupo y recibe lo que averiguo.
// - Modo de prueba (rdo_prueba_inc): siempre acierta, reconoce todo, no espera, no gasta la tirada y muestra dificultades.
#include "rdo_terreno_inc"
#include "rdo_prueba_inc"
#include "rdo_const_skill"
#include "prc_feat_const"
#include "prc_class_const"
#include "Fly_inc"
#include "nwnx_core"
#include "nwnx_visibility"
#include "nw_inc_nui"
#include "prc_inc_racial"
#include "inc_item_props"

const int   HUE_DOTE     = 27152;
const int   HUE_MAX      = 240;   // puntos por personaje: 24 minutos de marcha
const float HUE_RADIO    = 15.0;  // hasta donde busca alrededor
const float HUE_PASO     = 3.0;   // metros entre huellas
const int   HUE_PIES     = 26;    // huellas que se muestran
const float HUE_DURA     = 60.0;
const int   HUE_SIGILO_TIRADA = TRUE; // TRUE: suma 1d20 + Esconderse del que huye; FALSE: suma 5, como en mesa
const int   HUE_RASTROS  = 1;     // rastros de jugadores en la ventana: el mas fresco que encuentre
const float HUE_LEJOS    = 90.0;  // si esta en la misma area y sin esconderse, a menos de esto no se lo rastrea
const float HUE_SALTO    = 60.0;  // dos puntos seguidos mas lejos que esto: se teletransporto

void HUE_tabla();
void HUE_tabla() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "HUEtabla" ) )
        return;
    SetLocalInt( oMod, "HUEtabla", TRUE );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS huella(n INTEGER PRIMARY KEY AUTOINCREMENT, pj TEXT, area TEXT, x REAL, y REAL, z REAL, " +
        "t INTEGER, sig INTEGER, her INTEGER, tam INTEGER, grupo INTEGER, raza INTEGER, hid INTEGER, arm INTEGER, vis INTEGER);" ) );
    SqlStep( SqlPrepareQueryObject( oMod, "CREATE TABLE IF NOT EXISTS huella_tirada(yo TEXT, pj TEXT, vis INTEGER, ok INTEGER, PRIMARY KEY(yo, pj, vis));" ) );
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

// 0 sin armadura, 1 ligera, 2 media, 3 pesada (por la CA base)
int HUE_armadura( object pc );
int HUE_armadura( object pc ) {
    object o = GetItemInSlot( INVENTORY_SLOT_CHEST, pc );
    if( !GetIsObjectValid( o ) )
        return 0;
    int nCa = GetBaseAC( o );
    return nCa < 1 ? 0 : ( nCa <= 3 ? 1 : ( nCa <= 5 ? 2 : 3 ) );
}

void HUE_cruzo( object pc );
int HUE_lluvia( object area, int nT ); // ajuste por la lluvia, ver abajo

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
    if( GetAreaFromLocation( ultimo ) != area || GetLocalInt( pc, "HUEvis" ) == 0 )
        SetLocalInt( pc, "HUEvis", HUE_ahora() ); // cada paso por un area tiene su numero
    if( GetLocalString( pc, "HUEfArea" ) != "" )
        HUE_cruzo( pc ); // venia siguiendo un rastro que cambio de area
    if( Fly_GetIsHovering( pc ) || ( GetHasFeat( FEAT_TRACKLESS_STEP, pc ) && GetIsAreaNatural( area ) ) )
        return;
    HUE_tabla();
    string sPj = HUE_clave( pc );
    SetLocalObject( GetModule(), "HUE_" + sPj, pc );
    vector v = GetPositionFromLocation( lugar );
    sqlquery q = SqlPrepareQueryObject( GetModule(), "INSERT INTO huella(pj, area, x, y, z, t, sig, her, tam, grupo, raza, hid, arm, vis) " +
        "VALUES(@p, @a, @x, @y, @z, CAST(strftime('%s','now') AS INTEGER), @s, @h, @c, @g, @r, @i, @m, @v);" );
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
    SqlBindInt( q, "@i", GetSkillRank( SKILL_HIDE, pc ) );
    SqlBindInt( q, "@m", HUE_armadura( pc ) );
    SqlBindInt( q, "@v", GetLocalInt( pc, "HUEvis" ) );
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

// Recorre el rastro de sPj desde el punto n. Devuelve el rumbo ("Hacia el norte") y deja en la variable HUEfin del PJ donde termina.
// Con bPies pone ademas las huellas en el piso, visibles solo para pc.
string HUE_mostrar( object pc, string sPj, int n, int nTam, int bPies );
string HUE_mostrar( object pc, string sPj, int n, int nTam, int bPies ) {
    object area = GetArea( pc );
    int bVer = bPies && NWNX_Core_PluginExists( "NWNX_Visibility" );
    if( bPies )
        HUE_borrarPies( pc );
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT area, x, y, z FROM huella WHERE pj = @p AND n >= @n ORDER BY n LIMIT 60;" );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@n", n );
    vector vIni;
    vector vAnt;
    int nPies = 0;
    int nPuntos = 0;
    float fResto = 0.0; // metros que faltan para la proxima huella
    string sFin = ""; // termina en esta area
    while( SqlStep( q ) ) {
        vector v = Vector( SqlGetFloat( q, 1 ), SqlGetFloat( q, 2 ), SqlGetFloat( q, 3 ) );
        if( SqlGetString( q, 0 ) != ObjectToString( area ) ) {
            sFin = "sale hacia " + GetName( StringToObject( SqlGetString( q, 0 ) ) );
            break;
        }
        if( nPuntos == 0 )
            vIni = v;
        else {
            vector vD = v - vAnt;
            float fLargo = VectorMagnitude( vD );
            if( fLargo > HUE_SALTO ) {
                sFin = "se corta de golpe";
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
            sFin = "sigue más adelante";
            break;
        }
    }
    SetLocalString( pc, "HUEfin", sFin );
    if( VectorMagnitude( vAnt - vIni ) < 1.0 )
        return "Aquí mismo";
    return "Hacia " + HUE_rumbo( vAnt - vIni );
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
    if( PRB_activo( pc ) || nSaber >= 0 && d20() + nSaber >= 10 + FloatToInt( GetChallengeRating( o ) + 0.5 ) )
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
        // las criaturas estan ahi ahora: cuenta como rastro recien dejado
        int nCd = nCdBase + HUE_lluvia( area, HUE_ahora() ) - ( n > 1 ? 3 : 0 ) + HUE_ajusteTamano( PRCGetCreatureSize( oJefe ) );
        if( PRB_activo( pc ) )
            SendMessageToPC( pc, "[Prueba] " + GetName( oJefe ) + " x" + IntToString( n ) + ": dificultad " + IntToString( nCd ) );
        else if( nTirada < nCd || ( !bRastrear && nCd > 10 ) )
            continue;
        string sRumbo = HUE_rumbo( GetPosition( oLugar ) - vYo );
        string sQue = HUE_queEs( pc, oJefe, n );
        string sFila = IntToString( JsonGetLength( jFilas ) );
        SetLocalLocation( pc, "HUEcLoc" + sFila, GetLocation( oLugar ) );
        SetLocalString( pc, "HUEcTx" + sFila, sQue + ", hacia " + sRumbo + "." );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, NuiWidth( NuiLabel( JsonString( "Hacia " + sRumbo ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 150.0 ) );
        jFila = JsonArrayInsert( jFila, NuiLabel( JsonString( sQue ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ) );
        jFila = JsonArrayInsert( jFila, NuiWidth( NuiId( NuiButton( JsonString( "Mirar" ) ), "hue_mir_" + sFila ), 80.0 ) );
        jFilas = JsonArrayInsert( jFilas, NuiHeight( NuiRow( jFila ), 32.0 ) );
    }
    return jFilas;
}

const int HUE_BARRO_HORAS = 4; // horas del juego que el suelo sigue mojado despues de llover

// Ajuste a la dificultad por la lluvia para un rastro dejado en el momento nT (segundos desde 1970). Solo al aire libre; el pantano ya esta mojado.
//                     antes de llover  lloviendo  hasta 4 horas despues
// bosque/pradera/colinas      +4           -4              -4
// costa/desierto              +5           +3              -2
// montana/ruinas/ciudad       +2           +3              -4   (pisadas mojadas sobre piedra)
int HUE_lluvia( object area, int nT );
int HUE_lluvia( object area, int nT ) {
    object oMod = GetModule();
    int nDesde = GetLocalInt( oMod, "CLIllDesde" );
    if( nDesde == 0 || GetIsAreaInterior( area ) || !GetIsAreaAboveGround( area ) )
        return 0;
    string s = RDO_terreno( area );
    int bBlando = s == "bosque" || s == "pradera" || s == "colinas";
    int bArena = s == "costa" || s == "desierto";
    int bPiedra = s == "montana" || s == "ruinas" || s == "ciudad";
    if( !bBlando && !bArena && !bPiedra )
        return 0;
    if( s == "desierto" && !GetLocalInt( oMod, "CLIllConj" ) )
        return 0; // en el desierto solo llueve por un conjuro
    if( nT < nDesde )
        return bBlando ? 4 : ( bArena ? 5 : 2 );
    int nHasta = GetLocalInt( oMod, "CLIllHasta" );
    if( nHasta == 0 || nT <= nHasta )
        return bBlando ? -4 : 3;
    if( nT - nHasta > HUE_BARRO_HORAS * FloatToInt( HoursToSeconds( 1 ) ) )
        return 0;
    return bArena ? -2 : -4;
}

// Dificultad base de rastrear en el area donde esta pc (terreno, noche y nieve). 0 = no quedan huellas.
int HUE_cdArea( object area );
int HUE_cdArea( object area ) {
    int nCd = RDO_terrenoCd( RDO_terreno( area ) );
    if( nCd > 0 && !GetIsAreaInterior( area ) && GetIsAreaAboveGround( area ) ) {
        if( GetIsNight() )
            nCd += 3;
        if( GetWeather( area ) == WEATHER_SNOW )
            nCd += 3; // la lluvia va aparte, segun cuando se dejo el rastro (HUE_lluvia)
    }
    return nCd;
}

// nSigilo: lo que suma haber ido en sigilo (HUE_sigilo), 0 si no.
int HUE_cdJugador( int nCdBase, int nSigilo, int bHerido, int nTam, int nGrupo );
int HUE_cdJugador( int nCdBase, int nSigilo, int bHerido, int nTam, int nGrupo ) {
    return nCdBase + nSigilo - ( bHerido ? 2 : 0 ) - ( nGrupo > 1 ? 3 : 0 ) + HUE_ajusteTamano( nTam );
}

int HUE_sigilo( int nEsconderse );
int HUE_sigilo( int nEsconderse ) {
    int n = HUE_SIGILO_TIRADA ? d20() + nEsconderse : 5;
    return n < 1 ? 1 : n;
}

// Resultado ya tirado por pc para ese paso de sPj por un area: 0 todavia no tiro, 1 acerto, 2 fallo.
int HUE_resultado( object pc, string sPj, int nVis );
int HUE_resultado( object pc, string sPj, int nVis ) {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT ok FROM huella_tirada WHERE yo = @y AND pj = @p AND vis = @v;" );
    SqlBindString( q, "@y", HUE_clave( pc ) );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@v", nVis );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

void HUE_anotar( object pc, string sPj, int nVis, int bAcierto );
void HUE_anotar( object pc, string sPj, int nVis, int bAcierto ) {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "INSERT OR REPLACE INTO huella_tirada(yo, pj, vis, ok) VALUES(@y, @p, @v, @o);" );
    SqlBindString( q, "@y", HUE_clave( pc ) );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@v", nVis );
    SqlBindInt( q, "@o", bAcierto ? 1 : 2 );
    SqlStep( q );
}

int HUE_sabeRastrear( object pc );
int HUE_sabeRastrear( object pc ) {
    return GetHasFeat( FEAT_TRACK, pc ) || GetLevelByClass( CLASS_TYPE_RANGER, pc ) > 0;
}

// Rastros de jugadores cerca de pc que la tirada alcanza. Filas con el boton Seguir (hue_seg_<i>); el rastro de cada una queda en HUEr<i>.
json HUE_jugadores( object pc, int nTirada, int nCdBase, int bRastrear );
json HUE_jugadores( object pc, int nTirada, int nCdBase, int bRastrear ) {
    json jFilas = JsonArray();
    vector v = GetPosition( pc );
    int nFila = 0;
    HUE_tabla();
    // de cada personaje, su paso mas reciente por aca
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT pj, MAX(n), sig, her, tam, grupo, raza, hid, arm, CAST(strftime('%s','now') AS INTEGER) - t, vis FROM huella " +
        "WHERE area = @a AND pj <> @yo AND (x-@x)*(x-@x) + (y-@y)*(y-@y) < @d GROUP BY pj ORDER BY 2 DESC;" );
    SqlBindString( q, "@a", ObjectToString( GetArea( pc ) ) );
    SqlBindString( q, "@yo", HUE_clave( pc ) );
    SqlBindFloat( q, "@x", v.x );
    SqlBindFloat( q, "@y", v.y );
    SqlBindFloat( q, "@d", HUE_RADIO * HUE_RADIO );
    while( nFila < HUE_RASTROS && SqlStep( q ) ) {
        string sPj = SqlGetString( q, 0 );
        object oEl = GetLocalObject( GetModule(), "HUE_" + sPj );
        if( GetIsObjectValid( oEl ) && GetFactionEqual( oEl, pc ) && !PRB_activo( pc ) )
            continue; // las de mi propio grupo no
        // a quien esta a la vista y cerca no hace falta rastrearlo
        if( GetIsObjectValid( oEl ) && GetArea( oEl ) == GetArea( pc ) && GetStealthMode( oEl ) != STEALTH_MODE_ACTIVATED &&
            GetDistanceBetween( oEl, pc ) < HUE_LEJOS )
            continue;
        int n = SqlGetInt( q, 1 );
        int bSigilo = SqlGetInt( q, 2 );
        int bHerido = SqlGetInt( q, 3 );
        int nTam = SqlGetInt( q, 4 );
        int nGrupo = SqlGetInt( q, 5 );
        int nVis = SqlGetInt( q, 10 );
        int nRes = HUE_resultado( pc, sPj, nVis );
        int nCdRastro = nCdBase + HUE_lluvia( GetArea( pc ), HUE_ahora() - SqlGetInt( q, 9 ) ); // segun cuando paso
        if( PRB_activo( pc ) ) {
            nRes = 1;
            SendMessageToPC( pc, "[Prueba] " + sPj + ": dificultad " + IntToString( HUE_cdJugador( nCdRastro, bSigilo ? HUE_sigilo( SqlGetInt( q, 7 ) ) : 0, bHerido, nTam, nGrupo ) ) );
        }
        if( nRes == 0 ) {
            int nCd = HUE_cdJugador( nCdRastro, bSigilo ? HUE_sigilo( SqlGetInt( q, 7 ) ) : 0, bHerido, nTam, nGrupo );
            nRes = nTirada < nCd || ( !bRastrear && nCd > 10 ) ? 2 : 1;
            HUE_anotar( pc, sPj, nVis, nRes == 1 );
        }
        if( nRes == 2 )
            continue;
        string sQue;
        if( bSigilo )
            sQue = "Alguien que cuidaba sus pasos";
        else {
            sQue = GetStringByStrRef( StringToInt( Get2DAString( "racialtypes", "Name", SqlGetInt( q, 6 ) ) ) );
            if( sQue == "" )
                sQue = "Alguien";
            switch( SqlGetInt( q, 8 ) ) {
                case 0: sQue += ", sin armadura"; break;
                case 1: sQue += ", armadura ligera"; break;
                case 2: sQue += ", armadura media"; break;
                case 3: sQue += ", armadura pesada"; break;
            }
        }
        if( nGrupo > 1 )
            sQue += ", en grupo";
        if( bHerido )
            sQue += ", sangrando";
        int nHoras = FloatToInt( IntToFloat( SqlGetInt( q, 9 ) ) / HoursToSeconds( 1 ) );
        sQue += nHoras < 1 ? ", hace menos de una hora" : ( nHoras == 1 ? ", hace una hora" : ", hace unas " + IntToString( nHoras ) + " horas" );
        string sRumbo = HUE_mostrar( pc, sPj, n, nTam, FALSE );
        string sFin = GetLocalString( pc, "HUEfin" );
        if( sFin != "" )
            sQue += "; " + sFin;
        string s = IntToString( nFila );
        SetLocalString( pc, "HUErPj" + s, sPj );
        SetLocalInt( pc, "HUErN" + s, n );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, NuiWidth( NuiLabel( JsonString( sRumbo ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 150.0 ) );
        jFila = JsonArrayInsert( jFila, NuiText( JsonString( sQue ), FALSE, NUI_SCROLLBARS_NONE ) );
        jFila = JsonArrayInsert( jFila, NuiWidth( NuiId( NuiButton( JsonString( "Seguir" ) ), "hue_seg_" + s ), 80.0 ) );
        jFilas = JsonArrayInsert( jFilas, NuiHeight( NuiRow( jFila ), 44.0 ) );
        nFila++;
    }
    return jFilas;
}

json HUE_titulo( string s );
json HUE_titulo( string s ) {
    return NuiHeight( NuiLabel( JsonString( s ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 24.0 );
}

// Arriba los grupos de criaturas, abajo los rastros de jugadores (arriba de todo si no hay criaturas).
void HUE_ventana( object pc, json jCriaturas, json jJugadores );
void HUE_ventana( object pc, json jCriaturas, json jJugadores ) {
    int nVieja = NuiFindWindow( pc, "rdo_huellas" );
    if( nVieja != 0 )
        NuiDestroy( pc, nVieja );
    json jCol = JsonArray();
    float fAlto = 50.0;
    int n = JsonGetLength( jCriaturas );
    if( n > 0 ) {
        float fLista = 40.0 * IntToFloat( n > 6 ? 6 : n ) + 14.0;
        jCol = JsonArrayInsert( jCol, HUE_titulo( "Huellas de criaturas" ) );
        jCol = JsonArrayInsert( jCol, NuiHeight( NuiGroup( NuiCol( jCriaturas ), FALSE, NUI_SCROLLBARS_AUTO ), fLista ) );
        fAlto += fLista + 42.0;
    }
    n = JsonGetLength( jJugadores );
    if( n > 0 ) {
        float fLista = 52.0 * IntToFloat( n > 3 ? 3 : n ) + 14.0;
        jCol = JsonArrayInsert( jCol, HUE_titulo( "Rastros de viajeros" ) );
        jCol = JsonArrayInsert( jCol, NuiHeight( NuiGroup( NuiCol( jJugadores ), FALSE, NUI_SCROLLBARS_AUTO ), fLista ) );
        fAlto += fLista + 42.0;
    }
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( "Huellas" ), NuiRect( -1.0, -1.0, 640.0, fAlto ),
        JsonBool( FALSE ), JsonBool( FALSE ), JsonBool( TRUE ), JsonBool( FALSE ), JsonBool( TRUE ) );
    NuiCreate( pc, jVentana, "rdo_huellas" );
}

int HUE_tirar( object pc );
int HUE_tirar( object pc ) {
    int nDado = d20();
    int nSup = GetSkillRank( SKILL_SURVIVAL, pc );
    SendMessageToPC( pc, "Buscar huellas: " + IntToString( nDado ) + " + " + IntToString( nSup ) + " = " + IntToString( nDado + nSup ) );
    return nDado + nSup;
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
    int nCdBase = HUE_cdArea( area );
    if( nCdBase == 0 )
        return;
    int bRastrear = HUE_sabeRastrear( pc );
    int nTirada = HUE_tirar( pc );
    if( PRB_activo( pc ) )
        SendMessageToPC( pc, "[Prueba] Terreno " + RDO_terreno( area ) + ": dificultad " + IntToString( nCdBase ) + " con noche y nieve; lluvia para lo recién pisado " + IntToString( HUE_lluvia( area, HUE_ahora() ) ) );
    json jCriaturas = HUE_criaturas( pc, nTirada, nCdBase, bRastrear );
    json jJugadores = HUE_jugadores( pc, nTirada, nCdBase, bRastrear );
    if( JsonGetLength( jCriaturas ) == 0 && JsonGetLength( jJugadores ) == 0 ) {
        SetLocalInt( pc, "HUEespera", HUE_ahora() + 60 );
        FloatingTextStringOnCreature( "No encuentras ningún rastro que puedas seguir.", pc, FALSE );
        return;
    }
    SetLocalInt( pc, "HUEespera", HUE_ahora() + 30 );
    HUE_ventana( pc, jCriaturas, jJugadores );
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
    if( nFalta > 0 && nFalta <= 60 && !PRB_activo( pc ) ) {
        FloatingTextStringOnCreature( "Espera " + IntToString( nFalta ) + " segundos para volver a buscar huellas.", pc, FALSE );
        return;
    }
    if( HUE_cdArea( GetArea( pc ) ) == 0 ) {
        FloatingTextStringOnCreature( "Aquí no quedan huellas.", pc, FALSE );
        return;
    }
    SetLocalInt( pc, "HUEespera", HUE_ahora() + 4 );
    AssignCommand( pc, ClearAllActions() );
    AssignCommand( pc, PlayAnimation( ANIMATION_LOOPING_GET_LOW, 1.0, 3.0 ) );
    DelayCommand( 3.2, HUE_resolver( pc, GetLocation( pc ) ) );
}

///////////////////////////////// seguir un rastro ////////////////////////////////
// Variables del PJ: HUEfPj (a quien sigue), HUEfN (ultimo punto alcanzado), HUEfVis (paso por el area que ya gano), HUEfArea (area a la que tiene que cruzar) y HUEfHasta.

void HUE_dejar( object pc );
void HUE_dejar( object pc ) {
    DeleteLocalString( pc, "HUEfPj" );
    DeleteLocalString( pc, "HUEfArea" );
}

void HUE_caminar( object pc );

// Llego al punto n (accion del PJ: si hizo clic para moverse, la cola se borro y esto no se ejecuta)
void HUE_llego( int nTurno, int n );
void HUE_llego( int nTurno, int n ) {
    if( GetLocalString( OBJECT_SELF, "HUEfPj" ) == "" || nTurno != GetLocalInt( OBJECT_SELF, "HUEfTurno" ) )
        return;
    SetLocalInt( OBJECT_SELF, "HUEfN", n );
    DelayCommand( 0.1, HUE_caminar( OBJECT_SELF ) );
}

// Va al proximo punto del rastro. Al empezar en un area nueva tira (una sola vez, ver HUE_resultado).
void HUE_caminar( object pc ) {
    string sPj = GetLocalString( pc, "HUEfPj" );
    object area = GetArea( pc );
    if( sPj == "" || !GetIsObjectValid( area ) || GetIsDead( pc ) || GetIsInCombat( pc ) )
        return;
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT n, area, x, y, z, sig, her, tam, grupo, hid, vis, t FROM huella WHERE pj = @p AND n > @n AND (@t = 0 OR n <= @t) ORDER BY n LIMIT 1;" );
    SqlBindString( q, "@p", sPj );
    SqlBindInt( q, "@n", GetLocalInt( pc, "HUEfN" ) );
    SqlBindInt( q, "@t", GetLocalInt( pc, "HUEfTope" ) );
    if( !SqlStep( q ) ) {
        FloatingTextStringOnCreature( "El rastro termina aquí.", pc, FALSE );
        HUE_dejar( pc );
        return;
    }
    string sArea = SqlGetString( q, 1 );
    if( sArea != ObjectToString( area ) ) {
        SetLocalString( pc, "HUEfArea", sArea );
        SetLocalInt( pc, "HUEfHasta", HUE_ahora() + 60 );
        FloatingTextStringOnCreature( "El rastro sale hacia " + GetName( StringToObject( sArea ) ) + ". Cruza para seguirlo.", pc, FALSE );
        return;
    }
    vector v = Vector( SqlGetFloat( q, 2 ), SqlGetFloat( q, 3 ), SqlGetFloat( q, 4 ) );
    if( VectorMagnitude( v - GetPosition( pc ) ) > HUE_SALTO ) {
        FloatingTextStringOnCreature( "El rastro se corta de golpe.", pc, FALSE );
        HUE_dejar( pc );
        return;
    }
    int nVis = SqlGetInt( q, 10 );
    if( nVis != GetLocalInt( pc, "HUEfVis" ) ) {
        int nTam = SqlGetInt( q, 7 );
        int nRes = PRB_activo( pc ) ? 1 : HUE_resultado( pc, sPj, nVis );
        if( nRes == 0 ) {
            int nCdBase = HUE_cdArea( area );
            int nCd = HUE_cdJugador( nCdBase + HUE_lluvia( area, SqlGetInt( q, 11 ) ), SqlGetInt( q, 5 ) ? HUE_sigilo( SqlGetInt( q, 9 ) ) : 0, SqlGetInt( q, 6 ), nTam, SqlGetInt( q, 8 ) );
            nRes = nCdBase == 0 || HUE_tirar( pc ) < nCd || ( nCd > 10 && !HUE_sabeRastrear( pc ) ) ? 2 : 1;
            HUE_anotar( pc, sPj, nVis, nRes == 1 );
        }
        if( nRes == 2 ) {
            FloatingTextStringOnCreature( "Pierdes el rastro.", pc, FALSE );
            HUE_dejar( pc );
            return;
        }
        SetLocalInt( pc, "HUEfVis", nVis );
        HUE_mostrar( pc, sPj, SqlGetInt( q, 0 ), nTam, TRUE );
    }
    int nTurno = GetLocalInt( pc, "HUEfTurno" ) + 1;
    SetLocalInt( pc, "HUEfTurno", nTurno );
    AssignCommand( pc, ClearAllActions() );
    AssignCommand( pc, ActionMoveToLocation( Location( area, v, 0.0 ), TRUE ) );
    AssignCommand( pc, ActionDoCommand( HUE_llego( nTurno, SqlGetInt( q, 0 ) ) ) );
}

void HUE_seguir( object pc, string sPj, int n );
void HUE_seguir( object pc, string sPj, int n ) {
    HUE_dejar( pc );
    SetLocalString( pc, "HUEfPj", sPj );
    SetLocalInt( pc, "HUEfN", n - 1 );
    DeleteLocalInt( pc, "HUEfVis" );
    DeleteLocalInt( pc, "HUEfTope" );
    if( sPj == HUE_clave( pc ) ) { // modo de prueba: su propio rastro, sin contar los puntos que deje mientras lo sigue
        sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT MAX(n) FROM huella WHERE pj = @p;" );
        SqlBindString( q, "@p", sPj );
        if( SqlStep( q ) )
            SetLocalInt( pc, "HUEfTope", SqlGetInt( q, 0 ) );
    }
    HUE_caminar( pc );
}

// Cambio de area mientras seguia un rastro (lo llama el pulso)
void HUE_cruzo( object pc ) {
    if( HUE_ahora() > GetLocalInt( pc, "HUEfHasta" ) ) {
        HUE_dejar( pc );
        return;
    }
    if( ObjectToString( GetArea( pc ) ) != GetLocalString( pc, "HUEfArea" ) )
        return; // todavia no cruzo
    DeleteLocalString( pc, "HUEfArea" );
    HUE_caminar( pc );
}

// Evento NUI (qst_nui)
void HUE_onNui();
void HUE_onNui() {
    object pc = NuiGetEventPlayer();
    string sBoton = NuiGetEventElement();
    if( NuiGetEventType() != "click" || GetStringLeft( sBoton, 4 ) != "hue_" || NuiGetWindowId( pc, NuiGetEventWindow() ) != "rdo_huellas" )
        return;
    string s = GetStringRight( sBoton, GetStringLength( sBoton ) - 8 );
    NuiDestroy( pc, NuiGetEventWindow() );
    if( GetStringLeft( sBoton, 8 ) == "hue_mir_" ) {
        location lGrupo = GetLocalLocation( pc, "HUEcLoc" + s );
        if( GetAreaFromLocation( lGrupo ) == GetArea( pc ) && !GetIsInCombat( pc ) ) {
            AssignCommand( pc, ClearAllActions() );
            AssignCommand( pc, SetFacingPoint( GetPositionFromLocation( lGrupo ) ) );
        }
        FloatingTextStringOnCreature( GetLocalString( pc, "HUEcTx" + s ), pc, FALSE );
        return;
    }
    if( GetIsInCombat( pc ) ) {
        FloatingTextStringOnCreature( "No puedes seguir un rastro en combate.", pc, FALSE );
        return;
    }
    HUE_seguir( pc, GetLocalString( pc, "HUErPj" + s ), GetLocalInt( pc, "HUErN" + s ) );
}
