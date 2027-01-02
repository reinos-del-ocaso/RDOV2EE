# Indice de `qst` (generado de 195e5dca; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_amb_inc.nss (454 lineas)
incluye: location_tools
- L27 `int AMB_esRuta(object area)`
- L36 `void AMB_log(object area, string sMsg)`
- L47 `void AMB_sinIA(object o, string sConv)`
- L65 `int AMB_atacado(object o)`
- L75 `void AMB_irse(object npc, int bTraicion)`
- L154 `void AMB_pulso(string sId)`
- L186 `void AMB_hablar(object pc, object npc)`
- L203 `string AMB_resrefMercenario(int nCr)`
- L215 `int AMB_crearMercenarios(object area, string sId, location lPc, int nCr, int bJunto = FALSE)`
- L258 `location AMB_enSuelo(location lPc, float fAdel, float fLado, float fGiro)`
- L267 `int AMB_lugarBueno(location lPc, float fAdel, float fLado)`
- L289 `int AMB_crear(object area, object pc)`
- L392 `int CAR_nivelParty(object pc, object area)`
- L406 `int AMB_onEnter(object area, object pc)`
consts: CAR_UNO_DE, CAR_NIVEL_MAX, AMB_PROB, AMB_DESNIVEL, AMB_MERCADER, AMB_CARRETA, AMB_CABALLO, AMB_TIENDA_BASE, AMB_MERCENARIOS, AMB_PULSO, AMB_VIDA

## qst_ase_band.nss (74 lineas)
incluye: rs_sgetools, rs_ade
- L7 `void main()`

## qst_ase_inc.nss (1199 lineas)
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
- L448 `void ASE_mostrar(object pc, object npc, string sTexto, json jBotones)`
- L467 `void ASE_abrirAlto(object pc, object lider)`
- L495 `void ASE_abrirPedido(object pc, object h)`
- L508 `void ASE_negociar(object pc, object lider, int nSkill)`
- L552 `int ASE_esMiembro(object h, object m)`
- L557 `void ASE_avisarMiembros(object h, string sChat, string sFlot)`
- L568 `void ASE_terminarViaje(object h, int bDestruir)`
- L588 `void ASE_llegar(object h)`
- L613 `object ASE_heredero(object h)`
- L630 `void ASE_viajePulso(string sId)`
- L686 `void ASE_aceptar(object pc, object h)`
- L719 `void ASE_rechazar(object h)`
- L733 `void ASE_onMuerte(object h)`
- L744 `int ASE_alEntrar(object area, object pc)`
- L795 `void ASE_onNui(object pc, object npc, string sElem)`
- L823 `void ASE_hablar(object pc, object npc)`
- L852 `int ASE_agredidos(object area)`
- L870 `void ASE_anotarVida(object area)`
- L881 `int ASE_bandidosVivos(object area)`
- L887 `object ASE_testigo(object area, object h)`
- L901 `void ASE_pulso(string sId)`
- L1032 `object ASE_crearMercenario(location l, int nCr)`
- L1043 `void ASE_matarCompanero(object c)`
- L1049 `int ASE_crear(object area, object pc)`
- L1158 `void ASE_onEnter(object area, object pc)`
consts: ASE_PROB, ASE_ENFRIA, ASE_CR_MIN, ASE_SEG_MATAN, ASE_SEG_PAUSA, ASE_DIST_ALTO, ASE_ORO_MAX, ASE_XP_MAPA, ASE_VACIO, ASE_PULSO_VIAJE, ASE_PROB_EMBOSCADA, ASE_FASE_ESPERA, ASE_FASE_CHARLA, ASE_FASE_PELEA, ASE_FASE_SALVADO, ASE_FASE_FIN, ASE_CIUDADES

## qst_ase_muerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_car_bloq.nss (25 lineas)
- L3 `void main()`

