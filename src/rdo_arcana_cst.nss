/*
rdo_arcana_cst - Fuego arcano y Aptitud sortilega como modos (12/2026).
La dote se activa sin gastar accion; el siguiente conjuro arcano se intercepta antes de lanzarse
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
    FloatingTextStringOnCreature( bActivo ? "Fuego arcano activado: el próximo conjuro arcano se convierte en fuego arcano."
                                          : "Fuego arcano desactivado.", oPC, FALSE );
    return TRUE;
}

// Prende o apaga la Aptitud sortilega de la dote nFeat. El uso lo descuenta el motor al activarla;
// al apagarla se devuelven los dos (el de encender y el de apagar).
int RDO_ArcanaSortilega( object oPC, int nFeat );
int RDO_ArcanaSortilega( object oPC, int nFeat ) {
    if( !RDO_nwnxEventos() )
        return FALSE;
    int nActiva = GetLocalInt( oPC, RDO_SLA_VAR );
    if( nActiva ) {
        DeleteLocalInt( oPC, RDO_SLA_VAR );
        IncrementRemainingFeatUses( oPC, nActiva );
        IncrementRemainingFeatUses( oPC, nFeat );
        FloatingTextStringOnCreature( "Aptitud sortílega desactivada.", oPC, FALSE );
    } else {
        SetLocalInt( oPC, RDO_SLA_VAR, nFeat );
        FloatingTextStringOnCreature( "Aptitud sortílega activada: el próximo conjuro arcano no gasta espacio.", oPC, FALSE );
    }
    return TRUE;
}
