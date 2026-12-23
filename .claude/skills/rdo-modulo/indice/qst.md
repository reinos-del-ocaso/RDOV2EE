# Indice de `qst` (generado de c212387a; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_escblock.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_escmuerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_inc.nss (3143 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, rdo_const_skill, rtg_inc, random_inc, rdo_nwnx_inc, infamia_inc, cib_registro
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
- L1084 `int QST_puedeCaminar(object o)`
- L1092 `int QST_esNpcDador(object o, object pc)`
- L1107 `int QST_esNpcCandidato(object o, object pc)`
- L1112 `object QST_buscarNpc(object pc)`
- L1129 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L1147 `void QST_cazaRestaurarReintento(object a)`
- L1155 `void QST_cazaRestaurarArea(object a)`
- L1182 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L1200 `void QST_slotBorrarRegistro(int nSlot)`
- L1215 `string QST_cazaSgeVecino(int nAreas)`
- L1245 `void QST_liberarNpc(object npc)`
- L1300 `void QST_cerrarVentanas(object pc)`
- L1311 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L1328 `void QST_cicloLlamado(string sId)`
- L1366 `void QST_ofrecer(object pc, object npc, object area)`
- L1419 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1465 `int QST_muestraEncuentro(object area)`
- L1501 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1594 `void QST_vigilarSlots()`
- L1631 `void QST_vigilarPJ(object pc)`
- L1654 `void QST_refrescarDiario(object pc)`
- L1673 `void QST_heartbeatPJ(object pc)`
- L1803 `json QST_retrato(object npc)`
- L1813 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L1820 `json QST_boton(string sId, string sTexto, float fAncho)`
- L1828 `int QST_plazoEscolta(object npc)`
- L1834 `string QST_minutos(int nSegundos)`
- L1839 `void QST_abrirOferta(object pc, object npc)`
- L1900 `void QST_abrirEntrega(object pc, object npc)`
- L1929 `void QST_cicloReclamo(string sId)`
- L1971 `void QST_tokenTiempo(object npc)`
- L1982 `void QST_aceptar(object pc, object npc)`
- L2033 `void QST_salirMiembro(object m, int bFallo)`
- L2049 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L2057 `void QST_fallarMision(object npc, string sMotivo)`
- L2074 `void QST_cicloMision(string sId)`
- L2087 `void QST_onMuertePJ(object pc)`
- L2107 `void QST_entregar(object pc, object npc, int nOpcion)`
- L2190 `void QST_avisoFlotante(object pc, string sTexto)`
- L2194 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L2202 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L2247 `location QST_ubicCerca(location l, float fDist, float fAng)`
- L2273 `void QST_escVidaVerificar(object o, int nHp)`
- L2290 `void QST_plebeyosModelo()`
- L2316 `object QST_escCrearPlebeyo(location lUbic, int nCr)`
- L2392 `void QST_escDespedir(object o)`
- L2420 `void QST_escApagarSpawn(object area)`
- L2429 `void QST_escRestaurarSpawn(object area)`
- L2439 `void QST_escRestaurarCiclo(object area, int nFin)`
- L2451 `void QST_escLimpiar(object npc)`
- L2497 `void QST_escJuntoA(object o, object pc)`
- L2507 `int QST_escOro(object pc, int nXp)`
- L2514 `object QST_escBuscarDestino(object origen, int nNivel)`
- L2538 `int QST_ofrecerEscolta(object pc, int nNivel)`
- L2590 `void QST_escMuerte(object o)`
- L2601 `void QST_escBloqueado(object o)`
- L2613 `void QST_escCompletar(object npc)`
- L2629 `void QST_escPagarDirecto(object npc)`
- L2655 `int QST_escBandidosMuertos(object area)`
- L2668 `void QST_escHostiles(object npc, int bContraNpc)`
- L2691 `void QST_escLiberar(object npc, object pc, int bCritico)`
- L2712 `void QST_escTraicion(object npc, object lider)`
- L2754 `void QST_resolverRescate(object pc, object lider, int nOpcion)`
- L2797 `void QST_abrirRescate(object pc, object lider)`
- L2822 `void QST_escHablarBandido(object pc, object bandido)`
- L2835 `object QST_escEmboscada(object npc, object area, int nVar)`
- L2884 `void QST_escLlegada(object npc, object pc)`
- L2942 `void QST_escPulsoA(object npc, object pc, object otro)`
- L2973 `void QST_escPulso(string sId)`
- L3040 `void QST_escIniciar(object npc, object pc)`
- L3051 `void QST_onConversacion()`
- L3096 `void QST_onNui()`
- L3136 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PROB_ESCOLTA, QST_PLAZO_ESCOLTA, QST_ESC_PLAZO_EXTRA, QST_ESC_DIST_MIN, QST_ESC_PROB_A, QST_ESC_PROB_B, QST_ESC_XP_A_MIN, QST_ESC_XP_A_MAX, QST_ESC_XP_BC_MIN, QST_ESC_XP_BC_MAX, QST_ESC_SGE, QST_ESC_BANDIDOS_MIN, QST_ESC_ESPERA_ATENCION, QST_LLAMADO_PULSO, QST_LLAMADO_FRASE_CADA, QST_ESC_PLAZO_ENCUENTRO, QST_ESC_JUNTOS, QST_PLAZO_CAZA, QST_CAZA_CR_MAS, QST_CAZA_DIST_SGE ...

## qst_muerte.nss (8 lineas)
incluye: tablon_inc
- L3 `void main()`

## qst_nui.nss (25 lineas)
incluye: tablon_inc, arn_inc, rdo_nom_ui, ips_examen_inc, guardia_inc, grm_inc, kpb_nui_inc, forja_inc, rdo_nomileg_inc, rdo_dios_inc
- L12 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

