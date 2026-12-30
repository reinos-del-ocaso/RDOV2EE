// (12/2026) Libro de conjuros NUI para las clases con libro del juego (mago, clérigo, druida, paladín, explorador,
// hechicero y bardo). Comparte la ventana con el libro del PRC (prc_nui_sb_view / prc_nui_sb_event).
#include "prc_nui_sb_inc"

const string RDO_LIBRO_PRE    = "rdoL_";       // prefijo de los botones propios
const string RDO_LIBRO_SPELL  = "rdoL_s_";     // + indice en RDO_LIBRO_BOTONES
const string RDO_LIBRO_METAB  = "rdoL_m_";     // + METAMAGIC_*
const string RDO_LIBRO_BOTONES = "RDOLibroBtns"; // json: [conjuro, metamagia, nivel de dominio, es opción de un radial]
const string RDO_LIBRO_META   = "RDOLibroMeta";  // metamagia elegida (espontáneos)
const string RDO_LIBRO_RADIAL = "RDOLibroRad";   // json del conjuro radial abierto
const string RDO_LIBRO_AGRUPAR = "RDOLibroAgr";  // todos los niveles juntos, uno abajo del otro

int RDO_libroClase( int i ) { // las clases con libro del juego; -1 al terminar
    switch( i ) {
        case 0: return CLASS_TYPE_WIZARD;
        case 1: return CLASS_TYPE_CLERIC;
        case 2: return CLASS_TYPE_DRUID;
        case 3: return CLASS_TYPE_SORCERER;
        case 4: return CLASS_TYPE_BARD;
        case 5: return CLASS_TYPE_PALADIN;
        case 6: return CLASS_TYPE_RANGER;
    }
    return -1;
}

int RDO_libroEspontaneo( int nClase ) {
    return nClase == CLASS_TYPE_SORCERER || nClase == CLASS_TYPE_BARD;
}

int RDO_libroCantidad( object oPC, int nClase, int nNivel ) {
    if( RDO_libroEspontaneo( nClase ) )
        return GetKnownSpellCount( oPC, nClase, nNivel );
    return GetMemorizedSpellCountByLevel( oPC, nClase, nNivel );
}

// TRUE si esta clase del personaje se muestra con el libro del juego
int RDO_libroEsMotor( object oPC, int nClase ) {
    int i = 0;
    while( RDO_libroClase( i ) != -1 && RDO_libroClase( i ) != nClase )
        i++;
    if( RDO_libroClase( i ) == -1 || !GetLevelByClass( nClase, oPC ) )
        return FALSE;
    if( RDO_libroEspontaneo( nClase ) && IsClassAllowedToUseNUISpellbook( oPC, nClase ) )
        return FALSE; // con clase de prestigio usa el libro del PRC
    int nNivel;
    for( nNivel = 0; nNivel <= 9; nNivel++ )
        if( RDO_libroCantidad( oPC, nClase, nNivel ) > 0 )
            return TRUE;
    return FALSE;
}

// Las clases que entran en la ventana: primero las del juego, despues las del PRC
json RDO_libroClases( object oPC ) {
    json jLista = JsonArray();
    int i;
    for( i = 0; RDO_libroClase( i ) != -1; i++ )
        if( RDO_libroEsMotor( oPC, RDO_libroClase( i ) ) )
            jLista = JsonArrayInsert( jLista, JsonInt( RDO_libroClase( i ) ) );
    json jPrc = GetSupportedNUISpellbookClasses( oPC );
    for( i = 0; i < JsonGetLength( jPrc ); i++ )
        jLista = JsonArrayInsert( jLista, JsonArrayGet( jPrc, i ) );
    return jLista;
}

string RDO_libroNombre( int nConjuro, int nMeta ) {
    string s = GetStringByStrRef( StringToInt( Get2DACache( "spells", "Name", nConjuro ) ) );
    if( nMeta == METAMAGIC_EMPOWER )  s += " (potenciado)";
    if( nMeta == METAMAGIC_EXTEND )   s += " (extendido)";
    if( nMeta == METAMAGIC_MAXIMIZE ) s += " (maximizado)";
    if( nMeta == METAMAGIC_QUICKEN )  s += " (apresurado)";
    if( nMeta == METAMAGIC_SILENT )   s += " (silencioso)";
    if( nMeta == METAMAGIC_STILL )    s += " (inmóvil)";
    return s;
}

