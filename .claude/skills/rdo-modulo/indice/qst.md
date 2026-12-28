# Indice de `qst` (generado de 33d4f8b7; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_amb_inc.nss (414 lineas)
incluye: location_tools
- L25 `int AMB_esRuta(object area)`
- L34 `void AMB_log(object area, string sMsg)`
- L45 `void AMB_sinIA(object o, string sConv)`
- L63 `int AMB_atacado(object o)`
- L73 `void AMB_irse(object npc, int bTraicion)`
- L151 `void AMB_pulso(string sId)`
- L183 `void AMB_hablar(object pc, object npc)`
- L200 `string AMB_resrefMercenario(int nCr)`
- L210 `int AMB_crearMercenarios(object area, string sId, location lPc, int nCr)`
- L243 `location AMB_enSuelo(location lPc, float fAdel, float fLado, float fGiro)`
- L252 `int AMB_lugarBueno(location lPc, float fAdel, float fLado)`
- L274 `int AMB_crear(object area, object pc)`
- L376 `int AMB_onEnter(object area, object pc)`
consts: AMB_PROB, AMB_DESNIVEL, AMB_MERCADER, AMB_CARRETA, AMB_CABALLO, AMB_TIENDA_BASE, AMB_MERCENARIOS, AMB_PULSO, AMB_VIDA

## qst_ase_band.nss (62 lineas)
incluye: rs_sgetools, rs_ade
- L7 `void main()`

## qst_ase_inc.nss (1166 lineas)
incluye: rdo_hito_inc
- L37 `int ASE_esCiudad(object a)`
- L43 `object ASE_ciudadCercana(object origen)`
- L66 `void ASE_tabla()`
- L72 `int ASE_enfriado(object pc)`
- L87 `void ASE_enfriar(object area)`
- L105 `string ASE_frase(int nVar, int n)`
- L139 `void ASE_sinBotin(object c)`
- L157 `void ASE_borrar(object o)`
- L168 `int ASE_puntoBueno(location l, float fBase, float fDesnivel)`
- L181 `int ASE_buscarLugar(object area, object pc)`
- L222 `location ASE_alrededor(location lCentro, float fDist, float fAng)`
- L231 `void ASE_derribar(object h)`
- L240 `void ASE_posar(object h)`
- L247 `int ASE_derribado(object h)`
- L258 `void ASE_levantar(object h)`
- L272 `void ASE_fijarVida(object h, int nPorciento)`
- L278 `object ASE_lider(object area)`
- L291 `void ASE_limpiarCuerpos(object area, string sId)`
- L310 `void ASE_cerrar(object area, int bBorrarHerido)`
- L324 `void ASE_cerrarVentanas(object area)`
- L337 `void ASE_rematar(object h)`
- L349 `void ASE_golpeFinal(object area)`
- L365 `void ASE_atacar(object area)`
- L390 `void ASE_pelea(object area, int bMatanHerido)`
- L405 `void ASE_seVan(object area)`
- L425 `void ASE_salvado(object area)`
- L450 `void ASE_mostrar(object pc, object npc, string sTexto, json jBotones)`
- L469 `void ASE_abrirAlto(object pc, object lider)`
- L488 `void ASE_abrirPedido(object pc, object h)`
- L501 `void ASE_negociar(object pc, object lider, int nSkill)`
- L538 `int ASE_esMiembro(object h, object m)`
- L543 `void ASE_avisarMiembros(object h, string sChat, string sFlot)`
- L554 `void ASE_terminarViaje(object h, int bDestruir)`
- L574 `void ASE_llegar(object h)`
- L593 `object ASE_heredero(object h)`
- L610 `void ASE_viajePulso(string sId)`
- L666 `void ASE_aceptar(object pc, object h)`
- L698 `void ASE_rechazar(object h)`
- L712 `void ASE_onMuerte(object h)`
- L723 `int ASE_alEntrar(object area, object pc)`
- L774 `void ASE_onNui(object pc, object npc, string sElem)`
- L802 `void ASE_hablar(object pc, object npc)`
- L831 `int ASE_agredidos(object area)`
- L849 `void ASE_anotarVida(object area)`
- L860 `int ASE_bandidosVivos(object area)`
- L866 `object ASE_testigo(object area, object h)`
- L880 `void ASE_pulso(string sId)`
- L1012 `object ASE_crearMercenario(location l, int nCr)`
- L1023 `void ASE_matarCompanero(object c)`
- L1029 `int ASE_crear(object area, object pc)`
- L1138 `void ASE_onEnter(object area, object pc)`
consts: ASE_PROB, ASE_ENFRIA, ASE_CR_MIN, ASE_SEG_MATAN, ASE_SEG_PAUSA, ASE_DIST_ALTO, ASE_ORO_MAX, ASE_XP_MAPA, ASE_VACIO, ASE_PULSO_VIAJE, ASE_PROB_EMBOSCADA, ASE_FASE_ESPERA, ASE_FASE_CHARLA, ASE_FASE_PELEA, ASE_FASE_SALVADO, ASE_FASE_FIN, ASE_CIUDADES

