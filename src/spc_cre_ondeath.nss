/*********************** SPC creature onDeath handler **************************
Package: Sistema Premio Combate
Author: Inquisidor
Descripcion: Encargado de determinar que y cuanto premio dar por vencer a esta criatura
Esto incluye el loot y la XP.
*******************************************************************************/
#include "SPC_inc"
#include "RTG_inc"
#include "rdo_perg_inc"

// Funcion que se debe llamar desde el onDeath handler de las criaturas que den experiencia.
// (12/2026) Bolsa con el botin de una criatura que escapa por moral (rdo_moral): queda donde huyo.
const float SPC_BOLSA_DURACION = 180.0;

void SPC_liberarBolsa( object bolsa ) {
    object item = GetFirstItemInInventory( bolsa );
    while( GetIsObjectValid( item ) ) {
        CIB_cancelarReserva( item );
        item = GetNextItemInInventory( bolsa );
    }
}

void SPC_guardarEnBolsa( object item, object bolsa ) {
    if( GetIsObjectValid( item ) && GetLocalInt( item, "RDObotin" ) ) {
        object copia = CopyItem( item, bolsa, TRUE );
        DeleteLocalInt( copia, "RDObotin" );
        SetDroppableFlag( copia, TRUE );
        DestroyObject( item );
    }
}

object SPC_crearBolsaEscape() {
    object bolsa = CreateObject( OBJECT_TYPE_PLACEABLE, "plc_lootbag3", GetLocation( OBJECT_SELF ) );
    SetName( bolsa, "Bolsa abandonada" );
    SetLocalInt( bolsa, "NW_DO_ONCE", TRUE ); // sin tesoro por defecto
    SetPlotFlag( bolsa, TRUE );
    SetUseableFlag( bolsa, TRUE );

    int ranura;
    for( ranura = 0; ranura < NUM_INVENTORY_SLOTS; ranura++ )
        SPC_guardarEnBolsa( GetItemInSlot( ranura ), bolsa );
    object item = GetFirstItemInInventory();
    while( GetIsObjectValid( item ) ) {
        SPC_guardarEnBolsa( item, bolsa );
        item = GetNextItemInInventory();
    }
    if( GetGold() > 0 )
        CreateItemOnObject( "nw_it_gold001", bolsa, GetGold() );
    return bolsa;
}

