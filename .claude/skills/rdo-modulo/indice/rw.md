# Indice de `rw` (generado de b172086f; regenerar: `python3 -I scripts/rdo.py indice`)

## rw_area_dedas.nss (40 lineas)
_RandomWay - Area - dungeon end - default on activate script | Autor: Inquisidor | Description: The RandomSpawn system has an area property called 'RS_scriptPreparacionArea_PN' (="RSspa") which, | when the name of a script S is set, S is called by the RandomSpa_
incluye: rw_facade_inc, rs_itf
- L16 `void main()`
consts: RW_Area_bossSge_PN

## rw_area_dedss.nss (74 lineas)
_RandomWay Area dungeon end default setup script | Autor: Inquisidor | Description: The RandomWay system has an area property called 'RW_Area_singularSetupScript_PN' (="RWAsss") which, | when the name of a script S is set, S is is executed the first time any of_
incluye: spc_cofre_inc
- L19 `void createChest(object chestWaypoint, int areaCr)`
- L44 `void main()`

## rw_area_onenter.nss (43 lineas)
_RandomWay - area onEnter event handler | Package: RandomWay - area onEnter event handler | Author: Inquisidor_
incluye: rw_facade_inc, mod_inc
- L8 `void main()`

## rw_area_onexit.nss (15 lineas)
_RandomWay - area onExit event handler | Package: RandomWay - area onExit event handler | Author: Inquisidor_
incluye: rw_facade_inc
- L7 `void main()`

## rw_chest_onopen.nss (23 lineas)
_RandomWay - treasure chest - onOpen event handler | Author: Inquisidor | Description: must be tied to the onOpen event of any container that lays in the | final area of a dungeon, and which is designated to generate a reward the first_
incluye: rw_implement_inc
- L10 `void main()`

## rw_door_onclose.nss (15 lineas)
_RandomWay - door onClose handler | Package: RandomWay - door onClose event handler | Author: Inquisidor_
incluye: rw_implement_inc
- L7 `void main()`

## rw_door_ondeath.nss (12 lineas)
_RandomWay - door onDeath handler | Package: RandomWay - door onDeath event handler | Author: Inquisidor_
incluye: rw_implement_inc
- L7 `void main()`

## rw_door_onlock.nss (18 lineas)
_RandomWay - door onLock handler | Package: RandomWay - door onLock event handler | Author: Inquisidor_
incluye: rw_implement_inc
- L7 `void main()`

## rw_door_onopen.nss (15 lineas)
_RandomWay - door onOpen handler | Package: RandomWay - door onOpen event handler | Author: Inquisidor_
incluye: rw_implement_inc
- L7 `void main()`

## rw_door_onunlock.nss (17 lineas)
_RandomWay - door onUnlock handler | Package: RandomWay - door onUnlock event handler | Author: Inquisidor_
incluye: rw_implement_inc, spc_cofre_inc
- L8 `void main()`

## rw_dungeon.nss (141 lineas)
_class Dungeon extends RandomWay | Autor: Guido Gustavo Pollitzer (Inquisidor) | Version: 0.1 | Descripcion: a RandomWay implementation._
incluye: rw_randomway, rw_populatools
- L14 `int RW_Dungeon_constructor(struct Address this, object exitBody)`
- L105 `void RW_Dungeon_destructor(struct Address this)`
- L106 `void RW_Dungeon_destructor_UMC(struct Address this)`
- L119 `int RW_Dungeon_isEqual(struct Address this, struct Address other)`
- L120 `int RW_Dungeon_isEqual_UMC(struct Address this, struct Address other)`
- L127 `string RW_Dungeon_toText(struct Address this)`
- L128 `string RW_Dungeon_toText_UMC(struct Address this)`
- L134 `int RW_Dungeon_isAnyPcInside(struct Address this)`
consts: RW_Dungeon_TYPE_ID

## rw_dungeon0.nss (61 lineas)
_Containers - RW_Dungeon - polymorphism support | Author: Inquisidor (Guido Gustavo Pollitzer) | Version: 0.1 | Descripcion: Soporte de polimorfismo de la clase RW_Dungeon. RW_Dungeon implementa RW_RandomWay_
incluye: rw_dungeon
- L11 `void main()`