json RDO_libroBoton( string sId, string sIcono, string sAyuda, int bActivo ) {
    json jBoton = NuiId( NuiButtonImage( JsonString( sIcono ) ), sId );
    jBoton = NuiWidth( jBoton, 38.0 );
    jBoton = NuiHeight( jBoton, 38.0 );
    if( !bActivo )
        jBoton = GreyOutButton( jBoton, 38.0, 38.0 );
    return NuiTooltip( jBoton, JsonString( sAyuda ) );
}

// Preferencias de la ventana (posición, tamaño y "agrupar"): se guardan en la base "rdo_libro" por CD key + personaje
string RDO_libroClave( object oPC, string sDato ) {
    return sDato + "|" + GetPCPublicCDKey( oPC ) + "|" + GetName( oPC );
}

// A veces el cliente avisa una posicion basura (esquina 0,0 o casi sin tamanio): esa no se guarda ni se usa
int RDO_libroGeoOk( json j ) {
    return JsonGetType( j ) == JSON_TYPE_OBJECT &&
           JsonGetFloat( JsonObjectGet( j, "w" ) ) >= 40.0 && JsonGetFloat( JsonObjectGet( j, "h" ) ) >= 40.0 &&
           ( fabs( JsonGetFloat( JsonObjectGet( j, "x" ) ) ) >= 1.0 || fabs( JsonGetFloat( JsonObjectGet( j, "y" ) ) ) >= 1.0 );
}

void RDO_libroGuardar( object oPC ) {
    json jGeo = GetLocalJson( oPC, PRC_SPELLBOOK_NUI_GEOMETRY_VAR );
    if( RDO_libroGeoOk( jGeo ) )
        SetCampaignString( "rdo_libro", RDO_libroClave( oPC, "geo" ), JsonDump( jGeo ) );
    SetCampaignInt( "rdo_libro", RDO_libroClave( oPC, "agr" ), GetLocalInt( oPC, RDO_LIBRO_AGRUPAR ) );
}

// La primera vez que se abre en la sesión trae lo guardado
void RDO_libroCargar( object oPC ) {
    if( GetLocalInt( oPC, "RDOLibroCargado" ) )
        return;
    SetLocalInt( oPC, "RDOLibroCargado", TRUE );
    string sGeo = GetCampaignString( "rdo_libro", RDO_libroClave( oPC, "geo" ) );
    DeleteLocalJson( oPC, PRC_SPELLBOOK_NUI_GEOMETRY_VAR );
    if( sGeo != "" && RDO_libroGeoOk( JsonParse( sGeo ) ) )
        SetLocalJson( oPC, PRC_SPELLBOOK_NUI_GEOMETRY_VAR, JsonParse( sGeo ) );
    SetLocalInt( oPC, RDO_LIBRO_AGRUPAR, GetCampaignInt( "rdo_libro", RDO_libroClave( oPC, "agr" ) ) );
}

// Al mover o estirar llegan muchos avisos seguidos: se guarda cuando paran (2 s)
void RDO_libroGuardarSi( object oPC, int nVez ) {
    if( GetIsObjectValid( oPC ) && GetLocalInt( oPC, "RDOLibroVez" ) == nVez )
        RDO_libroGuardar( oPC );
}

void RDO_libroGuardarLuego( object oPC ) {
    int nVez = GetLocalInt( oPC, "RDOLibroVez" ) + 1;
    SetLocalInt( oPC, "RDOLibroVez", nVez );
    DelayCommand( 2.0, RDO_libroGuardarSi( oPC, nVez ) );
}

// Botones de conjuro que entran en una fila según el ancho de la ventana
int RDO_libroPorFila( object oPC ) { // cada grupo va en una sola fila; RDO_libroAjustar la parte
    return 999;
}

