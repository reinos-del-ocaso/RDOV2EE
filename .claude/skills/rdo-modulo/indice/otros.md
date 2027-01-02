# Indice de `otros` (generado de 755d0b71; regenerar: `python3 -I scripts/rdo.py indice`)

## heartbeat_inc.nss (122 lineas)
incluye: ips_property_inc, rdo_arma_pod_inc, pct_obj_inc, horses_inc, inc_bat_hechizos, inc_bat_dotes, rdo_hench_inc, inc_ca_arma, aviso_reinicio, rdo_lugar_inc, rdo_huella_inc, rdo_clima_inc, qst_inc
- L28 `void heartbeat_controlVida(object oPC, string sID)`
- L35 `void heartbeat_controlLugar(object oPC, string sID)`
- L43 `void heartbeat_aplicarEfectos(object oPC)`
- L61 `void heartbeat_sangrado(object oPC)`
- L73 `void heartbeat_controlAlineamientos(object oPC, string sID)`
- L86 `void heartbeat_adminPcExportation()`
- L93 `void heartbeat_ejecutar()`

## mercenario_inc.nss (442 lineas)
_Mercenario include | Package: Generador de mercenarios - include | Autor: Inquisidor | Descripcion: Generacion de mercenarios contratables por PJs._
incluye: mercenario_itf, area_generic, npc_inc, vnnpc_inc, vendas_inc, resourceslist
- L21 `void Mercenario_caminar(int tiempo, object camino)`
- L49 `object Mercenario_crear(string sMerc, location ubicacion)`
- L138 `void MercSpawn_onMercContracted(object cliente, object mercenario)`
- L170 `struct MercSpawn_Censo MercSpawn_censarYRetomar(object camino)`
- L197 `void MercSpawn_generarCr4(location ubicacion, object camino)`
- L202 `void MercSpawn_generarCr6(location ubicacion, object camino)`
- L207 `void MercSpawn_generarCr8(location ubicacion, object camino)`
- L212 `void MercSpawn_generarCr11(location ubicacion, object camino)`
- L217 `void MercSpawn_generarCr14(location ubicacion, object camino)`
- L223 `void MercSpawn_generarCrMasCercano(location ubicacion, object camino, int cr)`
- L255 `void Mercenario_prepararInventario()`
- L262 `void MercSpawn_rutina(object camino)`
- L283 `void Mercenario_onPjEntersTavern(object pj)`
- L316 `void Mercenario_onDeath()`
- L333 `void Mercenario_destruirse()`
- L341 `void Mercenario_onPcAcquiresItem(object pj, object item, object sourceContainer)`
- L354 `void Mercenario_matarMercenarioMuerto(object itemCuerpo)`
- L362 `void Mercenario_convertirItemEnCriatura()`
- L384 `void Mercenario_onPcUnacquiresItem(object unacquirer, object item)`
- L394 `void Mercenario_onPcSuccessfullyRest(object pc)`
- L163 struct `MercSpawn_Censo`
consts: MercSpawn_ENTRADA_WAYPOINT_TAG, MercSpawn_WALK_WAYPOINT_TAG, MercSpawn_WALK_WAYPOINT_RANGE

## mercenario_itf.nss (51 lineas)
_Mercenario interface | Package: Generador de mercenarios - interface | Autores: Inquisidor | Descripcion: constantes, setter y getters de los mercenarios de taberna._
- L37 `int Mercenario_getCantidad(object pc)`
consts: Mercenario_ES_DE_TABERNA_TAG, MercSpawn_PC_PERSISTENT_VARIABLES_HOLDER_ITEM_TAG, Mercenario_itemCuerpo_TAG, Mercenario_resRef_VN, Mercenario_criaturaCuerpo_VN, Mercenario_masterName_VN, Mercenario_itemCuerpo_VN, MercSpawn_isActive_VN, MercSpawn_estaGeneracionActiva_VN, Mercenario_estaCaminando_VN, MercSpawn_exclusionList_VN, MercSpawn_colaAcomodados_VN, MercSpawn_mercsPreferidos_VN

