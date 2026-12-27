# Indice de `qst` (generado de a3874b1e; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_amb_inc.nss (280 lineas)
incluye: location_tools
- L23 `int AMB_esRuta(object area)`
- L29 `void AMB_sinIA(object o, string sConv)`
- L47 `int AMB_atacado(object o)`
- L57 `void AMB_irse(object npc, int bTraicion)`
- L118 `void AMB_pulso(string sId)`
- L148 `void AMB_hablar(object pc, object npc)`
- L163 `int AMB_crear(object area, object pc)`
- L260 `int AMB_onEnter(object area, object pc)`
consts: AMB_PROB, AMB_MERCADER, AMB_CARRETA, AMB_CABALLO, AMB_TIENDA_BASE, AMB_SGE_MERC, AMB_PULSO, AMB_VIDA

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3625 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro, qst_msj_inc, qst_nino_inc, qst_amb_inc
- L115 `int QST_esDebug(object pc)`
- L128 `void QST_dbg(object pc, string sMsg)`
- L137 `void QST_dbgLeer(object pc)`
- L157 `int QST_ahora()`
- L164 `string QST_clave(object pc)`
- L169 `int QST_nivelPj(object pc)`
- L186 `int QST_huirDeHostiles(object o)`
- L197 `void QST_restaurarEnter(object area)`
- L203 `int QST_plazoJefe(int nDist)`
- L209 `int QST_oroDeXp(int nXp)`
- L214 `int QST_premio(object pc)`
- L220 `void QST_diario(object pc, int nEstado)`
- L236 `void QST_diarioSlot(object pc, int nFase)`
- L249 `void QST_guardarGrupoOferta(object npc, object pc)`
- L267 `int QST_estaEnGrupoOferta(object npc, object m)`
- L278 `int QST_slotLibre()`
- L301 `void QST_cargarPj(object pc)`
- L340 `void QST_guardarPj(object pc)`
- L353 `int QST_getFama(object pc)`
- L360 `int QST_nivelFama(int nFama)`
- L368 `void QST_sumarFama(object pc, int nDelta)`
- L392 `int QST_getReloj(object pc)`
- L398 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L411 `int QST_crEfectivo(object a)`
- L425 `int QST_ordinal(string x, string sQue)`
- L436 `int QST_piso(object area)`
- L457 `string QST_rumbo(object a, object o, object b)`
- L487 `string QST_rumboDe(string sDe, string sA)`
- L495 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L505 `void QST_grafoArea(object a)`
- L551 `void QST_grafoLote(int nDesde)`
- L568 `void QST_grafoConstruir()`
- L590 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L600 `object QST_buscarZona(object origen, int nNivel)`
- L636 `object QST_elegirFuente(object zona)`
- L655 `int QST_camino(object origen, object destino, int nMax = 0)`
- L687 `string QST_rutaDiario(object npc)`
- L699 `int QST_esCaster(object c)`
- L710 `int QST_esLiderNatural(object c)`
- L718 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L745 `object QST_sondaAzar(object area)`
- L767 `void QST_limpiarAlVaciar(object area)`
- L778 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L786 `void QST_deshacerZona(object area, int bDestruir)`
- L847 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L962 `int QST_jefeEsBestia(object area, int nCapt)`
- L985 `void QST_limpiarSpawnPrevio(object area)`
- L997 `object QST_prepararZona(object area, string sId, string sSge)`
- L1154 `string QST_tratamiento(object pc, int nForma)`
- L1176 `string QST_fraseLlamado(object pc, int nForma)`
- L1195 `int QST_reconoce(object pc, object npc)`
- L1211 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1223 `int QST_formaDeLlamar(object pc, object npc)`
- L1256 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1265 `void QST_guardarCasa(object npc)`
- L1276 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1303 `void QST_programarVuelta(object npc, float fEspera)`
- L1313 `int QST_puedeCaminar(object o)`
- L1321 `int QST_esNpcDador(object o, object pc)`
- L1341 `int QST_esNpcCandidato(object o, object pc)`
- L1346 `object QST_buscarNpc(object pc)`
- L1363 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1381 `void QST_cazaRestaurarReintento(object a)`
- L1389 `void QST_cazaRestaurarArea(object a)`
- L1416 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1434 `void QST_slotBorrarRegistro(int nSlot)`
- L1449 `string QST_cazaSgeVecino(int nAreas)`
- L1479 `void QST_liberarNpc(object npc)`
- L1542 `void QST_cerrarVentanas(object pc)`
- L1553 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1570 `void QST_cicloLlamado(string sId)`
- L1609 `void QST_ofrecer(object pc, object npc, object area)`
- L1668 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1714 `int QST_muestraEncuentro(object area)`
- L1750 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1845 `void QST_vigilarSlots()`
- L1885 `string QST_claveMiembro(object pc)`
- L1891 `object QST_buscarHeredero(object npc, object viejo)`
- L1911 `void QST_ponerDueno(object npc, object nuevo, object viejo)`
- L1923 `void QST_heredarDueno(object npc, object viejo)`
- L1934 `void QST_reincorporar(object pc)`
- L1970 `void QST_vigilarPJ(object pc)`
- L1999 `void QST_refrescarDiario(object pc)`
- L2024 `void QST_ocultarJefe(object area, object oJefe)`
- L2045 `void QST_revelarJefe(object pc)`
- L2076 `void QST_heartbeatPJ(object pc)`
- L2220 `json QST_retrato(object npc)`
- L2230 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2237 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2245 `int QST_plazoEscolta(object npc)`
- L2251 `string QST_minutos(int nSegundos)`
- L2256 `void QST_abrirOferta(object pc, object npc)`
- L2319 `void QST_abrirEntrega(object pc, object npc)`
- L2348 `void QST_cicloReclamo(string sId)`
- L2389 `void QST_tokenTiempo(object npc)`
- L2400 `void QST_aceptar(object pc, object npc)`
- L2456 `void QST_salirMiembro(object m, int bFallo)`
- L2478 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2486 `void QST_fallarMision(object npc, string sMotivo)`
- L2503 `void QST_cicloMision(string sId)`
- L2519 `void QST_onMuertePJ(object pc)`
- L2540 `void QST_onSalirPJ(object pc)`
- L2555 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2638 `void QST_avisoFlotante(object pc, string sTexto)`
- L2642 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2650 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2695 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2721 `void QST_escVidaVerificar(object o, int nHp)`
- L2738 `void QST_plebeyosModelo()`
- L2764 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2840 `void QST_escDespedir(object o)`
- L2868 `void QST_escApagarSpawn(object area)`
- L2877 `void QST_escRestaurarSpawn(object area)`
- L2887 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2899 `void QST_escLimpiar(object npc)`
- L2945 `void QST_escJuntoA(object o, object pc)`
- L2955 `int QST_escOro(object pc, int nXp)`
- L2962 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2986 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L3043 `void QST_escMuerte(object o)`
- L3054 `void QST_escBloqueado(object o)`
- L3066 `void QST_escCompletar(object npc)`
- L3082 `void QST_escPagarDirecto(object npc)`
- L3108 `int QST_escBandidosMuertos(object area)`
- L3121 `void QST_escHostiles(object npc, int bContraNpc)`
- L3144 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L3165 `void QST_escTraicion(object npc, object lider)`
- L3207 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L3250 `void QST_abrirRescate(object pc, object lider)`
- L3275 `void QST_escHablarBandido(object pc, object bandido)`
- L3288 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3337 `void QST_escLlegada(object npc, object pc)`
- L3395 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3426 `void QST_escPulso(string sId)`
- L3497 `void QST_escIniciar(object npc, object pc)`
- L3508 `void QST_onConversacion()`
- L3568 `void QST_onNui()`
- L3614 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_JEFE_DIST_MIN, QST_JEFE_PLAZO_EXTRA, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PROB_MSJ, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS ...

