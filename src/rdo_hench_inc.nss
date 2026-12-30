// (12/2026) A veces un henchman deja de tener dueno al cambiar de area (causa sin identificar). En el heartbeat del PJ
// se recuerdan sus henchmen y, si alguno queda sin dueno sin que lo hayan despedido, vuelve con el y se anota en el log.
// Despedirlo, morir o salir del juego ponen "merc" en 0: en esos casos no vuelve.
const int HEN_MAXIMO = 12; // SetMaxHenchmen del modulo

void HEN_vigilar( object oPC );
void HEN_vigilar( object oPC ) {
    object oArea = GetArea( oPC );
    if( !GetIsObjectValid( oArea ) || GetIsDead( oPC ) || GetIsDM( oPC ) )
        return;

    // los recordados que quedaron sin dueno
    int i;
    for( i = 1; i <= HEN_MAXIMO; i++ ) {
        object h = GetLocalObject( oPC, "HENm" + IntToString( i ) );
        if( !GetIsObjectValid( h ) || GetIsDead( h ) || !GetLocalInt( h, "merc" )
                || GetIsObjectValid( GetMaster( h ) ) || GetLocalObject( h, "HENdueno" ) != oPC )
            continue;
        WriteTimestampedLogEntry( "HEN: " + GetName( h ) + " habia perdido a su dueno " + GetName( oPC ) +
            ". area del henchman=[" + GetTag( GetArea( h ) ) + "] area del PJ=[" + GetTag( oArea ) + "]" );
        AddHenchman( oPC, h );
        if( GetArea( h ) != oArea ) {
            AssignCommand( h, ClearAllActions( TRUE ) );
            AssignCommand( h, JumpToObject( oPC ) );
        }
        SendMessageToPC( oPC, GetName( h ) + " vuelve contigo." );
    }

    // recordar los actuales (el que no vuelve a entrar en la lista deja de vigilarse salvo que siga sin dueno)
    int n = 1;
    object oActual = GetHenchman( oPC, n );
    while( GetIsObjectValid( oActual ) && n <= HEN_MAXIMO ) {
        if( GetLocalInt( oActual, "merc" ) ) {
            SetLocalObject( oActual, "HENdueno", oPC );
            int nLibre = 0;
            for( i = 1; i <= HEN_MAXIMO; i++ ) {
                object h = GetLocalObject( oPC, "HENm" + IntToString( i ) );
                if( h == oActual )
                    break;
                if( !nLibre && ( !GetIsObjectValid( h ) || !GetLocalInt( h, "merc" ) || GetLocalObject( h, "HENdueno" ) != oPC ) )
                    nLibre = i;
            }
            if( i > HEN_MAXIMO && nLibre )
                SetLocalObject( oPC, "HENm" + IntToString( nLibre ), oActual );
        }
        oActual = GetHenchman( oPC, ++n );
    }
}