## mod_inc.nss (80 lineas)
incluye: experience_inc, item_inc
- L33 `int Mod_isPcInitialized(object pc)`
- L43 `void Mod_onPcEntersArea(object pc)`
- L54 `int Mod_esItemHabilitadoEquipar(object item)`
consts: Mod_IS_PC_INITIALIZED_REF_PREFIX, Mod_GATE_WAYPOINT_TAG, Mod_BASE_VARA_CREADA, Mod_BASE_BASTON_CREADO, Mod_BASE_CETRO_CREADO, Mod_BASE_VIAL_CREADO, Mod_BASE_HIERBA_CREADA, Mod_WAS_FIRST_PC_INITIALIZATION_AFTER_MODULE_RESET_DONE, Mod_ON_PC_ENTERS_WORLD_LATCH, Mod_isResting_VN

## mod_onacquire.nss (119 lineas)
_onItemAquire handler | Author: original por Zero. Emprolijado y agregados por Inquisidor. | ScrptName: x2_mod_def_aqu_
incluye: x2_inc_switches, cib_frente, invred_inc, muerte_inc, ips_pj_inc, store_inc, inventario_inc, mercenario_inc, rdo_toc_inc

## mod_onactivate.nss (355 lineas)
_Put into: OnItemActivate Event_
incluye: rdo_runa_inc, x2_inc_switches, vendas_inc, rs_dmc_onactivat, cib_oro, ips_inc, vnnpc_inc, scanner, deity_onload, drogas_inc, horses_inc, fuw_inc, rcw_inc, xpw_inc, deadmagic_inc, clericctrl_inc, carpas_inc, mensajeria_inc, dmspy_inc, volumectrl_inc, torreorvin_inc, seguridad_inc, rdo_toc_inc
- L39 `void main()`

## mod_ondeath.nss (85 lineas)
_Zero, te voy a ser sincero. Aun sigue andando mal y estando muy | desordenado el codigo. Tenes que dividir la funcionalidad en partes tales que | la interaccion entre ellas sea minima. | Para este caso hay que separar el sistema de PvP, el sistema de manejo de_
incluye: matasumon, sacahench, nigromancia_inc, horses_inc, arena, qst_inc, arn_inc
- L9 `void main()`

## mod_ondying.nss (107 lineas)
_This script handles the default behavior | that occurs when a player is dying. | DEFAULT CAMPAIGN: player dies automatically_
incluye: prc_feat_const, prc_spell_const, prc_class_const, nw_i0_generic, domains_inc
- L22 `void main()`

## mod_onenter.nss (556 lineas)
incluye: entradas, cib_frente, deity_onlevel, prc_class_const, spc_inc, muerte_inc, experience_inc, zep_inc_craft, reglasdelacasa, mod_inc, rdo_dios_inc, invred_inc, skills_sinergy, dm_inc, horses_inc, phenos_inc, speed_inc, dmfi_voice_inc, rdo_races_inc, rdo_clases_inc, fuw_inc, rcw_inc, xpw_inc, ips_pj_inc, competencias_inc, fly_inc, seguridad_inc, rdo_nom_inc, oficio_inc, inc_bat_dotes, inc_ca_arma, rdo_nomileg_inc, rdo_rehacer_inc, rdo_prueba_inc, rdo_nwnx_inc, rdo_marcas_inc
- L44 `void main()`
- L292 `void prepararPersonajeNivel1(object oPC)`
- L482 `void darVaritas(object oPC)`

## mod_onequip.nss (109 lineas)
incluye: inventario_inc, ips_inc, invred_inc, item_inc, horses_inc, competencias_inc, rdo_clases_inc, reglasdelacasa, mod_inc, inc_ca_arma, prc_inc_skin, prc_ipfeat_const
- L22 `int tieneEfectoPolymorph(object creature)`
- L32 `void main()`

## mod_onheartbeat.nss (11 lineas)
- L5 `void main()`

## mod_onleave.nss (71 lineas)
incluye: av_persistencias, salida_inc, cib_frente, letoscript_inc, rdo_nom_inc, rdo_nomileg_inc, rdo_rehacer_inc, rdo_lugar_inc
- L10 `void main()`

## mod_onlevelup.nss (36 lineas)
incluye: deity_eventonlvl, reglasdelacasa, dmfi_voice_inc, rdo_clases_inc
- L12 `void main()`

## mod_onmoduleload.nss (187 lineas)
_Put into: OnModuleLoad Event | This example script demonstrates how to tweak the | behavior of several subsystems in your module. | For more information, please check x2_inc_switches_
incluye: x2_inc_switches, deity_onload, reglasdelacasa, item_inc, inventario_inc, ips_inc, ra_inc, nwnx_inc, muerte_inc, qst_inc
- L49 `void main()`