## qst_car_inc.nss (1778 lineas)
- L46 `string CAR_k(int k)`
- L49 `void CAR_cosaAlSuelo(object area, int k, location l)`
- L79 `void CAR_quitar(object o)`
- L87 `void CAR_quitarItem(object pc)`
- L99 `void CAR_darItem(object pc, int k)`
- L115 `void CAR_frenado(object o, int bPoner, int nPorciento)`
- L131 `void CAR_levantar(object area, object o, int k)`
- L146 `void CAR_soltar(object area, int k)`
- L159 `void CAR_cargar(object area, int k)`
- L170 `int CAR_cuantas(object area, int nEstado)`
- L181 `void CAR_aviso(object area, string sMsg)`
- L194 `string CAR_una(string a, string b, string c)`
- L201 `string CAR_perseguidores(object area)`
- L207 `void CAR_dice(object o, string s)`
- L214 `void CAR_diceGuardia(object area, string s)`
- L227 `object CAR_trabajador(object area, int i)`
- L236 `object CAR_enemigo(object area, object o, int bLadron)`
- L255 `object CAR_pjCercano(object area, object o)`
- L270 `void CAR_atacar(object o, object oBlanco)`
- L282 `void CAR_ir(object o, location l, int bCorre)`
- L318 `object CAR_crearEnemigo(object area, int nCr, int nMin, int nMax, int bCaster)`
- L338 `string CAR_nombreJefe(object j)`
- L352 `void CAR_oleada(object area, int nOleada)`
- L396 `void CAR_ladron(object area, object e)`
- L447 `void CAR_atacante(object area, object e)`
- L469 `object CAR_ladronDe(object area, object w)`
- L490 `int CAR_defensor(object area, object w, int i, int bArreglada)`
- L586 `void CAR_trabar(object area, int bTrabar)`
- L600 `void CAR_sinComportamiento(object area)`
- L624 `void CAR_aplicarDominio(object w)`
- L629 `void CAR_liberar(object w)`
- L641 `void CAR_dominar(object area)`
- L667 `void CAR_limpiar(object area, int bExito)`
- L714 `void CAR_penalizar(object area, string sMsg)`
- L726 `void CAR_fallar(object area, string sMsg)`
- L737 `string CAR_nombreCiudad(int n)`
- L753 `int CAR_ciudadCercana(object area)`
- L787 `void CAR_tabla()`
- L795 `void CAR_tablaSalvado()`
- L800 `void CAR_recordar(object pc, object npc, string sId, int nCr)`
- L814 `object CAR_salvado(object pc, location l)`
- L824 `void CAR_exito(object area)`
- L866 `int CAR_pendiente(object pc)`
- L880 `void CAR_pagadorPulso(object npc, int n)`
- L917 `void CAR_pulsoPj(object pc)`
- L942 `int CAR_cdRegateo(object pc)`
- L950 `void CAR_cobroHablar(object pc, object npc)`
- L971 `void CAR_cobrar(object pc, int nOpcion)`
- L997 `void CAR_apagar(object o)`
- L1008 `void CAR_soltarPJ(object area)`
- L1017 `int CAR_hayPJ(object area)`
- L1029 `void CAR_cerrarEscena(object area, int nDura)`
- L1058 `string CAR_frasePanico(int n)`
- L1075 `void CAR_huir(object area)`
- L1103 `void CAR_matanza(object area)`
- L1136 `void CAR_ofrecer(object pc, object npc)`
- L1173 `void CAR_onNui()`
- L1212 `void CAR_sinLider(object area)`
- L1241 `void CAR_pulso(string sId)`
- L1459 `void CAR_usarItem(object pc)`
- L1473 `void CAR_usar(object o, object pc)`
- L1509 `object CAR_transicion(object area, location l)`
- L1532 `location CAR_sitioCosa(location lCarreta, int k)`
- L1539 `int CAR_parejo(location lCarreta)`
- L1558 `void CAR_anotarTransiciones(object area)`
- L1572 `int CAR_camino(object area, vector a, vector b)`
- L1587 `int CAR_buscarSitio(object area, object pc, int nPasada)`
- L1629 `int CAR_crear(object area, object pc, int bForzado = FALSE)`
- L1749 `int CAR_onEnter(object area, object pc)`
consts: CAR_DIST_SALIDA, CAR_RADIO_COSAS, CAR_DIST_PJ, CAR_DESNIVEL, CAR_DIST_EMPIEZA, CAR_COSAS, CAR_OLEADAS_MIN, CAR_OLEADAS_MAX, CAR_PRIMERA, CAR_PLAZO, CAR_RESPIRO, CAR_RAPIDO, CAR_PREMIO, CAR_ARREGLO, CAR_AYUDA, CAR_ACELERA, CAR_LIMITE, CAR_LEJOS, CAR_AMENAZA, CAR_VE_LADRON, CAR_EN_LA_CARA, CAR_ITEM, CAR_XP_BASE, CAR_XP_COSA, CAR_SUELO, CAR_LLEVADA, CAR_CARGADA, CAR_PERDIDA

## qst_car_item.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_car_obj.nss (9 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_car_pago.nss (7 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_car_spawn.nss (81 lineas)
incluye: rs_sgetools, rs_ade
- L6 `string CAR_tablaTipo(int nTipo, int bCaster)`
- L16 `string CAR_elegir(string sTabla, int nMin, int nMax)`
- L39 `void main()`

## qst_cul_abrir.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_cul_amu.nss (5 lineas)
- L2 `int StartingConditional()`

## qst_cul_demonio.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_cul_ev.nss (12 lineas)
- L2 `void main()`

