// qst_nino_inc - Mision del nino perdido (12/2026). Incluido al final de qst_inc. Diseno: doc "Mision del nino perdido";
// resumen en el skill (references/qst.md, seccion "Nino perdido").
//
// Un grupo con mas de 2000 de XP transitoria en promedio, que descanso desde la ultima tirada, tira una vez un 10 % al entrar a un area
// nueva y vacia de su CR (si falla, no vuelve a tirar hasta que alguien del grupo complete otro descanso) (nivel - 1 o mas) de cruzarse con un nino perdido. Se apaga el SGE del area y aparece el nino (campesino o
// noble, escala de nino). Llevarlo a la zona segura mas cercana (area QSTciudad del grafo, a 3 mapas o mas) paga 200 XP por mapa del
// trayecto minimo. En el 10 % de los encuentros es un demonio (CR del grupo + 2, del SGE sgedemonios o sgediablos, con todo lo de un
// jefe) que se revela por Detectar el mal + 3 preguntas, Vision verdadera, intento de teleport, un PJ bajo el 60 % de HP o a 2 mapas
// de la zona segura. Cumplir (llevarlo o matar al demonio) deja al PJ 2 dias reales sin otro nino.
// Debug (qst_debug): sin requisito de XP, CR, descanso ni enfriamiento, 100 %; qst_debug_forzar tipo 5: sub 1 nino, 2 demonio.
#include "rdo_vision_inc"

const int    NIN_XP_MIN_TRANS   = 2000;
const int    NIN_PROB           = 10;
const int    NIN_PROB_DEMONIO   = 10;
const int    NIN_XP_POR_MAPA    = 200;
const int    NIN_DIST_MIN       = 3;
const int    NIN_DIST_REVELA    = 2;
const int    NIN_SEG_MAPA       = 5;     // segundos tras cambiar de mapa antes de llegar o revelarse por distancia
const float  NIN_SEG_TRANSFORMA = 3.5;   // entre la frase del demonio y la transformacion
const float NIN_SEG_DEMONIO     = 1.5;  // del portal (el niño ya no se ve) al demonio
const int    NIN_DIST_MAX       = 30;
const int    NIN_ENFRIA_EXITO   = 172800; // 2 dias reales
const float  NIN_DIST_HUIDA     = 20.0;   // distancia de una bola de fuego
const float  NIN_PULSO          = 2.0;
const int    NIN_HP_REVELA      = 60;
const int    NIN_SPELL_DETECTAR_MAL = 3201; // SPELL_DETECT_EVIL de prc_spell_const
const int    NIN_FASE_LLAMA     = 1;
const int    NIN_FASE_LLEVA     = 2;
const int    NIN_FASE_SOLO      = 3;

/////////////////////////////// grupo y persistencia //////////////////////////

int NIN_xpPromedio( object pc );
int NIN_xpPromedio( object pc ) {
    int nSuma = 0;
    int nCant = 0;
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) ) {
            nSuma += GetLocalInt( m, SPC_xpTransitoriaPorMil_VN ) / 1000;
            nCant++;
        }
        m = GetNextFactionMember( pc, TRUE );
    }
    return nCant > 0 ? nSuma / nCant : 0;
}

int NIN_nivelGrupo( object pc );
int NIN_nivelGrupo( object pc ) {
    int nMax = QST_nivelPj( pc );
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( !GetIsDM( m ) && QST_nivelPj( m ) > nMax )
            nMax = QST_nivelPj( m );
        m = GetNextFactionMember( pc, TRUE );
    }
    return nMax;
}

void NIN_tabla();
void NIN_tabla() {
    SqlStep( SqlPrepareQueryCampaign( QST_DB, "CREATE TABLE IF NOT EXISTS qst_nino(clave TEXT PRIMARY KEY, hasta INTEGER NOT NULL DEFAULT 0);" ) );
}

// TRUE si algun PJ del grupo cumplio una mision del nino hace menos de 2 dias reales.
int NIN_enfriado( object pc );
int NIN_enfriado( object pc ) {
    NIN_tabla();
    int nAhora = QST_ahora();
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        sqlquery q = SqlPrepareQueryCampaign( QST_DB, "SELECT hasta FROM qst_nino WHERE clave = @k;" );
        SqlBindString( q, "@k", QST_clave( m ) );
        if( SqlStep( q ) && SqlGetInt( q, 0 ) > nAhora )
            return TRUE;
        m = GetNextFactionMember( pc, TRUE );
    }
    return FALSE;
}

void NIN_enfriar( object m );
void NIN_enfriar( object m ) {
    NIN_tabla();
    sqlquery q = SqlPrepareQueryCampaign( QST_DB, "INSERT INTO qst_nino(clave, hasta) VALUES(@k, @h) ON CONFLICT(clave) DO UPDATE SET hasta = @h;" );
    SqlBindString( q, "@k", QST_clave( m ) );
    SqlBindInt( q, "@h", QST_ahora() + NIN_ENFRIA_EXITO );
    SqlStep( q );
}

// Al completar un descanso (mod_onrest, RestMeUp): todo el grupo vuelve a poder cruzarse con un nino, desde el proximo mapa.
void NIN_onDescanso( object pc );
void NIN_onDescanso( object pc ) {
    if( !GetIsPC( pc ) || GetIsDM( pc ) )
        return;
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        SetLocalInt( m, "NINlisto", TRUE );
        m = GetNextFactionMember( pc, TRUE );
    }
}

// (12/2026) Zona segura: ciudad (puertas), area "seguro" o una de las aldeas, barrios y posadas sin puerta de ciudad de la
// lista. No alcanza con que el area no tenga encuentros: hay cuevas y alcantarillas sin spawn.
const string NIN_AREAS_SEGURAS =
    "|ornalpen|colinabria|area072|area125|benzormercad|bencityse1|bencityne1|bencityno1|broantiguo|bromerca|brotemple|broolddok" +
    "|bronewdok|bropuertaocc|tobdistfortaleza|tobdisttemple|tobdistnorthgate" + // aldeas y barrios
    "|posadacamino|33kktavern001|caminoinns|caminoinns002|caminoinns006|ponysur|ponysur001|ponysur002|posadabenin" +
    "|vposadapuertovie|broposvipb|bensalty|eldescansodeltem|silentbird0|th_synd01|"; // posadas

int NIN_esSegura( object a );
int NIN_esSegura( object a ) {
    return GetLocalInt( a, "QSTciudad" ) || GetLocalInt( a, "seguro" ) || FindSubString( NIN_AREAS_SEGURAS, "|" + GetResRef( a ) + "|" ) >= 0;
}