## qst_ase_muerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3687 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: rdo_traba_inc, xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, rdo_habla_inc, cib_registro, qst_msj_inc, qst_nino_inc, qst_amb_inc, qst_mer_inc, qst_ase_inc
- L117 `int QST_esDebug(object pc)`
- L130 `void QST_dbg(object pc, string sMsg)`
- L139 `void QST_dbgLeer(object pc)`
- L159 `int QST_ahora()`
- L166 `string QST_clave(object pc)`
- L171 `int QST_nivelPj(object pc)`
- L191 `int QST_huirDeHostiles(object o)`
- L212 `void QST_restaurarEnter(object area)`
- L218 `int QST_plazoJefe(int nDist)`
- L224 `int QST_oroDeXp(int nXp)`
- L229 `int QST_premio(object pc)`
- L235 `void QST_diario(object pc, int nEstado)`
- L251 `void QST_diarioSlot(object pc, int nFase)`
- L264 `void QST_guardarGrupoOferta(object npc, object pc)`
- L282 `int QST_estaEnGrupoOferta(object npc, object m)`
- L293 `int QST_slotLibre()`
- L316 `void QST_cargarPj(object pc)`
- L355 `void QST_guardarPj(object pc)`
- L368 `int QST_getFama(object pc)`
- L375 `int QST_nivelFama(int nFama)`
- L383 `void QST_sumarFama(object pc, int nDelta)`
- L407 `int QST_getReloj(object pc)`
- L413 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L426 `int QST_crEfectivo(object a)`
- L440 `int QST_ordinal(string x, string sQue)`
- L451 `int QST_piso(object area)`
- L472 `string QST_rumbo(object a, object o, object b)`
- L502 `string QST_rumboDe(string sDe, string sA)`
- L510 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L520 `void QST_grafoArea(object a)`
- L568 `void QST_grafoLote(int nDesde)`
- L585 `void QST_grafoConstruir()`
- L607 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L617 `object QST_buscarZona(object origen, int nNivel)`
- L653 `object QST_elegirFuente(object zona)`
- L672 `int QST_camino(object origen, object destino, int nMax = 0)`
- L704 `string QST_rutaDiario(object npc)`
- L716 `int QST_esCaster(object c)`
- L727 `int QST_esLiderNatural(object c)`
- L735 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L762 `object QST_sondaAzar(object area)`
- L784 `void QST_limpiarAlVaciar(object area)`
- L795 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L803 `void QST_deshacerZona(object area, int bDestruir)`
- L864 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L979 `int QST_jefeEsBestia(object area, int nCapt)`
- L1002 `void QST_limpiarSpawnPrevio(object area)`
- L1014 `object QST_prepararZona(object area, string sId, string sSge)`
- L1171 `string QST_tratamiento(object pc, int nForma)`
- L1193 `string QST_fraseLlamado(object pc, int nForma)`
- L1212 `int QST_reconoce(object pc, object npc)`
- L1228 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1240 `int QST_formaDeLlamar(object pc, object npc)`
- L1274 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1283 `void QST_guardarCasa(object npc)`
- L1294 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1321 `void QST_programarVuelta(object npc, float fEspera)`
- L1331 `int QST_puedeCaminar(object o)`
- L1339 `int QST_esNpcDador(object o, object pc)`
- L1359 `int QST_esNpcCandidato(object o, object pc)`
- L1365 `int QST_oculto(object pc)`
- L1378 `object QST_buscarNpc(object pc)`
- L1395 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1413 `void QST_cazaRestaurarReintento(object a)`
- L1421 `void QST_cazaRestaurarArea(object a)`
- L1448 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1466 `void QST_slotBorrarRegistro(int nSlot)`
- L1481 `string QST_cazaSgeVecino(int nAreas)`
- L1511 `void QST_liberarNpc(object npc)`
- L1574 `void QST_cerrarVentanas(object pc)`
- L1585 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1602 `void QST_cicloLlamado(string sId)`
- L1641 `void QST_ofrecer(object pc, object npc, object area)`
- L1700 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1746 `int QST_muestraEncuentro(object area)`
- L1782 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1877 `void QST_vigilarSlots()`
- L1917 `string QST_claveMiembro(object pc)`
- L1923 `object QST_buscarHeredero(object npc, object viejo)`
- L1943 `void QST_ponerDueno(object npc, object nuevo, object viejo)`
- L1955 `void QST_heredarDueno(object npc, object viejo)`
- L1966 `void QST_reincorporar(object pc)`
- L2002 `void QST_vigilarPJ(object pc)`
- L2031 `void QST_refrescarDiario(object pc)`
- L2056 `void QST_ocultarJefe(object area, object oJefe)`
- L2077 `void QST_revelarJefe(object pc)`
- L2108 `void QST_heartbeatPJ(object pc)`
- L2256 `json QST_retrato(object npc)`
- L2266 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2273 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2281 `int QST_plazoEscolta(object npc)`
- L2287 `string QST_minutos(int nSegundos)`
- L2292 `void QST_abrirOferta(object pc, object npc)`
- L2356 `void QST_abrirEntrega(object pc, object npc)`
- L2386 `void QST_cicloReclamo(string sId)`
- L2427 `void QST_tokenTiempo(object npc)`
- L2438 `void QST_aceptar(object pc, object npc)`
- L2494 `void QST_salirMiembro(object m, int bFallo)`
- L2516 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2524 `void QST_fallarMision(object npc, string sMotivo)`
- L2541 `void QST_cicloMision(string sId)`
- L2557 `void QST_onMuertePJ(object pc)`
- L2578 `void QST_onSalirPJ(object pc)`
- L2593 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2676 `void QST_avisoFlotante(object pc, string sTexto)`
- L2680 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2688 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2733 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2759 `void QST_escVidaVerificar(object o, int nHp)`
- L2776 `void QST_plebeyosModelo()`
- L2802 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2878 `void QST_escDespedir(object o)`
- L2907 `void QST_escApagarSpawn(object area)`
- L2916 `void QST_escRestaurarSpawn(object area)`
- L2926 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2938 `void QST_escLimpiar(object npc)`
- L2984 `void QST_escJuntoA(object o, object pc)`
- L2994 `int QST_escOro(object pc, int nXp)`
- L3001 `object QST_escBuscarDestino(object origen, int nNivel)`
- L3025 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L3082 `void QST_escMuerte(object o)`
- L3093 `void QST_escBloqueado(object o)`
- L3105 `void QST_escCompletar(object npc)`
- L3121 `void QST_escPagarDirecto(object npc)`
- L3147 `int QST_escBandidosMuertos(object area)`
- L3160 `void QST_escHostiles(object npc, int bContraNpc)`
- L3183 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L3204 `void QST_escTraicion(object npc, object lider)`
- L3246 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L3289 `void QST_abrirRescate(object pc, object lider)`
- L3315 `void QST_escHablarBandido(object pc, object bandido)`
- L3328 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3377 `void QST_escLlegada(object npc, object pc)`
- L3435 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3466 `void QST_escPulso(string sId)`
- L3537 `void QST_escIniciar(object npc, object pc)`
- L3548 `void QST_onConversacion()`
- L3624 `void QST_onNui()`
- L3674 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_JEFE_DIST_MIN, QST_JEFE_PLAZO_EXTRA, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PROB_MSJ, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS ...

