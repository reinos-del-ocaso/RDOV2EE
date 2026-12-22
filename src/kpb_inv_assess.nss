////////////////////////////////////////////
//  Kittrell's Persistent Banking System  //
//  Designed by: Brian J. Kittrell        //
//                                        //
//  This script does the following:       //
//                                        //
//  kpb_inv_assess - This script allows   //
//  players to assess their investment    //
//  that they have made with the Broker.  //
////////////////////////////////////////////
#include "kpb_dateinc"

void main()
{
  object oPC = GetPCSpeaker();
  int nYear = GetCampaignInt("kpb_bank", "KPB_INVEST_YEAR", oPC);
  int nMonth = GetCampaignInt("kpb_bank", "KPB_INVEST_MONTH", oPC);
  int nDay = GetCampaignInt("kpb_bank", "KPB_INVEST_DAY", oPC);

  int iMonth = GetCalendarMonth();
  int iDay = GetCalendarDay();
  int iYear = GetCalendarYear();

  string sCurrentDate = GetCurrentDate();
  string sDepDate = GetDateString(nDay, nMonth, nYear);
  int nTotalDays = GetDateDifference(sDepDate, sCurrentDate, "days");

  int nInvestment = GetCampaignInt("kpb_bank", "KPB_INVEST_TYPE", oPC);
  int nInvested = GetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", oPC);

if (nInvested == 1 && nTotalDays < 1)
    {
    SpeakString("Denos un poco más de tiempo: debe esperar un día desde que invirtió para ver los resultados.", TALKVOLUME_TALK);
    return;
    }

if (nInvested != 1)
    {
    SpeakString("Según nuestros registros no tiene inversiones pendientes.", TALKVOLUME_TALK);
    SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
    return;
    }

if (nInvested == 1 && nTotalDays >= 1)
    {
        if (nInvestment == 1)
        {
        int nOriginal = 100;
        int nChance = d20(1);
            if (nChance == 1)
            {
            int nReturn = 80;
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Las herramientas en las que invertimos no ayudaron nada a los granjeros! Recupera menos de lo invertido: " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 2 && nChance <= 10)
            {
            int nReturn = 100 + (d10(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Las nuevas técnicas de siembra que enseñamos dieron resultado! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 11 && nChance <= 19)
            {
            int nReturn = 100 + (d20(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El nuevo caballo de arado ayudó más de lo esperado! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance == 20)
            {
            int nReturn = 100 + (d10(2)) + (d8(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡La paga extra a los peones rindió más de lo que soñábamos! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
        }
        if (nInvestment == 2)
        {
        int nOriginal = 5000;
        int nChance = (d100(1));
            if (nChance == 1)
            {
            SpeakString("¡El barco en el que invertimos se cruzó con piratas! Perdimos el barco, la tripulación, la carga... y su oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 2 && nChance <= 5)
            {
            int nReturn = 5000 - (d100(20));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El barco en el que invertimos se topó con una tormenta! Tuvo que malvender la carga para pagar las reparaciones. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 6 && nChance <= 15)
            {
            int nReturn = 5000 - (d20(10));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("Los precios cambiaron antes de que llegara el barco y hubo que vender por menos de lo que pagamos. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 16 && nChance <= 30)
            {
            int nReturn = 5000 + (d20(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El precio fue aceptable, aunque no el que esperábamos. Al menos hubo ganancia. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 31 && nChance <= 60)
            {
            int nReturn = 5000 + (d20(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El precio fue mejor que el habitual, aunque no el que esperábamos. Al menos hubo ganancia. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 61 && nChance <= 80)
            {
            int nReturn = 5040 + (d100(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El precio fue muy bueno y el barco ganó bastante. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 81 && nChance <= 95)
            {
            int nReturn = 5200 + (d100(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El precio subió antes de que el barco llegara a puerto! La ruta dio una gran ganancia. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 96 && nChance <= 99)
            {
            int nReturn = 5400 + (d100(3));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El puerto se quedó sin buena mercancía justo antes de nuestra llegada! La ruta fue muy próspera. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance == 100)
            {
            int nReturn = 5500 + (d100(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Una tormenta llevó el barco a una tierra desconocida! La Corona pagó un extra por nuestras cartas de navegación. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
        }
        if (nInvestment == 3)
        {
        int nOriginal = 2500;
        int nChance = (d100(1));
            if (nChance >= 1 && nChance <= 5)
            {
            SpeakString("La nueva estructura del mercado se derrumbó por mala construcción. Tras reconstruirla y pagar a los sanadores no quedó nada.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 6 && nChance <= 15)
            {
            int nReturn = 2500 - (d100(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("A los clientes el nuevo mercado no les pareció gran cosa y la inauguración rindió poco. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 16 && nChance <= 25)
            {
            int nReturn = 2500 + (d20(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El nuevo mercado despertó algo de interés y al menos hubo ganancia. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 26 && nChance <= 55)
            {
            int nReturn = 2500 + (d20(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El nuevo mercado atrajo clientes nuevos y recuperó algunos viejos. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 56 && nChance <= 85)
            {
            int nReturn = 2600 + (d20(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El mercado revivió y todos querían gastar! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 86 && nChance <= 95)
            {
            int nReturn = 2650 + (d20(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El mercado está dando nueva vida a toda la ciudad! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 96 && nChance <= 100)
            {
            int nReturn = 2700 + (d20(3));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Nuestro mercado es tan grande que se habla de él en tierras lejanas! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
        }

        if (nInvestment == 4)
        {
        int nOriginal = 3000;
        int nChance = (d100(1));
            if (nChance >= 1 && nChance <= 15)
            {
            SpeakString("No encontramos al comerciante... creemos que huyó de la ciudad con su oro. Avisaremos a la guardia, pero no hay esperanza.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 16 && nChance <= 30)
            {
            int nReturn = 3000 - (d100(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("La tienda gastó el dinero en vitrales carísimos: hermosos, pero no dejaban ver la mercancía. Hubo pérdidas. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 31 && nChance <= 50)
            {
            int nReturn = 3000 + ((d20(2)) - (d20(2)));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("La mejora dejó indiferentes a los transeúntes. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 51 && nChance <= 75)
            {
            int nReturn = 3050 + (d100(1));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("La mejora llamó un poco la atención de los clientes. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 76 && nChance <= 90)
            {
            int nReturn = 3100 + (d100(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡La tienda se llenó de clientes gracias a la nueva disposición de la mercancía! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 91 && nChance <= 99)
            {
            int nReturn = 3200 + (d100(3));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El nuevo estilo y la buena administración dieron ganancias récord! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance == 100)
            {
            int nReturn = 5500 + (d100(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡La tienda duplicó sus ventas y el tendero ya puede mudarse a una ciudad más grande! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
        }


        if (nInvestment == 5)
        {
        int nOriginal = 3000;
        int nChance = (d100(1));
            if (nChance >= 1 && nChance <= 10)
            {
            SpeakString("¡El gnomo engreído en el que invertimos construyó algo diabólico, se lo vendió a los drow y no volvimos a verlo! Perdimos la inversión.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 11 && nChance <= 20)
            {
            SpeakString("El mago a cargo del proyecto murió a los 124 años y había cifrado todo su trabajo, así que perdimos la inversión. Viejo paranoico...", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 21 && nChance <= 30)
            {
            SpeakString("Wilhelm Shakesbeare sacó unos poemas y cuentos que solo sirvieron para avivar la fogata frente a su casa. ¡Qué desperdicio de oro!", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 31 && nChance <= 40)
            {
            SpeakString("Los investigadores informan que el Jugo de Contemplador, una nueva bebida casera, hizo explotar o enloquecer a casi todos los que la probaron. Si nos hubieran dicho el TEMA del proyecto...", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 41 && nChance <= 50)
            {
            int nReturn = 1000 - (d100(2));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("Los sabios idearon un nuevo mecanismo de reloj... idéntico a los engranajes de Billigard Greenfoot, así que hubo que pagarle regalías. Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 51 && nChance <= 75)
            {
            int nReturn = 1000 - (d20(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("El genio Christof Columbo anunció que el mundo es redondo. La Corona rechazó la teoría y perdimos oro. Uno creería que un genio sabría la VERDADERA forma del mundo... Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 76 && nChance <= 85)
            {
            int nReturn = 1000 + (d20(10));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Descubrieron que templar el hierro en una nueva solución lo hace más fuerte y duradero! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 86 && nChance <= 90)
            {
            int nReturn = 1000 + (d100(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Inventaron una pluma de escriba más duradera y la compraron clérigos y monjes de todas partes! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 91 && nChance <= 94)
            {
            int nReturn = 1500 + (d100(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡El genio Herman Treffpunkt creó una serie de libros para enseñar común a la gente común! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 95 && nChance <= 98)
            {
            int nReturn = 1900 + (d100(5));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Nuestros inventores crearon un cristal para comunicarse a distancia y la Corona quiere comprarlo! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
            if (nChance >= 99 && nChance <= 100)
            {
            int nReturn = 2100 + (d100(10));
            GiveGoldToCreature(oPC, nReturn);
            SpeakString("¡Nuestros inventores crearon una máquina voladora y la Corona compró el prototipo para probarlo! Aquí tiene sus " + IntToString(nReturn) + " monedas de oro.", TALKVOLUME_TALK);
            SetCampaignInt("kpb_bank", "KPB_BROKER_TOGGLE", 0, oPC);
            }
        }
    }
}