// La zona segura mas cercana (NIN_esSegura, por el grafo) y su distancia en "NINdist" del modulo (-1 si no hay).
object NIN_ciudadCercana( object origen );
object NIN_ciudadCercana( object origen ) {
    object oMod = GetModule();
    SetLocalInt( oMod, "NINdist", -1 );
    if( NIN_esSegura( origen ) ) {
        SetLocalInt( oMod, "NINdist", 0 );
        return origen;
    }
    sqlquery q = SqlPrepareQueryObject( oMod,
        "WITH RECURSIVE r(ref, d) AS (SELECT @o, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < @max) " +
        "SELECT ref, MIN(d) AS dd FROM r GROUP BY ref ORDER BY dd;" );
    SqlBindString( q, "@o", GetResRef( origen ) );
    SqlBindInt( q, "@max", NIN_DIST_MAX );
    while( SqlStep( q ) ) {
        object a = GetLocalObject( oMod, "QSTA_" + SqlGetString( q, 0 ) );
        if( GetIsObjectValid( a ) && NIN_esSegura( a ) ) {
            SetLocalInt( oMod, "NINdist", SqlGetInt( q, 1 ) );
            return a;
        }
    }
    return OBJECT_INVALID;
}

int NIN_esMiembro( object nino, object m );
int NIN_esMiembro( object nino, object m ) {
    return FindSubString( GetLocalString( nino, "NINmiembros" ), "|" + QST_clave( m ) + "|" ) != -1;
}

void NIN_anotar( object nino, object m );
void NIN_anotar( object nino, object m ) {
    if( NIN_esMiembro( nino, m ) )
        return;
    string s = GetLocalString( nino, "NINmiembros" );
    SetLocalString( nino, "NINmiembros", ( s == "" ? "|" : s ) + QST_clave( m ) + "|" );
    SetLocalObject( m, "NINnino", nino );
}

/////////////////////////////// el area ///////////////////////////////////////

int NIN_tieneEfecto( object m, int nTipo );
int NIN_tieneEfecto( object m, int nTipo ) {
    effect e = GetFirstEffect( m );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == nTipo )
            return TRUE;
        e = GetNextEffect( m );
    }
    return FALSE;
}

int NIN_veVerdad( object m );
int NIN_veVerdad( object m ) {
    return RDO_veVerdad( m );
}

// El area sirve si tiene spawn, no es ciudad ni segura, nadie la toco (otra mision, tablon, escolta) y esta vacia: pasiva y sin otros PJ.
int NIN_areaApta( object area, object pc, int bDbg );
int NIN_areaApta( object area, object pc, int bDbg ) {
    if( GetLocalString( area, RS_sge_PN ) == "" || GetLocalInt( area, RS_crArea_PN ) <= 0 || GetLocalInt( area, "QSTciudad" ) || GetLocalInt( area, "seguro" ) )
        return FALSE;
    if( GetLocalString( area, "QSTid" ) != "" || GetLocalInt( area, "QSTcazaAlt" ) || GetLocalInt( area, "QSTescApag" ) || GetLocalString( area, "TABid" ) != ""
        || GetIsObjectValid( GetLocalObject( area, "NINnino" ) ) )
        return FALSE;
    if( GetLocalInt( area, RS_estado_VN ) != RS_Estado_PASIVO )
        return FALSE;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( c != pc && GetArea( c ) == area && !GetFactionEqual( c, pc ) )
            return FALSE;
        c = GetNextPC();
    }
    if( !bDbg && QST_crEfectivo( area ) < NIN_nivelGrupo( pc ) - 1 )
        return FALSE;
    return TRUE;
}

// Devuelve el CR al area (si el encuentro se lo saco) y, con bSpawn y un PJ adentro, genera el spawn como si recien entrara.
void NIN_restaurarArea( object area, int bSpawn );
void NIN_restaurarArea( object area, int bSpawn ) {
    if( !GetLocalInt( area, "NINapagada" ) )
        return;
    DeleteLocalInt( area, "NINapagada" );
    SetLocalInt( area, RS_crArea_PN, GetLocalInt( area, "NINcrOrig" ) );
    DeleteLocalInt( area, "NINcrOrig" );
    if( !bSpawn )
        return;
    SetLocalInt( area, "NINsinSpawn", TRUE ); // si ya no hay nadie, el spawn sale con el proximo que entre (qst_nino_enter)
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && !GetIsDead( c ) ) {
            SetLocalInt( area, RS_estado_VN, RS_Estado_PASIVO );
            SetLocalObject( area, "NINrsPj", c );
            ExecuteScript( "qst_nino_rs", area );
            DeleteLocalObject( area, "NINrsPj" );
            return;
        }
        c = GetNextPC();
    }
}

/////////////////////////////// textos /////////////////////////////////////////

// (12/2026) Se llama "Niño" o "Niña" hasta que alguien le pregunta el nombre.
int NIN_esNina( object nino );
int NIN_esNina( object nino ) {
    return GetGender( nino ) == GENDER_FEMALE;
}

// Como se lo nombra en los avisos: su nombre si ya lo dijo; si no, "el niño" / "la niña" (bMay: con mayuscula).
string NIN_ref( object nino, int bMay = FALSE );
string NIN_ref( object nino, int bMay = FALSE ) {
    if( GetLocalInt( nino, "NINsabido" ) )
        return GetName( nino );
    if( bMay )
        return NIN_esNina( nino ) ? "La niña" : "El niño";
    return NIN_esNina( nino ) ? "la niña" : "el niño";
}

string NIN_historia( int n, object nino );
string NIN_historia( int n, object nino ) {
    switch( n ) {
        case 1: return "Se me escapó la cabra del corral y la seguí monte adentro... y se hizo de noche. No sé volver.";
        case 2: return "Unos bandidos entraron a la granja. Papá me gritó que corriera y corrí y corrí... y ahora no sé dónde estoy.";
        case 3: return "Estaba juntando hongos con la abuela y ella se cayó por una barranca. La llamé mucho... no me contesta.";
        case 4: return "Me mandaron a llevarle la comida al leñador y agarré el sendero equivocado. Ya no sé cuál es el bueno.";
        case 5: return "Vi una lucecita que bailaba entre los árboles y la seguí. Cuando se apagó... ya no sabía volver.";
        case 6: return "Los chicos del pueblo me desafiaron a pasar la noche en el bosque. Oí aullidos y escapé... para el lado equivocado.";
        case 7: return "Mi carruaje volcó. Los guardias pelearon con algo enorme y yo huí entre los árboles. Mi familia pagará bien si me lleváis a salvo.";
        case 8: return "Me escapé de mi institutriz para ver la feria del pueblo y tomé un atajo. Fue una pésima idea, lo admito.";
        case 9: return "Salí de cacería con mi tío. El caballo se espantó, me tiró al suelo y se fue al galope. Estoy " + ( NIN_esNina( nino ) ? "sola" : "solo" ) + " desde entonces.";
        case 10: return "Me raptaron para pedir un rescate a mi familia. Esta noche se emborracharon y logré escaparme. Por favor, no dejéis que me encuentren.";
    }
    return "Me perdí... y tengo mucho miedo.";
}

