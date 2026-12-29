// (12/2026) Hacia donde queda la ciudad mas cercana (grafo qst_vec) y por que transicion se va. Lo usan rs_patrulla y qst_mer_inc.

// ciudad de guardias segun el tag del area
string PAT_ciudad( int i );
string PAT_ciudad( int i ) {
    switch( i ) {
        case 0: return "benz:BenzorDistritodelosmercaderes";
        case 1: return "benz:BenzorDistritodelTemplo";
        case 2: return "benz:BenzorDistritodelosmuelles";
        case 3: return "benz:BenzorBarriosbajos";
        case 4: return "bro:Brosna1";
        case 5: return "bro:Brosna3";
        case 6: return "tob:01TobaroPuertaSur";
        case 7: return "tob:03TobaroBarriodelapuertanorte";
        case 8: return "bria:ColinaBria";
        case 9: return "trom:08BosquesdeTrommelBosqueAltoLaal";
        case 10: return "mror:Mror";
    }
    return "";
}

// Busca la ciudad mas cercana. Deja en el area "PATciudad" y "PATvecina" (area vecina por donde se va). FALSE si no hay.
// bCamino: solo pasa por caminos entre ciudades (variable de area RDOcamino) y areas de Cr 0.
int PAT_buscarCiudad( object oArea, int nMax, int bCamino = FALSE );
int PAT_buscarCiudad( object oArea, int nMax, int bCamino = FALSE ) {
    // (12/2026) los caminos traen la ciudad ya calculada en sus variables (skill rdo-modulo, scripts/caminos.py)
    string sFija = GetLocalString( oArea, "RDOciudad" );
    if( sFija != "" ) {
        SetLocalString( oArea, "PATciudad", sFija );
        SetLocalString( oArea, "PATvecina", GetLocalString( oArea, "RDOvecina" ) );
        SetLocalString( oArea, "PATciudadRef", GetLocalString( oArea, "RDOciudadRef" ) );
        return GetLocalInt( oArea, "RDOdist" ) <= nMax;
    }
    string sFiltro = bCamino ? " AND v.b IN (SELECT ref FROM qst_area WHERE camino = 1)" : "";
    object oMod = GetModule();
    int nMejor = nMax + 1;
    int i = 0;
    string sDato = PAT_ciudad( 0 );
    while( sDato != "" ) {
        int nSep = FindSubString( sDato, ":" );
        object oCiudad = GetObjectByTag( GetStringRight( sDato, GetStringLength( sDato ) - nSep - 1 ) );
        if( GetIsObjectValid( oCiudad ) && oCiudad != oArea ) {
            sqlquery q = SqlPrepareQueryObject( oMod,
                "WITH RECURSIVE c(ref, primero, d) AS (SELECT v.b, v.b, 1 FROM qst_vec v WHERE v.a = @o" + sFiltro + " " +
                "UNION SELECT v.b, c.primero, c.d + 1 FROM qst_vec v JOIN c ON v.a = c.ref WHERE c.d < @max AND v.b <> @o" + sFiltro + ") " +
                "SELECT primero, d FROM c WHERE ref = @c ORDER BY d LIMIT 1;" );
            SqlBindString( q, "@o", GetResRef( oArea ) );
            SqlBindString( q, "@c", GetResRef( oCiudad ) );
            SqlBindInt( q, "@max", nMax );
            if( SqlStep( q ) && SqlGetInt( q, 1 ) < nMejor ) {
                nMejor = SqlGetInt( q, 1 );
                SetLocalString( oArea, "PATciudad", GetStringLeft( sDato, nSep ) );
                SetLocalString( oArea, "PATvecina", SqlGetString( q, 0 ) );
                SetLocalString( oArea, "PATciudadRef", GetResRef( oCiudad ) );
            }
        }
        sDato = PAT_ciudad( ++i );
    }
    return nMejor <= nMax;
}

// Puerta o trigger del area que lleva a la vecina elegida.
object PAT_salida( object oArea );
object PAT_salida( object oArea ) {
    string sVecina = GetLocalString( oArea, "PATvecina" );
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        if( nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ) {
            object oDestino = GetTransitionTarget( o );
            if( GetIsObjectValid( oDestino ) && GetResRef( GetArea( oDestino ) ) == sVecina )
                return o;
        }
        o = GetNextObjectInArea( oArea );
    }
    return OBJECT_INVALID;
}

// Transicion que mas aleja de la ciudad hallada por PAT_buscarCiudad. Si no hay otra vecina, la misma de la ciudad.
object PAT_salidaOpuesta( object oArea, int nMax );
object PAT_salidaOpuesta( object oArea, int nMax ) {
    object oMejor = OBJECT_INVALID;
    int nMejor = -1;
    object o = GetFirstObjectInArea( oArea );
    while( GetIsObjectValid( o ) ) {
        int nTipo = GetObjectType( o );
        object oDestino = nTipo == OBJECT_TYPE_DOOR || nTipo == OBJECT_TYPE_TRIGGER ? GetTransitionTarget( o ) : OBJECT_INVALID;
        if( GetIsObjectValid( oDestino ) ) {
            string sVecina = GetResRef( GetArea( oDestino ) );
            if( sVecina != GetResRef( oArea ) && sVecina != GetLocalString( oArea, "PATvecina" ) ) {
                sqlquery q = SqlPrepareQueryObject( GetModule(),
                    "WITH RECURSIVE c(ref, d) AS (SELECT @v, 0 UNION SELECT v.b, c.d + 1 FROM qst_vec v JOIN c ON v.a = c.ref WHERE c.d < @max AND v.b <> @o) " +
                    "SELECT d FROM c WHERE ref = @c ORDER BY d LIMIT 1;" );
                SqlBindString( q, "@v", sVecina );
                SqlBindString( q, "@o", GetResRef( oArea ) );
                SqlBindString( q, "@c", GetLocalString( oArea, "PATciudadRef" ) );
                SqlBindInt( q, "@max", nMax );
                int d = SqlStep( q ) ? SqlGetInt( q, 0 ) : nMax + 1;
                if( d > nMejor ) {
                    nMejor = d;
                    oMejor = o;
                }
            }
        }
        o = GetNextObjectInArea( oArea );
    }
    return GetIsObjectValid( oMejor ) ? oMejor : PAT_salida( oArea );
}
