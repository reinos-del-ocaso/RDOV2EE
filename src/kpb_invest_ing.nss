////////////////////////////////////////////
//  Kittrell's Persistent Banking System  //
//  Designed by: Brian J. Kittrell        //
//                                        //
//  This script does the following:       //
//                                        //
//  kpb_invest_ing - This script allows   //
//  players to invest 1000 of their gold  //
//  into an Ingenuity project.            //
////////////////////////////////////////////

void main()
{
object oPC = GetPCSpeaker();
int nInvestment = 1000;
int nInvested = GetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", oPC);
int nGold = GetGold(oPC);
int iMonth = GetCalendarMonth();
int iDay = GetCalendarDay();
int iYear = GetCalendarYear();
if (nGold >= nInvestment && nInvested < 1)
    {
    TakeGoldFromCreature(nInvestment, oPC, TRUE);
    SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 1, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_TYPE", 5, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_YEAR", iYear, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_DAY", iDay, oPC);
    SetCampaignInt("kpb_bank", "KPB_INVEST_MONTH", iMonth, oPC);
    SpeakString("Invirtió 1000 monedas de oro en un proyecto de investigación. Dele al banco un día para colocar su oro.", TALKVOLUME_TALK);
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