## qst_jefe_enter.nss (12 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_mer_inc.nss (302 lineas)
incluye: rdo_junto_inc, rdo_ciudad_inc
- L22 `int MER_enemigosCerca(object lider)`
- L31 `object MER_buscarEnemigo(object lider)`
- L48 `object MER_salida(object area, int bVuelve)`
- L68 `void MER_saludar(object lider)`
- L86 `void MER_pulso()`
- L163 `string MER_relato(int bVuelve)`
- L183 `void MER_hablar(object pc, object npc)`
- L220 `void MER_crear(object pc, int nNivel)`
- L286 `void MER_onEnter(object area, object pc)`
consts: MER_PROB, MER_CANT, MER_PULSO, MER_ESPERA, MER_CIUDAD_MAX, MER_CAZA_PULSOS, MER_OBJETIVO_PULSOS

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

## qst_msj_inc.nss (1026 lineas)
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
- L603 `void QST_msjResultadoDar(object pc, object npc)`
- L643 `void QST_msjResultadoIrse(object npc, int nIntento = 0)`
- L655 `void QST_msjResultadoPulso(object npc, object pc, int nPulso)`
- L677 `void QST_msjResultado(object pc)`
- L709 `void QST_msjPulsoPj(object pc)`
- L758 `void QST_msjRetirarArqueros(object holder)`
- L766 `location QST_msjPuestoTiro(object npc, int nAngBase)`
- L781 `object QST_msjCrearArquero(object npc, int nAngBase)`
- L804 `void QST_msjImpacto(object npc, string sId)`
- L823 `void QST_msjTiroteo(object npc, string sId, int nVida, int nSeg)`
- L844 `void QST_msjDisparar(object npc, string sId)`
- L868 `void QST_msjEsperar(object npc)`
- L880 `void QST_msjRestaurar(object area, string sId)`
- L896 `void QST_msjAvanzarEmboscada(object area, object pc)`
- L911 `void QST_msjCruzarEmboscada(object area, object pc)`
- L942 `void QST_msjMarcarSalida(object pc, object area, object destino)`
- L977 `void QST_msjAlEntrar(object pc, object area)`
consts: QST_MSJ_PLAZO, QST_MSJ_PLAZO_EXTRA, QST_MSJ_DIST, QST_MSJ_DIST_MAX, QST_MSJ_XP_MIN, QST_MSJ_XP_MAX, QST_MSJ_XP_EXTRA, QST_MSJ_PROB_IMPOSTOR, QST_MSJ_AVISTAR, QST_MSJ_PROB_EMBOSCADA, QST_MSJ_ESPERA, QST_MSJ_DEMORA, QST_MSJ_ITEM, QST_MSJ_RESREF, QST_MSJ_PLACA, QST_MSJ_FRASES