## rw_facade_inc.nss (827 lineas)
_RandomWay - low dependent code | Package: RandomWay - low dependent code | Author: Inquisidor | Description: A RandomWay is a list of areas where each one is linked, through propagator transitions, to one immediate previos and one immediate next areas._
incluye: random_inc, fwk_instance, ctnr_vectorobj
- L239 `int RW_Initiator_getRandomWayInstanceId(object initiatorBody)`
- L245 `object RW_Transition_getPrimaryEntrance(object thisTransitionBody)`
- L258 `object RW_Transition_getSecondaryEntrance(object thisTransitionBody)`
- L271 `object RW_Transition_getExit(object thisTransitionBody)`
- L289 `object RW_Transition_getArrivePoint(object thisTransitionBody)`
- L315 `int RW_Transition_getOrientationCode(object thisTransitionBody)`
- L337 `object RW_Propagator_getAndConfigureInnerDeputyTransition(object thisDoor)`
- L363 `void RW_Transition_enable(object thisTransitionBody)`
- L381 `void RW_Transition_disable(object thisTransitionBody)`
- L419 `struct RW_Transition_Properties RW_Transition_getProperties(object thisTransitionBody)`
- L431 `int RW_Transition_areCompatible(struct RW_Transition_Properties maleProperties, struct RW_Transition_Properties femaleProperties, int maleOrientationOffsetCode)`
- L472 `object RW_Transition_seekWife(object thisTransitionBody, struct WeightedSelector eligibleAreasWS, int areaFilterMask, int areaFilterValue, int wifeFilterMask, int wifeFil)`
- L522 `int RW_Area_isOriented(object thisAreaBody)`
- L530 `void RW_Area_initialize(object thisAreaBody, int areaManualCharsSet)`
- L560 `void RW_Area_hideAllPropagatorTriggersAndCloseAllDoors(object thisAreaBody)`
- L581 `object RW_Area_searchMatchingFemale(object thisAreaBody, struct RW_Transition_Properties maleProperties, int maleOrientationOffeset, int femaleFilterMask, int femaleFilterValue)`
- L646 `int RW_Transition_isEligibleToBecomeBrother(object this, struct RW_BrotherRequisites br, struct RW_Transition_Properties futureWifeProperties)`
- L684 `object RW_Area_seekBrotherOf(object thisAreaBody, int extraFilterMask, int extraFilterValue, object sisterBody, int defaultPermitedPoolsForDoorsDestination, int defaultP)`
- L762 `struct RW_Pool RW_Pool_get(object initiatorBody, int poolIndex)`
- L790 `struct WeightedSelector RW_Pool_getEligibleAreasWs(struct RW_Pool thisPool)`
- L802 `object RW_PoolsManager_getSingleton()`
- L822 `void RW_PoolsManager_register(object this, object initiator)`
- L409 struct `RW_Transition_Properties`
- L632 struct `RW_BrotherRequisites`
- L751 struct `RW_Pool`
consts: RW_debug, RW_Pc_lastTraversedEntrance_DB, RW_Pc_lastTraversedEntranceTag_VN, RW_Pc_rwInstanceIdOfTheLastTraversedEntrance_VN, RW_Pool_Index_GENERIC_ARTIFICIAL_EXTERIOR, RW_Pool_Index_GENERIC_ARTIFICIAL_INTERIOR, RW_Pool_Index_GENERIC_NATURAL_EXTERIOR, RW_Pool_Index_GENERIC_NATURAL_INTERIOR, RW_Pool_Index_BEHOLDER_CAVES, RW_Pool_Index_CRYPT, RW_Pool_Index_DROW_INTERIOR, RW_Pool_Index_DUNGEON, RW_Pool_Index_ILLITHID_INTERIOR, RW_Pool_Index_MINES_AND_CAVERNS, RW_Pool_Index_RUINS, RW_Pool_Index_SEWERS, RW_Pool_Index_UNDERDARK, RW_COMMON_AREA_ON_ENTER_SCRIPT, RW_COMMON_AREA_ON_EXIT_SCRIPT, RW_Area_Char_CAN_BE_A_ROUTE, RW_Area_Char_CAN_GO_MALE_WAY, RW_Area_Char_CAN_GO_FEMALE_WAY, RW_Area_Char_HAS_A_TELEPORTER, RW_Area_Char_CAN_BE_DUNGEON_END, RW_Area_isOriented_PN, RW_Area_isUnoriented_PN, RW_Area_singularSetupScript_PN, RW_Area_trasitionBitmapCode_PN, RW_Area_initiatorTransition_VN, RW_Area_maleTransition_VN, RW_Area_femaleTransition_VN, RW_Area_orientationOffsetCode_VN, RW_Area_isInitialized_VN, RW_Area_noSgeWasSpecified_VN, RW_Area_isDungeonEnd_VN, RW_Area_isVirgin_VN, RW_IGNORED_CHARS_FOR_MARRIAGE_BETWEEN_DIFFERENT_POOLS, RW_Transition_TypeCode_PROPAGATOR, RW_Transition_TypeCode_DUNGEON_ENTRANCE, RW_Transition_TypeCode_DUNGEON_EXIT ...