## qst_cul_exam.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_cul_inc.nss (960 lineas)
incluye: rdo_lugar_inc
- L33 `object CUL_infierno()`
- L37 `int CUL_ocupado()`
- L42 `void CUL_marcar(object pc, string sVar)`
- L47 `void CUL_marcarCercanos(object area, location l)`
- L56 `int CUL_nivel(object pc)`
- L61 `object CUL_crear(object area, int nTipo, int nCr, int nMin, int nMax, location l)`
- L90 `location CUL_punto(location lCentro, float fDist, float fAng)`
- L97 `void CUL_vfx(int nVfx, location l)`
- L101 `void CUL_amuleto(location l, int nNivel)`
- L111 `object CUL_sectario(object area, int i)`
- L115 `void CUL_limpiar(object area)`
- L131 `void CUL_liberarZona(object area, string sId)`
- L136 `void CUL_explotar(object area)`
- L157 `void CUL_fallar(object area, object culpable)`
- L187 `void CUL_portalFuera(object area, location c, int nNivel, object oSolo, object oLector = OBJECT_INVALID)`
- L196 `void CUL_completar(object area)`
- L224 `void CUL_demonio(object area)`
- L240 `void CUL_rayo(object area, int nPaso)`
- L249 `void CUL_haz(object area, int nPaso)`
- L255 `void CUL_pulso(string sId)`
- L347 `float CUL_giro(location c)`
- L360 `void CUL_montar(object pc, int nSub)`
- L430 `int CUL_areaSirve(object area)`
- L438 `void CUL_onEnter(object area, object pc)`
- L449 `location CUL_medio(object h)`
- L471 `location CUL_alrededorInf(location c, float fMin, float fMax)`
- L481 `void CUL_aviso(object h, string s)`
- L492 `void CUL_volver(object pc)`
- L502 `void CUL_cofreCaducar(object c)`
- L514 `void CUL_liberarBotin(object c)`
- L523 `void CUL_cofre(object saco, location l)`
- L543 `void CUL_infFin(object h, int bEstallido)`
- L586 `location CUL_punta(location c)`
- L612 `object CUL_presa(object h)`
- L624 `void CUL_llegar(object d)`
- L637 `void CUL_correr(object h, object d)`
- L664 `void CUL_infDemonio(object h, int nCr, int nMin, int nMax, int bJefe)`
- L693 `void CUL_oleada(object h)`
- L719 `void CUL_alimentar(object h, location l)`
- L728 `void CUL_infExpulsar(object h)`
- L739 `void CUL_infPulso(string sId)`
- L801 `void CUL_entrar(object pc, location c)`
- L811 `void CUL_arrastrar(object area, location lPortal, int nNivel, object oSolo, object oLector = OBJECT_INVALID)`
- L866 `int CUL_entiende(object amu, object pc)`
- L871 `void CUL_examinar(object pc, object amu)`
- L890 `void CUL_leer(object pc, object amu)`
- L917 `void CUL_clerigo(object pc, object clerigo)`
- L932 `void CUL_latido(object pc)`
consts: CUL_PROB, CUL_ENFRIA, CUL_FALLA, CUL_RADIO, CUL_VER, CUL_ESPERA, CUL_PLAZO_RITUAL, CUL_RAPIDA, CUL_SIGUE, CUL_PLAZO, CUL_DB, CUL_AREA, CUL_DESNIVEL, CUL_LIMITE

## qst_cul_leer.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_cul_ocup.nss (6 lineas)
- L2 `int StartingConditional()`

## qst_cul_portal.nss (8 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_cul_spawn.nss (61 lineas)
incluye: rs_sgetools, rs_ade
- L7 `string CUL_elegir(string sTabla, int nMin, int nMax)`
- L30 `void main()`

## qst_ddc_inc.nss (350 lineas)
- L17 `int DDC_libre(object pc)`
- L25 `void DDC_desaparecer(object npc)`
- L33 `void DDC_irse(object npc, int bCorre, float fPlazo)`
- L43 `void DDC_pulso()`
- L68 `int DDC_ofrecer(object pc, int bForzado)`
- L95 `int DDC_nivelMago(object pc)`
- L108 `string DDC_elegirConjuros(object pc, int nNivel, int nCuantos)`
- L143 `void DDC_hablar(object pc, object npc)`
- L202 `void DDC_onNui(object pc, object npc, string sElem)`
- L228 `void DDC_texto(object pc, string s)`
- L236 `void DDC_pocion(object pc, int nConjuro, string sNombre, int nCant)`
- L253 `void DDC_varios(object pc, string sResref, int nCant)`
- L261 `void DDC_contenido(object pc, string sPerg)`
- L300 `void DDC_terminar(object pc, object oPaq)`
- L334 `void DDC_usar(object pc, object oPaq)`
consts: DDC_PROB, DDC_ENFRIA, DDC_PRECIO, DDC_ESPERA

## qst_ddc_usar.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_emb_inc.nss (249 lineas)
- L15 `void EMB_cerrarVentana(object pc)`
- L22 `object EMB_bandido(object area, int i)`
- L28 `void EMB_cerrar(object area)`
- L39 `void EMB_atacar(object area, string sGrito)`
- L63 `void EMB_irse(object area)`
- L81 `void EMB_abrir(object area, object pc, object jefe)`
- L107 `void EMB_pulso(string sId)`
- L150 `int EMB_onEnter(object area, object pc)`
- L228 `void EMB_onNui(object pc, object jefe, string sElem)`
consts: EMB_PROB, EMB_ENFRIA, EMB_NIVEL_MIN, EMB_PLAZO

