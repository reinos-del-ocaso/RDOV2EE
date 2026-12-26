# Indice de `qst` (generado de 4b9986a4; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3503 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro, qst_msj_inc
- L115 `int QST_esDebug(object pc)`
- L128 `void QST_dbg(object pc, string sMsg)`
- L137 `void QST_dbgLeer(object pc)`
- L157 `int QST_ahora()`
- L164 `string QST_clave(object pc)`
- L169 `int QST_nivelPj(object pc)`
- L179 `int QST_plazoJefe(int nDist)`
- L185 `int QST_oroDeXp(int nXp)`
- L190 `int QST_premio(object pc)`
- L196 `void QST_diario(object pc, int nEstado)`
- L212 `void QST_diarioSlot(object pc, int nFase)`
- L225 `void QST_guardarGrupoOferta(object npc, object pc)`
- L243 `int QST_estaEnGrupoOferta(object npc, object m)`
- L254 `int QST_slotLibre()`
- L277 `void QST_cargarPj(object pc)`
- L316 `void QST_guardarPj(object pc)`
- L329 `int QST_getFama(object pc)`
- L336 `int QST_nivelFama(int nFama)`
- L344 `void QST_sumarFama(object pc, int nDelta)`
- L368 `int QST_getReloj(object pc)`
- L374 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L387 `int QST_crEfectivo(object a)`
- L401 `int QST_ordinal(string x, string sQue)`
- L412 `int QST_piso(object area)`
- L433 `string QST_rumbo(object a, object o, object b)`
- L463 `string QST_rumboDe(string sDe, string sA)`
- L471 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L481 `void QST_grafoArea(object a)`
- L527 `void QST_grafoLote(int nDesde)`
- L544 `void QST_grafoConstruir()`
- L566 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L576 `object QST_buscarZona(object origen, int nNivel)`
- L612 `object QST_elegirFuente(object zona)`
- L631 `int QST_camino(object origen, object destino, int nMax = 0)`
- L663 `string QST_rutaDiario(object npc)`
- L675 `int QST_esCaster(object c)`
- L686 `int QST_esLiderNatural(object c)`
- L694 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L721 `object QST_sondaAzar(object area)`
- L743 `void QST_limpiarAlVaciar(object area)`
- L754 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L762 `void QST_deshacerZona(object area, int bDestruir)`
- L817 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L932 `int QST_jefeEsBestia(object area, int nCapt)`
- L955 `void QST_limpiarSpawnPrevio(object area)`
- L967 `object QST_prepararZona(object area, string sId, string sSge)`
- L1115 `string QST_tratamiento(object pc, int nForma)`
- L1137 `string QST_fraseLlamado(object pc, int nForma)`
- L1156 `int QST_reconoce(object pc, object npc)`
- L1172 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1184 `int QST_formaDeLlamar(object pc, object npc)`
- L1217 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1226 `void QST_guardarCasa(object npc)`
- L1237 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1264 `void QST_programarVuelta(object npc, float fEspera)`
- L1274 `int QST_puedeCaminar(object o)`
- L1282 `int QST_esNpcDador(object o, object pc)`
- L1302 `int QST_esNpcCandidato(object o, object pc)`
- L1307 `object QST_buscarNpc(object pc)`
- L1324 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1342 `void QST_cazaRestaurarReintento(object a)`
- L1350 `void QST_cazaRestaurarArea(object a)`
- L1377 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1395 `void QST_slotBorrarRegistro(int nSlot)`
- L1410 `string QST_cazaSgeVecino(int nAreas)`
- L1440 `void QST_liberarNpc(object npc)`
- L1503 `void QST_cerrarVentanas(object pc)`
- L1514 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1531 `void QST_cicloLlamado(string sId)`
- L1570 `void QST_ofrecer(object pc, object npc, object area)`
- L1627 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1673 `int QST_muestraEncuentro(object area)`
- L1709 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1804 `void QST_vigilarSlots()`
- L1844 `string QST_claveMiembro(object pc)`
- L1850 `object QST_buscarHeredero(object npc, object viejo)`
- L1870 `void QST_ponerDueno(object npc, object nuevo, object viejo)`
- L1882 `void QST_heredarDueno(object npc, object viejo)`
- L1893 `void QST_reincorporar(object pc)`
- L1928 `void QST_vigilarPJ(object pc)`
- L1957 `void QST_refrescarDiario(object pc)`
- L1976 `void QST_heartbeatPJ(object pc)`
- L2119 `json QST_retrato(object npc)`
- L2129 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2136 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2144 `int QST_plazoEscolta(object npc)`
- L2150 `string QST_minutos(int nSegundos)`
- L2155 `void QST_abrirOferta(object pc, object npc)`
- L2218 `void QST_abrirEntrega(object pc, object npc)`
- L2247 `void QST_cicloReclamo(string sId)`
- L2288 `void QST_tokenTiempo(object npc)`
- L2299 `void QST_aceptar(object pc, object npc)`
- L2355 `void QST_salirMiembro(object m, int bFallo)`
- L2376 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2384 `void QST_fallarMision(object npc, string sMotivo)`
- L2401 `void QST_cicloMision(string sId)`
- L2417 `void QST_onMuertePJ(object pc)`
- L2438 `void QST_onSalirPJ(object pc)`
- L2453 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2536 `void QST_avisoFlotante(object pc, string sTexto)`
- L2540 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2548 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2593 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2619 `void QST_escVidaVerificar(object o, int nHp)`
- L2636 `void QST_plebeyosModelo()`
- L2662 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2738 `void QST_escDespedir(object o)`
- L2766 `void QST_escApagarSpawn(object area)`
- L2775 `void QST_escRestaurarSpawn(object area)`
- L2785 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2797 `void QST_escLimpiar(object npc)`
- L2843 `void QST_escJuntoA(object o, object pc)`
- L2853 `int QST_escOro(object pc, int nXp)`
- L2860 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2884 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L2941 `void QST_escMuerte(object o)`
- L2952 `void QST_escBloqueado(object o)`
- L2964 `void QST_escCompletar(object npc)`
- L2980 `void QST_escPagarDirecto(object npc)`
- L3006 `int QST_escBandidosMuertos(object area)`
- L3019 `void QST_escHostiles(object npc, int bContraNpc)`
- L3042 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L3063 `void QST_escTraicion(object npc, object lider)`
- L3105 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L3148 `void QST_abrirRescate(object pc, object lider)`
- L3173 `void QST_escHablarBandido(object pc, object bandido)`
- L3186 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3235 `void QST_escLlegada(object npc, object pc)`
- L3293 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3324 `void QST_escPulso(string sId)`
- L3391 `void QST_escIniciar(object npc, object pc)`
- L3402 `void QST_onConversacion()`
- L3452 `void QST_onNui()`
- L3494 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_JEFE_DIST_MIN, QST_JEFE_PLAZO_EXTRA, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PROB_MSJ, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS ...