## rw_implement_inc.nss (146 lineas)
_RandomWay - high dependent code | Package: RandomWay - high dependent code | Author: Inquisidor | Description: A RandomWay is a list of areas where each one is linked, through propagator transitions, to one immediate previos and one immediate next areas._
incluye: rw_facade_inc, rw_shortcut, rw_dungeon, datetime, rtg_inc
- L21 `int RW_RandomWay_mustBeConstructed(struct Address randomWay, object user)`
- L44 `int RW_Transition_buildDungeonIfNecesary(object entranceBody, object exitBody, object user)`
- L54 `int RW_Transition_buildShortcutIfNecesary(object primaryEntranceBody, object secondaryEntranceBody, object user)`
- L64 `object RW_Entrance_getCouple(object thisEntranceBody, object messageTargetPc)`
- L102 `location RW_Transition_getTargetLocation(object thisTransitionBody=OBJECT_SELF)`
- L109 `object RW_Door_getOtherSide(object this)`
- L131 `void RW_Dungeon_createFinalReward(object initiator, object container, float fractionCorrespondingToContainer)`

## rw_innerdoor_otc.nss (41 lineas)
_RandomWay - inner deputy onUse event Handler | Package: RandomWay - inner deputy onUse event handler | Author: Inquisidor_
- L6 `void main()`

## rw_ontransclick.nss (155 lineas)
_RandomWay - initiator and propagator transitions, on transition click event handler | Package: RandomWay - onTransitionClick | Author: Inquisidor | Description: A RandomWay is a list of areas where each one is linked, through propagator transitions, to one imm_
incluye: rw_implement_inc, party_generic, location_tools
- L20 `void goToOtherArea(object user, object initiatorBody, object couple, object previousTransition, object destinationAreaBody, object arrivePoint)`
- L52 `void leaveClosedSector(object user, object previousTransition, object propagator)`
- L71 `void enterClosedSector(object user, object previousTransition)`
- L94 `void main()`

## rw_pm_defpds.nss (65 lineas)
_RandomWay PoolsManager default pools descriptors script | Author: Inquisidor_
incluye: rw_facade_inc
- L6 `void main()`

## rw_populatools.nss (168 lineas)
_RandomWay - Popultaton tools | Author: Inquisidor | Descripcion: funciones para poblar instancias de RandomWay con criaturas y placeables obstaculizadores_
incluye: rw_randomway, rs_inc, rs_dmc_inc, spc_poderrel_inc, spc_cofre_inc
- L20 `void RW_PopulationTools_mountTrapsAndLocksOnDoors(object areaBody, int crIngeniero)`
- L31 `float RW_PopulationTools_calculatePenalty(int currentCr, int previousCr, float previousPenalty)`
- L44 `struct CrAndPenalty RW_PopulationTools_generateCrAndPenalty(struct CrAndPenalty previous, float threshold=0.25)`
- L60 `struct CrAndPenalty RW_PopulationTools_populate(struct Address randomWay, int firstAreaCr, string defaultSge, float threshold=0.25)`
- L114 `struct NumAreasAndFirstCr RW_PopulationTools_calculateNumAreasAndCrOfTheFirst(int baseCr, float basePenalty, int minNumAreas, int finalCr, float finalPenalty)`
- L149 `int RW_PopulationTools_populateShortcut(struct Address shortcut, object secondaryEntranceBody, string defaultSge)`
- L13 struct `CrAndPenalty`
- L106 struct `NumAreasAndFirstCr`
consts: fpK1

