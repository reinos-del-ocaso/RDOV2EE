// (12/2026) PRC8 cambio el numero de fila de dotes y conjuros (PR #49): los personajes guardados conservan el numero viejo.
// Se ejecuta una sola vez por personaje (marca en la base del propio PJ) desde mod_onenter. Necesita NWNX Creature.
#include "rdo_nwnx_inc"

int doteNueva( int n ) {
    switch( n ) {
        case 3457: return 3136;
        case 4459: return 24181;
        case 4460: return 24182;
        case 4461: return 24183;
        case 4462: return 24184;
        case 4463: return 24185;
        case 4464: return 24186;
        case 4465: return 24187;
        case 4466: return 24188;
        case 4467: return 24189;
        case 4468: return 24190;
        case 4469: return 24191;
        case 4470: return 24192;
        case 4471: return 24193;
        case 4472: return 24194;
        case 4473: return 24195;
        case 4474: return 24196;
        case 4475: return 24197;
        case 4476: return 24198;
        case 4477: return 24199;
        case 4478: return 24200;
        case 4479: return 24201;
        case 4480: return 24202;
        case 4481: return 24203;
        case 4482: return 24204;
        case 4483: return 24205;
        case 4484: return 24206;
        case 4485: return 24207;
        case 4486: return 24208;
        case 4487: return 24209;
        case 4488: return 24210;
        case 4489: return 24211;
        case 5203: return 27003;
        case 5212: return 27012;
        case 5232: return 27032;
        case 5233: return 27033;
        case 5240: return 27040;
        case 5241: return 27041;
        case 5242: return 27042;
        case 5255: return 27055;
        case 5259: return 27059;
        case 5308: return 27108;
        case 5311: return 27111;
        case 5315: return 2351;
        case 5316: return 27116;
        case 5317: return 27117;
        case 5318: return 27118;
        case 5319: return 27119;
        case 5321: return 27121;
        case 5323: return 27123;
        case 5324: return 27124;
        case 5325: return 27125;
        case 5326: return 27126;
        case 5327: return 27127;
        case 5328: return 27128;
        case 5329: return 27129;
        case 5330: return 27130;
        case 5331: return 27131;
        case 5332: return 27132;
        case 5333: return 27133;
        case 5334: return 27134;
        case 5335: return 1088;
        case 5336: return 27136;
        case 5337: return 27137;
        case 5338: return 27138;
        case 5340: return 27140;
        case 5341: return 27141;
        case 5342: return 27142;
        case 5343: return 27143;
        case 5344: return 27144;
        case 5345: return 27145;
        case 5346: return 27146;
        case 5347: return 27147;
        case 5348: return 27148;
        case 5349: return 27149;
        case 5350: return 27150;
    }
    return -1;
}

int conjuroNuevo( int n ) {
    switch( n ) {
        case 1500: return 3999;
        case 1501: return 3998;
        case 1502: return 3997;
        case 1505: return 3995;
        case 1506: return 3994;
        case 1507: return 3993;
        case 1508: return 3992;
        case 1509: return 3991;
        case 1510: return 3990;
        case 1511: return 3989;
        case 1582: return 17297;
        case 2056: return 3206;
        case 2065: return 2342;
        case 2352: return 2360;
        case 2353: return 2361;
        case 2354: return 2362;
        case 2355: return 2363;
        case 2356: return 2364;
        case 2359: return 2380;
        case 2360: return 2381;
        case 2361: return 2382;
        case 2362: return 2383;
        case 2363: return 2384;
        case 2364: return 2385;
        case 2365: return 2377;
        case 3300: return 19596;
        case 3301: return 19597;
        case 3302: return 19598;
        case 3303: return 19599;
        case 3304: return 19600;
        case 3305: return 19601;
        case 3306: return 19602;
        case 3307: return 19603;
        case 3308: return 19604;
        case 3309: return 19605;
        case 3310: return 19606;
        case 3311: return 19607;
        case 3312: return 19608;
        case 3313: return 19609;
        case 3314: return 19610;
        case 3315: return 19611;
        case 3316: return 19612;
        case 3317: return 19613;
        case 3318: return 19614;
        case 3319: return 19615;
        case 3330: return 19616;
        case 3331: return 19617;
        case 3332: return 19618;
        case 3333: return 19619;
        case 3334: return 19620;
        case 3335: return 19621;
    }
    return -1;
}

int yaMigrado( object oPC ) {
    sqlquery q = SqlPrepareQueryObject( oPC, "CREATE TABLE IF NOT EXISTS rdo_migracion(v INTEGER)" );
    SqlStep( q );
    q = SqlPrepareQueryObject( oPC, "SELECT v FROM rdo_migracion" );
    return SqlStep( q );
}

void marcar( object oPC ) {
    sqlquery q = SqlPrepareQueryObject( oPC, "INSERT INTO rdo_migracion VALUES(1)" );
    SqlStep( q );
}

