# Indice de `qst` (generado de ba752e32; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3349 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro, qst_msj_inc
- L113 `int QST_esDebug(object pc)`
- L126 `void QST_dbg(object pc, string sMsg)`
- L135 `void QST_dbgLeer(object pc)`
- L155 `int QST_ahora()`
- L162 `string QST_clave(object pc)`
- L167 `int QST_nivelPj(object pc)`
- L173 `int QST_premio(object pc)`
- L179 `void QST_diario(object pc, int nEstado)`
- L195 `void QST_diarioSlot(object pc, int nFase)`
- L208 `void QST_guardarGrupoOferta(object npc, object pc)`
- L226 `int QST_estaEnGrupoOferta(object npc, object m)`
- L237 `int QST_slotLibre()`
- L260 `void QST_cargarPj(object pc)`
- L299 `void QST_guardarPj(object pc)`
- L312 `int QST_getFama(object pc)`
- L319 `int QST_nivelFama(int nFama)`
- L327 `void QST_sumarFama(object pc, int nDelta)`
- L351 `int QST_getReloj(object pc)`
- L357 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L370 `int QST_crEfectivo(object a)`
- L384 `int QST_ordinal(string x, string sQue)`
- L395 `int QST_piso(object area)`
- L416 `string QST_rumbo(object a, object o, object b)`
- L446 `string QST_rumboDe(string sDe, string sA)`
- L454 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L464 `void QST_grafoArea(object a)`
- L510 `void QST_grafoLote(int nDesde)`
- L527 `void QST_grafoConstruir()`
- L549 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L559 `object QST_buscarZona(object origen, int nNivel)`
- L595 `object QST_elegirFuente(object zona)`
- L613 `int QST_camino(object origen, object destino)`
- L644 `string QST_rutaDiario(object npc)`
- L656 `int QST_esCaster(object c)`
- L667 `int QST_esLiderNatural(object c)`
- L675 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L702 `object QST_sondaAzar(object area)`
- L724 `void QST_limpiarAlVaciar(object area)`
- L735 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L743 `void QST_deshacerZona(object area, int bDestruir)`
- L798 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L909 `int QST_jefeEsBestia(object area, int nCapt)`
- L932 `void QST_limpiarSpawnPrevio(object area)`
- L944 `object QST_prepararZona(object area, string sId, string sSge)`
- L1086 `string QST_tratamiento(object pc, int nForma)`
- L1108 `string QST_fraseLlamado(object pc, int nForma)`
- L1127 `int QST_reconoce(object pc, object npc)`
- L1143 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1155 `int QST_formaDeLlamar(object pc, object npc)`
- L1188 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1197 `void QST_guardarCasa(object npc)`
- L1208 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1235 `void QST_programarVuelta(object npc, float fEspera)`
- L1245 `int QST_puedeCaminar(object o)`
- L1253 `int QST_esNpcDador(object o, object pc)`
- L1273 `int QST_esNpcCandidato(object o, object pc)`
- L1278 `object QST_buscarNpc(object pc)`
- L1295 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1313 `void QST_cazaRestaurarReintento(object a)`
- L1321 `void QST_cazaRestaurarArea(object a)`
- L1348 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1366 `void QST_slotBorrarRegistro(int nSlot)`
- L1381 `string QST_cazaSgeVecino(int nAreas)`
- L1411 `void QST_liberarNpc(object npc)`
- L1474 `void QST_cerrarVentanas(object pc)`
- L1485 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1502 `void QST_cicloLlamado(string sId)`
- L1541 `void QST_ofrecer(object pc, object npc, object area)`
- L1594 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1640 `int QST_muestraEncuentro(object area)`
- L1676 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1769 `void QST_vigilarSlots()`
- L1806 `void QST_vigilarPJ(object pc)`
- L1829 `void QST_refrescarDiario(object pc)`
- L1848 `void QST_heartbeatPJ(object pc)`
- L1991 `json QST_retrato(object npc)`
- L2001 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2008 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2016 `int QST_plazoEscolta(object npc)`
- L2022 `string QST_minutos(int nSegundos)`
- L2027 `void QST_abrirOferta(object pc, object npc)`
- L2090 `void QST_abrirEntrega(object pc, object npc)`
- L2119 `void QST_cicloReclamo(string sId)`
- L2160 `void QST_tokenTiempo(object npc)`
- L2171 `void QST_aceptar(object pc, object npc)`
- L2226 `void QST_salirMiembro(object m, int bFallo)`
- L2242 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2250 `void QST_fallarMision(object npc, string sMotivo)`
- L2267 `void QST_cicloMision(string sId)`
- L2283 `void QST_onMuertePJ(object pc)`
- L2303 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2386 `void QST_avisoFlotante(object pc, string sTexto)`
- L2390 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2398 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2443 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2469 `void QST_escVidaVerificar(object o, int nHp)`
- L2486 `void QST_plebeyosModelo()`
- L2512 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2588 `void QST_escDespedir(object o)`
- L2616 `void QST_escApagarSpawn(object area)`
- L2625 `void QST_escRestaurarSpawn(object area)`
- L2635 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2647 `void QST_escLimpiar(object npc)`
- L2693 `void QST_escJuntoA(object o, object pc)`
- L2703 `int QST_escOro(object pc, int nXp)`
- L2710 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2734 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L2787 `void QST_escMuerte(object o)`
- L2798 `void QST_escBloqueado(object o)`
- L2810 `void QST_escCompletar(object npc)`
- L2826 `void QST_escPagarDirecto(object npc)`
- L2852 `int QST_escBandidosMuertos(object area)`
- L2865 `void QST_escHostiles(object npc, int bContraNpc)`
- L2888 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L2909 `void QST_escTraicion(object npc, object lider)`
- L2951 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L2994 `void QST_abrirRescate(object pc, object lider)`
- L3019 `void QST_escHablarBandido(object pc, object bandido)`
- L3032 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3081 `void QST_escLlegada(object npc, object pc)`
- L3139 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3170 `void QST_escPulso(string sId)`
- L3237 `void QST_escIniciar(object npc, object pc)`
- L3248 `void QST_onConversacion()`
- L3298 `void QST_onNui()`
- L3340 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PROB_MSJ, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS, QST_PLAZO_CAZA, QST_CAZA_CR_MAS ...

