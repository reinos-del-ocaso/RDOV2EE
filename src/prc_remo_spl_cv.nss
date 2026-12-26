 //:://///////////////////////////////////////////////////////////////
//:: End Self-Cast Active Spells - DynConv
//:: prc_remo_spl_fx.nss
//::
//:: Created by: Jaysyn
//:: Created on: 2025-11-22 15:45:50
 //:://///////////////////////////////////////////////////////////////
/*
	- Lists all active spell effects on and cast by the PC.
	- Allows the player to end any of them (removes all effects
	- from that spell cast by the PC).

	- Start with:
	- StartDynamicConversation("prc_remo_spl_cv", OBJECT_SELF);
 */
 //:://///////////////////////////////////////////////////////////////
#include "rdo_cancel_inc"
#include "inc_dynconv"

const int STAGE_ENTRY = 0;

// Get a localized spell name from spells.2da; fallback to "Spell #"
string PRCGetSpellName(int nSpell)
{
	string sName = "";
	string sRef = Get2DAString("spells", "Name", nSpell);
	if (sRef != "")
	{
		int nStrRef = StringToInt(sRef);
		if (nStrRef > 0)
		{
			sName = GetStringByStrRef(nStrRef);
		}
	}
	if (sName == "")
	{
		sName = "Spell #" + IntToString(nSpell);
	}
	return sName;
}

// (12/2026) Conjuros míos sobre la criatura elegida, o mis áreas cerca del punto elegido (rdo_cancel_inc)
void AgregarConjuro(object oPC, int nSpell)
{
	if (nSpell < 0 || array_get_int(oPC, "PC_SPELL_LIST", nSpell))
		return;
	if (!GetLocalInt(oPC, "RDOCancelCuantos"))
		AddChoice("TODO", RDO_CANCEL_TODOS, oPC);
	AddChoice(PRCGetSpellName(nSpell), nSpell, oPC);
	array_set_int(oPC, "PC_SPELL_LIST", nSpell, 1);
	SetLocalInt(oPC, "RDOCancelCuantos", GetLocalInt(oPC, "RDOCancelCuantos") + 1);
}

int BuildSpellChoiceList(object oPC)
{
	DeleteLocalInt(oPC, "RDOCancelCuantos");
	array_create(oPC, "PC_SPELL_LIST");

	if (GetLocalInt(oPC, RDO_CANCEL_AREA_LN))
	{
		location l = GetLocalLocation(oPC, RDO_CANCEL_LOC_LL);
		object oAoE = GetFirstObjectInShape(SHAPE_SPHERE, RDO_CANCEL_RADIO, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT);
		while (GetIsObjectValid(oAoE))
		{
			if (GetAreaOfEffectCreator(oAoE) == oPC)
			{
				// TODO se ofrece aunque alguna área no diga de qué conjuro es
				if (!GetLocalInt(oPC, "RDOCancelCuantos"))
				{
					AddChoice("TODO", RDO_CANCEL_TODOS, oPC);
					SetLocalInt(oPC, "RDOCancelCuantos", 1);
				}
				AgregarConjuro(oPC, RDO_CancelSpellDeArea(oAoE));
			}
			oAoE = GetNextObjectInShape(SHAPE_SPHERE, RDO_CANCEL_RADIO, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT);
		}
	}
	else
	{
		object oTarget = GetLocalObject(oPC, RDO_CANCEL_OBJ_LO);
		effect e = GetFirstEffect(oTarget);
		while (GetIsEffectValid(e))
		{
			AgregarConjuro(oPC, RDO_CancelSpellMio(oPC, e)); // incluye lo que viene de mis áreas
			e = GetNextEffect(oTarget);
		}
	}

	array_delete(oPC, "PC_SPELL_LIST");
	int nCount = GetLocalInt(oPC, "RDOCancelCuantos");
	DeleteLocalInt(oPC, "RDOCancelCuantos");
	return nCount;
}
	
void main()
{
	object oPC = GetPCSpeaker();

	int nValue = GetLocalInt(oPC, DYNCONV_VARIABLE);
	int nStage = GetStage(oPC);

	if (nValue == 0)
	return;

	if (nValue == DYNCONV_SETUP_STAGE)
	{
		if (!GetIsStageSetUp(nStage, oPC))
		{
			if (nStage == STAGE_ENTRY)
			{
				int nList = BuildSpellChoiceList(oPC);

				if (nList > 0)
				{
					SetHeader("¿Qué conjuro tuyo querés cancelar?");
				}
				else
				{
					SetHeader("No hay conjuros tuyos para cancelar ahí.");
				}

				MarkStageSetUp(nStage, oPC);
				SetDefaultTokens();
			}
		}

		SetupTokens(oPC);
	}
	
	else if (nValue == DYNCONV_EXITED)
	{
	// no-op
	}
	else if (nValue == DYNCONV_ABORTED)
	{
	// no-op
	}
	else
	{
		// Player selected a spell id
		int nSpellId = GetChoice(oPC);

		if (nStage == STAGE_ENTRY)
		{
			// End the spell
			if (GetLocalInt(oPC, RDO_CANCEL_AREA_LN))
				RDO_CancelQuitarAreas(oPC, GetLocalLocation(oPC, RDO_CANCEL_LOC_LL), nSpellId);
			else
				RDO_CancelQuitar(oPC, GetLocalObject(oPC, RDO_CANCEL_OBJ_LO), nSpellId);

			// Rebuild list
			ClearCurrentStage(oPC);
		}

		SetStage(nStage, oPC);
	}
}