string NIN_llanto();
string NIN_llanto() {
    switch( Random( 4 ) ) {
        case 0: return "¡Ayuda! ¿Hay alguien ahí?";
        case 1: return "*solloza* Quiero volver a casa...";
        case 2: return "¡Por favor! ¡Que alguien me ayude!";
    }
    return "*llora en voz baja*";
}

string NIN_pregunta( int n );
string NIN_pregunta( int n ) {
    if( n == 0 ) return "Siento algo extraño en ti. ¿Quién eres en realidad?";
    if( n == 1 ) return "No me mientas. Hay algo oscuro dentro de ti.";
    return "Deja de fingir. Sé perfectamente lo que eres.";
}

string NIN_negativa( int n, object nino );
string NIN_negativa( int n, object nino ) {
    if( n == 0 ) return "¿Q-qué? Soy... soy solo " + ( NIN_esNina( nino ) ? "una niña" : "un niño" ) + ". Quiero volver a casa.";
    return "¡No sé de qué hablas! Me estás asustando...";
}

/////////////////////////////// huida ////////////////////////////////////////////

// (definida en qst_inc: QST_huirDeHostiles) corre en sentido contrario del hostil mas cercano a menos de NIN_DIST_HUIDA.

int NIN_visto( object nino );
int NIN_visto( object nino ) {
    object area = GetArea( nino );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && GetObjectSeen( nino, c ) )
            return TRUE;
        c = GetNextPC();
    }
    return FALSE;
}

void NIN_avisarArea( object area, string sMsg );
void NIN_avisarArea( object area, string sMsg ) {
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area )
            SendMessageToPC( c, sMsg );
        c = GetNextPC();
    }
}

void NIN_avisarMiembros( object nino, string sChat, string sFlot );
void NIN_avisarMiembros( object nino, string sChat, string sFlot ) {
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( NIN_esMiembro( nino, c ) )
            QST_avisar( c, sChat, sFlot );
        c = GetNextPC();
    }
}

/////////////////////////////// fin /////////////////////////////////////////////

// Libera a los miembros y al area. bDestruir: el nino desaparece.
void NIN_terminar( object nino, int bDestruir );
void NIN_terminar( object nino, int bDestruir ) {
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetLocalObject( c, "NINnino" ) == nino )
            DeleteLocalObject( c, "NINnino" );
        c = GetNextPC();
    }
    object area = GetLocalObject( nino, "NINorigen" );
    NIN_restaurarArea( area, TRUE ); // antes de soltar el area: el spawn que genera no puede volver a tirar otro nino
    if( GetLocalObject( area, "NINnino" ) == nino )
        DeleteLocalObject( area, "NINnino" );
    DeleteLocalString( nino, "NINid" ); // corta el pulso
    if( bDestruir ) {
        object oMaestro = GetMaster( nino );
        if( GetIsObjectValid( oMaestro ) )
            RemoveHenchman( oMaestro, nino );
        SetPlotFlag( nino, FALSE );
        AssignCommand( nino, SetIsDestroyable( TRUE, FALSE, FALSE ) );
        DestroyObject( nino, 0.5 );
    }
}

// Abandonado o muerto: grito en el area (no en todo el servidor).
void NIN_gritoFinal( object nino );
void NIN_gritoFinal( object nino ) {
    NIN_avisarArea( GetArea( nino ), "A lo lejos se oye el grito desgarrador de " + ( NIN_esNina( nino ) ? "una niña" : "un niño" ) + "... que se apaga de golpe." );
    NIN_terminar( nino, TRUE );
}

void NIN_llegar( object nino );
void NIN_llegar( object nino ) {
    object area = GetArea( nino );
    int nXp = NIN_XP_POR_MAPA * GetLocalInt( nino, "NINdist" );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && NIN_esMiembro( nino, c ) ) {
            Experience_dar( c, nXp );
            SendMessageToPC( c, "Misión cumplida: " + NIN_ref( nino, TRUE ) + " está a salvo. Recibes " + IntToString( nXp ) + " de experiencia." );
            NIN_enfriar( c );
        }
        c = GetNextPC();
    }
    AssignCommand( nino, SpeakString( "¡Gracias, gracias! Desde aquí ya sé volver." ) );
    object oMaestro = GetMaster( nino );
    if( GetIsObjectValid( oMaestro ) )
        RemoveHenchman( oMaestro, nino );
    AssignCommand( nino, ClearAllActions( TRUE ) );
    AssignCommand( nino, ActionMoveAwayFromLocation( GetLocation( nino ), FALSE, 20.0 ) );
    SetLocalInt( nino, "NINfase", 0 );
    DelayCommand( 6.0, NIN_terminar( nino, TRUE ) );
}

/////////////////////////////// el demonio ///////////////////////////////////////

void NIN_limpiarDemonio( object area, string sId );
void NIN_limpiarDemonio( object area, string sId ) {
    if( GetLocalString( area, "QSTid" ) == sId )
        QST_deshacerZona( area, TRUE );
}

// Revela al demonio en el lugar del nino. FALSE si no se pudo (area ocupada por otra mision o sin criatura del SGE): se reintenta.
int NIN_revelar( object nino, string sFrase );
void NIN_transformar( object nino, string sFrase );

// Dice la frase y a los NIN_SEG_TRANSFORMA segundos se transforma (NIN_transformar).
int NIN_revelar( object nino, string sFrase ) {
    if( !GetIsObjectValid( nino ) || GetLocalInt( nino, "NINrevelado" ) || GetLocalString( nino, "NINid" ) == "" )
        return FALSE;
    if( GetLocalInt( nino, "NINrevelando" ) )
        return TRUE;
    SetLocalInt( nino, "NINrevelando", TRUE );
    SetPlotFlag( nino, TRUE );
    AssignCommand( nino, ClearAllActions( TRUE ) );
    AssignCommand( nino, SpeakString( sFrase ) );
    NIN_avisarArea( GetArea( nino ), GetName( nino ) + ": " + sFrase );
    AssignCommand( GetModule(), DelayCommand( NIN_SEG_TRANSFORMA, NIN_transformar( nino, sFrase ) ) );
    return TRUE;
}

