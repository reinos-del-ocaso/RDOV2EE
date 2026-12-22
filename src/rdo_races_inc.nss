/******************************************************************************
Sistema de Subrazas - Script By dragoncin

Para agregar una subraza hay que:
    . Agregar un ID a la lista de identificadores de la subraza
    . Aumentar en 1 la constante Races_NUMBER_OF_SUBRACES
    . Agregar una rama en el switch de la funcion RDO_getSubRaceInfo() con los datos de la subraza

La unica limitacion esta en el numero de feats raciales que no puede superar 5 sin cambiar más código
******************************************************************************/

#include "RDO_Races_Itf"
#include "rdo_nwnx_inc"
#include "LetoCommands_inc"
#include "RDO_Clases_Itf"
#include "inc_msg"
#include "Skills_inc"
#include "PRC_Feat_Const"
#include "SPC_PoderRel_inc"


// Setea la subraza de oPC y guarda en la DB que su subraza fue seteada
// Devuelve TRUE si la subraza necesita un cambio a traves del Leto
// IMPORTANTE: Usa el LetoScript para ajustar los stats. Por lo tanto, "reloguea" al usuario pasandolo por otro mod
int SetAllowedSubRace( object oPC, int subRaceId );
int SetAllowedSubRace( object oPC, int subRaceId )
{
    int subRaceNeedsAdjustments = FALSE;
    SetCampaignInt(SubRaces_DATABASE, SubRaces_DB_SUBRACE_WAS_SET, TRUE, oPC);
    struct RDO_SubraceInfo subRace = RDO_getSubRaceInfo( subRaceId );
    int playerXP = GetXP(oPC);
    if (playerXP == 0)
    {
        // (12/2026) caracteristicas y dotes: ver RDO_subrazaAplicar (vale tambien para personajes ya creados)
        // ---- IMPLEMENTACION ANTERIOR (Leto, no existe en EE). La actual, con NWNX, va debajo. ----
        // if (subRace.Str != 0)
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_STRENGTH, subRace.Str));
        // if (subRace.Dex != 0)
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_DEXTERITY, subRace.Dex));
        // if (subRace.Con != 0)
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_CONSTITUTION, subRace.Con));
        // if (subRace.Int != 0) {
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_INTELLIGENCE, subRace.Int));
        //     int spareSkills = (GetAbilityScore(oPC, ABILITY_INTELLIGENCE, TRUE) + subRace.Int - 10) / 2 + StringToInt(Get2DAString("classes", "SkillPointBase", GetClassByPosition(1, oPC)));
        //     spareSkills = (spareSkills < 1) ? 4 : (spareSkills * 4);
        //     Skills_ResetLevel1Skills(oPC, spareSkills);
        // }
        // if (subRace.Wis != 0)
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_WISDOM, subRace.Wis));
        // if (subRace.Cha != 0)
        //     Leto_addScriptToPCStack(oPC, Leto_AdjustAbility(ABILITY_CHARISMA, subRace.Cha));
        // ---- FIN DE LA IMPLEMENTACION ANTERIOR ----
        // ---- IMPLEMENTACION ANTERIOR (Leto, no existe en EE). La actual, con NWNX, va debajo. ----
        // if (subRace.Feat1 > -1)
        //     Leto_addScriptToPCStack(oPC, Leto_AddFeat(subRace.Feat1));
        // if (subRace.Feat2 > -1)
        //     Leto_addScriptToPCStack(oPC, Leto_AddFeat(subRace.Feat2));
        // if (subRace.Feat3 > -1)
        //     Leto_addScriptToPCStack(oPC, Leto_AddFeat(subRace.Feat3));
        // if (subRace.Feat4 > -1)
        //     Leto_addScriptToPCStack(oPC, Leto_AddFeat(subRace.Feat4));
        // if (subRace.Feat5 > -1)
        //     Leto_addScriptToPCStack(oPC, Leto_AddFeat(subRace.Feat5));
        // ---- FIN DE LA IMPLEMENTACION ANTERIOR ----
        // ---- IMPLEMENTACION ANTERIOR (Leto, no existe en EE). La actual, con NWNX, va debajo. ----
        // // ---> Correccion de las dotes tomadas tramposamente
        // if (newStrength < 13 && GetHasFeat(FEAT_POWER_ATTACK, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_POWER_ATTACK));
        // if (newStrength < 13 && GetHasFeat(FEAT_IMPROVED_POWER_ATTACK, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_IMPROVED_POWER_ATTACK ));
        // if (newStrength < 13 && GetHasFeat(FEAT_CLEAVE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_CLEAVE));
        // if (newStrength < 13 && GetHasFeat(FEAT_GREAT_CLEAVE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_GREAT_CLEAVE));
        //
        // if (newDexterity < 15 && GetHasFeat(FEAT_AMBIDEXTERITY, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_AMBIDEXTERITY));
        // if (newDexterity < 13 && GetHasFeat(FEAT_DODGE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DODGE));
        // if (newDexterity < 13 && GetHasFeat(FEAT_MOBILITY, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_MOBILITY));
        // if (newDexterity < 13 && GetHasFeat(FEAT_RAPID_SHOT, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_RAPID_SHOT));
        //
        // if (newIntelligence < 13 && GetHasFeat(FEAT_DISARM, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DISARM));
        // if (newIntelligence < 13 && GetHasFeat(FEAT_EXPERTISE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_EXPERTISE));
        // if (newIntelligence < 13 && GetHasFeat(FEAT_IMPROVED_EXPERTISE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_IMPROVED_EXPERTISE));
        // if (newIntelligence < 13 && GetHasFeat(FEAT_IMPROVED_PARRY, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_IMPROVED_PARRY));
        //
        // if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_CLEANSING, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DIVINE_CLEANSING));
        // if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_MIGHT, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DIVINE_MIGHT));
        // if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_SHIELD, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DIVINE_SHIELD));
        // if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_VIGOR, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_DIVINE_VIGOR));
        // if (newCharisma < 11 && GetHasFeat(FEAT_ETHRAN, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_ETHRAN));
        // if (newCharisma < 15 && GetHasFeat(FEAT_HOLYRADIANCE, oPC))
        //     Leto_addScriptToPCStack(oPC, Leto_RemoveFeat(FEAT_HOLYRADIANCE));
        // // <---
        // ---- FIN DE LA IMPLEMENTACION ANTERIOR ----
        // ---> Correccion de las dotes tomadas tramposamente
        // <---
        // ---- IMPLEMENTACION ANTERIOR (Leto, no existe en EE). La actual, con NWNX, va debajo. ----
        // if (subRace.Str != 0 || subRace.Dex != 0 || subRace.Con != 0 || subRace.Int != 0 || subRace.Wis != 0 || subRace.Cha != 0)
        // {
        //     subRaceNeedsAdjustments = TRUE;
        //     mensajeFlotanteReiterativo( oPC, "Debes reloguear para que los cambios por tu subraza hagan efecto." );
        // }
        // ---- FIN DE LA IMPLEMENTACION ANTERIOR ----
        SetSubRace(oPC, subRace.Name);
      }
    // Si no es un personaje recien creado, solo puede tomar subrazas sin ajuste de nivel,
    // y se asume que los atributos fueron cambiados
    else if (subRace.LevelAdjustmentFixed == 0 && subRace.LevelAdjustmentProgressive == 0 )
    {
        SetSubRace(oPC, subRace.Name);
    }
    // Si la subraza tiene ajuste de nivel, borrarla
    else
    {
        SetSubRace(oPC, "");
    }

    string sSubRace = GetSubRace(oPC);
    if (sSubRace != "")
        SendMessageToPC(oPC, "Ahora eres un "+subRace.Name+"!");

    if (subRaceId == SUBRACE_ID_HALFLING_STRONGHEART) {
        SendMessageToPC(oPC, "Debes contactar un DM para obtener tu Dote Extra.");
    }

    return subRaceNeedsAdjustments;
}

