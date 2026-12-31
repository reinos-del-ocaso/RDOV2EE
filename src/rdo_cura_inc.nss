// rdo_cura_inc - (12/2026) Curas del mercenario clerigo: las preparadas y la conversion espontanea.
// Lo usan rdo_ia_hench ("con cuidado") y rdo_ia_cura ("solo dedicate a curarnos").
#include "rdo_ia_magia_inc"
#include "rdo_defcast_inc"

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

int H_alcanza( object o ) {
    return GetIsObjectValid( o ) && GetArea( o ) == GetArea( OBJECT_SELF ) && GetDistanceToObject( o ) <= 30.0
            && GetCurrentHitPoints( o ) > -10;
}

// Fraccion de vida que le queda al peor herido hasta ahora (H_herido)
float gPeor;
object gHerido;

void H_mirar( object o, int nUmbral ) {
    if( !H_alcanza( o ) || IA_constructo( o ) )
        return;
    int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
    float f = IntToFloat( GetCurrentHitPoints( o ) ) / IntToFloat( GetMaxHitPoints( o ) );
    if( nFalta * nUmbral > GetMaxHitPoints( o ) && f < gPeor ) {
        gPeor = f;
        gHerido = o;
    }
}

// La cura que mas vale para lo que le falta (IA_valorCura castiga lo que sobra)
void H_elegir( object o ) {
    int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
    int nPeso = GetCurrentHitPoints( o ) * 10 < GetMaxHitPoints( o ) * 3 ? 2 : 1;
    int nCL = GetHitDice( OBJECT_SELF ), bNoMuerto = IA_noMuerto( o ), i;
    for( i = 0; i < 5; i++ ) {
        int nSpell = bNoMuerto ? IA_conjuroInfligir( i ) : IA_conjuroCura( i );
        int nValor = IA_valorCura( i, nCL, nFalta, nPeso );
        if( nValor <= gValor || ( GetHasSpell( nSpell ) <= 0 && !IA_espontaneo( nSpell ) ) )
            continue;
        gApoyo = nSpell;
        oApoyo = o;
        gValor = nValor;
    }
}

// Para "solo dedicate a curarnos": mira a todo el grupo del amo (PJs y asociados), atiende al
// peor herido y, si esta lejos, primero camina: no gasta el conjuro preparado hasta llegar.
int H_curarGrupo( object oAmo, int nUmbral, int bEncima ) {
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    gPeor = 2.0;
    gHerido = OBJECT_INVALID;
    H_mirar( OBJECT_SELF, nUmbral );
    int bPJ;
    for( bPJ = 0; bPJ <= 1; bPJ++ ) {
        object o = GetFirstFactionMember( oAmo, bPJ );
        while( GetIsObjectValid( o ) ) {
            if( o != OBJECT_SELF )
                H_mirar( o, nUmbral );
            o = GetNextFactionMember( oAmo, bPJ );
        }
    }
    if( GetIsObjectValid( gHerido ) )
        H_elegir( gHerido );

    // nadie para curar: estados (paralisis, ceguera, veneno...)
    if( gApoyo < 0 ) {
        IA_curarA( OBJECT_SELF, GetHitDice( OBJECT_SELF ), 1 );
        for( bPJ = 0; bPJ <= 1; bPJ++ ) {
            object o = GetFirstFactionMember( oAmo, bPJ );
            while( GetIsObjectValid( o ) ) {
                if( o != OBJECT_SELF && H_alcanza( o ) )
                    IA_curarA( o, GetHitDice( OBJECT_SELF ), 1 );
                o = GetNextFactionMember( oAmo, bPJ );
            }
        }
    }
    if( gApoyo < 0 || gValor <= 0 )
        return FALSE;
    if( oApoyo != OBJECT_SELF && GetDistanceToObject( oApoyo ) > 4.0 ) {
        ClearAllActions();
        ActionMoveToObject( oApoyo, TRUE, 2.0 );
    } else {
        // con un enemigo encima lanza a la defensiva
        SetActionMode( OBJECT_SELF, ACTION_MODE_DEFENSIVE_CAST,
            bEncima && RDO_concentracionAlcanza( StringToInt( Get2DAString( "spells", "Cleric", gApoyo ) ) ) );
        H_tirar();
    }
    return TRUE;
}