void NIN_aparecerDemonio( object nino );
void NIN_aparecerDemonio( object nino ) {
    if( !GetIsObjectValid( nino ) || GetLocalString( nino, "NINid" ) == "" )
        return;
    object area = GetArea( nino );
    string sId = GetLocalString( nino, "NINid" );
    object pc = GetMaster( nino );
    if( !GetIsObjectValid( pc ) ) pc = GetLocalObject( nino, "NINpj" );
    // los PJ del area quedan anotados (por si se revela antes de aceptarlo)
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && GetFactionEqual( c, pc ) )
            NIN_anotar( nino, c );
        c = GetNextPC();
    }
    if( GetLocalObject( area, "NINnino" ) == nino ) // area de origen: primero vuelve su CR (el demonio se arma con el suyo)
        NIN_restaurarArea( area, FALSE );
    location l = GetLocation( nino );
    if( GetIsObjectValid( pc ) && GetIsObjectValid( GetArea( pc ) ) && GetArea( pc ) != area ) { // se fueron mientras hablaba
        area = GetArea( pc );
        l = QST_ubicCerca( GetLocation( pc ), 6.0, IntToFloat( Random( 360 ) ) );
    }
    SetLocalInt( area, "QSTcrForzado", NIN_nivelGrupo( pc ) + 2 );
    SetLocalInt( area, "QSTforzarSolo", TRUE );
    SetLocalInt( area, "QSTsinExtras", TRUE );
    SetLocalLocation( area, "QSTjefeLoc", l );
    string sSge = Random( 2 ) == 0 ? "sgedemonios" : "sgediablos";
    object oDem = QST_prepararZona( area, sId, sSge );
    if( !GetIsObjectValid( oDem ) )
        oDem = QST_prepararZona( area, sId, sSge == "sgedemonios" ? "sgediablos" : "sgedemonios" );
    DeleteLocalInt( area, "QSTcrForzado" );
    DeleteLocalInt( area, "QSTforzarSolo" );
    DeleteLocalInt( area, "QSTsinExtras" );
    DeleteLocalLocation( area, "QSTjefeLoc" );
    if( !GetIsObjectValid( oDem ) ) { // no se pudo armar el demonio: sigue como un niño comun
        DeleteLocalInt( nino, "NINrevelando" );
        DeleteLocalInt( nino, "NINdemonio" );
        SetPlotFlag( nino, FALSE );
        DeleteLocalObject( nino, "NINareaUlt" );
        effect e = GetFirstEffect( nino ); // vuelve a verse
        while( GetIsEffectValid( e ) ) {
            if( GetEffectTag( e ) == "NINoculto" )
                RemoveEffect( nino, e );
            e = GetNextEffect( nino );
        }
        return;
    }
    SetLocalInt( nino, "NINrevelado", TRUE );
    if( area != GetArea( nino ) ) // se fueron: el portal se abre tambien donde estan
        ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SUMMON_GATE ), l );
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SMOKE_PUFF ), l );
    SetLocalString( oDem, "NINid", sId );
    SetLocalString( oDem, "NINmiembros", GetLocalString( nino, "NINmiembros" ) );
    SetLocalInt( oDem, "NINxp", NIN_XP_POR_MAPA * GetLocalInt( nino, "NINdist" ) );
    NIN_avisarMiembros( nino, "¡No era " + ( NIN_esNina( nino ) ? "una niña" : "un niño" ) + "! Un demonio se alza entre el humo.", "¡Un demonio!" );
    AssignCommand( area, DelayCommand( 1800.0, NIN_limpiarDemonio( area, sId ) ) ); // si nadie lo mata, la zona vuelve a la normalidad
    SetPlotFlag( nino, FALSE );
    NIN_terminar( nino, TRUE );
}

// Orden pedido: portal y el niño desaparece; NIN_SEG_DEMONIO segundos despues aparece el demonio.
void NIN_transformar( object nino, string sFrase ) {
    if( !GetIsObjectValid( nino ) || GetLocalString( nino, "NINid" ) == "" )
        return;
    ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_FNF_SUMMON_GATE ), GetLocation( nino ) );
    AssignCommand( nino, ClearAllActions( TRUE ) );
    ApplyEffectToObject( DURATION_TYPE_PERMANENT, TagEffect( EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ), "NINoculto" ), nino );
    AssignCommand( GetModule(), DelayCommand( NIN_SEG_DEMONIO, NIN_aparecerDemonio( nino ) ) );
}

// Muerte de una criatura (qst_muerte, una vez por PJ en el area): el demonio paga la XP del viaje a cada miembro, una vez.
void NIN_onMuerteCriatura( object criatura, object m );
void NIN_onMuerteCriatura( object criatura, object m ) {
    string sId = GetLocalString( criatura, "NINid" );
    if( sId == "" || GetIsDM( m ) || FindSubString( GetLocalString( criatura, "NINmiembros" ), "|" + QST_clave( m ) + "|" ) == -1
        || GetLocalInt( criatura, "NINpago_" + QST_clave( m ) ) )
        return;
    SetLocalInt( criatura, "NINpago_" + QST_clave( m ), TRUE );
    int nXp = GetLocalInt( criatura, "NINxp" );
    Experience_dar( m, nXp );
    SendMessageToPC( m, "Has acabado con el demonio que se hacía pasar por un niño. Recibes " + IntToString( nXp ) + " de experiencia." );
    NIN_enfriar( m );
    object area = GetArea( criatura );
    if( GetLocalString( area, "QSTid" ) == sId )
        AssignCommand( area, DelayCommand( 5.0, NIN_limpiarDemonio( area, sId ) ) );
}

// Intento de teleport de un miembro (rdo_spellhook via qst_nino_tp): con el demonio, el hechizo se contrarresta y se revela.
int NIN_onTeleport( object pc );
int NIN_onTeleport( object pc ) {
    object nino = GetLocalObject( pc, "NINnino" );
    if( !GetIsObjectValid( nino ) || !GetLocalInt( nino, "NINdemonio" ) || GetLocalInt( nino, "NINrevelado" ) )
        return FALSE;
    SendMessageToPC( pc, "Algo en " + NIN_ref( nino ) + " contrarresta tu hechizo." );
    FloatingTextStringOnCreature( "¡Hechizo contrarrestado!", pc, FALSE );
    NIN_revelar( nino, "¿Creías que te dejaría escapar así de fácil?" );
    return TRUE;
}

