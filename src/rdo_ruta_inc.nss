// rdo_ruta_inc - (12/2026) Puertas abiertas en el camino de una mision.
// Al aceptar una mision se marcan las areas de la ruta (local RDOrutaHasta = hora de vencimiento): sus puertas se destraban
// y se abren, y los scripts de autocierre (sc_closedoor, sc_autolockdoor) no cierran mientras dure la marca. Las que piden
// llave quedan como estan, salvo que sean el paso al area anterior o siguiente de la ruta. Al vencer, cuando no queda
// ningun PJ en el area, cada puerta vuelve a como estaba. Sin dependencias.

int RUTA_ahora();
int RUTA_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    SqlStep( q );
    return SqlGetInt( q, 0 );
}

int RUTA_marcada( object area );
int RUTA_marcada( object area ) {
    int nHasta = GetLocalInt( area, "RDOrutaHasta" );
    return nHasta > 0 && RUTA_ahora() < nHasta;
}

// para los scripts de autocierre: se evalua al momento de cerrar, no al programarlo
void RUTA_cerrar( object oPuerta, int bTrabar );
void RUTA_cerrar( object oPuerta, int bTrabar ) {
    if( RUTA_marcada( GetArea( oPuerta ) ) )
        return;
    // (12/2026) estado sorteado para este spawn (rdo_puertas): 1 abierta, 2 cerrada, 3 cerrada y trabada
    int nEstado = GetLocalInt( oPuerta, "RDOpuertaEstado" );
    if( nEstado == 1 )
        return;
    if( nEstado > 0 )
        bTrabar = ( nEstado == 3 );
    AssignCommand( oPuerta, ActionCloseDoor( oPuerta ) );
    if( bTrabar && RUTA_ahora() >= GetLocalInt( oPuerta, "RDOsinTrabaHasta" ) ) // (12/2026) recién destrabada por un PJ
        DelayCommand( 0.1, SetLocked( oPuerta, TRUE ) );
}

void RUTA_restaurar( object area );
void RUTA_restaurar( object area ) {
    if( RUTA_marcada( area ) ) { // otra mision extendio la marca
        DelayCommand( 60.0, RUTA_restaurar( area ) );
        return;
    }
    object pc = GetFirstPC();
    while( GetIsObjectValid( pc ) ) {
        if( GetArea( pc ) == area ) {
            DelayCommand( 60.0, RUTA_restaurar( area ) );
            return;
        }
        pc = GetNextPC();
    }
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR ) {
            if( GetLocalInt( o, "RDOrutaCerrar" ) ) {
                AssignCommand( o, ActionCloseDoor( o ) );
                if( GetLocalInt( o, "RDOrutaTrabar" ) )
                    DelayCommand( 1.0, SetLocked( o, TRUE ) );
            }
            DeleteLocalInt( o, "RDOrutaCerrar" );
            DeleteLocalInt( o, "RDOrutaTrabar" );
        }
        o = GetNextObjectInArea( area );
    }
    DeleteLocalInt( area, "RDOrutaHasta" );
}

void RUTA_marcarArea( object area, int nHasta, object oAntes, object oSigue );
void RUTA_marcarArea( object area, int nHasta, object oAntes, object oSigue ) {
    int bNueva = GetLocalInt( area, "RDOrutaHasta" ) == 0;
    if( nHasta > GetLocalInt( area, "RDOrutaHasta" ) )
        SetLocalInt( area, "RDOrutaHasta", nHasta );
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR ) {
            object t = GetTransitionTarget( o );
            object b = GetIsObjectValid( t ) ? GetArea( t ) : OBJECT_INVALID;
            int bPaso = GetIsObjectValid( b ) && ( b == oAntes || b == oSigue );
            if( ( bPaso || !GetLockKeyRequired( o ) ) && !GetLocalInt( o, "RDOrutaNo" ) ) { // (12/2026) RDOrutaNo: resiste Apertura forzada
                string sAl = GetEventScript( o, EVENT_SCRIPT_DOOR_ON_OPEN );
                if( GetLocalInt( o, "RDOpuertaEstado" ) != 1 && ( !GetIsOpen( o ) || sAl == "sc_closedoor" || sAl == "sc_autolockdoor" ) )
                    SetLocalInt( o, "RDOrutaCerrar", TRUE );
                if( GetLocked( o ) ) {
                    SetLocalInt( o, "RDOrutaTrabar", TRUE );
                    SetLocked( o, FALSE );
                }
                if( !GetIsOpen( o ) )
                    AssignCommand( o, ActionOpenDoor( o ) );
            }
        }
        o = GetNextObjectInArea( area );
    }
    if( bNueva )
        AssignCommand( GetModule(), DelayCommand( 60.0, RUTA_restaurar( area ) ) );
}

// abre el camino mas corto de origen a destino (grafo de areas de qst_inc) durante nSegundos
void RUTA_abrir( object origen, object destino, int nSegundos );
void RUTA_abrir( object origen, object destino, int nSegundos ) {
    if( !GetIsObjectValid( origen ) || !GetIsObjectValid( destino ) )
        return;
    object oMod = GetModule();
    int nHasta = RUTA_ahora() + nSegundos;
    string sDest = GetResRef( destino ), sCur = GetResRef( origen );
    object oAntes = OBJECT_INVALID, oActual = origen;
    int nPasos = 0;
    while( sCur != sDest && nPasos < 31 ) {
        sqlquery q = SqlPrepareQueryObject( oMod,
            "WITH RECURSIVE r(ref, d) AS (SELECT @dest, 0 UNION SELECT v.b, r.d + 1 FROM r JOIN qst_vec v ON v.a = r.ref WHERE r.d < 30) " +
            "SELECT v.b, MIN(r.d) AS dd FROM qst_vec v JOIN r ON r.ref = v.b WHERE v.a = @cur GROUP BY v.b ORDER BY dd LIMIT 1;" );
        SqlBindString( q, "@dest", sDest );
        SqlBindString( q, "@cur", sCur );
        if( !SqlStep( q ) )
            return;
        sCur = SqlGetString( q, 0 );
        object oSigue = GetLocalObject( oMod, "QSTA_" + sCur );
        RUTA_marcarArea( oActual, nHasta, oAntes, oSigue );
        oAntes = oActual;
        oActual = oSigue;
        nPasos++;
    }
    RUTA_marcarArea( oActual, nHasta, oAntes, OBJECT_INVALID );
}
