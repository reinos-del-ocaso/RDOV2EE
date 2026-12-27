// (12/2026) NWNX: un PJ se transforma o vuelve a su forma. Los demas pasan a verlo con el nombre de la forma (o el de siempre).
// Lo lanzan los eventos de polimorfismo y prc_inc_shifting.
// Ver RDO_nomForma en rdo_nom_inc. La espera deja que el juego termine de cambiar efectos y apariencia.
#include "rdo_nom_inc"

void main() {
    object oPJ = OBJECT_SELF;
    if( GetIsPC( oPJ ) && !GetIsDM( oPJ ) )
        DelayCommand( 0.5, RDO_nomFormaCambio( oPJ ) );
}
