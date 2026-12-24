/*
rdo_arcana_cst - Fuego arcano y Aptitud sortilega como modos (12/2026).
Se prenden y apagan sin gastar accion; mientras estan prendidos, el conjuro arcano se intercepta antes de lanzarse (la Aptitud se apaga al usarla)
(NWNX_ON_INPUT_CAST_SPELL_BEFORE, lo atiende rdo_ev_arcana): sale al instante, sin contraconjuro
ni ataque de oportunidad.
*/
#include "rdo_nwnx_inc"
#include "prc_feat_const"

const string RDO_FUEGO_VAR = "RDOfuegoArcano";
const string RDO_SLA_VAR = "RDOaptSortilega";

// Prende o apaga Fuego arcano. FALSE si no hay NWNX Events (queda el metodo anterior).
int RDO_ArcanaFuego( object oPC );
int RDO_ArcanaFuego( object oPC ) {
    if( !RDO_nwnxEventos() )
        return FALSE;
    int bActivo = !GetLocalInt( oPC, RDO_FUEGO_VAR );
    SetLocalInt( oPC, RDO_FUEGO_VAR, bActivo );
    FloatingTextStringOnCreature( bActivo ? "Fuego arcano activado: tus conjuros arcanos se convierten en fuego arcano hasta que lo apagues."
                                          : "Fuego arcano desactivado.", oPC, FALSE );
    return TRUE;
}

// Prende o apaga la Aptitud sortilega de la dote nFeat. Encender y apagar no gastan usos (se devuelve
// el que descuenta el motor al hacer clic); al lanzar un conjuro gasta un uso y se apaga.
int RDO_ArcanaSortilega( object oPC, int nFeat );
int RDO_ArcanaSortilega( object oPC, int nFeat ) {
    if( !RDO_nwnxEventos() )
        return FALSE;
    DelayCommand( 0.1, IncrementRemainingFeatUses( oPC, nFeat ) );
    if( GetLocalInt( oPC, RDO_SLA_VAR ) == nFeat ) {
        DeleteLocalInt( oPC, RDO_SLA_VAR );
        FloatingTextStringOnCreature( "Aptitud sortílega desactivada.", oPC, FALSE );
    } else {
        SetLocalInt( oPC, RDO_SLA_VAR, nFeat );
        FloatingTextStringOnCreature( "Aptitud sortílega activada: el próximo conjuro arcano gasta un uso en vez del espacio.", oPC, FALSE );
    }
    return TRUE;
}