## qst_jefe_enter.nss (12 lineas)
incluye: qst_inc
- L4 `void main()`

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

## qst_muerte.nss (9 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nino_enter.nss (9 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nino_inc.nss (806 lineas)
- L31 `int NIN_xpPromedio(object pc)`
- L46 `int NIN_nivelGrupo(object pc)`
- L58 `void NIN_tabla()`
- L64 `int NIN_enfriado(object pc)`
- L79 `void NIN_enfriar(object m)`
- L89 `void NIN_onDescanso(object pc)`
- L101 `object NIN_ciudadCercana(object origen)`
- L124 `int NIN_esMiembro(object nino, object m)`
- L129 `void NIN_anotar(object nino, object m)`
- L140 `int NIN_tieneEfecto(object m, int nTipo)`
- L151 `int NIN_veVerdad(object m)`
- L157 `int NIN_areaApta(object area, object pc, int bDbg)`
- L178 `void NIN_restaurarArea(object area, int bSpawn)`
- L202 `string NIN_historia(int n, object nino)`
- L219 `string NIN_llanto()`
- L229 `string NIN_pregunta(int n)`
- L236 `string NIN_negativa(int n)`
- L246 `int NIN_visto(object nino)`
- L258 `void NIN_avisarArea(object area, string sMsg)`
- L268 `void NIN_avisarMiembros(object nino, string sChat, string sFlot)`
- L281 `void NIN_terminar(object nino, int bDestruir)`
- L305 `void NIN_gritoFinal(object nino)`
- L311 `void NIN_llegar(object nino)`
- L336 `void NIN_limpiarDemonio(object area, string sId)`
- L343 `int NIN_revelar(object nino, string sFrase)`
- L392 `void NIN_onMuerteCriatura(object criatura, object m)`
- L409 `int NIN_onTeleport(object pc)`
- L422 `void NIN_abrir(object pc, object nino)`
- L453 `void NIN_aceptar(object pc, object nino)`
- L472 `void NIN_rechazar(object pc, object nino)`
- L485 `void NIN_preguntar(object pc, object nino)`
- L502 `void NIN_onNui(object pc, object nino, string sElem)`
- L512 `void NIN_hablar(object pc, object nino)`
- L534 `void NIN_senales(object nino)`
- L563 `object NIN_heredero(object nino)`
- L580 `void NIN_pulso(string sId)`
- L674 `void NIN_onMuerteNino(object nino)`
- L686 `object NIN_crear(object area, object pc, int nDist, int bDbg)`
- L757 `void NIN_onEnter(object area, object pc)`
consts: NIN_XP_MIN_TRANS, NIN_PROB, NIN_PROB_DEMONIO, NIN_XP_POR_MAPA, NIN_DIST_MIN, NIN_DIST_REVELA, NIN_DIST_MAX, NIN_ENFRIA_EXITO, NIN_DIST_HUIDA, NIN_PULSO, NIN_HP_REVELA, NIN_SPELL_DETECTAR_MAL, NIN_FASE_LLAMA, NIN_FASE_LLEVA, NIN_FASE_SOLO

## qst_nino_muerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nino_rs.nss (6 lineas)
incluye: rs_onenter
- L3 `void main()`

## qst_nino_tp.nss (6 lineas)
incluye: qst_inc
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