/////////////////////////////// ventana ///////////////////////////////////////////

// (12/2026) Habla con uno a la vez: TRUE si otro PJ (distinto de pc) tiene abierta su ventana y sigue cerca.
int NIN_ocupado( object nino, object pc );
int NIN_ocupado( object nino, object pc ) {
    object h = GetLocalObject( nino, "NINhablaCon" );
    return GetIsObjectValid( h ) && h != pc && NuiFindWindow( h, "qst_nin" ) != 0 && GetArea( h ) == GetArea( nino )
        && GetDistanceBetween( h, nino ) < 10.0;
}

void NIN_abrir( object pc, object nino );
void NIN_abrir( object pc, object nino ) {
    if( GetLocalInt( nino, "NINrevelando" ) )
        return;
    if( NIN_ocupado( nino, pc ) ) {
        SendMessageToPC( pc, NIN_ref( nino, TRUE ) + " está hablando con " + GetName( GetLocalObject( nino, "NINhablaCon" ) ) + "." );
        return;
    }
    SetLocalObject( nino, "NINhablaCon", pc );
    int nTok = NuiFindWindow( pc, "qst_nin" );
    if( nTok != 0 )
        NuiDestroy( pc, nTok );
    int nFase = GetLocalInt( nino, "NINfase" );
    string sTexto = nFase == NIN_FASE_LLAMA
        ? NIN_historia( GetLocalInt( nino, "NINhist" ), nino ) + "\n\n¿Me llevas a un lugar seguro? Por favor...\n\n(Llévalo a la zona segura más cercana. Nadie te dirá el camino.)"
        : "¿Falta mucho? Tengo miedo...";
    if( GetLocalString( nino, "NINultima" ) != "" ) {
        sTexto = GetLocalString( nino, "NINultima" ) + "\n\n" + sTexto;
        DeleteLocalString( nino, "NINultima" );
    }
    json jFila = NuiRow( JsonArrayInsert( JsonArrayInsert( JsonArray(), QST_retrato( nino ) ), QST_texto( sTexto, 410.0, 200.0 ) ) );
    json jCol = JsonArrayInsert( JsonArray(), jFila );
    if( nFase == NIN_FASE_LLAMA ) {
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_nin_llevar", "Ven conmigo, te llevaré a un lugar seguro.", 550.0 ) );
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_nin_dejar", "Lo siento, no puedo ayudarte.", 550.0 ) );
    }
    else
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_nin_ok", "Ya falta poco. Quédate cerca.", 550.0 ) );
    if( !GetLocalInt( nino, "NINsabido" ) )
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_nin_nombre", "¿Cómo te llamas?", 550.0 ) );
    if( GetLocalInt( nino, "NINde_" + QST_clave( pc ) ) && !GetLocalInt( nino, "NINrevelado" ) )
        jCol = JsonArrayInsert( jCol, QST_boton( "qst_nin_preg", NIN_pregunta( GetLocalInt( nino, "NINpreg" ) ), 550.0 ) );
    json jVentana = NuiWindow( NuiCol( jCol ), JsonString( GetName( nino ) ), NuiRect( -1.0, -1.0, 580.0, 450.0 ),
        JSON_FALSE, JSON_FALSE, JSON_TRUE, JSON_FALSE, JSON_TRUE );
    NuiCreate( pc, jVentana, "qst_nin" );
    SetLocalObject( pc, "QSTnpcVentana", nino );
    RDO_gestoHablar( nino, pc, "qst_nin" );
}

void NIN_pulso( string sId );

void NIN_aceptar( object pc, object nino );
void NIN_aceptar( object pc, object nino ) {
    if( GetLocalInt( nino, "NINfase" ) != NIN_FASE_LLAMA )
        return;
    SetLocalInt( nino, "NINfase", NIN_FASE_LLEVA );
    AddHenchman( pc, nino );
    object area = GetArea( nino );
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && GetFactionEqual( c, pc ) )
            NIN_anotar( nino, c );
        c = GetNextPC();
    }
    NIN_avisarMiembros( nino, "Misión: " + NIN_ref( nino, TRUE ) + " tiene que llegar a la zona segura más cercana. Si muere, la misión fracasa.", "Nueva misión" );
    AssignCommand( nino, SpeakString( "¡Gracias! Me quedo cerquita, lo prometo." ) );
    float fVuelta = IntToFloat( 10 + Random( 11 ) ); // el SGE del area vuelve en 10 a 20 s
    AssignCommand( area, DelayCommand( fVuelta, NIN_restaurarArea( area, TRUE ) ) );
}

void NIN_rechazar( object pc, object nino );
void NIN_rechazar( object pc, object nino ) {
    if( GetLocalInt( nino, "NINfase" ) != NIN_FASE_LLAMA )
        return;
    SetLocalInt( nino, "NINfase", NIN_FASE_SOLO );
    AssignCommand( nino, SpeakString( "Por favor... no me dejéis aquí..." ) );
    AssignCommand( nino, ClearAllActions( TRUE ) );
    AssignCommand( nino, ActionMoveAwayFromObject( pc, FALSE, 15.0 ) );
    object area = GetArea( nino );
    float fVuelta = IntToFloat( 10 + Random( 11 ) );
    AssignCommand( area, DelayCommand( fVuelta, NIN_restaurarArea( area, TRUE ) ) );
}

void NIN_preguntar( object pc, object nino );
void NIN_preguntar( object pc, object nino ) {
    if( !GetLocalInt( nino, "NINde_" + QST_clave( pc ) ) || GetLocalInt( nino, "NINrevelado" ) )
        return;
    int n = GetLocalInt( nino, "NINpreg" );
    if( n >= 2 ) {
        if( NIN_revelar( nino, "Muy bien... ya no tiene sentido seguir fingiendo." ) )
            return;
        SetLocalString( nino, "NINultima", NIN_negativa( 1, nino ) );
    }
    else {
        SetLocalInt( nino, "NINpreg", n + 1 );
        SetLocalString( nino, "NINultima", NIN_negativa( n, nino ) );
    }
    NIN_abrir( pc, nino );
}