## qst_enc_abrir.nss (11 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_enc_inc.nss (857 lineas)
incluye: qst_enc_lista
- L33 `string ENC_ciudad(int i)`
- L44 `string ENC_origen(int i)`
- L57 `string ENC_destino(int i)`
- L72 `string ENC_item(int i)`
- L82 `int ENC_pago(int i)`
- L87 `string ENC_titulo(int i)`
- L106 `string ENC_donde(string sPunto)`
- L127 `int ENC_cantidad(int i)`
- L140 `void ENC_tablas()`
- L150 `int ENC_campo(int i, string sCol)`
- L157 `void ENC_poner(int i, string sCol, int nVal)`
- L165 `int ENC_activado()`
- L172 `int ENC_ve(object pc)`
- L177 `int ENC_abierto(int i)`
- L182 `string ENC_clave(object pc)`
- L187 `int ENC_acepto(object pc, int i)`
- L195 `void ENC_aceptar(object pc, int i, int bAceptar)`
- L214 `int ENC_disponibles(int i)`
- L225 `string ENC_pedidas(int i)`
- L232 `int ENC_vencido(int i)`
- L240 `string ENC_limpio(string s)`
- L251 `void ENC_sortearBichos(int i)`
- L275 `void ENC_abrir(int i)`
- L284 `void ENC_cerrar(int i)`
- L293 `string ENC_detalle(int i)`
- L318 `string ENC_puntoArea(object area)`
- L341 `string ENC_ancla(object area)`
- L363 `string ENC_nombreNpc(object area)`
- L380 `location ENC_apoyado(location l)`
- L391 `void ENC_crearPunto(object area)`
- L430 `int ENC_retiraAqui(object pc, string sPunto)`
- L440 `void ENC_onEnter(object area, object pc)`
- L453 `void ENC_restaurarAreas()`
- L473 `void ENC_reloj()`
- L505 `int ENC_interruptor()`
- L523 `void ENC_marcarHierbas(object area, int nResta)`
- L541 `void ENC_cargar()`
- L562 `void ENC_brotar(object area)`
- L594 `int ENC_dar(object pc, int i)`
- L616 `int ENC_bultoVale(object it)`
- L627 `int ENC_esCarga(object it)`
- L633 `int ENC_crDe(object cri)`
- L640 `string ENC_nombrePieza(object cri, int bPiel)`
- L657 `void ENC_soltarParte(object pc, object cri)`
- L693 `int ENC_entregar(object pc, object npc, string sPunto)`
- L732 `void ENC_usar(object pc, object o)`
- L765 `void ENC_pulsoPj(object pc)`
- L814 `int ENC_sobrecargado(object pc)`
- L829 `void ENC_abrirDetalle(object pc, int i)`
- L846 `void ENC_onNui()`
consts: ENC_TOTAL, ENC_PARTES, ENC_UNIDADES, ENC_UNIDADES_MAGO, ENC_PAGO_MAGO, ENC_CRIATURAS, ENC_FAMA_PARTE, ENC_DURA_PARTES, ENC_TAGP, ENC_HIERBAS, ENC_BULTOS, ENC_PLANTAS, ENC_PAGO, ENC_FAMA_BULTO, ENC_FAMA_PLANTA, ENC_FAMA_TOPE, ENC_VENCE, ENC_ENFRIA, ENC_FUERZA, ENC_PROB, ENC_TAG, ENC_SW

## qst_enc_lista.nss (57 lineas)
- L4 `string ENC_bichos(int i)`