int round( float value ) {
    if( value >=0.0 )
        return FloatToInt( value + 0.5 );
    else
        return FloatToInt( value - 0.5 );
}


int CalculateSubRaceLevelAdjustment( object oPC );
int CalculateSubRaceLevelAdjustment( object oPC ) {
    struct RDO_SubraceInfo sri = RDO_getSubRaceInfo( GetSubRaceId(oPC) );
    if( sri.LevelAdjustmentProgressive != 0 ) {
        float poderRelativo = IntToFloat(100 + sri.LevelAdjustmentProgressive) / 100.0;
        int nivelPj = GetHitDice( oPC );
        float nivelPjConAjusteProgresivo = SisPremioCombate_calcularNivelParaPoderRelativo( IntToFloat(nivelPj), poderRelativo );
        return sri.LevelAdjustmentFixed + round( nivelPjConAjusteProgresivo ) - nivelPj;
    }
    else {
        return sri.LevelAdjustmentFixed;
    }
}

// Calcula el ajuste de nivel de la subraza de oPC, y guarda el resultado en el PJ para su uso posterior.
// Si la subraza de oPC no tiene ajuste de nivel, no hace nada
void SetSubRaceLevelAdjustment( object oPC );
void SetSubRaceLevelAdjustment( object oPC )
{
    SetLocalInt(oPC, RDO_modificadorNivelSubraza_PN, CalculateSubRaceLevelAdjustment( oPC ) );
}