void NIN_onNui( object pc, object nino, string sElem );
void NIN_onNui( object pc, object nino, string sElem ) {
    if( !GetIsObjectValid( nino ) || GetLocalString( nino, "NINid" ) == "" || GetLocalInt( nino, "NINrevelando" )
        || GetLocalObject( nino, "NINhablaCon" ) != pc )
        return;
    if( sElem == "qst_nin_nombre" ) {
        SetName( nino, GetLocalString( nino, "NINnombre" ) );
        SetLocalInt( nino, "NINsabido", TRUE );
        string sDice = "Me llamo " + GetLocalString( nino, "NINnombre" ) + ".";
        AssignCommand( nino, SpeakString( sDice ) );
        SetLocalString( nino, "NINultima", sDice );
        NIN_abrir( pc, nino );
        return;
    }
    if( sElem == "qst_nin_llevar" ) NIN_aceptar( pc, nino );
    else if( sElem == "qst_nin_dejar" ) NIN_rechazar( pc, nino );
    else if( sElem == "qst_nin_preg" ) NIN_preguntar( pc, nino );
}

// Clic en el nino (qst_onconv).
void NIN_hablar( object pc, object nino );
void NIN_hablar( object pc, object nino ) {
    int nFase = GetLocalInt( nino, "NINfase" );
    if( nFase == NIN_FASE_SOLO ) {
        AssignCommand( nino, SpeakString( "*te mira con los ojos llenos de lágrimas y se aleja*" ) );
        return;
    }
    if( nFase == NIN_FASE_LLEVA && !NIN_esMiembro( nino, pc ) ) {
        AssignCommand( nino, SpeakString( "Ya me están llevando a casa." ) );
        return;
    }
    if( nFase == NIN_FASE_LLAMA && !GetFactionEqual( pc, GetLocalObject( nino, "NINpj" ) ) ) {
        AssignCommand( nino, SpeakString( "*se esconde, asustado*" ) );
        return;
    }
    AssignCommand( nino, SetFacingPoint( GetPosition( pc ) ) );
    NIN_abrir( pc, nino );
}

/////////////////////////////// pulso ///////////////////////////////////////////////

// Senales del demonio (fases 1 y 2): Detectar el mal (habilita las preguntas), Vision verdadera; en la fase 2, un PJ bajo el 60 %.
void NIN_senales( object nino );
void NIN_senales( object nino ) {
    if( !GetLocalInt( nino, "NINdemonio" ) || GetLocalInt( nino, "NINrevelado" ) || GetLocalInt( nino, "NINrevelando" ) )
        return;
    object area = GetArea( nino );
    object grupo = GetLocalObject( nino, "NINpj" );
    int bLleva = GetLocalInt( nino, "NINfase" ) == NIN_FASE_LLEVA;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( GetArea( c ) == area && !GetIsDM( c ) && !GetIsDead( c ) && ( NIN_esMiembro( nino, c ) || GetFactionEqual( c, grupo ) ) ) {
            if( NIN_veVerdad( c ) && GetDistanceBetween( c, nino ) < 30.0 ) {
                SendMessageToPC( c, "Con la visión verdadera lo ves tal cual es: " + NIN_ref( nino ) + " es en realidad un demonio." );
                if( NIN_revelar( nino, "Ahora que puedes verme, no tiene sentido ocultarme." ) )
                    return;
            }
            string sK = "NINde_" + QST_clave( c );
            if( !GetLocalInt( nino, sK ) && GetHasSpellEffect( NIN_SPELL_DETECTAR_MAL, c ) ) {
                SetLocalInt( nino, sK, TRUE );
                SendMessageToPC( c, "Sientes una presencia maligna muy fuerte: " + NIN_ref( nino ) + " la emana. Quizá deberías hablarle." );
            }
            // (12/2026) el arma inteligente equipada hace de Detectar el mal (rdo_arma_intel pone la marca)
            if( !GetLocalInt( nino, sK ) && GetLocalInt( c, "RDOarmaIntel" ) && GetDistanceBetween( c, nino ) < 10.0 ) {
                SetLocalInt( nino, sK, TRUE );
                int nAl = Random( 3 );
                string sAviso = "Tu arma murmura: " + ( nAl == 0 ? "hay algo raro ahí... es " + NIN_ref( nino )
                    : ( nAl == 1 ? "no te fíes de " + NIN_ref( nino ) + ", hay algo detrás de esos ojos"
                                 : "esa vocecita no me convence. Mira bien a " + NIN_ref( nino ) ) ) + ". Quizá deberías hablarle.";
                FloatingTextStringOnCreature( sAviso, c, FALSE );
                SendMessageToPC( c, sAviso );
            }
            if( bLleva && NIN_esMiembro( nino, c ) && GetCurrentHitPoints( c ) * 100 < GetMaxHitPoints( c ) * NIN_HP_REVELA ) {
                if( NIN_revelar( nino, "Estaba esperando este momento." ) )
                    return;
            }
        }
        c = GetNextPC();
    }
}

object NIN_heredero( object nino );
object NIN_heredero( object nino ) {
    object area = GetArea( nino );
    object oOtro = OBJECT_INVALID;
    object c = GetFirstPC();
    while( GetIsObjectValid( c ) ) {
        if( !GetIsDM( c ) && !GetIsDead( c ) && NIN_esMiembro( nino, c ) ) {
            SetLocalObject( c, "NINnino", nino ); // por si se reconecto
            if( GetArea( c ) == area )
                return c;
            if( !GetIsObjectValid( oOtro ) )
                oOtro = c;
        }
        c = GetNextPC();
    }
    return oOtro;
}

