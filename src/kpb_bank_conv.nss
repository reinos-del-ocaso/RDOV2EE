#include "kpb_nui_inc"
void main()
{
    int nConversation = GetListenPatternNumber();
    object oPC = GetLastSpeaker();
    int iMonth = GetCalendarMonth();
    int iDay = GetCalendarDay();
    int iYear = GetCalendarYear();

    if (nConversation == -1 && GetCommandable(OBJECT_SELF))
    {
        ClearAllActions();
        BeginConversation();
    }

    if(GetIsPC(oPC) == FALSE)
        return;

    if(nConversation == 20)
    {
        string sGold = GetMatchedSubstring(2);
        int nGold = StringToInt(sGold);
        int nBalance = GetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", oPC);
        int nGoldHeld = GetGold(oPC);

        if(nGoldHeld == 0)
        {
            SpeakString("¿Me trae pelusa del bolsillo? En este banco solo aceptamos oro.");
            return;
        }

        if(nGold > nGoldHeld)
            {
            SpeakString("No puede depositar más oro del que tiene.");
            }

        else if(nGold <= 0)
            {
            SpeakString("No puede depositar cero monedas... no tenemos formularios para eso.");
            }

        else
        {
                int nTributo = KPB_tributo(oPC, nGold); // (12/2026) por chat tambien se paga
                int nAmount = (nBalance + nGold - nTributo);
                SetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", nAmount, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_YEAR", iYear, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_DAY", iDay, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_MONTH", iMonth, oPC);
                SpeakString("He sumado el oro a su cuenta." + (nTributo > 0 ? " La ciudad retuvo " + IntToString(nTributo) + " monedas de tributo." : ""));
                TakeGoldFromCreature(nGold, oPC, TRUE);
        }
    }

    if(nConversation == 21)
    {
        string sGold = GetMatchedSubstring(2);
        int nGold = StringToInt(sGold);
        int nBalance = GetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", oPC);

        if(nBalance == 0)
        {
            SpeakString("Lo siento, no podemos atender su pedido. No tiene fondos en nuestro banco.");
            return;
        }

        if(nGold <= 0)
            {
            SpeakString("¿Qué? ¡No me haga perder el tiempo!");
            }

        else if(nGold > nBalance)
            {
            SpeakString("No puede retirar más oro del que tiene.");
            }

        else
        {
            int nAmount = (nBalance - nGold);
            SetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", nAmount, oPC);
            SpeakString("Aquí están sus fondos. Que tenga un buen día.");
            GiveGoldToCreature(oPC, nGold);
        }
    }

    if(nConversation == 22)
    {
        int nBalance = GetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", oPC);

        if(nBalance == 0)
        {
            SpeakString("No tiene oro en su cuenta.");
            return;
        }
        if(nBalance >= 1)
        {
            SpeakString("Tiene " + IntToString(nBalance) + " monedas de oro en nuestras bóvedas.", TALKVOLUME_TALK);
        }
    }

    if(nConversation == 23)
    {
        int nBalance = GetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", oPC);

        if(nBalance == 0)
        {
            SpeakString("Lo siento, no podemos atender su pedido. No tiene fondos en nuestro banco.");
            return;
        }

        else if(nBalance >= 1)
        {
            int nAmount = 0;
            int nGold = nBalance;
            SetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", nAmount, oPC);
            SpeakString("Aquí están sus fondos. Que tenga un buen día.");
            GiveGoldToCreature(oPC, nGold);
        }
    }

    if(nConversation == 24)
    {
        int nBalance = GetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", oPC);
        int nGoldHeld = GetGold(oPC);

        if(nGoldHeld == 0)
        {
            SpeakString("¿Me trae pelusa del bolsillo? En este banco solo aceptamos oro.");
            return;
        }

        else if (nGoldHeld >= 1)
        {
                int nTributo = KPB_tributo(oPC, nGoldHeld); // (12/2026) por chat tambien se paga
                int nAmount = (nBalance + nGoldHeld - nTributo);
                SetCampaignInt("kpb_bank", "KPB_BANK_BALANCE", nAmount, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_YEAR", iYear, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_DAY", iDay, oPC);
                SetCampaignInt("kpb_bank", "KPB_DEPO_MONTH", iMonth, oPC);
                SpeakString("He sumado el oro a su cuenta." + (nTributo > 0 ? " La ciudad retuvo " + IntToString(nTributo) + " monedas de tributo." : ""));
                TakeGoldFromCreature(nGoldHeld, oPC, TRUE);
        }
    }
}
