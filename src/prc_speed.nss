//:://////////////////////////////////////////////
//:: Switch-based speed alterations
//:: prc_speed
//:://////////////////////////////////////////////
/** @file
    A script called from EvalPRCFeats() that
    applies optional speed modifications.

     - Racial speed
     - Medium or heavier armor speed reduction
     - Removal of PC speed advantage
*/
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////

#include "prc_alterations"
#include "rdo_nwnx_inc"
#include "horses_props_inc"

void main()
{
    object oPC = OBJECT_SELF;
    //get the object thats going to apply the effect
    //this strips previous effects too
    object oWP = GetObjectToApplyNewEffect("WP_SpeedEffect", oPC, TRUE);
    
    // This applies fast travel when the PC is in safe areas
    if (GetPRCSwitch(PRC_FAST_TRAVEL_SPEED) && !GetIsInCombat(oPC) && GetIsObjectValid(GetAreaFromLocation(GetLocation(oPC))))
    {
    	AssignCommand(oWP, ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(EffectMovementSpeedIncrease(99)), oPC)));
    	AddEventScript(oPC, EVENT_ONHEARTBEAT, "prc_speed", TRUE, FALSE);
    	return;
    }
    else if (!GetPRCSwitch(PRC_FAST_TRAVEL_SPEED))
    	RemoveEventScript(oPC, EVENT_ONHEARTBEAT, "prc_speed", TRUE, FALSE);

    //30feet is the default speed
    //rather than try to fudge around biowares differences
    //Ill just scale relative to that
    int nNewSpeed = 30;

    // (12/2026) Regla de la casa: raza y armadura multiplican la velocidad (un PJ corre a 4.00). Con NWNX va como
    // multiplicador, sin efecto en la ficha; nNewSpeed queda solo para los bonos. Lentas (enano, gnomo, mediano): 3.50.
    float fFreno = 1.0;
    if(GetPRCSwitch(PRC_PNP_RACIAL_SPEED))
    {
        int nRaza = StringToInt(Get2DACache("racialtypes", "Endurance", GetRacialType(oPC)));
        if(nRaza > 0 && nRaza <= 20)
            fFreno = 0.875;
        else if(nRaza > 0 && nRaza != 30)
            fFreno = IntToFloat(nRaza) / 30.0;
        if (DEBUG) DoDebug("Racial Speed equals: "+IntToString(nRaza));
    }
    
    // Adds a 5 foot boost to speed when 10th level or up
    object oWOL = GetItemPossessedBy(oPC, "WOL_WargirdsArmor");    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 10 && GetHasFeat(FEAT_LEAST_LEGACY, oPC)) nNewSpeed += 5;
    // Adds a 5 foot boost to speed when 10th level or up
    oWOL = GetItemPossessedBy(oPC, "BowoftheBlackArcher");    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 18 && GetHasFeat(FEAT_GREATER_LEGACY, oPC)) nNewSpeed += 10;
    // Adds a 5 foot boost to speed when 10th level or up
    oWOL = GetItemPossessedBy(oPC, "WOL_Ur");    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 6 && GetHasFeat(FEAT_LEAST_LEGACY, oPC)) nNewSpeed += 5;    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 11 && GetHasFeat(FEAT_LESSER_LEGACY, oPC)) nNewSpeed += 5; 
    // Adds a 10 foot boost to speed when 11th level or up
    oWOL = GetItemPossessedBy(oPC, "WOL_Treebrother");    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 11 && GetHasFeat(FEAT_LESSER_LEGACY, oPC)) nNewSpeed += 10; 
    // Adds a 10 foot boost to speed when 11th level or up
    oWOL = GetItemPossessedBy(oPC, "WOL_Arik");    
    if (GetIsObjectValid(oWOL) && GetHitDice(oPC) >= 10 && GetHasFeat(FEAT_LEAST_LEGACY, oPC)) nNewSpeed += 10;     
    // Adds a 5 foot boost per point of essentia invested
    if(GetEssentiaInvested(oPC, MELD_CERULEAN_SANDALS)) nNewSpeed += (5 * GetEssentiaInvested(oPC, MELD_CERULEAN_SANDALS));
    // Adds a 60 foot boost 
    if (GetLocalInt(oPC, "DreadCarapaceTimer")) nNewSpeed += 60; 
    // 30 foot boost
    if (GetLocalInt(oPC, "IncarnateAvatarSpeed")) nNewSpeed += 30; 
    // 10 foot boost
    if (GetLocalInt(oPC, "LamiaBeltSpeed")) nNewSpeed += 10;    
    // Adds a 5 foot boost per point of essentia invested, plus 5
    if (GetLocalInt(oPC, "WorgPeltSpeed")) nNewSpeed += GetLocalInt(oPC, "WorgPeltSpeed");
	// 10 foot boost
    if (GetLocalInt(oPC, "AstralVambraces") == 2) nNewSpeed += 10; 
	// 10 foot boost
    if (GetLocalInt(oPC, "DesharisSpeed")) nNewSpeed += 10;     
	// Adds a 10 foot boost per point
    if (GetLocalInt(oPC, "SpeedFromPain")) nNewSpeed += GetLocalInt(oPC, "SpeedFromPain") * 10;
    
    // Binding content
    if (GetLevelByClass(CLASS_TYPE_BINDER, oPC) || GetHasFeat(FEAT_PRACTICED_BINDER, oPC))
    {
    	if (GetHasSpellEffect(VESTIGE_RONOVE, oPC) && GetLocalInt(oPC, "ExploitVestige") != VESTIGE_RONOVE_SPRINT) nNewSpeed += 10; 
    }
    
    object oArmor = GetItemInSlot(INVENTORY_SLOT_CHEST, oPC);    
    //in an onunequip event the armor is still in the slot
    if(GetItemLastUnequipped() == oArmor && GetLocalInt(oPC, "ONEQUIP") == 1)
        oArmor = OBJECT_INVALID;
    int nArmorType = GetArmorType(oArmor);    
        
    // Adds a 5 foot boost per point of essentia invested
    if(GetEssentiaInvested(oPC, MELD_DUSKLING_SPEED) && nArmorType == ARMOR_TYPE_LIGHT) nNewSpeed += (5 * GetEssentiaInvested(oPC, MELD_DUSKLING_SPEED));    
    
    // See if we should remove PC speed advantage
    if(GetPRCSwitch(PRC_REMOVE_PLAYER_SPEED) &&
       (GetIsPC(oPC) || GetMovementRate(oPC) == 0)
       )
    {
        //PCs move at 4.0 NPC "normal" is 3.5
        nNewSpeed = FloatToInt(IntToFloat(nNewSpeed) * (3.5 / 4.0));
        if (DEBUG) DoDebug("Player Speed equals: "+IntToString(nNewSpeed));
    }    


    // See if we should alter speed based on armor. Dwarves ignore this, as does Wargird's Armor, and the Aym Vestige, and Wildren race
    int nAym = FALSE;
    if (GetLocalInt(oPC, "ExploitVestige") != VESTIGE_AYM_DWARVEN_STEP && GetHasSpellEffect(VESTIGE_AYM, oPC)) nAym = TRUE;
    // (12/2026) Regla de la casa: media 3.70 y pesada 3.50 (sobre 4.00); en las razas lentas se suma en proporcion. Enanos no se frenan.
    int nFreno = 0; // 0 nada, 1 media, 2 pesada
    if(MyPRCGetRacialType(oPC) != RACIAL_TYPE_DWARF 
	&& oArmor != oWOL && !nAym 
	&& GetRacialType(oPC) != RACIAL_TYPE_WILDREN)
	{
        int nCoc = (GetLevelByClass(CLASS_TYPE_COC, oPC));
        int nKnight = (GetLevelByClass(CLASS_TYPE_KNIGHT, oPC));
        if(nArmorType == ARMOR_TYPE_MEDIUM && nCoc < 5 && nKnight < 4)
        {
            fFreno *= 0.925;
            nFreno = 1;
        }
        else if(nArmorType == ARMOR_TYPE_HEAVY && nCoc < 5 && nKnight < 9)
        {
            fFreno *= 0.875;
            nFreno = 2;
        }
            
        if (DEBUG) DoDebug("Armor Speed factor: "+FloatToString(fFreno));            
    }

    if(GetIsPC(oPC) && nFreno != GetLocalInt(oPC, "RDOarmFreno"))
    {
        SetLocalInt(oPC, "RDOarmFreno", nFreno);
        if(nFreno)
            SendMessageToPC(oPC, "Llevas armadura " + (nFreno == 1 ? "media" : "pesada") + ": tu velocidad se reduce.");
        else
            SendMessageToPC(oPC, "Tu armadura ya no reduce tu velocidad.");
    }

    // Only apply the modification in case the PC is in a valid area. Invalid area means log(in|out)
    if(!GetIsObjectValid(GetAreaFromLocation(GetLocation(oPC))))
        return;

    // Store new speed for future checks
    SetLocalInt(oPC, "PRC_SwitchbasedSpeed", nNewSpeed);

    // Determine speed change
    // montado manda la velocidad de la montura (speed_inc)
    if(GetIsMounted(oPC))
        fFreno = 1.0;
    float fSpeedChange = (IntToFloat(nNewSpeed) / 30) - 1.0;
    if(RDO_nwnxCreature())
        NWNX_Creature_SetMovementRateFactorModifier(oPC, fFreno);
    else // sin NWNX (PC local) se hace con el efecto de siempre
        fSpeedChange = (IntToFloat(nNewSpeed) / 30) * fFreno - 1.0;
    if(DEBUG) DoDebug("prc_speed: NewSpeed = " + IntToString(nNewSpeed) + "; SpeedChange = " + FloatToString(fSpeedChange));
    if(DEBUG) DoDebug("GetMovementRate() = " + IntToString(GetMovementRate(oPC)));
    if(DEBUG) DoDebug("Speed Change equals: "+FloatToString(fSpeedChange));

    // Speed increase
    if(fSpeedChange > 0.0)
    {
        int nChange = PRCMin(99, PRCMax(0, FloatToInt(fSpeedChange * 100.0)));
        if(DEBUG) DoDebug("prc_speed: Applying an increase in speed: " + IntToString(nChange));
        AssignCommand(oWP, ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(EffectMovementSpeedIncrease(nChange)), oPC)));
    }
    // Speed decrease
    else if(fSpeedChange < 0.0)
    {
        int nChange = PRCMin(99, PRCMax(0, FloatToInt(-fSpeedChange * 100.0)));
        if(DEBUG) DoDebug("prc_speed: Applying an decrease in speed: " + IntToString(nChange));
        AssignCommand(oWP, ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(EffectMovementSpeedDecrease(nChange)), oPC)));
        //ApplyEffectToObject(DURATION_TYPE_PERMANENT, ExtraordinaryEffect(EffectMovementSpeedDecrease(nChange)), oPC)
    }
}