void NIN_pulso( string sId ) {
    object nino = OBJECT_SELF;
    if( GetLocalString( nino, "NINid" ) != sId || GetIsDead( nino ) )
        return;
    if( GetLocalInt( nino, "NINrevelando" ) ) { // hablando antes de transformarse
        DelayCommand( NIN_PULSO, NIN_pulso( sId ) );
        return;
    }
    int nFase = GetLocalInt( nino, "NINfase" );
    int nN = GetLocalInt( nino, "NINn" ) + 1;
    SetLocalInt( nino, "NINn", nN );
    object area = GetArea( nino );
    if( nFase == NIN_FASE_LLAMA ) {
        NIN_senales( nino );
        if( GetLocalString( nino, "NINid" ) != sId ) return;
        if( !QST_huirDeHostiles( nino ) && !RDO_hablando( nino ) ) {
            object grupo = GetLocalObject( nino, "NINpj" );
            object pc = GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, nino );
            if( GetIsObjectValid( pc ) && GetDistanceBetween( pc, nino ) < 6.0 && GetFactionEqual( pc, grupo ) && !GetLocalInt( nino, "NINhablo" ) ) {
                SetLocalInt( nino, "NINhablo", TRUE );
                AssignCommand( nino, SetFacingPoint( GetPosition( pc ) ) );
                AssignCommand( nino, SpeakString( "*te mira entre lágrimas* ¿Me ayudas?" ) ); // la ventana solo al hablarle
            }
            else if( nN % 3 == 0 && !NIN_ocupado( nino, OBJECT_INVALID ) )
                AssignCommand( nino, SpeakString( NIN_llanto() ) );
        }
        if( !RDO_hablando( nino ) && ( nN > 150 || ( nN > 15 && !NIN_visto( nino ) && !GetIsObjectValid( GetNearestCreature( CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, nino ) ) ) ) ) {
            // nadie lo ayudo en 5 minutos o se fueron todos: abandonado
            SetLocalInt( nino, "NINfase", NIN_FASE_SOLO );
            NIN_restaurarArea( area, TRUE );
        }
    }
    else if( nFase == NIN_FASE_LLEVA ) {
        object pc = GetMaster( nino );
        if( !GetIsObjectValid( pc ) ) {
            pc = NIN_heredero( nino );
            if( GetIsObjectValid( pc ) ) {
                AddHenchman( pc, nino );
                SendMessageToPC( pc, "Ahora te sigue a ti " + NIN_ref( nino ) + "." );
                DeleteLocalInt( nino, "NINsinDueno" );
            }
            else if( GetLocalInt( nino, "NINsinDueno" ) + 1 > 150 ) { // 5 minutos sin nadie del grupo conectado
                NIN_terminar( nino, TRUE );
                return;
            }
            else
                SetLocalInt( nino, "NINsinDueno", GetLocalInt( nino, "NINsinDueno" ) + 1 );
        }
        NIN_senales( nino );
        if( GetLocalString( nino, "NINid" ) != sId ) return;
        if( GetArea( nino ) != GetLocalObject( nino, "NINareaUlt" ) ) {
            SetLocalObject( nino, "NINareaUlt", area );
            SetLocalInt( nino, "NINcambio", QST_ahora() );
        }
        // llegada y revelacion por distancia: recien NIN_SEG_MAPA segundos despues de cambiar de mapa
        if( GetLocalInt( nino, "NINcambio" ) && QST_ahora() - GetLocalInt( nino, "NINcambio" ) >= NIN_SEG_MAPA ) {
            DeleteLocalInt( nino, "NINcambio" );
            if( NIN_esSegura( area ) ) {
                if( !GetLocalInt( nino, "NINdemonio" ) || !NIN_revelar( nino, "Maldita sea... no pienso entrar ahí." ) )
                    NIN_llegar( nino );
                else
                    DelayCommand( NIN_PULSO, NIN_pulso( sId ) );
                return;
            }
            if( GetLocalInt( nino, "NINdemonio" ) ) {
                NIN_ciudadCercana( area );
                int nFalta = GetLocalInt( GetModule(), "NINdist" );
                if( nFalta >= 0 && nFalta <= NIN_DIST_REVELA )
                    SetLocalInt( nino, "NINcerca", TRUE );
            }
        }
        if( GetLocalInt( nino, "NINcerca" ) && NIN_revelar( nino, "Maldita sea, estaba esperando que algo os debilitara, pero no puedo demorar más esto." ) ) {
            DelayCommand( NIN_PULSO, NIN_pulso( sId ) );
            return;
        }
        if( GetIsObjectValid( pc ) && !QST_huirDeHostiles( nino ) ) {
            if( GetArea( pc ) != area ) {
                int nLejos = GetLocalInt( nino, "NINlejos" ) + 1;
                if( nLejos >= 2 ) {
                    nLejos = 0;
                    QST_escJuntoA( nino, pc );
                }
                SetLocalInt( nino, "NINlejos", nLejos );
            }
            else {
                DeleteLocalInt( nino, "NINlejos" );
                if( GetDistanceBetween( nino, pc ) > 4.0 && GetCurrentAction( nino ) == ACTION_INVALID )
                    AssignCommand( nino, ActionMoveToObject( pc, TRUE, 2.5 ) );
            }
        }
    }
    else if( nFase == NIN_FASE_SOLO ) {
        if( !QST_huirDeHostiles( nino ) && nN % 3 == 0 )
            AssignCommand( nino, SpeakString( NIN_llanto() ) );
        int nNoVisto = NIN_visto( nino ) ? 0 : GetLocalInt( nino, "NINnoVisto" ) + 1;
        SetLocalInt( nino, "NINnoVisto", nNoVisto );
        if( nNoVisto >= 2 || nN > 300 ) {
            NIN_gritoFinal( nino );
            return;
        }
    }
    else
        return;
    DelayCommand( NIN_PULSO, NIN_pulso( sId ) );
}

// Muerte del nino (qst_nino_muerte).
void NIN_onMuerteNino( object nino );
void NIN_onMuerteNino( object nino ) {
    if( GetLocalString( nino, "NINid" ) == "" )
        return;
    if( GetLocalInt( nino, "NINfase" ) == NIN_FASE_LLEVA )
        NIN_avisarMiembros( nino, "Con un grito, " + NIN_ref( nino ) + " ha muerto. La misión ha fracasado.", "Misión fallida" );
    NIN_avisarArea( GetArea( nino ), "Un grito de " + ( NIN_esNina( nino ) ? "niña" : "niño" ) + " se apaga de golpe." );
    NIN_terminar( nino, FALSE );
}

/////////////////////////////// aparicion /////////////////////////////////////////////

