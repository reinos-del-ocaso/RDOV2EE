#include "av_persistencias"
#include "salida_inc"
#include "CIB_frente"
#include "LetoScript_inc"
#include "rdo_nom_inc"
#include "rdo_nomileg_inc"
#include "rdo_rehacer_inc"
#include "rdo_lugar_inc"

void main()
{

    object oMod = GetModule();
    object oPC = GetExitingObject();
    if( !GetIsDM( oPC ) )
        ExecuteScript( "qst_salida", oPC ); // (12/2026) misiones de NPC: herencia del encargo y estado para cuando vuelva
    string sID = GetStringLeft(GetName(oPC), 25);

    if(!(GetIsDM(oPC)) && !GetLocalInt( oPC, RDO_NOMILEG_PEND )) // (12/2026) sin nombre valido no hay nada que guardar
    {
        RDO_nomSalir( oPC ); // (12/2026) nombres de jugadores: ultima conexion
        Leto_onExit( oPC );

        // (12/2026) un personaje a rehacer no guarda lugar ni vida, ni deja copia (ver rdo_rehacer_inc)
        if( !GetLocalInt( oPC, RDO_REHACER_VIEJO ) ) {
            // Persistencia de puntos de vida
            int localHP = GetLocalInt(oPC, "vida");
            SetCampaignInt("Vidade", "vida" + sID, localHP);

            // Persistencia de la locacion
            location locacionPJ = GetLocalLocation(oPC, "locacionPC");
            object areaPJ = GetAreaFromLocation(locacionPJ);
            if( RDO_lugarValido( locacionPJ ) ) { // (12/2026) un lugar no valido no pisa al anterior (ver rdo_lugar_inc)
                RDO_lugarGuardar( oPC, locacionPJ );
                SetCampaignVector("Lugares", "vector" + sID, GetPositionFromLocation(locacionPJ));
                SetCampaignString("Lugares", "area" + sID, GetTag(areaPJ));
                SetCampaignFloat("Lugares", "mirando" + sID, GetFacingFromLocation(locacionPJ));

                // Si el Area no es segura...
                // (12/2026) desde el infierno del ritual la copia queda allá: pueden matarla o salvarla los compañeros
                location lInfierno = GetLocalLocation( oPC, RDO_LUGAR_INF );
                if( GetIsObjectValid( GetAreaFromLocation( lInfierno ) ) )
                    salida_crearCopiaPJ( oPC, lInfierno );
                else if(GetLocalInt(areaPJ, "seguro") != 1)
                    // ...crea una copia del pj en su lugar
                    salida_crearCopiaPJ(oPC, locacionPJ);
            }
            // Desactivado. Ver mod_oncliententr.nss(256)
            //else
                //SetLocalInt(GetModule(), "traer"+sID, 1);
        }

        object oSummon = GetFirstFactionMember(oPC, FALSE);
        while(GetIsObjectValid(oSummon))
        {
            if (GetAssociateType(oSummon)==ASSOCIATE_TYPE_HENCHMAN) {
                RemoveHenchman(oPC, oSummon);
                SetLocalInt(oSummon, "merc", 0);
            } else {
                salida_mataSummon(oSummon, oPC);
            }
            oSummon = GetNextFactionMember(oPC, FALSE);
        }
    }

    //  Control de intercambio de bienes
    CIB_onClientLeave( oPC );

    DeleteLocalInt( GetModule(), Mod_IS_PC_INITIALIZED_REF_PREFIX + GetName(oPC) ); // ver Mod_inc
}
