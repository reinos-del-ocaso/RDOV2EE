# Indice de `qst` (generado de 34f54bf0; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3194 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro
- L112 `int QST_esDebug(object pc)`
- L125 `void QST_dbg(object pc, string sMsg)`
- L134 `void QST_dbgLeer(object pc)`
- L154 `int QST_ahora()`
- L161 `string QST_clave(object pc)`
- L166 `int QST_nivelPj(object pc)`
- L172 `int QST_premio(object pc)`
- L178 `void QST_diario(object pc, int nEstado)`
- L194 `void QST_diarioSlot(object pc, int nFase)`
- L207 `void QST_guardarGrupoOferta(object npc, object pc)`
- L225 `int QST_estaEnGrupoOferta(object npc, object m)`
- L236 `int QST_slotLibre()`
- L259 `void QST_cargarPj(object pc)`
- L298 `void QST_guardarPj(object pc)`
- L311 `int QST_getFama(object pc)`
- L318 `int QST_nivelFama(int nFama)`
- L326 `void QST_sumarFama(object pc, int nDelta)`
- L350 `int QST_getReloj(object pc)`
- L356 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L369 `int QST_crEfectivo(object a)`
- L379 `void QST_grafoArea(object a)`
- L420 `void QST_grafoLote(int nDesde)`
- L437 `void QST_grafoConstruir()`
- L458 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L468 `object QST_buscarZona(object origen, int nNivel)`
- L504 `object QST_elegirFuente(object zona)`
- L522 `int QST_camino(object origen, object destino)`
- L549 `string QST_rutaDiario(object npc)`
- L561 `int QST_esCaster(object c)`
- L572 `int QST_esLiderNatural(object c)`
- L580 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L607 `object QST_sondaAzar(object area)`
- L629 `void QST_limpiarAlVaciar(object area)`
- L640 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L648 `void QST_deshacerZona(object area, int bDestruir)`
- L703 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L814 `int QST_jefeEsBestia(object area, int nCapt)`
- L837 `void QST_limpiarSpawnPrevio(object area)`
- L849 `object QST_prepararZona(object area, string sId, string sSge)`
- L988 `string QST_tratamiento(object pc, int nForma)`
- L1010 `string QST_fraseLlamado(object pc, int nForma)`
- L1029 `int QST_reconoce(object pc, object npc)`
- L1045 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1057 `int QST_formaDeLlamar(object pc, object npc)`
- L1076 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1085 `void QST_guardarCasa(object npc)`
- L1096 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1123 `void QST_programarVuelta(object npc, float fEspera)`
- L1133 `int QST_puedeCaminar(object o)`
- L1141 `int QST_esNpcDador(object o, object pc)`
- L1156 `int QST_esNpcCandidato(object o, object pc)`
- L1161 `object QST_buscarNpc(object pc)`
- L1178 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1196 `void QST_cazaRestaurarReintento(object a)`
- L1204 `void QST_cazaRestaurarArea(object a)`
- L1231 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1249 `void QST_slotBorrarRegistro(int nSlot)`
- L1264 `string QST_cazaSgeVecino(int nAreas)`
- L1294 `void QST_liberarNpc(object npc)`
- L1350 `void QST_cerrarVentanas(object pc)`
- L1361 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1378 `void QST_cicloLlamado(string sId)`
- L1417 `void QST_ofrecer(object pc, object npc, object area)`
- L1470 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1516 `int QST_muestraEncuentro(object area)`
- L1552 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1645 `void QST_vigilarSlots()`
- L1682 `void QST_vigilarPJ(object pc)`
- L1705 `void QST_refrescarDiario(object pc)`
- L1724 `void QST_heartbeatPJ(object pc)`
- L1854 `json QST_retrato(object npc)`
- L1864 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L1871 `json QST_boton(string sId, string sTexto, float fAncho)`
- L1879 `int QST_plazoEscolta(object npc)`
- L1885 `string QST_minutos(int nSegundos)`
- L1890 `void QST_abrirOferta(object pc, object npc)`
- L1951 `void QST_abrirEntrega(object pc, object npc)`
- L1980 `void QST_cicloReclamo(string sId)`
- L2021 `void QST_tokenTiempo(object npc)`
- L2032 `void QST_aceptar(object pc, object npc)`
- L2083 `void QST_salirMiembro(object m, int bFallo)`
- L2099 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2107 `void QST_fallarMision(object npc, string sMotivo)`
- L2124 `void QST_cicloMision(string sId)`
- L2137 `void QST_onMuertePJ(object pc)`
- L2157 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2240 `void QST_avisoFlotante(object pc, string sTexto)`
- L2244 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2252 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2297 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2323 `void QST_escVidaVerificar(object o, int nHp)`
- L2340 `void QST_plebeyosModelo()`
- L2366 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2442 `void QST_escDespedir(object o)`
- L2470 `void QST_escApagarSpawn(object area)`
- L2479 `void QST_escRestaurarSpawn(object area)`
- L2489 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2501 `void QST_escLimpiar(object npc)`
- L2547 `void QST_escJuntoA(object o, object pc)`
- L2557 `int QST_escOro(object pc, int nXp)`
- L2564 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2588 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L2641 `void QST_escMuerte(object o)`
- L2652 `void QST_escBloqueado(object o)`
- L2664 `void QST_escCompletar(object npc)`
- L2680 `void QST_escPagarDirecto(object npc)`
- L2706 `int QST_escBandidosMuertos(object area)`
- L2719 `void QST_escHostiles(object npc, int bContraNpc)`
- L2742 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L2763 `void QST_escTraicion(object npc, object lider)`
- L2805 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L2848 `void QST_abrirRescate(object pc, object lider)`
- L2873 `void QST_escHablarBandido(object pc, object bandido)`
- L2886 `object QST_escEmboscada(object npc, object area, int nVar)`
- L2935 `void QST_escLlegada(object npc, object pc)`
- L2993 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3024 `void QST_escPulso(string sId)`
- L3091 `void QST_escIniciar(object npc, object pc)`
- L3102 `void QST_onConversacion()`
- L3147 `void QST_onNui()`
- L3187 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS, QST_PLAZO_CAZA, QST_CAZA_CR_MAS, QST_CAZA_DIST_SGE ...

## qst_muerte.nss (8 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nui.nss (29 lineas)
incluye: tablon_inc, arn_inc, rdo_nom_ui, ips_examen_inc, guardia_inc, grm_inc, kpb_nui_inc, forja_inc, rdo_nomileg_inc, rdo_dios_inc, rdo_rehacer_inc, sub_inc
- L14 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

