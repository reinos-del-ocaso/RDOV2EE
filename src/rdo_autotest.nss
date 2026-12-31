// (12/2026) Autotest de efectos. Dos veces el server dejó de aplicar efectos (objetos, conjuros, armaduras) y solo
// lo arreglaba reiniciar. Cada minuto se le pone un efecto de prueba a una criatura y se mira si quedó.
// Si falla 3 veces seguidas: avisa a los jugadores, lo anota en el log y reinicia el server a los 10 minutos.
// Nunca reinicia si la prueba no funcionó al menos una vez desde que arrancó el módulo.
// Lo llama mod_onheartbeat.
#include "rdo_nwnx_inc"
#include "nwnx_admin"

const string AUTOTEST_TAG = "RDO_AUTOTEST";

void Autotest_avisar( string sMensaje ) {
    object oPC = GetFirstPC();
    while( GetIsObjectValid( oPC ) ) {
        FloatingTextStringOnCreature( sMensaje, oPC, FALSE );
        oPC = GetNextPC();
    }
}

void Autotest_apagar() {
    WriteTimestampedLogEntry( "RDO autotest: reinicio del server." );
    NWNX_Administration_ShutdownServer(); // el contenedor vuelve a levantarlo (restart: unless-stopped)
}

void Autotest_cuenta( int nMinutos ) {
    if( nMinutos <= 0 ) {
        Autotest_avisar( "El servidor se reinicia ahora." );
        ExportAllCharacters();
        DelayCommand( 5.0, Autotest_apagar() );
        return;
    }
    if( nMinutos == 1 )
        Autotest_avisar( "El servidor dejó de aplicar bonos. Se reiniciará en 1 minuto." );
    else
        Autotest_avisar( "El servidor dejó de aplicar bonos. Se reiniciará en " + IntToString( nMinutos ) + " minutos." );
    DelayCommand( 60.0, Autotest_cuenta( nMinutos - 1 ) );
}

// TRUE si el efecto de prueba quedó puesto en una criatura nueva; -1 si no se pudo crear
int Autotest_probar() {
    object oBicho = CreateObject( OBJECT_TYPE_CREATURE, "nw_chicken", GetStartingLocation(), FALSE, AUTOTEST_TAG );
    if( !GetIsObjectValid( oBicho ) )
        return -1;

    int nAntes = GetAbilityScore( oBicho, ABILITY_STRENGTH );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY,
                         TagEffect( EffectAbilityIncrease( ABILITY_STRENGTH, 2 ), AUTOTEST_TAG ), oBicho, 6.0 );

    int bQuedo = GetAbilityScore( oBicho, ABILITY_STRENGTH ) > nAntes;
    effect e = GetFirstEffect( oBicho );
    while( !bQuedo && GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == AUTOTEST_TAG )
            bQuedo = TRUE;
        e = GetNextEffect( oBicho );
    }
    DestroyObject( oBicho );
    return bQuedo;
}

void main() {
    object oMod = GetModule();
    if( GetLocalInt( oMod, "RDOautotestReinicio" ) )
        return; // ya está en cuenta regresiva

    // cada 10 heartbeats (1 minuto); después de un fallo, en cada uno para confirmar rápido
    int nFallos = GetLocalInt( oMod, "RDOautotestFallos" );
    int nPulso = GetLocalInt( oMod, "RDOautotestPulso" );
    SetLocalInt( oMod, "RDOautotestPulso", ( nPulso + 1 ) % 10 );
    if( nPulso && !nFallos )
        return;

    int nQuedo = Autotest_probar();
    if( nQuedo == -1 )
        return;

    if( nQuedo ) {
        if( !GetLocalInt( oMod, "RDOautotestAndaba" ) )
            WriteTimestampedLogEntry( "RDO autotest de efectos: activo." );
        else if( nFallos )
            WriteTimestampedLogEntry( "RDO autotest: la prueba volvio a andar tras " + IntToString( nFallos ) + " fallo(s)." );
        SetLocalInt( oMod, "RDOautotestAndaba", TRUE );
        DeleteLocalInt( oMod, "RDOautotestFallos" );
        return;
    }

    if( !GetLocalInt( oMod, "RDOautotestAndaba" ) )
        return; // nunca anduvo: el problema es la prueba, no el server

    int nHay = 0;
    object oPC = GetFirstPC();
    while( GetIsObjectValid( oPC ) ) {
        nHay++;
        oPC = GetNextPC();
    }
    nFallos++;
    SetLocalInt( oMod, "RDOautotestFallos", nFallos );
    WriteTimestampedLogEntry( "RDO autotest: el efecto de prueba NO se aplico (fallo " + IntToString( nFallos )
                              + " de 3, " + IntToString( nHay ) + " conectados)." );

    if( nFallos < 3 )
        return;

    if( !RDO_NWNX_ACTIVO || !NWNX_Core_PluginExists( "NWNX_Administration" ) ) {
        WriteTimestampedLogEntry( "RDO autotest: sin NWNX Administration no se puede reiniciar solo." );
        DeleteLocalInt( oMod, "RDOautotestAndaba" );
        return;
    }
    SetLocalInt( oMod, "RDOautotestReinicio", TRUE );
    AssignCommand( oMod, Autotest_cuenta( 10 ) );
}
