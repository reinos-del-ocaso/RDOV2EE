// Suscribe los eventos de NWNX Events que usa el modulo (lo llama mod_onmoduleload despues de NWNX_Init). (12/2026)
// Hoy: reemplazo del oro tirado por la bolsa del sistema (rdo_ev_oro).
#include "rdo_nwnx_inc"
#include "nwnx_events"
#include "nwnx_damage"

void main() {
    if( !RDO_nwnxEventos() )
        return;
    NWNX_Events_SubscribeEvent( "NWNX_ON_INPUT_CAST_SPELL_BEFORE", "rdo_ev_arcana" ); // Archmage: fuego arcano y aptitud sortilega
    NWNX_Events_SubscribeEvent( "NWNX_ON_CAST_SPELL_AFTER", "rdo_ev_contra" ); // Archimago: maestria del contraconjuro
    NWNX_Events_SubscribeEvent( "NWNX_ON_BARTER_START_AFTER", "rdo_ev_trade" ); // oro en el intercambio entre jugadores -> bolsa del sistema
    NWNX_Events_SubscribeEvent( "NWNX_ON_BARTER_END_AFTER", "rdo_ev_trade" );
    NWNX_Events_SubscribeEvent( "NWNX_ON_INVENTORY_REMOVE_GOLD_BEFORE", "rdo_ev_oro" ); // oro tirado -> bolsa del sistema
    NWNX_Events_SubscribeEvent( "NWNX_ON_CLIENT_DISCONNECT_BEFORE", "rdo_ev_salir" ); // desconexion con un objeto en la forja -> vuelve a su mochila
    NWNX_Events_SubscribeEvent( "NWNX_ON_EFFECT_APPLIED_AFTER", "rdo_tam_ev" ); // tamaño
    NWNX_Events_SubscribeEvent( "NWNX_ON_EFFECT_REMOVED_AFTER", "rdo_tam_ev" );
    NWNX_Events_SubscribeEvent( "NWNX_ON_POLYMORPH_AFTER", "rdo_ev_forma" ); // nombre segun la forma adoptada
    NWNX_Events_SubscribeEvent( "NWNX_ON_UNPOLYMORPH_AFTER", "rdo_ev_forma" );
    NWNX_Damage_SetAttackEventScript( "rdo_img_atk" ); // Imagen multiple: ataques contra ilusiones
    NWNX_Events_SubscribeEvent( "NWNX_ON_USE_FEAT_BEFORE", "rdo_ev_volar" ); // Volar sin accion
    NWNX_Events_SubscribeEvent( "NWNX_ON_USE_FEAT_BEFORE", "rdo_ev_carga" ); // cargas sin accion
    NWNX_Events_SubscribeEvent( "NWNX_ON_USE_SKILL_BEFORE", "rdo_ev_prov" ); // Provocar obliga a atacar al que provoca
    NWNX_Events_SubscribeEvent( "NWNX_ON_EXAMINE_OBJECT_BEFORE", "rdo_ev_exam" ); // examinar item virgen -> ventana de identificacion (reemplaza la lupa)
}