## qst_msj_sc.nss (11 lineas)
- L2 `int StartingConditional()`

## qst_muerte.nss (9 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nino_enter.nss (22 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nino_inc.nss (921 lineas)
incluye: rdo_vision_inc
- L35 `int NIN_xpPromedio(object pc)`
- L50 `int NIN_nivelGrupo(object pc)`
- L62 `void NIN_tabla()`
- L68 `int NIN_enfriado(object pc)`
- L83 `void NIN_enfriar(object m)`
- L93 `void NIN_onDescanso(object pc)`
- L112 `int NIN_esSegura(object a)`
- L118 `object NIN_ciudadCercana(object origen)`
- L141 `int NIN_esMiembro(object nino, object m)`
- L146 `void NIN_anotar(object nino, object m)`
- L157 `int NIN_tieneEfecto(object m, int nTipo)`
- L168 `int NIN_veVerdad(object m)`
- L174 `int NIN_areaApta(object area, object pc, int bDbg)`
- L195 `void NIN_restaurarArea(object area, int bSpawn)`
- L221 `int NIN_esNina(object nino)`
- L227 `string NIN_ref(object nino, int bMay = FALSE)`
- L236 `string NIN_historia(int n, object nino)`
- L253 `string NIN_llanto()`
- L263 `string NIN_pregunta(int n)`
- L270 `string NIN_negativa(int n, object nino)`
- L280 `int NIN_visto(object nino)`
- L292 `void NIN_avisarArea(object area, string sMsg)`
- L302 `void NIN_avisarMiembros(object nino, string sChat, string sFlot)`
- L315 `void NIN_terminar(object nino, int bDestruir)`
- L339 `void NIN_gritoFinal(object nino)`
- L345 `void NIN_llegar(object nino)`
- L370 `void NIN_limpiarDemonio(object area, string sId)`
- L380 `int NIN_revelar(object nino, string sFrase)`
- L395 `void NIN_aparecerDemonio(object nino)`
- L455 `void NIN_transformar(object nino, string sFrase)`
- L466 `void NIN_onMuerteCriatura(object criatura, object m)`
- L483 `int NIN_onTeleport(object pc)`
- L497 `int NIN_ocupado(object nino, object pc)`
- L504 `void NIN_abrir(object pc, object nino)`
- L545 `void NIN_aceptar(object pc, object nino)`
- L564 `void NIN_rechazar(object pc, object nino)`
- L577 `void NIN_preguntar(object pc, object nino)`
- L594 `void NIN_onNui(object pc, object nino, string sElem)`
- L614 `void NIN_hablar(object pc, object nino)`
- L636 `void NIN_senales(object nino)`
- L665 `object NIN_heredero(object nino)`
- L682 `void NIN_pulso(string sId)`
- L790 `void NIN_onMuerteNino(object nino)`
- L802 `object NIN_crear(object area, object pc, int nDist, int bDbg)`
- L872 `void NIN_onEnter(object area, object pc)`
consts: NIN_XP_MIN_TRANS, NIN_PROB, NIN_PROB_DEMONIO, NIN_XP_POR_MAPA, NIN_DIST_MIN, NIN_DIST_REVELA, NIN_SEG_MAPA, NIN_SEG_TRANSFORMA, NIN_SEG_DEMONIO, NIN_DIST_MAX, NIN_ENFRIA_EXITO, NIN_DIST_HUIDA, NIN_PULSO, NIN_HP_REVELA, NIN_SPELL_DETECTAR_MAL, NIN_FASE_LLAMA, NIN_FASE_LLEVA, NIN_FASE_SOLO, NIN_AREAS_SEGURAS

## qst_nino_muerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nino_rs.nss (6 lineas)
incluye: rs_onenter
- L3 `void main()`

## qst_nino_tp.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nui.nss (34 lineas)
incluye: tablon_inc, arn_inc, rdo_nom_ui, ips_examen_inc, guardia_inc, grm_inc, kpb_nui_inc, forja_inc, rdo_nomileg_inc, rdo_dios_inc, rdo_rehacer_inc, sub_inc, rdo_huella_inc
- L15 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_salida.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