## qst_enc_muerte.nss (21 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_enc_npc.nss (7 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_enc_switch.nss (8 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_enc_tp.nss (9 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3930 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: rdo_traba_inc, rdo_ruta_inc, xpw_inc, rs_inc, area_generic, nw_inc_nui, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, rdo_habla_inc, spc_poderrel_inc, cib_registro, qst_msj_inc, qst_nino_inc, qst_amb_inc, qst_car_inc, qst_mer_inc, qst_ase_inc, qst_vie_inc, qst_emb_inc, rdo_perg_inc, qst_ddc_inc, qst_enc_inc, qst_per_inc, qst_tes_inc, qst_cul_inc
- L119 `int QST_esDebug(object pc)`
- L132 `void QST_dbg(object pc, string sMsg)`
- L141 `void QST_dbgLeer(object pc)`
- L162 `int QST_permitida(object pc, int nDesde, int nHasta)`
- L172 `int QST_ahora()`
- L179 `string QST_clave(object pc)`
- L184 `int QST_nivelPj(object pc)`
- L235 `int QST_huirDeHostiles(object o)`
- L256 `void QST_restaurarEnter(object area)`
- L262 `int QST_plazoJefe(int nDist)`
- L268 `int QST_oroDeXp(int nXp)`
- L273 `int QST_premio(object pc)`
- L279 `void QST_diario(object pc, int nEstado)`
- L295 `void QST_diarioSlot(object pc, int nFase)`
- L308 `void QST_guardarGrupoOferta(object npc, object pc)`
- L326 `int QST_estaEnGrupoOferta(object npc, object m)`
- L337 `int QST_slotLibre()`
- L360 `void QST_cargarPj(object pc)`
- L399 `void QST_guardarPj(object pc)`
- L412 `int QST_getFama(object pc)`
- L419 `int QST_nivelFama(int nFama)`
- L427 `void QST_sumarFama(object pc, int nDelta)`
- L451 `int QST_getReloj(object pc)`
- L457 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L470 `int QST_crEfectivo(object a)`
- L484 `int QST_ordinal(string x, string sQue)`
- L495 `int QST_piso(object area)`
- L516 `string QST_rumbo(object a, object o, object b)`
- L546 `string QST_rumboDe(string sDe, string sA)`
- L554 `string QST_paso(string sRumbo, string sAnterior, string sNombre)`
- L564 `void QST_grafoArea(object a)`
- L612 `void QST_grafoLote(int nDesde)`
- L629 `void QST_grafoConstruir()`
- L651 `int QST_areaLibre(object a, int bVacia = FALSE)`
- L661 `object QST_buscarZona(object origen, int nNivel)`
- L697 `object QST_elegirFuente(object zona)`
- L716 `int QST_camino(object origen, object destino, int nMax = 0)`
- L748 `string QST_rutaDiario(object npc)`
- L760 `int QST_esCaster(object c)`
- L771 `int QST_esLiderNatural(object c)`
- L779 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L806 `object QST_sondaAzar(object area)`
- L828 `void QST_limpiarAlVaciar(object area)`
- L839 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L847 `void QST_deshacerZona(object area, int bDestruir)`
- L908 `void QST_gruposExtra(object area, string sSge, location lJefe)`
- L1023 `int QST_jefeEsBestia(object area, int nCapt)`
- L1046 `void QST_limpiarSpawnPrevio(object area)`
- L1058 `object QST_prepararZona(object area, string sId, string sSge)`
- L1215 `string QST_tratamiento(object pc, int nForma)`
- L1237 `string QST_fraseLlamado(object pc, int nForma)`
- L1256 `int QST_reconoce(object pc, object npc)`
- L1272 `void QST_famaEntrega(object pc, object npc, int nDelta)`
- L1284 `int QST_formaDeLlamar(object pc, object npc)`
- L1318 `void QST_correrHacia(object oNpc, object oDest, float fDist = 2.0)`
- L1327 `void QST_guardarCasa(object npc)`
- L1338 `void QST_volverACasa(int nGen, int nIntento = 0)`
- L1365 `void QST_programarVuelta(object npc, float fEspera)`
- L1375 `int QST_puedeCaminar(object o)`
- L1383 `int QST_esNpcDador(object o, object pc)`
- L1403 `int QST_esNpcCandidato(object o, object pc)`
- L1409 `int QST_oculto(object pc)`
- L1422 `object QST_buscarNpc(object pc)`
- L1439 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1457 `void QST_cazaRestaurarReintento(object a)`
- L1465 `void QST_cazaRestaurarArea(object a)`
- L1492 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1510 `void QST_slotBorrarRegistro(int nSlot)`
- L1525 `string QST_cazaSgeVecino(int nAreas)`
- L1555 `void QST_liberarNpc(object npc)`
- L1620 `void QST_cerrarVentanas(object pc)`
- L1631 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1648 `void QST_cicloLlamado(string sId)`
- L1687 `void QST_ofrecer(object pc, object npc, object area)`
- L1746 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1792 `int QST_muestraEncuentro(object area)`
- L1828 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1923 `void QST_vigilarSlots()`
- L1963 `string QST_claveMiembro(object pc)`
- L1969 `object QST_buscarHeredero(object npc, object viejo)`
- L1989 `void QST_ponerDueno(object npc, object nuevo, object viejo)`
- L2001 `void QST_heredarDueno(object npc, object viejo)`
- L2012 `void QST_reincorporar(object pc)`
- L2048 `void QST_vigilarPJ(object pc)`
- L2077 `void QST_refrescarDiario(object pc)`
- L2102 `void QST_ocultarJefe(object area, object oJefe)`
- L2123 `void QST_revelarJefe(object pc)`
- L2154 `void QST_heartbeatPJ(object pc)`
- L2319 `json QST_retrato(object npc)`
- L2329 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L2336 `json QST_boton(string sId, string sTexto, float fAncho)`
- L2344 `int QST_plazoEscolta(object npc)`
- L2350 `string QST_minutos(int nSegundos)`
- L2355 `void QST_abrirOferta(object pc, object npc)`
- L2420 `string QST_alAzar(string sLista)`
- L2433 `void QST_abrirEntrega(object pc, object npc)`
- L2475 `void QST_cicloReclamo(string sId)`
- L2516 `void QST_tokenTiempo(object npc)`
- L2527 `void QST_aceptar(object pc, object npc)`
- L2591 `void QST_salirMiembro(object m, int bFallo)`
- L2613 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2621 `void QST_fallarMision(object npc, string sMotivo)`
- L2638 `void QST_cicloMision(string sId)`
- L2654 `void QST_onMuertePJ(object pc)`
- L2675 `void QST_onSalirPJ(object pc)`
- L2690 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2783 `void QST_avisoFlotante(object pc, string sTexto)`
- L2787 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2795 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2840 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2866 `void QST_escVidaVerificar(object o, int nHp)`
- L2883 `void QST_plebeyosModelo()`
- L2909 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2985 `void QST_escDespedir(object o)`
- L3014 `void QST_escApagarSpawn(object area)`
- L3023 `void QST_escRestaurarSpawn(object area)`
- L3033 `void QST_escRestaurarCiclo(object area, int nFin)`
- L3045 `void QST_escLimpiar(object npc)`
- L3091 `void QST_escJuntoA(object o, object pc)`
- L3101 `int QST_escOro(object pc, int nXp)`
- L3108 `object QST_escBuscarDestino(object origen, int nNivel)`
- L3132 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L3189 `void QST_escMuerte(object o)`
- L3200 `void QST_escBloqueado(object o)`
- L3212 `void QST_escCompletar(object npc)`
- L3228 `void QST_escPagarDirecto(object npc)`
- L3254 `int QST_escBandidosMuertos(object area)`
- L3267 `void QST_escHostiles(object npc, int bContraNpc)`
- L3290 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L3311 `void QST_escTraicion(object npc, object lider)`
- L3353 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L3405 `void QST_abrirRescate(object pc, object lider)`
- L3440 `void QST_escHablarBandido(object pc, object bandido)`
- L3453 `object QST_escEmboscada(object npc, object area, int nVar)`
- L3502 `void QST_escLlegada(object npc, object pc)`
- L3560 `void QST_escPulsoA(object npc, object pc, object otro)`
- L3591 `void QST_escPulso(string sId)`
- L3662 `void QST_escIniciar(object npc, object pc)`
- L3673 `void QST_onConversacion()`
- L3779 `void QST_onNui()`
- L3851 `void QST_onModuleLoad()`
- L3862 `json QST_botonesRegateo(json col, string sPref, int nCd)`
- L3885 `int QST_regatear(object pc, int nOpcion, int nCd, int nPremio)`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_JEFE_DIST_MIN, QST_JEFE_PLAZO_EXTRA, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PROB_MSJ, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS ...

