// Evento NUI del modulo: ventanas de las misiones de NPC (qst_inc) y de los eventos de tablon (tablon_inc).
#include "rdo_rehpide_inc"
#include "tablon_inc"
#include "arn_inc"
#include "rdo_nom_ui"
#include "ips_examen_inc"
#include "guardia_inc"
#include "grm_inc"
#include "kpb_nui_inc"
#include "forja_inc"
#include "rdo_nomileg_inc"
#include "rdo_dios_inc"
#include "rdo_rehacer_inc"
#include "sub_inc"
#include "rdo_huella_inc"
void main() {
    QST_onNui();
    CAR_onNui(); // (12/2026) carreta rota: ayudar o seguir de largo
    ENC_onNui(); // (12/2026) encargos del tablon
    // (12/2026) boton de Canalizar conjuro (Spellsword)
    if( NuiGetWindowId( NuiGetEventPlayer(), NuiGetEventWindow() ) == "rdo_canal" && NuiGetEventType() == "click" && NuiGetEventElement() == "rdo_canal_btn" )
        ExecuteScript( "rdo_canal_tog", NuiGetEventPlayer() );
    SUB_onNui(); // (12/2026) casa de subastas
    TAB_onNui();
    ARN_onNui();
    RDO_nomOnNui();
    IPS_examenOnNui();
    GRD_onNui();
    GRM_onNui();
    KPB_onNui(); // (12/2026) cuenta personal del banco
    FORJA_onNui();
    RDO_nombreOnNui();
    RDO_diosOnNui();
    HUE_onNui(); // (12/2026) seguir un rastro
    RDO_rehacerOnNui(); // (12/2026) rehacer personajes anteriores a PRC8
    ExecuteScript( "prc_onplayernui", OBJECT_SELF ); // (12/2026) ventanas del PRC (libro de conjuros y demas)
    RHP_onNui(); // (12/2026) pedir a un jugador que se rehaga (modo de prueba)
    if( GetStringLeft( NuiGetWindowId( NuiGetEventPlayer(), NuiGetEventWindow() ), 4 ) == "toc_" )
        ExecuteScript( "rdo_tocar_nui", OBJECT_SELF ); // (12/2026) dueto y duelo de bardos
}
