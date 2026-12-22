////////////////////////////////////////////
//  Kittrell's Persistent Banking System  //
//  Designed by: Brian J. Kittrell        //
//                                        //
//  This script does the following:       //
//                                        //
//  kpb_invest_food - This script allows  //
//  players to invest 100 of their gold   //
//  into Food production.                 //
////////////////////////////////////////////

void main()
{
object oPC = GetPCSpeaker();
int nInvestment = 100;
int nInvested = GetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", oPC);
int nGold = GetGold(oPC);
int iMonth = GetCalendarMonth();
int iDay = GetCalendarDay();
int iYear = GetCalendarYear();
if (nGold >= nInvestment && nInvested < 1)
    {
    TakeGoldFromCreature(nInvestment, oPC, TRUE);
    SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 1, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_TYPE", 1, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_YEAR", iYear, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_DAY", iDay, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_MONTH", iMonth, oPC);
    SpeakString("Invirtió 100 monedas de oro en producción de alimentos. Dele al banco un día para colocar su oro.", TALKVOLUME_TALK);
    return;
    }
if (nInvested == 1)
    {
    SpeakString("Lo siento, no puede invertir en más de un proyecto a la vez.", TALKVOLUME_TALK);
    return;
    }
else
    {
    SpeakString("Lo siento, no tiene suficiente oro para invertir.", TALKVOLUME_TALK);
    return;
    }
}