// (12/2026) Aplica una sola vez los ajustes de la subraza, tambien a personajes ya creados. La tabla guarda las caracteristicas
// finales ANTES de tocar el PJ y lo marca listo despues de exportarlo: si el servidor se cae en el medio, al volver a entrar se
// fijan los mismos valores (no se suman dos veces).
sqlquery RDO_subrazaSql( string sSql );
sqlquery RDO_subrazaSql( string sSql ) {
    return SqlPrepareQueryCampaign( "rdo_subrazas", sSql );
}

void RDO_subrazaAplicar( object oPC );
void RDO_subrazaAplicar( object oPC ) {
    // polimorfado no se exporta: se intenta en la proxima entrada
    if( !GetIsObjectValid( oPC ) || GetIsDM( oPC ) || !RDO_nwnxCreature() || GetSubRace( oPC ) == "" )
        return;
    effect eEf = GetFirstEffect( oPC );
    while( GetIsEffectValid( eEf ) ) {
        if( GetEffectType( eEf ) == EFFECT_TYPE_POLYMORPH )
            return;
        eEf = GetNextEffect( oPC );
    }
    struct RDO_SubraceInfo subRace = RDO_getSubRaceInfo( GetSubRaceId( oPC ) );
    if( subRace.Str == 0 && subRace.Dex == 0 && subRace.Con == 0 && subRace.Int == 0 && subRace.Wis == 0 && subRace.Cha == 0 && subRace.Feat1 < 0 )
        return;

    sqlquery q = RDO_subrazaSql( "CREATE TABLE IF NOT EXISTS rdo_subraza(uuid TEXT PRIMARY KEY, cuenta TEXT, personaje TEXT, subraza TEXT, listo INTEGER, fue INTEGER, des INTEGER, con INTEGER, inte INTEGER, sab INTEGER, car INTEGER);" );
    SqlStep( q );

    string sId = GetObjectUUID( oPC );
    q = RDO_subrazaSql( "SELECT listo, fue, des, con, inte, sab, car FROM rdo_subraza WHERE uuid=@id;" );
    SqlBindString( q, "@id", sId );
    int nFue; int nDes; int nCon; int nInt; int nSab; int nCar;
    if( SqlStep( q ) ) {
        if( SqlGetInt( q, 0 ) )
            return;
        nFue = SqlGetInt( q, 1 ); nDes = SqlGetInt( q, 2 ); nCon = SqlGetInt( q, 3 );
        nInt = SqlGetInt( q, 4 ); nSab = SqlGetInt( q, 5 ); nCar = SqlGetInt( q, 6 );
    } else {
        nFue = GetAbilityScore( oPC, ABILITY_STRENGTH, TRUE ) + subRace.Str;
        nDes = GetAbilityScore( oPC, ABILITY_DEXTERITY, TRUE ) + subRace.Dex;
        nCon = GetAbilityScore( oPC, ABILITY_CONSTITUTION, TRUE ) + subRace.Con;
        nInt = GetAbilityScore( oPC, ABILITY_INTELLIGENCE, TRUE ) + subRace.Int;
        nSab = GetAbilityScore( oPC, ABILITY_WISDOM, TRUE ) + subRace.Wis;
        nCar = GetAbilityScore( oPC, ABILITY_CHARISMA, TRUE ) + subRace.Cha;
        q = RDO_subrazaSql( "INSERT INTO rdo_subraza VALUES(@id,@cu,@pj,@sr,0,@f,@d,@c,@i,@s,@k);" );
        SqlBindString( q, "@id", sId );
        SqlBindString( q, "@cu", GetPCPlayerName( oPC ) );
        SqlBindString( q, "@pj", GetName( oPC ) );
        SqlBindString( q, "@sr", subRace.Name );
        SqlBindInt( q, "@f", nFue ); SqlBindInt( q, "@d", nDes ); SqlBindInt( q, "@c", nCon );
        SqlBindInt( q, "@i", nInt ); SqlBindInt( q, "@s", nSab ); SqlBindInt( q, "@k", nCar );
        SqlStep( q );
    }

    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_STRENGTH, nFue );
    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_DEXTERITY, nDes );
    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_CONSTITUTION, nCon );
    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_INTELLIGENCE, nInt );
    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_WISDOM, nSab );
    NWNX_Creature_SetRawAbilityScore( oPC, ABILITY_CHARISMA, nCar );

    RDO_doteAgregar( oPC, subRace.Feat1 );
    RDO_doteAgregar( oPC, subRace.Feat2 );
    RDO_doteAgregar( oPC, subRace.Feat3 );
    RDO_doteAgregar( oPC, subRace.Feat4 );
    RDO_doteAgregar( oPC, subRace.Feat5 );

    // Solo a personajes recien creados: rehacer las habilidades de nivel 1 y quitar las dotes que quedaron sin requisito.
    if( GetXP( oPC ) == 0 && GetHitDice( oPC ) == 1 ) {
        if( subRace.Int != 0 ) {
            int spareSkills = ( nInt - 10 ) / 2 + StringToInt( Get2DAString( "classes", "SkillPointBase", GetClassByPosition( 1, oPC ) ) );
            spareSkills = ( spareSkills < 1 ) ? 4 : ( spareSkills * 4 );
            Skills_ResetLevel1Skills( oPC, spareSkills );
        }
        int newStrength = nFue;
        int newDexterity = nDes;
        int newIntelligence = nInt;
        int newCharisma = nCar;
        if (newStrength < 13 && GetHasFeat(FEAT_POWER_ATTACK, oPC))
            RDO_doteQuitar(oPC, FEAT_POWER_ATTACK);
        if (newStrength < 13 && GetHasFeat(FEAT_IMPROVED_POWER_ATTACK, oPC))
            RDO_doteQuitar(oPC, FEAT_IMPROVED_POWER_ATTACK);
        if (newStrength < 13 && GetHasFeat(FEAT_CLEAVE, oPC))
            RDO_doteQuitar(oPC, FEAT_CLEAVE);
        if (newStrength < 13 && GetHasFeat(FEAT_GREAT_CLEAVE, oPC))
            RDO_doteQuitar(oPC, FEAT_GREAT_CLEAVE);

        if (newDexterity < 15 && GetHasFeat(FEAT_AMBIDEXTERITY, oPC))
            RDO_doteQuitar(oPC, FEAT_AMBIDEXTERITY);
        if (newDexterity < 13 && GetHasFeat(FEAT_DODGE, oPC))
            RDO_doteQuitar(oPC, FEAT_DODGE);
        if (newDexterity < 13 && GetHasFeat(FEAT_MOBILITY, oPC))
            RDO_doteQuitar(oPC, FEAT_MOBILITY);
        if (newDexterity < 13 && GetHasFeat(FEAT_RAPID_SHOT, oPC))
            RDO_doteQuitar(oPC, FEAT_RAPID_SHOT);

        if (newIntelligence < 13 && GetHasFeat(FEAT_DISARM, oPC))
            RDO_doteQuitar(oPC, FEAT_DISARM);
        if (newIntelligence < 13 && GetHasFeat(FEAT_EXPERTISE, oPC))
            RDO_doteQuitar(oPC, FEAT_EXPERTISE);
        if (newIntelligence < 13 && GetHasFeat(FEAT_IMPROVED_EXPERTISE, oPC))
            RDO_doteQuitar(oPC, FEAT_IMPROVED_EXPERTISE);
        if (newIntelligence < 13 && GetHasFeat(FEAT_IMPROVED_PARRY, oPC))
            RDO_doteQuitar(oPC, FEAT_IMPROVED_PARRY);

        if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_CLEANSING, oPC))
            RDO_doteQuitar(oPC, FEAT_DIVINE_CLEANSING);
        if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_MIGHT, oPC))
            RDO_doteQuitar(oPC, FEAT_DIVINE_MIGHT);
        if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_SHIELD, oPC))
            RDO_doteQuitar(oPC, FEAT_DIVINE_SHIELD);
        if (newCharisma < 13 && GetHasFeat(FEAT_DIVINE_VIGOR, oPC))
            RDO_doteQuitar(oPC, FEAT_DIVINE_VIGOR);
        if (newCharisma < 11 && GetHasFeat(FEAT_ETHRAN, oPC))
            RDO_doteQuitar(oPC, FEAT_ETHRAN);
        if (newCharisma < 15 && GetHasFeat(FEAT_HOLYRADIANCE, oPC))
            RDO_doteQuitar(oPC, FEAT_HOLYRADIANCE);
    }

    ExportSingleCharacter( oPC );
    q = RDO_subrazaSql( "UPDATE rdo_subraza SET listo=1 WHERE uuid=@id;" );
    SqlBindString( q, "@id", sId );
    SqlStep( q );
    SendMessageToPC( oPC, "Se aplicaron los ajustes de tu subraza (" + subRace.Name + ")." );
}