## qst_jefe_enter.nss (12 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_mer_inc.nss (321 lineas)
incluye: rdo_junto_inc, rdo_ciudad_inc
- L22 `int MER_enemigosCerca(object lider)`
- L31 `object MER_buscarEnemigo(object lider)`
- L48 `object MER_salida(object area, int bVuelve)`
- L68 `void MER_saludar(object lider)`
- L86 `void MER_pulso()`
- L163 `string MER_relato(int bVuelve)`
- L183 `void MER_hablar(object pc, object npc)`
- L226 `void MER_crear(object pc, int nNivel)`
- L298 `void MER_onEnter(object area, object pc)`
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

## qst_msj_hab.nss (7 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_msj_inc.nss (1142 lineas)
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
- L345 `int QST_msjEsGuardia(object o)`
- L353 `object QST_msjGuardiaModelo(object area)`
- L374 `object QST_msjCrearGuardia(object area, location lUbic, string sTag)`
- L388 `object QST_msjCrearDestinatario(object holder, object pc, int bImpostor, float fDist)`
- L402 `void QST_msjAcercar(object npc, object pc)`
- L437 `void QST_msjRetirar(object o)`
- L447 `string QST_msjRuego()`
- L461 `void QST_msjArrestar(object real, object impostor)`
- L482 `void QST_msjProvocar(object area, object pc)`
- L512 `void QST_msjPulso(string sId)`
- L565 `void QST_msjConversar(object pc, object npc)`
- L572 `void QST_msjLimpiar(object holder)`
- L587 `void QST_msjSqlTabla()`
- L595 `void QST_msjDiarioEspera(object pc)`
- L599 `void QST_msjEntregar(object pc, object npc)`
- L631 `void QST_msjVentana(object pc, object npc, string sTexto)`
- L643 `int QST_msjCd(object pc)`
- L650 `void QST_msjBorrarResultado(object pc)`
- L659 `int QST_msjResultadoDar(object pc, object npc)`
- L696 `void QST_msjCobrar(object pc, int nOpcion)`
- L726 `void QST_msjResultadoIrse(object npc, int nIntento = 0)`
- L738 `void QST_msjResultadoEsperar(object npc, object pc, int nPulso)`
- L751 `void QST_msjResultadoHablar(object pc, object npc)`
- L769 `void QST_msjResultadoPulso(object npc, object pc, int nPulso)`
- L793 `void QST_msjResultado(object pc)`
- L825 `void QST_msjPulsoPj(object pc)`
- L874 `void QST_msjRetirarArqueros(object holder)`
- L882 `location QST_msjPuestoTiro(object npc, int nAngBase)`
- L897 `object QST_msjCrearArquero(object npc, int nAngBase)`
- L920 `void QST_msjImpacto(object npc, string sId)`
- L939 `void QST_msjTiroteo(object npc, string sId, int nVida, int nSeg)`
- L960 `void QST_msjDisparar(object npc, string sId)`
- L984 `void QST_msjEsperar(object npc)`
- L996 `void QST_msjRestaurar(object area, string sId)`
- L1012 `void QST_msjAvanzarEmboscada(object area, object pc)`
- L1027 `void QST_msjCruzarEmboscada(object area, object pc)`
- L1058 `void QST_msjMarcarSalida(object pc, object area, object destino)`
- L1093 `void QST_msjAlEntrar(object pc, object area)`
consts: QST_MSJ_PLAZO, QST_MSJ_PLAZO_EXTRA, QST_MSJ_DIST, QST_MSJ_DIST_MAX, QST_MSJ_XP_MIN, QST_MSJ_XP_MAX, QST_MSJ_XP_EXTRA, QST_MSJ_PROB_IMPOSTOR, QST_MSJ_AVISTAR, QST_MSJ_PROB_EMBOSCADA, QST_MSJ_ESPERA, QST_MSJ_DEMORA, QST_MSJ_ITEM, QST_MSJ_RESREF, QST_MSJ_PLACA, QST_MSJ_FRASES

## qst_msj_sc.nss (11 lineas)
- L2 `int StartingConditional()`

