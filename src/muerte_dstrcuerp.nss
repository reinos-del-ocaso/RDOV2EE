///////////////////////////////////////////////////////////////////////////////
// Script by Zero
// 06/04/07 - Corregido por Dragoncin
// 04/08/07 - Rehecho de cero por Inquisidor
// 12/2026 - Un cuerpo cargado por un jugador conectado impide revivir solo los primeros 5 minutos; pasado ese tiempo se puede revivir aunque lo tengan.
///////////////////////////////////////////////////////////////////////////////
#include "Muerte_inc"
#include "Time_inc"

const int MUERTE_RETENCION_SEG = 300;

void main() {
    object pc = GetPCSpeaker();
    object cadaverItem = Muerte_getCadaverItem( pc );
    if( GetIsObjectValid(cadaverItem) ) {
        object cargadorCuerpo = GetItemPossessor(cadaverItem);
        int bCargado = GetIsPC(cargadorCuerpo) || ( GetLocalInt( cargadorCuerpo, "merc" ) && GetIsPC(GetMaster(cargadorCuerpo)) );
        if( bCargado ) {
            string pcId = GetStringLeft( GetName(pc), 25 );
            int nDesde = GetLocalInt( GetModule(), "MPdesde" + pcId );
            int nFalta = nDesde == 0 ? 0 : MUERTE_RETENCION_SEG - ( Time_secondsSince1300() - nDesde );
            if( nFalta > 0 ) {
                int nMin = ( nFalta + 59 ) / 60;
                if( GetIsPC(cargadorCuerpo) )
                    SendMessageToPC( pc, "Tu cuerpo esta siendo cargado por "+GetName(cargadorCuerpo)+". Debes esperar a ser rescatado (como mucho "+IntToString(nMin)+" minuto(s) mas)." );
                else
                    SendMessageToPC( pc, "Tu cuerpo esta siendo cargado por "+GetName(cargadorCuerpo)+", un asociado de "+GetName(GetMaster(cargadorCuerpo))+". Debes esperar a ser rescatado (como mucho "+IntToString(nMin)+" minuto(s) mas)." );
                return;
            }
        }
    }
    AssignCommand( pc, Muerte_resucitar() );
}
