// rdo_tocar_aviso - (12/2026) Al entrar a una taberna con un instrumento y sin espera: sugiere montar un show.
// Lo lanza entrada.nss sobre el PJ.
#include "rdo_tocar_inc"
#include "rdo_toc_inc"

void TOC_avisar( object pc, object area ) {
    if( !GetIsObjectValid( pc ) || GetArea( pc ) != area || TOC_impedimento( pc ) != "" || GetIsObjectValid( TOC_actuando( pc ) ) )
        return;
    object i = GetFirstItemInInventory( pc );
    while( GetIsObjectValid( i ) && !TOC_esInstrumento( i ) )
        i = GetNextItemInInventory( pc );
    if( !GetIsObjectValid( i ) )
        return;
    string s = "Hay una buena cantidad de gente aquí: tal vez podrías montar un show, si quisieras.";
    FloatingTextStringOnCreature( s, pc, FALSE );
    SendMessageToPC( pc, s );
}

void main() {
    DelayCommand( 4.0, TOC_avisar( OBJECT_SELF, GetArea( OBJECT_SELF ) ) ); // que ya haya cargado el área
}
