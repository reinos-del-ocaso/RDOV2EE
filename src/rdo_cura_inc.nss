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

void H_evaluar( object o, int nUmbral ) {
    if( GetIsObjectValid( o ) && GetArea( o ) == GetArea( OBJECT_SELF ) && GetDistanceToObject( o ) <= 30.0
            && GetCurrentHitPoints( o ) > -10 )
        IA_curarA( o, GetHitDice( OBJECT_SELF ), nUmbral );
}

// Para "solo dedicate a curarnos": mira a todo el grupo del amo (PJs y asociados) y, si el
// herido esta lejos, primero camina. Asi no gasta el conjuro preparado hasta llegar.
int H_curarGrupo( object oAmo, int nUmbral ) {
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    H_evaluar( OBJECT_SELF, nUmbral );
    int bPJ;
    for( bPJ = 0; bPJ <= 1; bPJ++ ) {
        object o = GetFirstFactionMember( oAmo, bPJ );
        while( GetIsObjectValid( o ) ) {
            if( o != OBJECT_SELF )
                H_evaluar( o, nUmbral );
            o = GetNextFactionMember( oAmo, bPJ );
        }
    }
    if( gApoyo < 0 || gValor <= 0 )
        return FALSE;
    if( oApoyo != OBJECT_SELF && GetDistanceToObject( oApoyo ) > 4.0 ) {
        ClearAllActions();
        ActionMoveToObject( oApoyo, TRUE, 2.0 );
    } else
        H_tirar();
    return TRUE;
}