// En dos pasos (juntar, luego quitar y poner) porque algunos numeros nuevos son el numero viejo de otra cosa.
int migrarDotes( object oPC ) {
    int nTotal = NWNX_Creature_GetFeatCount( oPC );
    int i;
    int nCambios = 0;
    for( i = 0; i < nTotal; i++ ) {
        int nVieja = NWNX_Creature_GetFeatByIndex( oPC, i );
        if( doteNueva( nVieja ) >= 0 ) {
            SetLocalInt( oPC, "RDOmigD" + IntToString( nCambios ), nVieja );
            SetLocalInt( oPC, "RDOmigN" + IntToString( nCambios ), NWNX_Creature_GetFeatGrantLevel( oPC, nVieja ) );
            nCambios++;
        }
    }
    for( i = 0; i < nCambios; i++ )
        NWNX_Creature_RemoveFeat( oPC, GetLocalInt( oPC, "RDOmigD" + IntToString( i ) ) );
    for( i = 0; i < nCambios; i++ ) {
        int nNueva = doteNueva( GetLocalInt( oPC, "RDOmigD" + IntToString( i ) ) );
        int nNivel = GetLocalInt( oPC, "RDOmigN" + IntToString( i ) );
        if( GetHasFeat( nNueva, oPC, TRUE ) )
            continue;
        if( nNivel > 0 )
            NWNX_Creature_AddFeatByLevel( oPC, nNueva, nNivel );
        else
            NWNX_Creature_AddFeat( oPC, nNueva );
    }
    return nCambios;
}

int migrarConocidos( object oPC, int nClase, int nNivel ) {
    int nTotal = GetKnownSpellCount( oPC, nClase, nNivel );
    int i;
    int nCambios = 0;
    for( i = 0; i < nTotal; i++ ) {
        int nViejo = GetKnownSpellId( oPC, nClase, nNivel, i );
        if( conjuroNuevo( nViejo ) >= 0 ) {
            SetLocalInt( oPC, "RDOmigC" + IntToString( nCambios ), nViejo );
            nCambios++;
        }
    }
    for( i = 0; i < nCambios; i++ )
        NWNX_Creature_RemoveKnownSpell( oPC, nClase, nNivel, GetLocalInt( oPC, "RDOmigC" + IntToString( i ) ) );
    for( i = 0; i < nCambios; i++ )
        NWNX_Creature_AddKnownSpell( oPC, nClase, nNivel, conjuroNuevo( GetLocalInt( oPC, "RDOmigC" + IntToString( i ) ) ) );
    return nCambios;
}

int migrarMemorizados( object oPC, int nClase, int nNivel ) {
    int nTotal = GetMemorizedSpellCountByLevel( oPC, nClase, nNivel );
    int i;
    int nCambios = 0;
    for( i = 0; i < nTotal; i++ ) {
        int nNuevo = conjuroNuevo( GetMemorizedSpellId( oPC, nClase, nNivel, i ) );
        if( nNuevo >= 0 ) {
            SetMemorizedSpell( oPC, nClase, nNivel, i, nNuevo,
                GetMemorizedSpellReady( oPC, nClase, nNivel, i ),
                GetMemorizedSpellMetaMagic( oPC, nClase, nNivel, i ),
                GetMemorizedSpellIsDomainSpell( oPC, nClase, nNivel, i ) );
            nCambios++;
        }
    }
    return nCambios;
}