## qst_muerte.nss (9 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nino_enter.nss (27 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nino_inc.nss (921 lineas)
incluye: rdo_arma_nom_inc, rdo_vision_inc
- L36 `int NIN_nivelGrupo(object pc)`
- L48 `void NIN_tabla()`
- L54 `int NIN_enfriado(object pc)`
- L69 `void NIN_enfriar(object m)`
- L79 `void NIN_onDescanso(object pc)`
- L98 `int NIN_esSegura(object a)`
- L104 `object NIN_ciudadCercana(object origen)`
- L127 `int NIN_esMiembro(object nino, object m)`
- L132 `void NIN_anotar(object nino, object m)`
- L143 `int NIN_tieneEfecto(object m, int nTipo)`
- L154 `int NIN_veVerdad(object m)`
- L160 `int NIN_areaApta(object area, object pc, int bDbg)`
- L181 `void NIN_restaurarArea(object area, int bSpawn)`
- L207 `int NIN_esNina(object nino)`
- L213 `string NIN_ref(object nino, int bMay = FALSE)`
- L222 `string NIN_historia(int n, object nino)`
- L239 `string NIN_llanto()`
- L249 `string NIN_pregunta(int n)`
- L256 `string NIN_negativa(int n, object nino)`
- L266 `int NIN_visto(object nino)`
- L278 `void NIN_avisarArea(object area, string sMsg)`
- L288 `void NIN_avisarMiembros(object nino, string sChat, string sFlot)`
- L301 `void NIN_terminar(object nino, int bDestruir)`
- L325 `void NIN_gritoFinal(object nino)`
- L331 `void NIN_llegar(object nino)`
- L356 `void NIN_limpiarDemonio(object area, string sId)`
- L366 `int NIN_revelar(object nino, string sFrase)`
- L381 `void NIN_aparecerDemonio(object nino)`
- L441 `void NIN_transformar(object nino, string sFrase)`
- L452 `void NIN_onMuerteCriatura(object criatura, object m)`
- L469 `int NIN_onTeleport(object pc)`
- L483 `int NIN_ocupado(object nino, object pc)`
- L490 `void NIN_abrir(object pc, object nino)`
- L531 `void NIN_aceptar(object pc, object nino)`
- L550 `void NIN_rechazar(object pc, object nino)`
- L563 `void NIN_preguntar(object pc, object nino)`
- L580 `void NIN_onNui(object pc, object nino, string sElem)`
- L600 `void NIN_hablar(object pc, object nino)`
- L622 `void NIN_senales(object nino)`
- L661 `object NIN_heredero(object nino)`
- L678 `void NIN_pulso(string sId)`
- L786 `void NIN_onMuerteNino(object nino)`
- L798 `object NIN_crear(object area, object pc, int nDist, int bDbg)`
- L868 `void NIN_onEnter(object area, object pc)`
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

## qst_nui.nss (41 lineas)
incluye: rdo_rehpide_inc, tablon_inc, arn_inc, rdo_nom_ui, ips_examen_inc, guardia_inc, grm_inc, kpb_nui_inc, forja_inc, rdo_nomileg_inc, rdo_dios_inc, rdo_rehacer_inc, sub_inc, rdo_huella_inc
- L16 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_per_huella.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_per_inc.nss (951 lineas)
incluye: rdo_huella_inc
- L27 `string PER_ciudad(int c)`
- L32 `string PER_areaPerro(int c)`
- L37 `object PER_origen(int c)`
- L42 `void PER_sql(string s)`
- L47 `void PER_tablas()`
- L58 `void PER_leer(int c)`
- L73 `int PER_activo(int c)`
- L80 `void PER_guardar(int c, int nSerie, int bActivo, string sRuta, int nHasta)`
- L95 `string PER_adjetivo(int n)`
- L107 `string PER_nombre(int c)`
- L121 `void PER_nombreNuevo(int c)`
- L142 `int PER_busca(object pc, int c)`
- L161 `string PER_elegirRuta(int c)`
- L199 `string PER_paso(int c, int i)`
- L210 `int PER_enRuta(int c, object area)`
- L223 `int PER_mapas(int c)`
- L231 `object PER_destino(int c)`
- L239 `void PER_perroCiudad(int c, int bYa = FALSE)`
- L272 `void PER_apagar(int c)`
- L281 `void PER_encender(object area)`
- L289 `int PER_iniciar(int c)`
- L301 `void PER_terminar(int c)`
- L310 `void PER_muerte(object dog)`
- L328 `object PER_crearPerro(int c, location l)`
- L342 `void PER_libre(object dog)`
- L349 `void PER_ia(object m, int bOn)`
- L365 `void PER_atacan(object area, object dog, object pc)`
- L387 `void PER_contraPerro(object area, object dog)`
- L402 `void PER_pulsoZona(string sId)`
- L428 `object PER_monstruo(object area, location l)`
- L467 `void PER_escena(int c, object area, object pc, int nForzada)`
- L525 `void PER_pulsoEscena(int c, object dog, object pc)`
- L572 `void PER_abrirMonstruo(object pc, object m)`
- L585 `void PER_abrirCartel(object pc, string sCiudad)`
- L598 `void PER_aceptar(object pc, int c)`
- L622 `string PER_direccion(int c)`
- L634 `void PER_comentar(object npc, object pc)`
- L651 `void PER_marcarNpcs(int c)`
- L667 `void PER_hablarPerro(object pc, object dog)`
- L682 `void PER_guia(object guia, object pc, location lFin, vector vUlt, int n)`
- L711 `void PER_huellas(object pc)`
- L775 `void PER_rumores(object pc)`
- L803 `void PER_premio(int c, object dueno)`
- L829 `void PER_seguir(int c, object dog)`
- L855 `void PER_sorteo(object pc)`
- L883 `void PER_latido(object pc)`
- L923 `void PER_onNui(object pc, object m, string sElem)`
consts: PER_CADA, PER_PROB, PER_ENFRIA, PER_CD, PER_CD_RUMOR, PER_ESPERA, PER_DIST_MIN, PER_DIST_MAX, PER_FAMA, PER_ORO_MIN, PER_ORO_MAX, PER_ADJETIVOS