// Handler para el evento onEnter del sistema de razas y subrazas
// Estandariza la subraza de oPC y asigna el ajuste de nivel si es necesario
// Asume que oPC es un PJ
// IMPORTANTE: debe llamarse antes de la funcion prepararPersonajeNivel1()
void Races_onEnter( object oPC );
void Races_onEnter( object oPC )
{
    int subRaceNeedsAdjustments = FALSE;
    int subRaceId = GetSubRaceId(oPC);
    if (GetCampaignInt(SubRaces_DATABASE, SubRaces_DB_SUBRACE_WAS_SET, oPC) == FALSE)
    {
        subRaceNeedsAdjustments = SetAllowedSubRace( oPC, subRaceId );
    }

    if (subRaceNeedsAdjustments)
        SetLocalInt(oPC, STOP_ON_ENTER_STUFF, TRUE);
    else
        DeleteLocalInt(oPC, STOP_ON_ENTER_STUFF);

    if ( subRaceId == SUBRACE_ID_DWARF_ARTIC )
    {
        // Para simular el tamaño pequeño de la subraza Enano Artico
        // Al ingresar se le debe dar su forma de enano y se le debe agregar a su cola de LetoScripts
        // el cambio de apariencia a gnomo, para que al salir se ejecute y al momento de entrar, sea pequeño
        // Eso no se hace al salir porque la subraza no esta disponible con GetSubRace()
        // ---- IMPLEMENTACION ANTERIOR (Leto, no existe en EE). La actual, con NWNX, va debajo. ----
        // SetCreatureAppearanceType( oPC, APPEARANCE_TYPE_DWARF );
        // Leto_addScriptToPCStack(oPC, Leto_SetAppearanceType(APPEARANCE_TYPE_GNOME));
        // ---- FIN DE LA IMPLEMENTACION ANTERIOR ----
        SetCreatureAppearanceType( oPC, APPEARANCE_TYPE_GNOME ); // aspecto y talla de gnomo
        if( RDO_nwnxCreature() )
            NWNX_Creature_SetSize( oPC, CREATURE_SIZE_SMALL );

        DelayCommand(1.0, AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyDamageImmunity(IP_CONST_DAMAGETYPE_COLD, IP_CONST_DAMAGEIMMUNITY_100_PERCENT), GetItemInSlot(INVENTORY_SLOT_CARMOUR, oPC)));
    }

    SetSubRaceLevelAdjustment( oPC );
    DelayCommand( 8.0, RDO_subrazaAplicar( oPC ) ); // (12/2026) despues de fijar la subraza
}

void Races_onExit( object oPC );
void Races_onExit( object oPC )
{
}