## mod_onplayerchat.nss (163 lineas)
_Notas sobre este evento - by dragoncin | La idea de este evento es poder modificar el volumen y el texto de los mensajes | que escriban los jugadores. | Por ende, toda funcion que se ejecute y haga cambios sobre el mensaje debe_
incluye: rdo_clima_inc, colors_inc, dmfi_voice_inc, volumectrl_inc, dmspy_inc, listener_inc, rdo_nom_ui, rdo_chat_inc
- L41 `void main()`
- L128 `struct ChatMessage AlterMessageByEffects(struct ChatMessage message)`
- L153 `int GetIsOutOfCharacter(struct ChatMessage message)`
- L158 `struct ChatMessage ColorOOC(struct ChatMessage message)`
consts: SILENCED_MESSAGE, ASLEEP_MESSAGE, OUT_OF_CHARACTER_TAG

## mod_onrespawn.nss (98 lineas)
_June 1: moved RestoreEffects into plot include_
- L16 `void ApplyPenalty(object oDead)`
- L45 `void ClearArena(object oPC,string sArena)`
- L82 `void main()`

## mod_onrest.nss (322 lineas)
incluye: matasumon, vendas_inc, rs_inc, spc_inc, mod_inc, experience_inc, domains_inc, competencias_inc, reglasdelacasa, time_inc, speed_inc, skills_sinergy, horses_inc, clericctrl_inc, mercenario_inc, inc_bat_hechizos, inc_bat_dotes, qst_inc
- L23 `void RestMeUp(int initialDamage)`
- L113 `void doRestingStuff_removePositiveEffects(object creature, object effectCreator)`
- L150 `int doRestingStuff_isAnyCreatureRestingInArea(object area)`
- L164 `void doRestingStuff_enterDream()`
- L179 `void doRestingStuff_monitorCheck(int sequenceNumber, effect continuousRestEffect, int initialDamage)`
- L190 `void doRestingStuff_monitorSetUp(int sequenceNumber, effect continuousRestEffect, int initialDamage)`
- L195 `void doRestingStuff_main()`
- L252 `int RDO_dormirInterrumpido(object oPC)`
- L277 `void main()`
consts: doRestingStuff_REST_TIME_PARTITION, RDO_DORMIR_DISTANCIA

## mod_onunacquire.nss (112 lineas)
_onItemUnAquire handler | Author: original por Zero. Emprolijado y agregados por Inquisidor. | ScripName: x2_mod_def_unaqu_
incluye: x2_inc_switches, cib_frente, ips_pj_inc, invred_inc, inventario_inc, muerte_inc, mercenario_inc
- L16 `void devolverArmaPerdida(object oArma, object oPJ)`

## mod_onunequip.nss (83 lineas)
_Put into: OnUnEquip Event_
incluye: x2_inc_switches, inventario_inc, ips_inc, speed_inc, horses_inc, competencias_inc, rdo_clases_inc, reglasdelacasa, inc_ca_arma
- L24 `void main()`

## mod_onworldenter.nss (20 lineas)
incluye: entradas, ips_pj_inc, location_tools, competencias_inc
- L11 `void main()`

## muerte_chktime.nss (10 lineas)
incluye: muerte_inc, time_inc
- L4 `int StartingConditional()`

## muerte_conv_fixd.nss (17 lineas)
- L8 `void main()`

## muerte_dstrcuerp.nss (34 lineas)
incluye: muerte_inc, time_inc
- L12 `void main()`
consts: MUERTE_RETENCION_SEG

## muerte_goodslost.nss (121 lineas)
_Muerte - perdida de items | package: Muerte - perdida de items - include | Author: Inquisidor | Descripcion: perdida de items al morir_
incluye: cib_frente, spc_inc, ips_basic_inc, infamia_inc
- L19 `int Muerte_determinarSiSePierdeItem(object item, int nivelPj)`
- L41 `void Muerte_perdidaDeBienes(object cueporPjMatado, int oroQueCargaba, object matador)`
consts: Muerte_RELACION_PERDIDAS_SOBRE_CONCERVAS_POR_UNIDAD_DE_DESAFIO

