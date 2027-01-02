// (12/2026) Botones de las ventanas de dueto y duelo (lo lanza qst_nui).
#include "rdo_tocar_inc"

void main() {
    object pc = NuiGetEventPlayer();
    int nToken = NuiGetEventWindow();
    if( NuiGetEventType() != "click" )
        return;
    string sBoton = NuiGetEventElement();

    if( sBoton == "toc_nada" ) {
        NuiDestroy( pc, nToken );
        return;
    }
    if( sBoton == "toc_duelo" ) {
        TOC_ventanaApuesta( pc );
        return;
    }
    if( sBoton == "toc_dueto" || sBoton == "toc_retar" ) {
        int nModo = sBoton == "toc_dueto" ? TOC_DUETO : TOC_DUELO;
        int nApuesta = 0;
        if( nModo == TOC_DUELO ) {
            nApuesta = StringToInt( JsonGetString( NuiGetBind( pc, nToken, "apuesta" ) ) );
            if( nApuesta < 1 || nApuesta > GetGold( pc ) ) {
                SendMessageToPC( pc, "Escribe cuánto apuestas, sin pasar del oro que llevas." );
                return;
            }
        }
        NuiDestroy( pc, nToken );
        object lider = GetLocalObject( pc, "TOCofrece" );
        if( TOC_impedimento( pc ) != "" || !GetIsObjectValid( lider ) || GetArea( lider ) != GetArea( pc ) || GetLocalInt( lider, "TOChasta" ) <= QST_ahora() ) {
            SendMessageToPC( pc, "La actuación ya terminó o no puedes sumarte." );
            return;
        }
        object area = GetArea( lider );
        string sPub = GetLocalString( lider, "TOCacto" );
        int n = GetLocalInt( area, sPub + "n" );
        if( GetLocalInt( area, sPub + "modo" ) == TOC_DUELO || n >= TOC_MAX || ( nModo == TOC_DUELO && n != 1 ) ) {
            SendMessageToPC( pc, "Ya no se puede: la actuación cambió." );
            return;
        }
        if( nModo == TOC_DUELO && GetGold( lider ) < nApuesta ) {
            SendMessageToPC( pc, "No puede cubrir una apuesta tan alta." );
            return;
        }
        SendMessageToPC( pc, "Esperas su respuesta." );
        TOC_ventanaAcepta( lider, pc, nModo, nApuesta, n );
        return;
    }
    // respuesta del que ya estaba tocando
    object otro = GetLocalObject( pc, "TOCpedido" );
    int nModo = GetLocalInt( pc, "TOCpedModo" );
    int nApuesta = GetLocalInt( pc, "TOCpedApuesta" );
    DeleteLocalObject( pc, "TOCpedido" );
    NuiDestroy( pc, nToken );
    if( sBoton != "toc_acepto" ) {
        if( GetIsObjectValid( otro ) )
            SendMessageToPC( otro, "No acepta: tendrás que esperar a que termine." );
        return;
    }
    object area = GetArea( pc );
    string sPub = GetLocalString( pc, "TOCacto" );
    int n = GetLocalInt( area, sPub + "n" );
    if( !GetIsObjectValid( otro ) || GetArea( otro ) != area || TOC_impedimento( otro ) != "" || GetIsInCombat( pc )
        || GetLocalInt( pc, "TOChasta" ) <= QST_ahora() || GetLocalInt( area, sPub + "modo" ) == TOC_DUELO
        || n >= TOC_MAX || ( nModo == TOC_DUELO && n != 1 ) ) {
        SendMessageToPC( pc, "Ya no se puede: la otra persona no está lista o tu actuación terminó." );
        return;
    }
    if( nModo == TOC_DUELO ) {
        if( GetGold( pc ) < nApuesta || GetGold( otro ) < nApuesta ) {
            SendMessageToPC( pc, "A alguno no le alcanza el oro para la apuesta." );
            SendMessageToPC( otro, "A alguno no le alcanza el oro para la apuesta." );
            return;
        }
        AssignCommand( pc, TakeGoldFromCreature( nApuesta, pc, TRUE ) );
        AssignCommand( otro, TakeGoldFromCreature( nApuesta, otro, TRUE ) );
    }
    string sAviso = nModo == TOC_DUETO ? ( n == 1 ? "Empieza el dueto." : ( n == 2 ? "Ahora son un trío." : "Ahora son una banda." ) ) : "Empieza el duelo: " + IntToString( nApuesta ) + " po cada uno.";
    int i;
    for( i = 0; i < n; i++ )
        FloatingTextStringOnCreature( sAviso, TOC_musico( area, sPub, i ), FALSE );
    FloatingTextStringOnCreature( sAviso, otro, FALSE );
    // TOC_ponerse limpia las acciones: el oro se cobra antes de esa orden
    DelayCommand( 0.5, TOC_empezar( pc, otro, nModo, nApuesta ) );
}