## qst_msj_a1.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_msj_a2.nss (10 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_msj_area.nss (9 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_msj_c1.nss (7 lineas)
- L2 `int StartingConditional()`

## qst_msj_inc.nss (977 lineas)
- L26 `string QST_msjAreas(int nCiudad)`
- L42 `string QST_msjVecinas(int nCiudad)`
- L57 `int QST_msjCiudadDe(object area)`
- L68 `object QST_msjAreaDe(int nCiudad)`
- L88 `string QST_msjFrase(int n)`
- L113 `int QST_msjCartaVigente(object oCarta)`
- L121 `int QST_msjTieneCarta(object pc)`
- L127 `void QST_msjBorrarCarta(object holder)`
- L141 `object QST_msjCrearEmpleado(object pc, float fDist, string sTag)`
- L163 `int QST_msjOfrecer(object pc, int nNivel)`
- L229 `string QST_msjTextoOferta(object npc, string sTrato)`
- L240 `int QST_msjPlazo(object npc)`
- L246 `void QST_msjSinIA(object o)`
- L266 `void QST_msjAceptar(object pc, object npc)`
- L344 `int QST_msjEsGuardia(object o)`
- L352 `object QST_msjGuardiaModelo(object area)`
- L373 `object QST_msjCrearGuardia(object area, location lUbic, string sTag)`
- L387 `object QST_msjCrearDestinatario(object holder, object pc, int bImpostor, float fDist)`
- L401 `void QST_msjAcercar(object npc, object pc)`
- L436 `void QST_msjRetirar(object o)`
- L446 `string QST_msjRuego()`
- L460 `void QST_msjArrestar(object real, object impostor)`
- L480 `void QST_msjPulso(string sId)`
- L531 `void QST_msjConversar(object pc, object npc)`
- L538 `void QST_msjLimpiar(object holder)`
- L553 `void QST_msjSqlTabla()`
- L560 `void QST_msjDiarioEspera(object pc)`
- L564 `void QST_msjEntregar(object pc, object npc)`
- L592 `void QST_msjVentana(object pc, object npc, string sTexto)`
- L602 `void QST_msjResultadoDar(object pc, object npc)`
- L642 `void QST_msjResultadoPulso(object npc, object pc, int nPulso)`
- L664 `void QST_msjResultado(object pc)`
- L696 `void QST_msjPulsoPj(object pc)`
- L745 `void QST_msjRetirarArqueros(object holder)`
- L753 `location QST_msjPuestoTiro(object npc, int nAngBase)`
- L768 `object QST_msjCrearArquero(object npc, int nAngBase)`
- L791 `void QST_msjImpacto(object npc, string sId)`
- L810 `void QST_msjTiroteo(object npc, string sId, int nVida, int nSeg)`
- L831 `void QST_msjDisparar(object npc, string sId)`
- L855 `void QST_msjEsperar(object npc)`
- L867 `void QST_msjRestaurar(object area, string sId)`
- L880 `void QST_msjAvanzarEmboscada(object area, object pc)`
- L896 `void QST_msjMarcarSalida(object pc, object area, object destino)`
- L929 `void QST_msjAlEntrar(object pc, object area)`
consts: QST_MSJ_PLAZO, QST_MSJ_PLAZO_EXTRA, QST_MSJ_DIST, QST_MSJ_DIST_MAX, QST_MSJ_XP_MIN, QST_MSJ_XP_MAX, QST_MSJ_XP_EXTRA, QST_MSJ_PROB_IMPOSTOR, QST_MSJ_AVISTAR, QST_MSJ_PROB_EMBOSCADA, QST_MSJ_ESPERA, QST_MSJ_DEMORA, QST_MSJ_ITEM, QST_MSJ_RESREF, QST_MSJ_PLACA, QST_MSJ_FRASES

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

## qst_salida.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