## rw_randomway.nss (220 lineas)
_class RandomWay implements Instance | Autor: Guido Gustavo Pollitzer (Inquisidor) | Version: 0.1 | Descripcion: ramdom way._
incluye: fwk_instance, fwk_object, rw_facade_inc, ctnr_vectorobj, datetime
- L30 `void RW_RandomWay_destructor(struct Address this)`
- L31 `void RW_RandomWay_destructor_UMC(struct Address this)`
- L67 `object RW_RandomWay_addTripAreas(struct Address this, int numTripAreas, object maleTransitionBody, int femaleFilterMask, int femaleFilterValue, int areaFilterMask, int areaF)`
- L116 `int RW_RandomWay_constructor(struct Address this)`
- L155 `int RW_RandomWay_isEqual(struct Address this, struct Address other)`
- L156 `int RW_RandomWay_isEqual_UMC(struct Address this, struct Address other)`
- L163 `string RW_RandomWay_toText(struct Address this)`
- L164 `string RW_RandomWay_toText_UMC(struct Address this)`
- L171 `int RW_RandomWay_isAnyPcInside(struct Address this)`
- L190 `int RW_RandomWay_hasExpired(struct Address this, int actualDateTime)`
- L195 `void RW_PoolsManager_recoverIdleAreas(object this, int recollectionIntensity)`
consts: RW_RandomWay_TYPE_ID, RW_RandomWay_femaleTransitionsList_FIELD

## rw_randomway0.nss (60 lineas)
_Containers - RW_RandomWay - polymorphism support | Author: Inquisidor (Guido Gustavo Pollitzer) | Version: 0.1 | Descripcion: Soporte de polimorfismo de la clase RW_RandomWay. RW_RandomWay implementa Instance_
incluye: rw_randomway
- L11 `void main()`

## rw_shortcut.nss (158 lineas)
_class Shortcut extends RandomWay | Autor: Guido Gustavo Pollitzer (Inquisidor) | Version: 0.1 | Descripcion: ramdom way._
incluye: rw_randomway, rw_populatools
- L17 `int RW_Shortcut_constructor(struct Address this, object secondaryEntranceBody, int direction=RW_Shortcut_Direction_DOUBLE_WAY)`
- L125 `void RW_Shortcut_destructor(struct Address this)`
- L126 `void RW_Shortcut_destructor_UMC(struct Address this)`
- L137 `int RW_Shortcut_isEqual(struct Address this, struct Address other)`
- L138 `int RW_Shortcut_isEqual_UMC(struct Address this, struct Address other)`
- L145 `string RW_Shortcut_toText(struct Address this)`
- L146 `string RW_Shortcut_toText_UMC(struct Address this)`
- L152 `int RW_Shortcut_isAnyPcInside(struct Address this)`
consts: RW_Shortcut_TYPE_ID, RW_Shortcut_Direction_DOUBLE_WAY, RW_Shortcut_Direction_FROM_PRIMARY_TO_SECONDARY, RW_Shortcut_Direction_FROM_SECONDARY_TO_PRIMARY

## rw_shortcut0.nss (61 lineas)
_Containers - RW_Shortcut - polymorphism support | Author: Inquisidor (Guido Gustavo Pollitzer) | Version: 0.1 | Descripcion: Soporte de polimorfismo de la clase RW_Shortcut. RW_Shortcut implementa RW_RandomWay_
incluye: rw_shortcut
- L11 `void main()`

