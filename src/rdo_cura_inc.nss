// rdo_cura_inc - (12/2026) Curas del mercenario clerigo: las preparadas y la conversion espontanea.
// Lo usan rdo_ia_hench ("con cuidado") y rdo_ia_cura ("solo dedicate a curarnos").
#include "rdo_ia_magia_inc"

void H_tirar() {
    ClearAllActions();
    IA_lanzarApoyo();
}

// Cura o saca un estado. TRUE si lanzo algo.
int H_curar() {
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    IA_curas();
    if( gApoyo >= 0 && gValor > 0 ) {
        H_tirar();
        return TRUE;
    }
    return FALSE;
}
