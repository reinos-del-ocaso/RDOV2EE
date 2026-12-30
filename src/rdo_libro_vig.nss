// (12/2026) Mientras el libro esta abierto, lo refresca si cambian los conjuros (memorizar o borrar en el libro
// del juego, descansar, gastar usos): el motor no tiene evento para eso, asi que se compara cada 2 segundos.
#include "rdo_libro_inc"

// lo memorizado o conocido, y lo que queda para lanzar, de las clases con libro del juego
string RDO_libroFirma( object oPC );
string RDO_libroFirma( object oPC ) {
    string s;
    int i, nNivel, k;
    for( i = 0; RDO_libroClase( i ) != -1; i++ ) {
        int nClase = RDO_libroClase( i );
        if( !GetLevelByClass( nClase, oPC ) )
            continue;
        int bEspontaneo = RDO_libroEspontaneo( nClase );
        for( nNivel = 0; nNivel <= 9; nNivel++ ) {
            int nCantidad = RDO_libroCantidad( oPC, nClase, nNivel );
            for( k = 0; k < nCantidad; k++ ) {
                if( bEspontaneo ) {
                    int nConjuro = GetKnownSpellId( oPC, nClase, nNivel, k );
                    s += IntToString( nConjuro ) + ":" + IntToString( GetSpellUsesLeft( oPC, nClase, nConjuro ) ) + ",";
                } else
                    s += IntToString( GetMemorizedSpellId( oPC, nClase, nNivel, k ) ) + ":" +
                         IntToString( GetMemorizedSpellReady( oPC, nClase, nNivel, k ) ) + ":" +
                         IntToString( GetMemorizedSpellMetaMagic( oPC, nClase, nNivel, k ) ) + ",";
            }
            s += ";";
        }
    }
    return s;
}

void RDO_libroVigilar( int nVuelta );
void RDO_libroVigilar( int nVuelta ) {
    object oPC = OBJECT_SELF;
    // se abrio de nuevo (sigue la otra vigilancia) o se cerro
    if( nVuelta != GetLocalInt( oPC, "RDOLibroVig" ) || !NuiFindWindow( oPC, PRC_SPELLBOOK_NUI_WINDOW_ID ) )
        return;
    string sFirma = RDO_libroFirma( oPC );
    if( sFirma != GetLocalString( oPC, "RDOLibroFirma" ) ) {
        SetLocalString( oPC, "RDOLibroFirma", sFirma );
        ExecuteScript( "rdo_libro_ref", oPC );
    }
    DelayCommand( 2.0, RDO_libroVigilar( nVuelta ) );
}

void main() {
    int nVuelta = GetLocalInt( OBJECT_SELF, "RDOLibroVig" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOLibroVig", nVuelta );
    SetLocalString( OBJECT_SELF, "RDOLibroFirma", RDO_libroFirma( OBJECT_SELF ) );
    DelayCommand( 2.0, RDO_libroVigilar( nVuelta ) );
}