// (12/2026) La primera version convertia las radiales automaticas del PRC viejo (3143 y 3144, que no hacian nada)
// en Ataque poderoso y Ataque poderoso mejorado. A quien ya paso por eso y las tiene: se quitan las regaladas
// y se baja a nivel 1 devolviendo la XP, para que vuelva a elegir al subir.
int estadoReparacion( object oPC ) { // -2 sin revisar, -1 listo, >= 0 XP pendiente de devolver
    sqlquery q = SqlPrepareQueryObject( oPC, "CREATE TABLE IF NOT EXISTS rdo_reparacion(xp INTEGER)" );
    SqlStep( q );
    q = SqlPrepareQueryObject( oPC, "SELECT xp FROM rdo_reparacion" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : -2;
}

void anotarReparacion( object oPC, int nXP ) {
    sqlquery q = SqlPrepareQueryObject( oPC, "DELETE FROM rdo_reparacion" );
    SqlStep( q );
    q = SqlPrepareQueryObject( oPC, "INSERT INTO rdo_reparacion VALUES(@xp)" );
    SqlBindInt( q, "@xp", nXP );
    SqlStep( q );
}

void devolverXP( object oPC ) {
    int nXP = estadoReparacion( oPC );
    if( !GetIsObjectValid( oPC ) || nXP < 0 )
        return;
    SetXP( oPC, nXP );
    anotarReparacion( oPC, -1 );
    ExportSingleCharacter( oPC );
    SendMessageToPC( oPC, "Se corrigieron dotes que te habia dado de mas la actualizacion. Volviste a nivel 1 con toda tu XP: subi de nivel y elegi de nuevo." );
}

// En nivel 1 solo las regalaron a monjes y picaros; las que no tienen nivel no se van al bajar.
void quitarRegalada( object oPC, int nDote ) {
    if( !GetHasFeat( nDote, oPC, TRUE ) )
        return;
    int nNivel = NWNX_Creature_GetFeatGrantLevel( oPC, nDote );
    int nPrimera = GetClassByPosition( 1, oPC );
    if( nNivel == 0 || ( nNivel == 1 && ( nPrimera == CLASS_TYPE_MONK || nPrimera == CLASS_TYPE_ROGUE ) ) )
        NWNX_Creature_RemoveFeat( oPC, nDote );
}

void reparar( object oPC ) {
    if( estadoReparacion( oPC ) != -2 )
        return;
    if( !GetHasFeat( FEAT_POWER_ATTACK, oPC, TRUE ) && !GetHasFeat( FEAT_IMPROVED_POWER_ATTACK, oPC, TRUE ) ) {
        anotarReparacion( oPC, -1 );
        return;
    }
    anotarReparacion( oPC, GetXP( oPC ) ); // primero la XP, por si se desconecta a mitad
    quitarRegalada( oPC, FEAT_IMPROVED_POWER_ATTACK );
    quitarRegalada( oPC, FEAT_POWER_ATTACK );
    NWNX_Creature_RemoveFeat( oPC, 3143 );
    NWNX_Creature_RemoveFeat( oPC, 3144 );
    WriteTimestampedLogEntry( "rdo_migrar: reparando " + GetName( oPC ) + " - XP " + IntToString( GetXP( oPC ) ) );
    SetXP( oPC, 0 );
    DelayCommand( 1.0, devolverXP( oPC ) );
}

// (12/2026) Volar se daba a todos por nivel: se quita una sola vez a quien no tiene alas. Montar es de nivel 1.
int tieneConjuroVolar( object oPC ) {
    int nPos, nNivel, i;
    for( nPos = 1; nPos <= 8; nPos++ ) {
        int nClase = GetClassByPosition( nPos, oPC );
        if( nClase == CLASS_TYPE_INVALID )
            continue;
        for( nNivel = 0; nNivel <= 9; nNivel++ ) {
            for( i = 0; i < GetKnownSpellCount( oPC, nClase, nNivel ); i++ )
                if( GetKnownSpellId( oPC, nClase, nNivel, i ) == 19598 )
                    return TRUE;
            for( i = 0; i < GetMemorizedSpellCountByLevel( oPC, nClase, nNivel ); i++ )
                if( GetMemorizedSpellId( oPC, nClase, nNivel, i ) == 19598 )
                    return TRUE;
        }
    }
    return FALSE;
}

void ajustarVueloYMonta( object oPC ) {
    RDO_doteAgregar( oPC, 27134 );
    sqlquery q = SqlPrepareQueryObject( oPC, "CREATE TABLE IF NOT EXISTS rdo_volar(hecho INTEGER)" );
    SqlStep( q );
    q = SqlPrepareQueryObject( oPC, "SELECT hecho FROM rdo_volar" );
    if( SqlStep( q ) )
        return;
    q = SqlPrepareQueryObject( oPC, "INSERT INTO rdo_volar VALUES(1)" );
    SqlStep( q );
    int nAlas = GetCreatureWingType( oPC );
    if( ( nAlas <= 0 || nAlas >= 60 ) && !tieneConjuroVolar( oPC ) ) // al lanzador no se le quita nunca
        RDO_doteQuitar( oPC, 27133 );
}

void main() {
    object oPC = OBJECT_SELF;
    if( !GetIsObjectValid( oPC ) || !GetIsPC( oPC ) || GetIsDM( oPC ) || !RDO_nwnxCreature() )
        return;
    NWNX_Creature_RemoveFeat( oPC, 2360 ); // ritos del camino de sombras: la donacion ya no existe
    if( estadoReparacion( oPC ) >= 0 ) { // quedo a medias: devolver la XP
        devolverXP( oPC );
        return;
    }
    if( yaMigrado( oPC ) ) {
        reparar( oPC );
        return;
    }
    anotarReparacion( oPC, -1 ); // con el mapa corregido no hace falta reparar
    if( GetXP( oPC ) == 0 ) { // personaje recien creado: ya usa los numeros nuevos
        marcar( oPC );
        return;
    }
    int nCambios = migrarDotes( oPC );
    int nPos;
    for( nPos = 1; nPos <= 8; nPos++ ) {
        int nClase = GetClassByPosition( nPos, oPC );
        if( nClase == CLASS_TYPE_INVALID )
            continue;
        int nNivel;
        for( nNivel = 0; nNivel <= 9; nNivel++ )
            nCambios += migrarConocidos( oPC, nClase, nNivel ) + migrarMemorizados( oPC, nClase, nNivel );
    }
    marcar( oPC );
    if( nCambios > 0 ) {
        ExportSingleCharacter( oPC );
        WriteTimestampedLogEntry( "rdo_migrar: " + GetName( oPC ) + " - " + IntToString( nCambios ) + " dotes y conjuros actualizados" );
        SendMessageToPC( oPC, "Se actualizaron tus dotes y conjuros a la nueva version (" + IntToString( nCambios ) + "). Si algo falta, volve a entrar y avisa a un DM." );
    }
}