json RDO_libroTitulo( string sTexto ) {
    return NuiRow( JsonArrayInsert( JsonArray(), NuiHeight( NuiWidth( NuiLabel( JsonString( sTexto ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 200.0 ), 20.0 ) ) );
}

// Devuelve [filas, ancho que ocupan, alto que ocupan]. Acomoda todo en el tamaño de la ventana: los íconos se agrandan o se achican hasta que entre. Cada fila lleva un
// espacio elástico al final (si no, la fila más angosta le impone su ancho a toda la ventana). Sin texto en la ventana:
// los rótulos ("Nivel 1", "Opción:") no se dibujan, cada grupo empieza en su fila y lo demás va en la ayuda del ícono.
json RDO_libroAjustar( json jFilas, float fAncho, float fAlto, int nCols = 0 ) {
    json jBotones = JsonArray();  // por grupo: sus botones; un grupo sin botones es una fila que va tal cual
    json jFijas = JsonArray();    // por grupo: la casilla que va a la derecha de sus botones (la fila de las clases)
    int i, j, s = 14;
    for( i = 0; i < JsonGetLength( jFilas ); i++ ) {
        json jFila = JsonArrayGet( jFilas, i );
        json jHijos = JsonObjectGet( jFila, "children" );
        json jDelGrupo = JsonArray();
        json jCasilla = JsonNull();
        for( j = 0; j < JsonGetLength( jHijos ); j++ ) {
            json jHijo = JsonArrayGet( jHijos, j );
            string sTipo = JsonGetString( JsonObjectGet( jHijo, "type" ) );
            if( FindSubString( sTipo, "button" ) >= 0 || sTipo == "spacer" ) // un espacio guarda un lugar vacio
                jDelGrupo = JsonArrayInsert( jDelGrupo, jHijo );
            else if( sTipo == "check" )
                jCasilla = jHijo;
        }
        if( !JsonGetLength( jDelGrupo ) )
            continue; // solo un rótulo
        jBotones = JsonArrayInsert( jBotones, jDelGrupo );
        jFijas = JsonArrayInsert( jFijas, jCasilla );
    }

    // El mayor tamaño de ícono con el que entra todo. Primero, con cada nivel en UNA sola fila (una segunda fila parece otro
    // nivel); solo si así quedarían menores de 24 px se parten, y entonces los niveles van separados por un espacio.
    int nGrupos = JsonGetLength( jBotones );
    int nPorFila, nAlto, bParte, bEntra = FALSE;
    for( bParte = FALSE; bParte <= TRUE; bParte++ ) {
        int nMinimo = bParte ? 14 : 24;
        for( s = 80; s >= nMinimo && !bEntra; s -= 2 ) {
            nPorFila = FloatToInt( ( fAncho - 36.0 ) / IntToFloat( s + 7 ) );
            if( nPorFila < 1 )
                nPorFila = 1;
            nAlto = 66; // barra de título y márgenes
            bEntra = TRUE;
            for( i = 0; i < nGrupos; i++ ) {
                int n = JsonGetLength( JsonArrayGet( jBotones, i ) );
                if( JsonArrayGet( jFijas, i ) != JsonNull() ) { // clases (hasta 3, tamaño fijo) y la casilla al lado
                    nAlto += fAncho - 36.0 < IntToFloat( n * 39 + 170 ) ? 72 : 40;
                    continue;
                }
                if( !bParte && ( n > nPorFila || nCols > nPorFila ) )
                    bEntra = FALSE;
                nAlto += ( ( n + nPorFila - 1 ) / nPorFila ) * ( s + 8 ) + ( bParte ? 10 : 0 );
            }
            if( nAlto > FloatToInt( fAlto ) )
                bEntra = FALSE;
            if( bEntra )
                break;
        }
        if( bEntra )
            break;
    }
    if( !bEntra ) {
        s = 14; // ni así entra: queda con barra de desplazamiento
        bParte = TRUE;
    }
    float fLado = IntToFloat( s );

    // ancho que ocupa lo dibujado (para ceñir la ventana después de estirarla)
    int nAncho = ( nCols > nPorFila ? nPorFila : nCols ) * ( s + 7 );
    for( i = 0; i < nGrupos; i++ ) {
        int n = JsonGetLength( JsonArrayGet( jBotones, i ) );
        int nFila = ( n > nPorFila ? nPorFila : n ) * ( s + 7 );
        if( JsonArrayGet( jFijas, i ) != JsonNull() )
            nFila = fAncho - 36.0 < IntToFloat( n * 39 + 170 ) ? 170 : n * 39 + 170;
        if( nFila > nAncho )
            nAncho = nFila;
    }

    json jRes = JsonArray();
    for( i = 0; i < nGrupos; i++ ) {
        json jDelGrupo = JsonArrayGet( jBotones, i );
        json jCasilla = JsonArrayGet( jFijas, i );
        if( jCasilla != JsonNull() ) {
            if( fAncho - 36.0 < IntToFloat( JsonGetLength( jDelGrupo ) * 39 + 170 ) ) { // no entra al lado: abajo
                jRes = JsonArrayInsert( jRes, NuiRow( JsonArrayInsert( jDelGrupo, NuiSpacer() ) ) );
                jDelGrupo = JsonArray();
            }
            jRes = JsonArrayInsert( jRes, NuiRow( JsonArrayInsert( JsonArrayInsert( jDelGrupo, jCasilla ), NuiSpacer() ) ) );
            continue;
        }
        json jFila = JsonArray();
        for( j = 0; j < JsonGetLength( jDelGrupo ); j++ ) {
            json jBoton = JsonArrayGet( jDelGrupo, j );
            int bGris = JsonGetType( JsonObjectGet( jBoton, "draw_list" ) ) == JSON_TYPE_ARRAY;
            if( bGris )
                jBoton = JsonObjectDel( JsonObjectDel( jBoton, "draw_list" ), "draw_list_scissor" );
            jBoton = NuiHeight( NuiWidth( jBoton, fLado ), fLado );
            if( bGris )
                jBoton = GreyOutButton( jBoton, fLado, fLado );
            jFila = JsonArrayInsert( jFila, jBoton );
            if( JsonGetLength( jFila ) >= nPorFila || j == JsonGetLength( jDelGrupo ) - 1 ) {
                jRes = JsonArrayInsert( jRes, NuiRow( JsonArrayInsert( jFila, NuiSpacer() ) ) );
                jFila = JsonArray();
            }
        }
        if( bParte ) // separa este nivel del siguiente
            jRes = JsonArrayInsert( jRes, NuiRow( JsonArrayInsert( JsonArray(), NuiHeight( NuiSpacer(), 6.0 ) ) ) );
    }
    return JsonArrayInsert( JsonArrayInsert( JsonArrayInsert( JsonArray(), jRes ), JsonInt( nAncho + 36 ) ), JsonInt( nAlto ) );
}

int RDO_libroSube( int nMeta ) { // niveles de espacio que suma la metamagia
    return nMeta == METAMAGIC_QUICKEN ? 4 : nMeta == METAMAGIC_MAXIMIZE ? 3 : nMeta == METAMAGIC_EMPOWER ? 2 : nMeta ? 1 : 0;
}

int RDO_libroNivelMax( object oPC, int nClase ) { // el nivel mas alto que conoce
    int n = 9;
    while( n > 0 && !GetKnownSpellCount( oPC, nClase, n ) )
        n--;
    return n;
}

// (12/2026) Conocidos de un espontaneo que van en este nivel: con una metamagia elegida, los que la admiten pasan al
// nivel del espacio que gastan; los que no (o no llegan a ese nivel), quedan en el suyo (oscurecidos).
json RDO_libroConocidos( object oPC, int nClase, int nNivel ) {
    int nMeta = GetLocalInt( oPC, RDO_LIBRO_META );
    int nSube = RDO_libroSube( nMeta ), nMax = RDO_libroNivelMax( oPC, nClase );
    json j = JsonArray();
    int nBase, i;
    for( nBase = 0; nBase <= 9; nBase++ ) {
        if( nBase != nNivel && nBase != nNivel - nSube )
            continue;
        for( i = 0; i < GetKnownSpellCount( oPC, nClase, nBase ); i++ ) {
            int nConjuro = GetKnownSpellId( oPC, nClase, nBase, i );
            int nVa = nMeta && nBase + nSube <= nMax && ( HexToInt( Get2DACache( "spells", "MetaMagic", nConjuro ) ) & nMeta ) ?
                      nBase + nSube : nBase;
            if( nVa == nNivel )
                j = JsonArrayInsert( j, JsonInt( nConjuro ) );
        }
    }
    return j;
}

// Si ese conjuro, en la fila de este nivel, se puede lanzar con la metamagia elegida
int RDO_libroSirve( object oPC, int nClase, int nConjuro, int nNivel ) {
    int nMeta = GetLocalInt( oPC, RDO_LIBRO_META );
    if( !nMeta )
        return TRUE;
    if( !( HexToInt( Get2DACache( "spells", "MetaMagic", nConjuro ) ) & nMeta ) )
        return FALSE;
    if( !RDO_libroEspontaneo( nClase ) )
        return TRUE;
    int i, nBase = nNivel - RDO_libroSube( nMeta );
    for( i = 0; nBase >= 0 && i < GetKnownSpellCount( oPC, nClase, nBase ); i++ )
        if( GetKnownSpellId( oPC, nClase, nBase, i ) == nConjuro )
            return TRUE;
    return FALSE;
}

// La fila mas larga que puede llegar a haber, sin metamagia o con cualquiera de las que tiene: el tamanio de los iconos
// se calcula con esa, asi no cambia al elegir una.
int RDO_libroColumnas( object oPC, int nClase ) {
    int nMax = RDO_libroNivelMax( oPC, nClase ), nCols = 0, nBase, i, nMeta;
    json jCuenta = JsonObject();
    for( nBase = 0; nBase <= nMax; nBase++ )
        for( i = 0; i < GetKnownSpellCount( oPC, nClase, nBase ); i++ ) {
            int nMascara = HexToInt( Get2DACache( "spells", "MetaMagic", GetKnownSpellId( oPC, nClase, nBase, i ) ) );
            for( nMeta = 0; nMeta <= METAMAGIC_STILL; nMeta = nMeta ? nMeta * 2 : 1 ) {
                int nDote = nMeta == METAMAGIC_EMPOWER ? FEAT_EMPOWER_SPELL : nMeta == METAMAGIC_EXTEND ? FEAT_EXTEND_SPELL :
                            nMeta == METAMAGIC_MAXIMIZE ? FEAT_MAXIMIZE_SPELL : nMeta == METAMAGIC_QUICKEN ? FEAT_QUICKEN_SPELL :
                            nMeta == METAMAGIC_SILENT ? FEAT_SILENCE_SPELL : FEAT_STILL_SPELL;
                if( nMeta && !GetHasFeat( nDote, oPC ) )
                    continue;
                int nSube = RDO_libroSube( nMeta );
                int nVa = nMeta && ( nMascara & nMeta ) && nBase + nSube <= nMax ? nBase + nSube : nBase;
                string k = IntToString( nMeta ) + "_" + IntToString( nVa );
                int n = JsonGetInt( JsonObjectGet( jCuenta, k ) ) + 1;
                jCuenta = JsonObjectSet( jCuenta, k, JsonInt( n ) );
                if( n > nCols )
                    nCols = n;
            }
        }
    return nCols;
}

int RDO_libroEnNivel( object oPC, int nClase, int nNivel ) {
    if( RDO_libroEspontaneo( nClase ) )
        return JsonGetLength( RDO_libroConocidos( oPC, nClase, nNivel ) );
    return RDO_libroCantidad( oPC, nClase, nNivel );
}

// Filas de la ventana para una clase del juego. Devuelve [cabecera (jRoot con metamagia, niveles y radial), lista de conjuros].
json RDO_libroFilas( object oPC, int nClase, json jRoot ) {
    int i, j;
    if( RDO_libroEspontaneo( nClase ) ) {
        json jFila = JsonArray();
        int nMeta = METAMAGIC_EMPOWER;
        while( nMeta <= METAMAGIC_STILL ) {
            int nDote = nMeta == METAMAGIC_EMPOWER ? FEAT_EMPOWER_SPELL : nMeta == METAMAGIC_EXTEND ? FEAT_EXTEND_SPELL :
                        nMeta == METAMAGIC_MAXIMIZE ? FEAT_MAXIMIZE_SPELL : nMeta == METAMAGIC_QUICKEN ? FEAT_QUICKEN_SPELL :
                        nMeta == METAMAGIC_SILENT ? FEAT_SILENCE_SPELL : FEAT_STILL_SPELL;
            if( GetHasFeat( nDote, oPC ) )
                jFila = JsonArrayInsert( jFila, RDO_libroBoton( RDO_LIBRO_METAB + IntToString( nMeta ), Get2DACache( "feat", "ICON", nDote ),
                    GetStringByStrRef( StringToInt( Get2DACache( "feat", "FEAT", nDote ) ) ), GetLocalInt( oPC, RDO_LIBRO_META ) == nMeta ) );
            nMeta *= 2;
        }
        if( JsonGetLength( jFila ) )
            jRoot = JsonArrayInsert( jRoot, NuiRow( jFila ) );
        SetLocalInt( oPC, "RDOLibroCols", RDO_libroColumnas( oPC, nClase ) );
    } else
        DeleteLocalInt( oPC, RDO_LIBRO_META );

    // niveles
    int bAgrupar = GetLocalInt( oPC, RDO_LIBRO_AGRUPAR );
    int nSel = GetLocalInt( oPC, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR );
    if( !RDO_libroEnNivel( oPC, nClase, nSel ) ) {
        nSel = 0;
        while( nSel < 9 && !RDO_libroEnNivel( oPC, nClase, nSel ) )
            nSel++;
        SetLocalInt( oPC, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR, nSel );
    }
    if( !bAgrupar ) {
        json jNiveles = JsonArray();
        for( i = 0; i <= 9; i++ ) {
            if( !RDO_libroEnNivel( oPC, nClase, i ) ) {
                if( RDO_libroEspontaneo( nClase ) && i <= RDO_libroNivelMax( oPC, nClase ) )
                    jNiveles = JsonArrayInsert( jNiveles, NuiHeight( NuiWidth( NuiSpacer(), 42.0 ), 42.0 ) );
                continue;
            }
            json jBoton = NuiId( NuiButtonImage( JsonString( GetSpellLevelIcon( i ) ) ), PRC_SPELLBOOK_NUI_CIRCLE_BUTTON_BASEID + IntToString( i ) );
            jBoton = NuiTooltip( NuiHeight( NuiWidth( jBoton, 42.0 ), 42.0 ), JsonString( GetSpellLevelToolTip( i ) ) );
            if( i != nSel )
                jBoton = GreyOutButton( jBoton, 42.0, 42.0 );
            jNiveles = JsonArrayInsert( jNiveles, jBoton );
        }
        jRoot = JsonArrayInsert( jRoot, NuiRow( jNiveles ) );
    }

    json jDatos = JsonArray(); // lo que hace cada botón: [conjuro, meta, dominio, tipo]
    json jLista = JsonArray();
    int nPorFila = RDO_libroPorFila( oPC );
    int nNivel;
    for( nNivel = bAgrupar ? 0 : nSel; nNivel <= ( bAgrupar ? 9 : nSel ); nNivel++ ) {
        json jConocidos = RDO_libroEspontaneo( nClase ) ? RDO_libroConocidos( oPC, nClase, nNivel ) : JsonArray();
        int nCant = RDO_libroEspontaneo( nClase ) ? JsonGetLength( jConocidos ) : RDO_libroCantidad( oPC, nClase, nNivel );
        if( !nCant ) {
            if( bAgrupar && RDO_libroEspontaneo( nClase ) && nNivel <= RDO_libroNivelMax( oPC, nClase ) &&
                ( nNivel || GetKnownSpellCount( oPC, nClase, 0 ) ) )
                jLista = JsonArrayInsert( jLista, NuiRow( JsonArrayInsert( JsonArray(), NuiSpacer() ) ) );
            continue;
        }
        // conjuros del nivel y sus usos [listos, total]
        json jDelNivel = JsonArray();
        json jUsos = JsonArray();
        for( i = 0; i < nCant; i++ ) {
            int nConjuro, nMeta, nDom, nListos, nTotal;
            if( RDO_libroEspontaneo( nClase ) ) {
                nConjuro = JsonGetInt( JsonArrayGet( jConocidos, i ) );
                nMeta = GetLocalInt( oPC, RDO_LIBRO_META );
                nDom = 0;
                nListos = GetSpellUsesLeft( oPC, nClase, nConjuro, nMeta );
                nTotal = -1;
            } else {
                nConjuro = GetMemorizedSpellId( oPC, nClase, nNivel, i );
                if( nConjuro < 0 )
                    continue; // espacio sin preparar
                nMeta = GetMemorizedSpellMetaMagic( oPC, nClase, nNivel, i );
                nDom = GetMemorizedSpellIsDomainSpell( oPC, nClase, nNivel, i ) > 0 ? nNivel : 0;
                nListos = GetMemorizedSpellReady( oPC, nClase, nNivel, i ) > 0;
                nTotal = 1;
            }
            json jDato = JsonArray();
            jDato = JsonArrayInsert( jDato, JsonInt( nConjuro ) );
            jDato = JsonArrayInsert( jDato, JsonInt( nMeta ) );
            jDato = JsonArrayInsert( jDato, JsonInt( nDom ) );
            jDato = JsonArrayInsert( jDato, JsonInt( 0 ) );
            // los repetidos se juntan en un solo botón
            for( j = 0; j < JsonGetLength( jDelNivel ); j++ )
                if( JsonArrayGet( jDelNivel, j ) == jDato )
                    break;
            if( j < JsonGetLength( jDelNivel ) ) {
                json jU = JsonArrayGet( jUsos, j );
                json jNuevo = JsonArray();
                jNuevo = JsonArrayInsert( jNuevo, JsonInt( JsonGetInt( JsonArrayGet( jU, 0 ) ) + nListos ) );
                jNuevo = JsonArrayInsert( jNuevo, JsonInt( JsonGetInt( JsonArrayGet( jU, 1 ) ) + nTotal ) );
                jUsos = JsonArraySet( jUsos, j, jNuevo );
            } else {
                json jU = JsonArray();
                jU = JsonArrayInsert( jU, JsonInt( nListos ) );
                jU = JsonArrayInsert( jU, JsonInt( nTotal ) );
                jDelNivel = JsonArrayInsert( jDelNivel, jDato );
                jUsos = JsonArrayInsert( jUsos, jU );
            }
        }

        if( bAgrupar )
            jLista = JsonArrayInsert( jLista, RDO_libroTitulo( GetSpellLevelToolTip( nNivel ) ) );
        json jFila = JsonArray();
        for( i = 0; i < JsonGetLength( jDelNivel ); i++ ) {
            json jDato = JsonArrayGet( jDelNivel, i );
            int nConjuro = JsonGetInt( JsonArrayGet( jDato, 0 ) );
            int nListos = JsonGetInt( JsonArrayGet( JsonArrayGet( jUsos, i ), 0 ) );
            int nTotal = JsonGetInt( JsonArrayGet( JsonArrayGet( jUsos, i ), 1 ) );
            string sAyuda = RDO_libroNombre( nConjuro, JsonGetInt( JsonArrayGet( jDato, 1 ) ) ) + "  " + IntToString( nListos );
            if( nTotal >= 0 )
                sAyuda += "/" + IntToString( nTotal );
            // (12/2026) con una metamagia elegida, los conjuros que no la admiten se oscurecen
            int nElegida = GetLocalInt( oPC, RDO_LIBRO_META );
            int bSirve = !nElegida || RDO_libroSirve( oPC, nClase, nConjuro, nNivel );
            if( !bSirve )
                sAyuda += "  (no se puede con esa metamagia)";
            jFila = JsonArrayInsert( jFila, RDO_libroBoton( RDO_LIBRO_SPELL + IntToString( JsonGetLength( jDatos ) ), Get2DACache( "spells", "IconResRef", nConjuro ), sAyuda, nListos > 0 && bSirve ) );
            jDatos = JsonArrayInsert( jDatos, jDato );
            if( JsonGetLength( jFila ) >= nPorFila ) {
                jLista = JsonArrayInsert( jLista, NuiRow( jFila ) );
                jFila = JsonArray();
            }
        }
        if( JsonGetLength( jFila ) )
            jLista = JsonArrayInsert( jLista, NuiRow( jFila ) );

        // Conversión espontánea del clérigo: un preparado (que no sea de dominio) se gasta en curar, o herir si es malvado
        if( nClase == CLASS_TYPE_CLERIC && nNivel >= 1 && nNivel <= 4 ) {
            int nLibres = 0;
            for( i = 0; i < nCant; i++ )
                if( GetMemorizedSpellId( oPC, nClase, nNivel, i ) >= 0 && GetMemorizedSpellReady( oPC, nClase, nNivel, i ) > 0 &&
                    GetMemorizedSpellIsDomainSpell( oPC, nClase, nNivel, i ) <= 0 )
                    nLibres++;
            int bMalo = GetAlignmentGoodEvil( oPC ) == ALIGNMENT_EVIL;
            int nConjuro = nNivel == 1 ? ( bMalo ? SPELL_INFLICT_LIGHT_WOUNDS : SPELL_CURE_LIGHT_WOUNDS ) :
                           nNivel == 2 ? ( bMalo ? SPELL_INFLICT_MODERATE_WOUNDS : SPELL_CURE_MODERATE_WOUNDS ) :
                           nNivel == 3 ? ( bMalo ? SPELL_INFLICT_SERIOUS_WOUNDS : SPELL_CURE_SERIOUS_WOUNDS ) :
                                         ( bMalo ? SPELL_INFLICT_CRITICAL_WOUNDS : SPELL_CURE_CRITICAL_WOUNDS );
            json jDato = JsonArray();
            jDato = JsonArrayInsert( jDato, JsonInt( nConjuro ) );
            jDato = JsonArrayInsert( jDato, JsonInt( 0 ) );
            jDato = JsonArrayInsert( jDato, JsonInt( 0 ) );
            jDato = JsonArrayInsert( jDato, JsonInt( 2 ) ); // 2 = conversión espontánea
            jFila = JsonArray();
            jFila = JsonArrayInsert( jFila, NuiHeight( NuiWidth( NuiLabel( JsonString( "Espontáneo:" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 90.0 ), 38.0 ) );
            jFila = JsonArrayInsert( jFila, RDO_libroBoton( RDO_LIBRO_SPELL + IntToString( JsonGetLength( jDatos ) ),
                Get2DACache( "spells", "IconResRef", nConjuro ), RDO_libroNombre( nConjuro, 0 ) + " (espontáneo)  " + IntToString( nLibres ), nLibres > 0 ) );
            jDatos = JsonArrayInsert( jDatos, jDato );
            jLista = JsonArrayInsert( jLista, NuiRow( jFila ) );
        }
    }

    // opciones del conjuro radial elegido (arriba de la lista, para que se vean siempre)
    json jRad = GetLocalJson( oPC, RDO_LIBRO_RADIAL );
    if( jRad != JsonNull() ) {
        int nMadre = JsonGetInt( JsonArrayGet( jRad, 0 ) );
        json jFila = JsonArray();
        jFila = JsonArrayInsert( jFila, NuiHeight( NuiWidth( NuiLabel( JsonString( "Opción:" ), JsonInt( NUI_HALIGN_LEFT ), JsonInt( NUI_VALIGN_MIDDLE ) ), 70.0 ), 38.0 ) );
        for( i = 1; i <= 8; i++ ) {
            string sSub = Get2DACache( "spells", "SubRadSpell" + IntToString( i ), nMadre );
            if( sSub == "" )
                continue;
            int nSub = StringToInt( sSub );
            json jDato = JsonArraySet( JsonArraySet( jRad, 0, JsonInt( nSub ) ), 3, JsonInt( 1 ) );
            jFila = JsonArrayInsert( jFila, RDO_libroBoton( RDO_LIBRO_SPELL + IntToString( JsonGetLength( jDatos ) ),
                Get2DACache( "spells", "IconResRef", nSub ), RDO_libroNombre( nSub, 0 ), TRUE ) );
            jDatos = JsonArrayInsert( jDatos, jDato );
        }
        jRoot = JsonArrayInsert( jRoot, NuiRow( jFila ) );
    }
    SetLocalJson( oPC, RDO_LIBRO_BOTONES, jDatos );
    return JsonArrayInsert( JsonArrayInsert( JsonArray(), jRoot ), jLista );
}

// Lanza lo elegido (locales RDOLibroS/M/D/C) y refresca la ventana cuando termina.
void RDO_libroLanzar( object oPC, object oObjetivo, location lLugar ) {
    int nConjuro = GetLocalInt( oPC, "RDOLibroS" );
    int nMeta = GetLocalInt( oPC, "RDOLibroM" );
    int nDom = GetLocalInt( oPC, "RDOLibroD" );
    int nClase = GetLocalInt( oPC, "RDOLibroC" );
    int bEsp = GetLocalInt( oPC, "RDOLibroE" );
    if( GetIsObjectValid( oObjetivo ) )
        AssignCommand( oPC, ActionCastSpellAtObject( nConjuro, oObjetivo, nMeta, FALSE, nDom, PROJECTILE_PATH_TYPE_DEFAULT, FALSE, nClase, bEsp ) );
    else
        AssignCommand( oPC, ActionCastSpellAtLocation( nConjuro, lLugar, nMeta, FALSE, PROJECTILE_PATH_TYPE_DEFAULT, FALSE, nClase, bEsp, nDom ) );
    AssignCommand( oPC, ActionDoCommand( ExecuteScript( "rdo_libro_ref", oPC ) ) );
}