## muerte_inc.nss (723 lineas)
incluye: matasumon, rdo_nom_inc, sacahench, location_tools, cib_oro, muerte_goodslost, rdo_spinc, penaporperdon, infamia_inc
- L68 `void Muerte_asociarCadaverConPj(object pjMuerto, object cuerpoItem, object cadaver)`
- L89 `object Muerte_getCadaverItem(object pjMuerto)`
- L101 `object Muerte_getPjDadoCadaver(object cadaver)`
- L128 `void destruirContenido(object container)`
- L138 `void matarCuerpoSoltado(string indiceTablaCadaveres, int watchdog=5)`
- L157 `void soltarCuerposCargados(object cargador)`
- L182 `int Muerte_TablaCadaveres_agregarCadaver(object pjMatado, object cadaver)`
- L203 `void viajarAlFugue_paso3()`
- L213 `void viajarAlFugue_paso2(object matador, object cuerpoPjMatado, int oroCargado, int hayQueAgregarATablaCadaveres)`
- L235 `void viajarAlFugue_paso1(object matador, int crearCadaver = TRUE)`
- L289 `void Raise(object oPlayer)`
- L328 `void consumirTodosLosConjuros(int distribucionTemporal=9)`
- L345 `void Muerte_fijarCarcel(object pj, object oGuardia)`
- L351 `location Muerte_celda(object pj)`
- L373 `int Muerte_esCarcelDeCiudad(object oArea)`
- L378 `void Muerte_esperarEncarcelado(object areaJaulas, int minutosRestantes, int consumirHechizos)`
- L416 `void Muerte_onPjEntersJailsArea(object pj)`
- L445 `void Muerte_encarcelarPorMulta(object pjAtrapado, int minutos)`
- L452 `void Muerte_encarcelarPorInfamia(object pjAtrapado, int minutos)`
- L459 `void Muerte_aplicarEntregaPendiente(object pj)`
- L477 `void viajarALaCarcel()`
- L497 `void ExecDeathActions(object matador, object pjMatado)`
- L558 `void Muerte_onAcquire_step2(object oUser)`
- L568 `void Muerte_onAcquire(object oUser, object itemCadaver)`
- L588 `void Muerte_onUnacquire(object cargador, object item)`
- L619 `void Muerte_destruirCuerposCargados(object cargador)`
- L630 `void destruirse()`
- L638 `void Muerte_onPjEntersArea(object pj)`
- L679 `void Muerte_resucitar(int cantIntentosPrevios=0, int volverAltar = FALSE)`
consts: WAYPOINT_FUGUE, Muerte_condicionResurreccion_VN, Muerte_REVIVIDO_CON_RAISE_DEAD, Muerte_REVIVIDO_CON_RESURRECTION, Muerte_REVIVIDO_CON_TRUERESURRECTION, Muerte_altarActivo_VN, Muerte_Penitencia_fechaFin_MVP, Muerte_IndicesCadaveres_FILE_NAME, Muerte_IndicesCadaveres_ESTA_INICIALIZADO, Muerte_IndicesCadaveres_INDICE_TABLA_CADAVERES, Muerte_ULTIMO_NUMERO_DE_SERIE, Muerte_CadaveresCriatura_FILE_NAME, Muerte_CadaveresLoc_FILE_NAME, Muerte_CadaveresLoc_PREFIJO_INDICE_AREA, Muerte_CadaveresLoc_PREFIJO_INDICE_POSICION, Muerte_CadaveresLoc_PREFIJO_INDICE_DIRECCION, Muerte_PREFIJO_CADAVER_ITEM, Muerte_PREFIJO_CADAVER_ITEM_LENGTH, Muerte_CADAVER_RELACIONADO, Muerte_ITEMCADAVER_RELACIONADO, Muerte_PJ_RELACIONADO, Muerte_PJ_RELACIONADO_NOMBRE, Muerte_CARCEL_BROSNA, Muerte_CARCEL_TOBARO

## muerte_statu_use.nss (14 lineas)
incluye: muerte_inc
- L9 `void main()`

## troll_inc.nss (142 lineas)
- L21 `void Troll_paralizarCaido(object oTroll)`
- L28 `void Troll_levantar()`
- L40 `void Troll_caer()`
- L51 `void Troll_onSpawn()`
- L58 `int Troll_esHechizoDeMuerte(int nSpell)`
- L67 `void Troll_abrirMuerte(object oTroll)`
- L75 `void Troll_onSpellHook()`
- L91 `void Troll_onDamaged()`
- L110 `void Troll_onHeartbeat()`
consts: TROLL_REGEN_POR_RONDA, TROLL_PAUSA_HEARTBEATS, TROLL_RONDAS_CAIDO