## qst_per_muerte.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_salida.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_tes_abrir.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_tes_buscar.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_tes_cerrar.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_tes_drop.nss (8 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_tes_inc.nss (1038 lineas)
incluye: nwnx_core, nwnx_player, rdo_huella_inc
- L39 `int TES_enEspera(object pc)`
- L44 `void TES_gastar(object pc)`
- L51 `string TES_elegirDestino()`
- L89 `string TES_siguiente(string sDe, string sA)`
- L99 `string TES_rumbo(string r)`
- L112 `void TES_encender(object area)`
- L120 `void TES_caducar(object area, int nHasta)`
- L126 `void TES_fin(object estado)`
- L146 `void TES_apagar(object area)`
- L156 `int TES_tomarZona(object area, int nNivel)`
- L176 `location TES_punto(object item, object area)`
- L183 `int TES_elegirPunto(object item, object pc)`
- L209 `int TES_plan(object item, object pc)`
- L219 `int TES_vivos(object area)`
- L230 `void TES_pelea(object area, object pc)`
- L247 `void TES_bandidos(object area, location l, string sFrase)`
- L270 `void TES_botin(object pc, object oDestino)`
- L293 `object TES_cofre(object area, object pc, vector vPozo)`
- L314 `void TES_pulso(string sId)`
- L365 `int TES_escena(object area, object pc, object item, int bCallado = FALSE)`
- L378 `void TES_fundido(object area, int bNegro)`
- L392 `void TES_cavado(object area, object pc, object item)`
- L405 `void TES_excavar(object pc)`
- L429 `void TES_abrir(object cofre)`
- L442 `void TES_cerrar(object cofre)`
- L456 `void TES_ventanaCavar(object pc)`
- L466 `int TES_llegaronAntes(object pc, object item)`
- L507 `void TES_leer(object pc, object item)`
- L582 `void TES_enArea(object pc, object item)`
- L616 `void TES_usar(object pc)`
- L631 `void TES_diario(object pc)`
- L641 `void TES_averiguar(object pc)`
- L671 `void TES_ventanaRumor(object pc)`
- L681 `void TES_pulsoRumor(object pc, int bForzado)`
- L725 `void TES_hablarBandido(object pc, object b)`
- L772 `void TES_marcharse(object area)`
- L784 `void TES_recoger(object duenio, string sId)`
- L798 `void TES_entregar(object area, object pc)`
- L846 `void TES_onNui(object pc, object npc, string sElem)`
- L894 `string TES_huida(string sDe)`
- L909 `void TES_ventanaHuellas(object pc, string sSig, string sHacia)`
- L922 `void TES_mirar(object pc)`
- L949 `void TES_buscar(object pc)`
- L985 `void TES_caida(object muerto)`
- L1014 `void TES_latido(object pc)`
consts: TES_PROB, TES_DIST_MIN, TES_DIST_MAX, TES_CERCA, TES_PUNTO_MIN, TES_PUNTO_MAX, TES_ENFRIA, TES_GIRO, TES_TOKEN

## qst_tes_usar.nss (7 lineas)
incluye: qst_inc
- L4 `void main()`

## qst_vie_inc.nss (496 lineas)
- L21 `void VIE_tabla()`
- L27 `int VIE_tieneAmigo(object pc)`
- L36 `int VIE_grupoTieneAmigo(object pc)`
- L47 `void VIE_olvidar(object pc)`
- L56 `void VIE_guardar(object pc, object h)`
- L66 `string VIE_salvador(object pc)`
- L72 `string VIE_trato(object pc)`
- L85 `void VIE_despedir(object h)`
- L111 `void VIE_preguntarNombre(object h)`
- L121 `void VIE_abrirNombre(object pc, object h)`
- L139 `object VIE_vecina(object area)`
- L153 `string VIE_hacia(object area, object vecina)`
- L162 `void VIE_enfriar(object area)`
- L176 `void VIE_cerrar(object area)`
- L185 `void VIE_humo(object o)`
- L193 `void VIE_pulsoEscena(string sId)`
- L253 `void VIE_reencuentro(object area, object pc, int bForzado)`
- L317 `object VIE_unirseAlGrupo(object pc, object c)`
- L350 `void VIE_dominar(object h, object pc)`
- L357 `void VIE_pulsoMision(object h, string sId)`
- L392 `void VIE_aceptar(object pc, object h)`
- L438 `void VIE_abrirPedido(object pc, object h)`
- L461 `void VIE_hablar(object pc, object h)`
- L474 `void VIE_onNui(object pc, object h, string sElem, int nTok)`
consts: VIE_PROB_MUERTO, VIE_ENFRIA, VIE_DIST_CIUDAD, VIE_VACIO, VIE_FASE_NOMBRE, VIE_FASE_PEDIDO, VIE_FASE_MISION