object NIN_crear( object area, object pc, int nDist, int bDbg );
object NIN_crear( object area, object pc, int nDist, int bDbg ) {
    int bNoble = Random( 100 ) < 40;
    int nHist = bNoble ? 7 + Random( 4 ) : 1 + Random( 6 );
    string sRes = Random( 2 ) == 0 ? "plebeyo" : "plebeyo001"; // el blueprint da el genero (varón / mujer)
    location l = QST_ubicCerca( GetLocation( pc ), 14.0, IntToFloat( Random( 360 ) ) );
    object o = CreateObject( OBJECT_TYPE_CREATURE, sRes, l, FALSE, "QSTnino" );
    if( !GetIsObjectValid( o ) )
        return OBJECT_INVALID;
    // (12/2026) modelos de niño y niña del juego: la ropa es parte del modelo, nunca queda desnudo
    int bNina = GetGender( o ) == GENDER_FEMALE;
    SetCreatureAppearanceType( o, bNina ? APPEARANCE_TYPE_KID_FEMALE : APPEARANCE_TYPE_KID_MALE );
    SetPortraitResRef( o, bNina ? "po_girl_" : "po_kid_" );
    object it = GetFirstItemInInventory( o ); // el nino no tira nada
    while( GetIsObjectValid( it ) ) {
        SetDroppableFlag( it, FALSE );
        it = GetNextItemInInventory( o );
    }
    string sNombre = GetGender( o ) == GENDER_FEMALE ? RandomName( NAME_FIRST_HUMAN_FEMALE ) : RandomName( NAME_FIRST_GENERIC_MALE );
    if( bNoble )
        sNombre += " de " + RandomName( NAME_LAST_HUMAN );
    SetLocalString( o, "NINnombre", sNombre ); // lo dice cuando se lo preguntan
    SetLocalInt( o, "TieneNombrePropio", TRUE ); // para que sc_onspawnmercr no lo renombre
    SetName( o, bNina ? "Niña" : "Niño" );
    AssignCommand( o, DelayCommand( 0.5, SetName( o, bNina ? "Niña" : "Niño" ) ) ); // por si el spawn del blueprint corre despues
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_NOTICE, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_MELEE_ATTACKED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DAMAGED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DISTURBED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_END_COMBATROUND, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_RESTED, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_USER_DEFINED_EVENT, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_BLOCKED_BY_DOOR, "" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "qst_onconv" );
    SetEventScript( o, EVENT_SCRIPT_CREATURE_ON_DEATH, "qst_nino_muerte" );
    AssignCommand( o, ClearAllActions( TRUE ) );
    string sId = "NIN" + IntToString( QST_ahora() ) + "_" + IntToString( Random( 100000 ) );
    SetLocalString( o, "NINid", sId );
    SetLocalInt( o, "NINnpc", TRUE );
    SetLocalInt( o, "NINfase", NIN_FASE_LLAMA );
    SetLocalInt( o, "NINdist", nDist );
    SetLocalInt( o, "NINhist", nHist );
    SetLocalObject( o, "NINpj", pc );
    SetLocalObject( o, "NINorigen", area );
    SetLocalObject( o, "NINareaUlt", area );
    // demonio: 10 %, salvo que alguien del grupo (este o no ya en el area: al cruzar entran de a uno) tenga Vision verdadera o Detectar el mal
    // activos al aparecer el nino (debug: forzado con qst_debug_forzar tipo 5)
    int bDem = Random( 100 ) < NIN_PROB_DEMONIO;
    QST_dbgLeer( pc );
    int bForzado = bDbg && GetLocalInt( pc, "QSTdbgTipo" ) == 5 && GetLocalInt( pc, "QSTdbgSub" ) > 0;
    if( bForzado )
        bDem = GetLocalInt( pc, "QSTdbgSub" ) == 2;
    else if( bDem ) {
        object c = GetFirstFactionMember( pc, TRUE );
        while( GetIsObjectValid( c ) ) {
            if( NIN_veVerdad( c ) || GetHasSpellEffect( NIN_SPELL_DETECTAR_MAL, c ) )
                bDem = FALSE;
            c = GetNextFactionMember( pc, TRUE );
        }
    }
    SetLocalInt( o, "NINdemonio", bDem );
    SetLocalObject( area, "NINnino", o );
    QST_dbg( pc, "nino perdido: " + ( bDem ? "DEMONIO" : "nino" ) + ", zona segura a " + IntToString( nDist ) + " mapas" );
    AssignCommand( o, DelayCommand( 1.0, NIN_pulso( sId ) ) );
    return o;
}

// Entrada de un PJ a un area con spawn (RS_onPcEntersArea, via qst_nino_enter), antes de generar el spawn.
void NIN_onEnter( object area, object pc );
void NIN_onEnter( object area, object pc ) {
    if( !QST_permitida( pc, 5, 5 ) )
        return;
    if( GetIsDM( pc ) || GetIsDead( pc ) || !GetIsPC( pc ) )
        return;
    // (12/2026) solo lo dispara el líder del grupo, al entrar a un área vacía (NIN_areaApta exige el área pasiva)
    int bDbg = QST_esDebug( pc );
    if( bDbg ) {
        QST_dbgLeer( pc );
        if( GetLocalInt( pc, "QSTdbgTipo" ) == 6 || GetLocalInt( pc, "QSTdbgTipo" ) == 8 )
            return; // depurando el mercader ambulante o el mercenario herido
    }
    if( !bDbg ) {
        if( GetFactionLeader( pc ) != pc )
            return;
        if( !GetLocalInt( pc, "NINlisto" ) )
            return;
        if( NIN_xpPromedio( pc ) <= NIN_XP_MIN_TRANS )
            return;
    }
    object m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        if( GetIsObjectValid( GetLocalObject( m, "NINnino" ) ) )
            return; // ya llevan uno
        m = GetNextFactionMember( pc, TRUE );
    }
    if( !NIN_areaApta( area, pc, bDbg ) ) {
        QST_dbg( pc, "nino perdido: el area no sirve" );
        return;
    }
    if( !bDbg && NIN_enfriado( pc ) )
        return;
    object ciudad = NIN_ciudadCercana( area );
    int nDist = GetLocalInt( GetModule(), "NINdist" );
    if( !GetIsObjectValid( ciudad ) || nDist < NIN_DIST_MIN ) {
        QST_dbg( pc, "nino perdido: la zona segura queda a menos de " + IntToString( NIN_DIST_MIN ) + " mapas" );
        return;
    }
    // la tirada se hace una sola vez por descanso: salga o no, todo el grupo necesita otro descanso completo para volver a tirar
    m = GetFirstFactionMember( pc, TRUE );
    while( GetIsObjectValid( m ) ) {
        DeleteLocalInt( m, "NINlisto" );
        m = GetNextFactionMember( pc, TRUE );
    }
    if( !bDbg && Random( 100 ) >= NIN_PROB )
        return;
    // se apaga el SGE del area mientras dura el encuentro
    SetLocalInt( area, "NINapagada", TRUE );
    SetLocalInt( area, "NINcrOrig", GetLocalInt( area, RS_crArea_PN ) );
    SetLocalInt( area, RS_crArea_PN, 0 );
    if( !GetIsObjectValid( NIN_crear( area, pc, nDist, bDbg ) ) )
        NIN_restaurarArea( area, FALSE );
}
