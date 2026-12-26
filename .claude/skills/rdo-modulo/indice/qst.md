# Indice de `qst` (generado de 9f4e4991; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3547 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro, qst_msj_inc
- L115 `int QST_esDebug(object pc)`
- L128 `void QST_dbg(object pc, string sMsg)`
- L137 `void QST_dbgLeer(object pc)`
- L157 `int QST_ahora()`
- L164 `string QST_clave(object pc)`
- L169 `int QST_nivelPj(object pc)`
- L180 `int QST_plazoJefe(int nDist)`
- L186 `int QST_oroDeXp(int nXp)`
- L191 `int QST_premio(object pc)`
- L197 `void QST_diario(object pc, int nEstado)`
- L213 `void QST_diarioSlot(object pc, int nFase)`
- L226 `void QST_guardarGrupoOferta(object npc, object pc)`
- L244 `int QST_estaEnGrupoOferta(object npc, object m)`
- L255 `int QST_slotLibre()`
- L278 `void QST_cargarPj(object pc)`
- L317 `void QST_guardarPj(object pc)`
- L330 `int QST_getFama(object pc)`
- L337 `int QST_nivelFama(int nFama)`
- L345 `void QST_sumarFama(object pc, int nDelta)`
- L369 `int QST_getReloj(object pc)`
- L375 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L388 `int QST_crEfectivo(object a)`
- L402 `int QST_ordinal(string x, string sQue)`
- L413 `int QST_piso(object area)`
- L434 `string QST_rumbo(object a, object o, object b)`
- L464 `string QST_rumboDe(string sDe, string sA)`
- L472 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L482 `void QST_grafoArea(object a)`
- L528 `void QST_grafoLote(int nDesde)`
- L545 `void QST_grafoConstruir()`
- L567 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L577 `object QST_buscarZona(object origen, int nNivel)`
- L613 `object QST_elegirFuente(object zona)`
- L632 `int QST_camino(object origen, object destino, int nMax = 0)`
- L664 `string QST_rutaDiario(object npc)`
- L676 `int QST_esCaster(object c)`
- L687 `int QST_esLiderNatural(object c)`
- L695 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L722 `object QST_sondaAzar(object area)`
- L744 `void QST_limpiarAlVaciar(object area)`
- L755 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L763 `void QST_deshacerZona(object area, int bDestruir)`
- L819 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L934 `int QST_jefeEsBestia(object area, int nCapt)`
- L957 `void QST_limpiarSpawnPrevio(object area)`
- L969 `object QST_prepararZona(object area, string sId, string sSge)`
- L1117 `string QST_tratamiento(object pc, int nForma)`
- L1139 `string QST_fraseLlamado(object pc, int nForma)`
- L1158 `int QST_reconoce(object pc, object npc)`
- L1174 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1186 `int QST_formaDeLlamar(object pc, object npc)`
- L1219 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1228 `void QST_guardarCasa(object npc)`
- L1239 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1266 `void QST_programarVuelta(object npc, float fEspera)`
- L1276 `int QST_puedeCaminar(object o)`
- L1284 `int QST_esNpcDador(object o, object pc)`
- L1304 `int QST_esNpcCandidato(object o, object pc)`
- L1309 `object QST_buscarNpc(object pc)`
- L1326 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1344 `void QST_cazaRestaurarReintento(object a)`
- L1352 `void QST_cazaRestaurarArea(object a)`
- L1379 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1397 `void QST_slotBorrarRegistro(int nSlot)`
- L1412 `string QST_cazaSgeVecino(int nAreas)`
- L1442 `void QST_liberarNpc(object npc)`
- L1505 `void QST_cerrarVentanas(object pc)`
- L1516 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1533 `void QST_cicloLlamado(string sId)`
- L1572 `void QST_ofrecer(object pc, object npc, object area)`
- L1630 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1676 `int QST_muestraEncuentro(object area)`
- L1712 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1807 `void QST_vigilarSlots()`
- L1847 `string QST_claveMiembro(object pc)`
- L1853 `object QST_buscarHeredero(object npc, object viejo)`
- L1873 `void QST_ponerDueno(object npc, object nuevo, object viejo)`
- L1885 `void QST_heredarDueno(object npc, object viejo)`
- L1896 `void QST_reincorporar(object pc)`
- L1931 `void QST_vigilarPJ(object pc)`
- L1960 `void QST_refrescarDiario(object pc)`
- L1984 `void QST_ocultarJefe(object area, object oJefe)`
- L1997 `void QST_revelarJefe(object pc)`
- L2019 `void QST_heartbeatPJ(object pc)`
- L2163 `json QST_retrato(object npc)`
- L2173 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2180 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2188 `int QST_plazoEscolta(object npc)`
- L2194 `string QST_minutos(int nSegundos)`
- L2199 `void QST_abrirOferta(object pc, object npc)`
- L2262 `void QST_abrirEntrega(object pc, object npc)`
- L2291 `void QST_cicloReclamo(string sId)`
- L2332 `void QST_tokenTiempo(object npc)`
- L2343 `void QST_aceptar(object pc, object npc)`
- L2399 `void QST_salirMiembro(object m, int bFallo)`
- L2420 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2428 `void QST_fallarMision(object npc, string sMotivo)`
- L2445 `void QST_cicloMision(string sId)`
- L2461 `void QST_onMuertePJ(object pc)`
- L2482 `void QST_onSalirPJ(object pc)`
- L2497 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2580 `void QST_avisoFlotante(object pc, string sTexto)`
- L2584 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2592 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2637 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2663 `void QST_escVidaVerificar(object o, int nHp)`
- L2680 `void QST_plebeyosModelo()`
- L2706 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2782 `void QST_escDespedir(object o)`
- L2810 `void QST_escApagarSpawn(object area)`
- L2819 `void QST_escRestaurarSpawn(object area)`
- L2829 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2841 `void QST_escLimpiar(object npc)`
- L2887 `void QST_escJuntoA(object o, object pc)`
- L2897 `int QST_escOro(object pc, int nXp)`
- L2904 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2928 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L2985 `void QST_escMuerte(object o)`
- L2996 `void QST_escBloqueado(object o)`
- L3008 `void QST_escCompletar(object npc)`
- L3024 `void QST_escPagarDirecto(object npc)`
- L3050 `int QST_escBandidosMuertos(object area)`
- L3063 `void QST_escHostiles(object npc, int bContraNpc)`
- L3086 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L3107 `void QST_escTraicion(object npc, object lider)`
- L3149 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L3192 `void QST_abrirRescate(object pc, object lider)`
- L3217 `void QST_escHablarBandido(object pc, object bandido)`
- L3230 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3279 `void QST_escLlegada(object npc, object pc)`
- L3337 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3368 `void QST_escPulso(string sId)`
- L3435 `void QST_escIniciar(object npc, object pc)`
- L3446 `void QST_onConversacion()`
- L3496 `void QST_onNui()`
- L3538 `void QST_onModuleLoad()`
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

