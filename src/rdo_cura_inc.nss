// rdo_cura_inc - (12/2026) Curas del mercenario clerigo: las preparadas y la conversion espontanea.
// Lo usan rdo_ia_hench ("con cuidado") y rdo_ia_cura ("solo dedicate a curarnos").
#include "rdo_ia_magia_inc"

void H_tirar() {
    ClearAllActions();
    if( bZona )
        ActionCastSpellAtLocation( gApoyo, gZona );
    else
        ActionCastSpellAtObject( gApoyo, oApoyo );
}

// El aliado (o yo) que mas vida perdio, si perdio mas de un tercio.
object H_herido() {
    object oMas = OBJECT_INVALID;
    int n, nPeor = 66;
    for( n = 0; n <= 6; n++ ) {
        object o = n ? GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n ) : OBJECT_SELF;
        if( !GetIsObjectValid( o ) || ( n && GetDistanceToObject( o ) > 20.0 ) )
            break;
        if( GetIsDead( o ) || IA_noMuerto( o ) || IA_constructo( o ) || GetMaxHitPoints( o ) <= 0 )
            continue;
        int nVida = GetCurrentHitPoints( o ) * 100 / GetMaxHitPoints( o );
        if( nVida < nPeor ) {
            nPeor = nVida;
            oMas = o;
        }
    }
    return oMas;
}

// Gasta un conjuro preparado (no de dominio) de nivel 1 a 4 para tirar la cura de ese nivel. Los clerigos malignos no.
int H_curaEspontanea() {
    if( GetAlignmentGoodEvil( OBJECT_SELF ) == ALIGNMENT_EVIL || GetLevelByClass( CLASS_TYPE_CLERIC ) <= 0 )
        return FALSE;
    object o = H_herido();
    if( !GetIsObjectValid( o ) )
        return FALSE;
    int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
    int nCL = GetLevelByClass( CLASS_TYPE_CLERIC );
    // primero el nivel mas alto que no se desperdicie; si no queda, el mas bajo que haya
    int nPasada, i;
    for( nPasada = 0; nPasada < 2; nPasada++ ) {
        for( i = 0; i < 4; i++ ) {
            int nNivel = nPasada ? i + 1 : 4 - i;
            if( !nPasada && IA_puntos( nNivel - 1, nCL ) > nFalta + 4 )
                continue;
            int n = GetMemorizedSpellCountByLevel( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel );
            int j;
            for( j = 0; j < n; j++ ) {
                if( GetMemorizedSpellReady( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j ) != TRUE ||
                    GetMemorizedSpellIsDomainSpell( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j ) == TRUE )
                    continue;
                SetMemorizedSpellReady( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j, FALSE );
                ClearAllActions();
                ActionCastSpellAtObject( IA_conjuroCura( nNivel - 1 ), o, METAMAGIC_NONE, TRUE );
                return TRUE;
            }
        }
    }
    return FALSE;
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
    return H_curaEspontanea();
}
