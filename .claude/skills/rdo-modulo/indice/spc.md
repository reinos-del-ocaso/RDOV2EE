# Indice de `spc` (generado de 05d1dd58; regenerar: `python3 -I scripts/rdo.py indice`)

## experience_inc.nss (201 lineas)
_void GiveLegalXP( object oPC, int nXPAmount ) | { | int xpAmount = Races_GetFavouredClassAdjustedXP(nXPAmount, oPC); | GiveXPToCreature(oPC, xpAmount);_
incluye: rdo_races_itf, location_tools
- L52 `void Experience_poner(object sujeto, int xp)`
- L59 `void ResetLevel(object oPC)`
- L87 `int Experience_calcularNivel(int xp)`
- L100 `int Experience_pasaControlYAjuste(object oPC)`
- L152 `void Experience_dar(object sujeto, int xpADar)`
- L193 `void Experience_onGateExit(object exitingPc)`
consts: XP_DATABASE, XPVAR_XP_DATABASE, MODULE_MAX_CR, Experience_hayQueAjustar_VN

## spc_cdeath.nss (14 lineas)
_Cofre_onDeath event handler | Paquete: SPC - Cofre | Author: Inquisidor | Handler del evento onDeath de los cofres en Placeables/Custom/Treasure_
incluye: spc_cofre_inc
- L9 `void main()`

## spc_cdisarm.nss (11 lineas)
_Cofre_onTrapDisarmed event handler | Paquete: SPC - Cofre | Author: Inquisidor | Este script es atado al placeable automaticamente cuando a este placeable se le monta una trampa usando 'SPC_Placeable_montarObstaculo(..)'._
incluye: spc_cofre_inc
- L8 `void main()`

## spc_cofre_inc.nss (259 lineas)
_Package: Sistema Premio Combate - Generacion de cofres para ubicar el premio | Author: Inquisidor_
incluye: ctnr_vectorobj, spc_itf, spc_poderrel_inc, spc_fasthandlers, rs_itf, rdo_races_itf, random_inc, rtg_itf, reggan_inc, cib_registro
- L21 `int hasEffectType(object creature, int searchedEffect)`
- L34 `object SPC_CofreWP_getCofre(object cofreWP)`
- L48 `void SPC_Placeable_montarObstaculo(object placeable, int crIngeniero, int invChanceTrampa=10, int invChanceTraba=5)`
- L106 `void SPC_Cofre_agregarWaypoint(struct Address waypointsReceptoresTesoro, string tagWaypointReceptorTesoroIterado)`
- L119 `object SPC_Cofre_determinarDestinoTesoro(object criaturaMatada)`
- L178 `void SPC_Cofre_onDeath(object cofre)`
- L197 `void SPC_Placeable_onUnlock(object placeable, object cerrajero)`
- L227 `void SPC_Placeable_onTrapDisarmed(object placeable)`
consts: SPC_Cofre_contenedorReceptorTesoro_VN

## spc_cre_ondeath.nss (233 lineas)
_SPC creature onDeath handler | Package: Sistema Premio Combate | Author: Inquisidor | Descripcion: Encargado de determinar que y cuanto premio dar por vencer a esta criatura_
incluye: spc_inc, rtg_inc, rdo_perg_inc
- L15 `void SPC_liberarBolsa(object bolsa)`
- L23 `void SPC_guardarEnBolsa(object item, object bolsa)`
- L32 `object SPC_crearBolsaEscape()`
- L53 `void SisPremioCombate_onDeath(object sujetoAgresor)`
consts: SPC_BOLSA_DURACION

## spc_ctriggered.nss (11 lineas)
_Cofre_onTrapTriggered event handler | Paquete: SPC - Cofre | Author: Inquisidor | Este script es designado cuando el cofre es creado. Ver "SPC_Cofre_determinarDestinoTesoro(..)"_
- L7 `void main()`

## spc_cunlock.nss (13 lineas)
_SPC_Cofre_onTrapUnlocked event handler | Paquete: SPC - Cofre | Author: Inquisidor | Script manejador del evento onUlock que debe estar atado a todos los placeables a los que se le monte una traba usando 'SPC_Placeable_montarObstaculo(..)'._
incluye: spc_cofre_inc
- L10 `void main()`

## spc_fasthandlers.nss (47 lineas)
incluye: rw_facade_inc
- L7 `void SPC_Creature_onDeathFastHandlers(float premioTotalNominal)`
- L28 `void SPC_Placeable_onUnlockFastHandlers(object placeable, float premioNominal)`
- L44 `void SPC_Placeable_onDisarmFastHandlers(object placeable, float premioNominal)`

## spc_inc.nss (394 lineas)
_Package: Sistema Premio Combate | Author: Inquisidor | Descripcion: Encargado de determinar que y cuando premio dar por vencer un encuentro. | Esto incluye el loot y la XP._
incluye: spc_itf, spc_poderrel_inc, experience_inc, rs_itf, mercenario_itf, resourceslist, spc_fasthandlers
- L69 `float SisPremioCombate_darExperienciaAMiembros(object party, object criatura, int nivelPremio, float premioNominal, float fraccionAporteEncuentro, int danioRealizado, float nivelParty, in)`
- L145 `void SisPremioCombate_onPerception()`
- L178 `void SisPremioCombate_onDamage(object sujetoAgresor, int danioRealizado)`
- L291 `void SistemaPremioCombate_desvanecerCuerpo()`
- L314 `void SisPremioCombate_onPjEnterArea(object sujeto)`
- L320 `void SisPremioCombate_onPjEnterModule(object sujeto)`
- L326 `void SPC_mostrarExperienciaTransitoriaAcumulada(object sujeto)`
- L332 `void SisPremioCombate_onPcSuccessfullyRest(object sujeto)`
consts: SPC_topeFactorPremioPorDiezMil_PN, SPC_maximoNivelAgresor_VN, SPC_danioTotalAcumulado_VN, SPC_danioAcumulado_FIELD, SPC_XP_BASE_ENCUENTRO, PREMIO_INDIVIDUAL_TOPE_POR_DEFECTO, ES_XP_SOLO_PARA_PJS

## spc_itf.nss (58 lineas)
_Package: Sistema Premio Combate - interface hacia otros sistemas | Author: Inquisidor | Descripcion: Encargado de determinar que y cuando premio dar por vencer un encuentro. | Esto incluye el loot y la XP._
- L50 `int SisPremioCombate_quitarPorcentajeXpTransitoria(object sujeto, int porcentajeAQuitar)`
consts: SPC_PREMIO_XP_NOMINAL, SPC_Cofre_TAG, SPC_Cofre_RESREF_PREFIX, SPC_Cofre_waypointsTagsList_PN, SPC_seAplicaPenaDescanso_PN, SPC_Cofre_crTrampa_VN, SPC_Cofre_crCerradura_VN, SPC_xpTransitoriaPorMil_VN, SPC_premioGanadoTotal_VN

## spc_poderrel_inc.nss (282 lineas)
_Package: Sistema Premio Combate - poder relativo | Author: Inquisidor | Version: 1.0 | Descripcion: funciones para obtener el poder relativo_
incluye: rdo_races_itf, mercenario_itf
- L40 `float SisPremioCombate_poderRelativoSujeto(int nivelX, int nivelY)`
- L55 `float SisPremioCombate_calcularNivelParaPoderRelativo(float nivelY, float poderRelativo)`
- L73 `struct ResultadoPoderRelativoParty SisPremioCombate_poderRelativoParty(object party, int nivelReferencia)`
- L112 `float SisPremioCombate_factorPenaSuave(float dificultadRelativa)`
- L127 `float SisPremioCombate_factorPenaSevera(float dificultadRelativa)`
- L173 `float SPC_poderRelativoJugador(float nivelX, float nivelY)`
- L182 `float SPC_nivelParaPoderJugador(float nivelY, float poderRelativo)`
- L205 `struct SPC_ResultadoParty SPC_calcularParty(object party, int nivelReferencia, object area)`
- L256 `float SPC_factorBrecha(float diferencia)`
- L274 `float SPC_factorSobrenivel(float diferencia, int nCr)`
- L62 struct `ResultadoPoderRelativoParty`
- L192 struct `SPC_ResultadoParty`
consts: K1, K2, SPC_CURVA_JUGADOR_DIVISOR_CR, SPC_LUGARES_PARTY, SPC_FANTASMA_NIVELES_ABAJO, SPC_FANTASMA_NIVEL_MIN, SPC_BRECHA_SIN_PENA, SPC_BRECHA_CERO, SPC_SOBRENIVEL_COEF, SPC_SOBRENIVEL_CR_REF, SPC_SOBRENIVEL_EXP