## qst_msj_a1.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_msj_a2.nss (6 lineas)
- L2 `void main()`

## qst_msj_area.nss (9 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_msj_c1.nss (7 lineas)
- L2 `int StartingConditional()`

## qst_msj_inc.nss (749 lineas)
- L24 `string QST_msjAreas(int nCiudad)`
- L40 `string QST_msjVecinas(int nCiudad)`
- L55 `int QST_msjCiudadDe(object area)`
- L66 `object QST_msjAreaDe(int nCiudad)`
- L86 `string QST_msjFrase(int n)`
- L111 `int QST_msjCartaVigente(object oCarta)`
- L119 `int QST_msjTieneCarta(object pc)`
- L125 `void QST_msjBorrarCarta(object holder)`
- L137 `int QST_msjOfrecer(object pc, int nNivel)`
- L198 `string QST_msjTextoOferta(object npc, string sTrato)`
- L209 `int QST_msjPlazo(object npc)`
- L215 `void QST_msjSinIA(object o)`
- L234 `void QST_msjAceptar(object pc, object npc)`
- L312 `int QST_msjEsGuardia(object o)`
- L320 `object QST_msjGuardiaModelo(object area)`
- L340 `object QST_msjCrearGuardia(object area, location lUbic, string sTag)`
- L352 `object QST_msjCrearDestinatario(object holder, object pc, int bImpostor, float fDist)`
- L366 `void QST_msjAcercar(object npc, object pc)`
- L401 `void QST_msjRetirar(object o)`
- L410 `void QST_msjArrestar(object real, object impostor)`
- L429 `void QST_msjPulso(string sId)`
- L480 `void QST_msjConversar(object pc, object npc)`
- L486 `void QST_msjLimpiar(object holder)`
- L500 `void QST_msjSqlTabla()`
- L505 `void QST_msjEntregar(object pc, object npc)`
- L530 `void QST_msjVentana(object pc, object npc, string sTexto)`
- L540 `void QST_msjResultadoDar(object pc, object npc)`
- L580 `void QST_msjResultadoPulso(object npc, object pc, int nPulso)`
- L602 `void QST_msjResultado(object pc)`
- L633 `void QST_msjPulsoPj(object pc)`
- L678 `void QST_msjRestaurar(object area, string sId)`
- L689 `void QST_msjAvanzarEmboscada(object area, object pc)`
- L702 `void QST_msjAlEntrar(object pc, object area)`
consts: QST_MSJ_PLAZO, QST_MSJ_PLAZO_EXTRA, QST_MSJ_DIST, QST_MSJ_XP_MIN, QST_MSJ_XP_MAX, QST_MSJ_XP_EXTRA, QST_MSJ_PROB_IMPOSTOR, QST_MSJ_AVISTAR, QST_MSJ_PROB_EMBOSCADA, QST_MSJ_DEMORA, QST_MSJ_ITEM, QST_MSJ_RESREF, QST_MSJ_PLACA, QST_MSJ_FRASES

## qst_msj_sc.nss (11 lineas)
- L2 `int StartingConditional()`

## qst_muerte.nss (8 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nui.nss (29 lineas)
incluye: tablon_inc, arn_inc, rdo_nom_ui, ips_examen_inc, guardia_inc, grm_inc, kpb_nui_inc, forja_inc, rdo_nomileg_inc, rdo_dios_inc, rdo_rehacer_inc, sub_inc
- L14 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

