# Indice de `qst` (generado de f8458998; regenerar: `python3 -I scripts/rdo.py indice`)

## qst_inc.nss (1833 lineas)
_Misiones de NPC (qst) | Package: Misiones de NPC | Autor: Claude para Reinos del Ocaso (12/2026). Diseno: documento "RDO - Sistema de misiones de NPC". | Cada 1 a 2 horas de juego (tiempo real), un NPC fijo de un area con CR 0 llama al personaje_
incluye: xpw_inc, rs_inc, area_generic, rdo_const_skill, rtg_inc, random_inc
- L88 `int QST_esDebug(object pc)`
- L101 `void QST_dbg(object pc, string sMsg)`
- L108 `int QST_ahora()`
- L115 `string QST_clave(object pc)`
- L120 `int QST_nivelPj(object pc)`
- L126 `int QST_premio(object pc)`
- L132 `void QST_diario(object pc, int nEstado)`
- L148 `void QST_diarioSlot(object pc, int nFase)`
- L158 `int QST_slotLibre()`
- L181 `void QST_cargarPj(object pc)`
- L220 `void QST_guardarPj(object pc)`
- L233 `int QST_getFama(object pc)`
- L240 `int QST_nivelFama(int nFama)`
- L248 `void QST_sumarFama(object pc, int nDelta)`
- L270 `int QST_getReloj(object pc)`
- L276 `void QST_setReloj(object pc, int nSegundos, int bGuardar)`
- L289 `int QST_crEfectivo(object a)`
- L299 `void QST_grafoArea(object a)`
- L329 `void QST_grafoLote(int nDesde)`
- L346 `void QST_grafoConstruir()`
- L365 `object QST_buscarZona(object origen, int nNivel)`
- L403 `object QST_elegirFuente(object zona)`
- L421 `int QST_camino(object origen, object destino)`
- L450 `int QST_esCaster(object c)`
- L461 `int QST_esLiderNatural(object c)`
- L469 `int QST_marcarLiderGrupo(object area, int nCapt)`
- L496 `object QST_sondaAzar(object area)`
- L518 `void QST_limpiarAlVaciar(object area)`
- L529 `void QST_deshacerZonaReintento(object area, string sId, int bDestruir)`
- L537 `void QST_deshacerZona(object area, int bDestruir)`
- L581 `object QST_prepararZona(object area, string sId, string sSge)`
- L709 `string QST_tratamiento(object pc, int nForma)`
- L731 `string QST_fraseLlamado(object pc, int nForma)`
- L749 `int QST_formaDeLlamar(object pc, object npc)`
- L763 `int QST_esNpcCandidato(object o, object pc)`
- L778 `object QST_buscarNpc(object pc)`
- L795 `void QST_cazaAlterarArea(object a, int nCrMas, string sSge)`
- L813 `void QST_cazaRestaurarReintento(object a)`
- L821 `void QST_cazaRestaurarArea(object a)`
- L848 `void QST_slotRegistrar(int nSlot, object npc, int nTipo, object oArea, int nAreasCaza)`
- L866 `void QST_slotBorrarRegistro(int nSlot)`
- L881 `string QST_cazaSgeVecino(int nAreas)`
- L911 `void QST_liberarNpc(object npc)`
- L954 `void QST_cerrarVentanas(object pc)`
- L963 `void QST_cancelarOferta(object npc, int bDestruir, int bOlvidalo)`
- L980 `void QST_cicloLlamado(string sId)`
- L1009 `void QST_ofrecer(object pc, object npc, object area)`
- L1055 `int QST_buscarGrupoCaza(object origen, int nNivel)`
- L1101 `int QST_muestraEncuentro(object area)`
- L1137 `int QST_ofrecerCaza(object pc, object npc, int nNivel)`
- L1229 `void QST_vigilarSlots()`
- L1266 `void QST_vigilarPJ(object pc)`
- L1284 `void QST_heartbeatPJ(object pc)`
- L1388 `json QST_retrato(object npc)`
- L1398 `json QST_texto(string sTexto, float fAncho, float fAlto)`
- L1405 `json QST_boton(string sId, string sTexto, float fAncho)`
- L1412 `string QST_minutos(int nSegundos)`
- L1417 `void QST_abrirOferta(object pc, object npc)`
- L1466 `void QST_abrirEntrega(object pc, object npc)`
- L1493 `void QST_tokenTiempo(object npc)`
- L1504 `void QST_aceptar(object pc, object npc)`
- L1545 `void QST_salirMiembro(object m, int bFallo)`
- L1560 `void QST_terminar(object npc, int bDestruirEncuentro)`
- L1568 `void QST_fallarMision(object npc, string sMotivo)`
- L1585 `void QST_cicloMision(string sId)`
- L1598 `void QST_onMuertePJ(object pc)`
- L1618 `void QST_entregar(object pc, object npc, int nOpcion)`
- L1700 `void QST_avisoFlotante(object pc, string sTexto)`
- L1704 `void QST_avisar(object pc, string sChat, string sFlotante)`
- L1712 `void QST_onMuerteCriatura(object criatura, object miembro)`
- L1759 `void QST_onConversacion()`
- L1794 `void QST_onNui()`
- L1829 `void QST_onModuleLoad()`
consts: QST_DB, QST_DIARIO, QST_MAX_ACTIVAS, QST_TOKEN_BASE, QST_ESPERA, QST_ESPERA_AZAR, QST_DIVISOR_OFFLINE, QST_PLAZO, QST_ESPERA_ATENCION, QST_ENFRIAMIENTO, QST_PROB_BUSCAR, QST_DIST_NPC, QST_DIST_AREAS, QST_SUBA_CR, QST_INTENTOS_ENCUENTRO, QST_FAE_MIN, QST_FAE_MAX, QST_PROB_JEFE_SOLO, QST_DIST_SGE, QST_PROB_CAZA, QST_PLAZO_CAZA, QST_CAZA_CR_MAS, QST_CAZA_DIST_SGE, QST_CAZA_MIN_AREAS, QST_CAZA_MAX_AREAS, QST_CAZA_GRUPOS_MIN, QST_CAZA_GRUPOS_MAX, QST_FACTOR_PREMIO, QST_XP_MIN, QST_XP_MAX, QST_FACTOR_XP_CAZA, QST_CAZA_TOKENS_BOTIN, QST_FAMA_NOMBRE, QST_FAMA_TITULO, QST_SONDA

## qst_muerte.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_nui.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

## qst_onconv.nss (6 lineas)
incluye: qst_inc
- L3 `void main()`