void SisPremioCombate_onDeath( object sujetoAgresor );
void SisPremioCombate_onDeath( object sujetoAgresor ) {
    object bolsa = OBJECT_INVALID;
    if( GetLocalInt( OBJECT_SELF, "RDOescapo" ) )
        bolsa = SPC_crearBolsaEscape();
    object criaturaAgredida = OBJECT_SELF;

    // si la criatura no corresponde a un encuentro que da experiencia, saltear todo
    int nivelPremio = GetLocalInt( criaturaAgredida, RS_nivelPremio_LN );
    if( nivelPremio <= 0 )
        return;

    // (12/2026) maldicion sed de sangre (ips_property_inc): matar algo que da XP calma al portador
    SetLocalInt( sujetoAgresor, "ipsBloodSec", 0 );

//    SendMessageToPC( sujetoAgresor, "Premio_onCriaturaAfligida: 1" );

    int danioTotalAcumulado = GetMaxHitPoints( criaturaAgredida ); // este es todo el danio que le fue hecho a la criatura (con maximo en MaxHitPoints).
    int danioRealizado =  danioTotalAcumulado - GetLocalInt( criaturaAgredida, SPC_danioTotalAcumulado_VN ); // este es el danio que faltaba hacer a la criatura para llegar a MaxHitPoints.

//    SendMessageToPC( sujetoAgresor, "Premio_onCriaturaAfligida: 2" );

    // si no hay agresor, no hay a quien darle premio, asi que saltear todo lo referente al premio, tanto de experiencia como de loot.
    if( GetIsObjectValid( sujetoAgresor ) ) {

//        SendMessageToPC( sujetoAgresor, "Premio_onCriaturaAfligida: 3" );

        // Registra en la criatura el nivel del sujeto de mas alto nivel que la haya afectado negativamente (asumiendo que 'sujetoAgresor' no es amigo de la 'criaturaAgredida' ).
        int maximoNivelAgresor = GetLocalInt( criaturaAgredida, SPC_maximoNivelAgresor_VN );
        int sujetoAgresorAssociateType = GetAssociateType( sujetoAgresor );
        if(
            sujetoAgresorAssociateType == ASSOCIATE_TYPE_NONE
            || (
                sujetoAgresorAssociateType == ASSOCIATE_TYPE_HENCHMAN
                && GetTag(sujetoAgresor) == Mercenario_ES_DE_TABERNA_TAG
            )
        ) {
            int nivelSujetoAgresor = GetHitDice( sujetoAgresor );
            if( nivelSujetoAgresor > maximoNivelAgresor ) {
                maximoNivelAgresor = nivelSujetoAgresor;
                   // la linea que el onDamage tiene acá no es necesaria en el onDeath
            }
        }

        // Determina el equipo que realizo el danio
        object liderEquipoAgresor = GetFactionLeader( sujetoAgresor );

        // (12/2026) Misiones de NPC (qst_inc) y eventos de tablon: jefe cumplido o criatura de una caceria. Solo al morir la
        // criatura (el reparto de XP tambien corre al danarla). Cuenta para cada PJ con mision que este en el area y cuyo
        // grupo sea el que la remato o le haya hecho dano (antes solo el grupo del golpe final; si la remataba otro, nada).
        // El jefe de su propia mision le cuenta con solo estar en el area (lo haya matado quien sea).
        // Va por un script aparte (qst_muerte) porque qst_inc incluye a spc_inc.
        object areaMuerte = GetArea( criaturaAgredida );
        int bTab = GetLocalString( criaturaAgredida, "TABid" ) != "";
        int bNin = GetLocalString( criaturaAgredida, "NINid" ) != ""; // (12/2026) demonio del nino perdido: cuenta estar en el area
        object miembroQst = GetFirstPC();
        while( GetIsObjectValid( miembroQst ) ) {
            if( GetArea( miembroQst ) == areaMuerte && ( bTab || bNin || GetLocalString( miembroQst, "QSTid" ) != "" ) ) {
                object liderQst = GetFactionLeader( miembroQst );
                string sQstM = GetLocalString( miembroQst, "QSTid" );
                if( bNin || liderQst == liderEquipoAgresor || GetLocalInt( criaturaAgredida, GetName( liderQst, TRUE ) + SPC_danioAcumulado_FIELD ) > 0
                    || ( sQstM != "" && GetLocalString( criaturaAgredida, "QSTid" ) == sQstM ) ) {
                    SetLocalObject( GetModule(), "QSTmiembro", miembroQst );
                    ExecuteScript( "qst_muerte", criaturaAgredida );
                }
            }
            miembroQst = GetNextPC();
        }

        // (12/2026) encargos de magos y peleteros: la parte cae al que acepto el pedido
        if( GetIsPC( liderEquipoAgresor ) ) {
            SetLocalObject( GetModule(), "ENCmatador", liderEquipoAgresor );
            ExecuteScript( "qst_enc_muerte", criaturaAgredida );
        }

        // Si el equipo no es de PCs, saltear premios.
        if( GetIsPC( liderEquipoAgresor ) ) {

//            SendMessageToPC( sujetoAgresor, "Premio_onCriaturaAfligida: 4" );

            // Actualiza el danio realizado a la criatura correspondiente al equipo que hizo el danio que disparo la llamada a este handler
            string danioAcumuladoCorrespondienteAEsteEquipoAds = GetName( liderEquipoAgresor, TRUE ) + SPC_danioAcumulado_FIELD;
            int danioAcumuladoCorrespondienteAEsteEquipo = GetLocalInt( criaturaAgredida, danioAcumuladoCorrespondienteAEsteEquipoAds ) + danioRealizado;
                // la linea que el onDamage tiene acá no es necesaria en el onDeath


            // si este equipo no hizo danio, no recibe experiencia. Tampoco habra loot cosa que es injusta en ciertas condiciones poco probables.
            if( danioAcumuladoCorrespondienteAEsteEquipo != 0 ) {

                // REWORK XP: poder del party con la curva de jugadores, solo miembros en el area, y fantasmas hasta completar 4 lugares.
                struct SPC_ResultadoParty resultadoParty = SPC_calcularParty( liderEquipoAgresor, nivelPremio, GetArea( criaturaAgredida ) );

                /* Estimacion del poder de este party relativo al poder total de todos los parties que combaten contra esta criatura.
                Esta estimacion parte de que la proporcion de danio realizada por los distintos parties es proporcional a sus poderes.*/
                float aporteEstimado = IntToFloat(danioAcumuladoCorrespondienteAEsteEquipo) / IntToFloat(danioTotalAcumulado);

                // REWORK XP: la unidad de dificultad es un encuentro de CR X contra un party de 4 sujetos de nivel X (poder 4).
                float dificultadRelativa = 0.0;
                if( resultadoParty.cantMiembros > 0 && resultadoParty.poder > 0.0 )
                    dificultadRelativa = aporteEstimado * IntToFloat( SPC_LUGARES_PARTY ) / resultadoParty.poder;

                // Obtencion del factor premio del encuentro al que pertenece la criatura. En este factor estan las penas y bonos que modifican el premio.
                float factorPremioEncuentro = GetLocalFloat( criaturaAgredida, RS_factorPremioEncuentro_VN );

                // REWORK XP: pena por asistencia externa, proporcional al danio que hicieron los de afuera del party.
                if( maximoNivelAgresor > resultadoParty.nivelMayor && resultadoParty.cantMiembros > 0 ) {
                    float poderCombatienteMasPoderoso = SPC_poderRelativoJugador( IntToFloat( maximoNivelAgresor ), IntToFloat( nivelPremio ) );
                    float penaExterna = SisPremioCombate_factorPenaSevera( resultadoParty.poderReal / poderCombatienteMasPoderoso );
                    factorPremioEncuentro *= 1.0 - ( 1.0 - aporteEstimado ) * ( 1.0 - penaExterna );
                }

                // REWORK XP: pena por sobrenivel, medida con el nivel del party.
                factorPremioEncuentro *= SPC_factorSobrenivel( resultadoParty.nivelParty - IntToFloat( nivelPremio ), nivelPremio );

                // El premio que recibe el party es proporcional a la dificultadRelativa, afectado por los bonos y penas.
                float premioNominal = dificultadRelativa * factorPremioEncuentro;
                if( premioNominal > 0.0 && !GetLocalInt( OBJECT_SELF, "SPCsinPremio" ) ) { // (12/2026) los guardias no dan XP ni botin

                    float factorAporteEncuentro = GetLocalFloat( criaturaAgredida, RS_fraccionAporteEncuentro_LN );

                    // Darle a cada miembro la experiencia que se merece
                    float premioTotal = SisPremioCombate_darExperienciaAMiembros(
                        liderEquipoAgresor,
                        criaturaAgredida,
                        nivelPremio,
                        premioNominal,
                        factorAporteEncuentro,
                        danioRealizado,
                        resultadoParty.nivelParty,
                        TRUE
                    );
                    SetLocalFloat( OBJECT_SELF, SPC_premioGanadoTotal_VN, premioTotal );

                    SPC_Creature_onDeathFastHandlers( premioTotal );

                //    SendMessageToPC( GetFirstPC(), "dificultadRelativa="+FloatToString(dificultadRelativa)+", acumuladorFactores="+FloatToString( factorPremioEncuentro ) );
                    ///////////////////////// LOOT ////////////////////////////
                //    SendMessageToPC( GetFirstPC(), "d="+IntToString(FloatToInt(100.0*dificultadRelativa)), "f="+IntToString(FloatToInt(100.0*factorPremioEncuentro)), "c="+IntToString(FloatToInt(200.0*premioTotal)) );

                    if( GetLocalInt( OBJECT_SELF, RS_esUltimoRefuerzo_VN ) )
                        premioTotal *= 5;

                    // generar el tesoro
                    // (12/2026) demonios del infierno (qst_cul_inc): el botin se junta para el cofre de la vuelta
                    object oSaco = GetLocalInt( OBJECT_SELF, "CULbicho" ) ? GetLocalObject( GetArea( OBJECT_SELF ), "INFsaco" ) : bolsa;
                    SetLocalObject( GetModule(), "RTGdestino", oSaco );
                    int bSinBotin = GetLocalInt( OBJECT_SELF, "SPCsinBotin" ); // (12/2026) XP sin botín (saqueadores del tesoro)
                    int reporte = 0;
                    if( !bSinBotin )
                        reporte = RTG_determineLoot( OBJECT_SELF, Random_generateItemCr( nivelPremio ), premioTotal, sujetoAgresor, 100.0, IntToFloat( nivelPremio ) );

                    // (12/2026) los lanzadores pueden dejar un pergamino de su lista y nivel
                    DeleteLocalObject( GetModule(), "RTGdestino" );
                    if( !bSinBotin && RDO_soltarPergamino( OBJECT_SELF, 100.0, oSaco ) )
                        reporte |= 1;

                    // si se generó algo de tesoro y el destino del tesoro es el mismo cuerpo de la criatura, hacer que no se desvanezca hasta pasado cierto tiempo.
                    if( (reporte&1)!=0 && !GetIsObjectValid( oSaco ) ) {
                        SetIsDestroyable( FALSE, TRUE, TRUE );
                        DelayCommand( 120.0, SistemaPremioCombate_desvanecerCuerpo() );
                    }
                }//if( premioNominal > 0.0 )
            }//if( danioAcumuladoCorrespondienteAEsteEquipo != 0 )
        }//if( GetIsPC( liderEquipoAgresor ) )
    }//if( GetIsObjectValid( sujetoAgresor ) )

    // La bolsa de la que escapo: si quedo vacia se borra. Los temporizadores van en la propia bolsa
    // porque la criatura desaparece enseguida (y con ella sus DelayCommand, incluida la reserva del CIB).
    if( GetIsObjectValid( bolsa ) ) {
        if( !GetIsObjectValid( GetFirstItemInInventory( bolsa ) ) )
            DestroyObject( bolsa );
        else {
            AssignCommand( bolsa, DelayCommand( 100.0, SPC_liberarBolsa( bolsa ) ) );
            AssignCommand( bolsa, DestroyObject( bolsa, SPC_BOLSA_DURACION ) );
        }
    }

    // ejecutar todos los handlers que se subscribieron al evento onCreatureDeath
    RL_fire( GetLocalString( OBJECT_SELF, RS_onDeathHL_LN ), OBJECT_SELF );
}



