// NWNX_ON_CAST_SPELL_AFTER (lo suscribe rdo_ev_init). OBJECT_SELF = quien lanza. (12/2026)
// Archimago, Maestria del contraconjuro: el conjuro contrarrestado se devuelve. Si es hostil, contra quien lo
// lanzo; si no, sobre el mago. Sale sin gastar espacios; las maestrias de formas y elementos las aplica el
// propio script del conjuro porque el lanzador es el mago.
#include "nwnx_events"
#include "rdo_arcana_inc"
#include "prc_alterations"
#include "prc_inc_spells"

const int RDO_DOTE_CONTRA = 27151;

// El mago con la dote que acaba de contrarrestar a oEnemigo
object BuscarMago( object oEnemigo ) {
    int i = 1;
    object oMago = GetNearestObject( OBJECT_TYPE_CREATURE, oEnemigo, i );
    while( GetIsObjectValid( oMago ) && GetDistanceBetween( oMago, oEnemigo ) <= 40.0 ) {
        if( GetLocalInt( oMago, "RDOcontraHizo" ) && GetHasFeat( RDO_DOTE_CONTRA, oMago ) ) {
            object oA = GetLocalObject( oMago, "RDOcontraA" );
            if( !GetIsObjectValid( oA ) || oA == oEnemigo )
                return oMago;
        }
        oMago = GetNearestObject( OBJECT_TYPE_CREATURE, oEnemigo, ++i );
    }
    return OBJECT_INVALID;
}

void Devolver( object oEnemigo, int nSpell, int nMeta ) {
    object oMago = BuscarMago( oEnemigo );
    if( !GetIsObjectValid( oMago ) || GetIsDead( oMago ) || !RDO_nwnxCreature() )
        return;
    DeleteLocalInt( oMago, "RDOcontraHizo" );
    int nClase = RDO_ArcanaClase( oMago );
    if( nClase == CLASS_TYPE_INVALID )
        return;
    object oObjetivo = Get2DACache( "spells", "HostileSetting", nSpell ) == "1" ? oEnemigo : oMago;
    if( GetIsDead( oObjetivo ) )
        return;

    int nNivel = StringToInt( Get2DACache( "spells", nClase == CLASS_TYPE_BARD ? "Bard" : "Wiz_Sorc", nSpell ) );
    if( nNivel == 0 )
        nNivel = StringToInt( Get2DACache( "spells", "Innate", nSpell ) );
    int nAtributo = nClase == CLASS_TYPE_WIZARD ? ABILITY_INTELLIGENCE : ABILITY_CHARISMA;
    int nLanzador = GetPrCAdjustedCasterLevel( nClase, oMago, TRUE );
    // Los scripts de PRC leen estos valores; el nivel tambien se pasa al motor para los que usan GetCasterLevel
    SetLocalInt( oMago, PRC_CASTERLEVEL_OVERRIDE, nLanzador );
    SetLocalInt( oMago, PRC_CASTERCLASS_OVERRIDE, nClase );
    SetLocalInt( oMago, PRC_DC_BASE_OVERRIDE, 10 + nNivel + GetAbilityModifier( nAtributo, oMago ) );
    if( nMeta > 0 )
        SetLocalInt( oMago, PRC_METAMAGIC_OVERRIDE, nMeta );
    SetLocalInt( oMago, "RDOcontraLibre", TRUE ); // prc_prespell: no cobra componentes ni aplica el chequeo anti-abuso

    // TargetType: 0x01 uno mismo, 0x02 criaturas; si no admite ninguno se lanza al lugar
    int nTipo = HexToInt( Get2DACache( "spells", "TargetType", nSpell ) );
    int bObjeto = nTipo & 0x02;
    if( oObjetivo == oMago )
        bObjeto = nTipo & 0x03;

    // Lanzamiento de NWNX: sin accion (no corta el modo contraconjuro), sin gastar espacios y con
    // conjuro, objetivo, lugar y nivel puestos por el motor
    float fProyectil = GetDistanceBetween( oMago, oObjetivo ) / 20.0;
    NWNX_Creature_DoItemCastSpell( oMago, bObjeto ? oObjetivo : OBJECT_INVALID, GetLocation( oObjetivo ),
        nSpell, nLanzador, fProyectil );
    FloatingTextStringOnCreature( "Contraconjuro devuelto.", oMago, FALSE );

    float fLimpiar = fProyectil + 1.5;
    DelayCommand( fLimpiar, DeleteLocalInt( oMago, PRC_CASTERLEVEL_OVERRIDE ) );
    DelayCommand( fLimpiar, DeleteLocalInt( oMago, PRC_CASTERCLASS_OVERRIDE ) );
    DelayCommand( fLimpiar, DeleteLocalInt( oMago, PRC_DC_BASE_OVERRIDE ) );
    DelayCommand( fLimpiar, DeleteLocalInt( oMago, PRC_METAMAGIC_OVERRIDE ) );
    DelayCommand( fLimpiar, DeleteLocalInt( oMago, "RDOcontraLibre" ) );
}

void main() {
    object oLanzador = OBJECT_SELF;
    int bContra = StringToInt( NWNX_Events_GetEventData( "COUNTERING_SPELL" ) );
    int bContrarrestado = StringToInt( NWNX_Events_GetEventData( "SPELL_COUNTERED" ) );
    if( !bContra && !bContrarrestado )
        return;
    int nSpell = StringToInt( NWNX_Events_GetEventData( "SPELL_ID" ) );
    WriteTimestampedLogEntry( "CONTRA " + GetName( oLanzador ) + " conjuro=" + IntToString( nSpell )
        + " contra=" + IntToString( bContra ) + " contrarrestado=" + IntToString( bContrarrestado ) );
    if( bContra && GetHasFeat( RDO_DOTE_CONTRA, oLanzador ) ) {
        SetLocalInt( oLanzador, "RDOcontraHizo", TRUE );
        SetLocalObject( oLanzador, "RDOcontraA", StringToObject( NWNX_Events_GetEventData( "TARGET_OBJECT_ID" ) ) );
        DelayCommand( 1.0, DeleteLocalInt( oLanzador, "RDOcontraHizo" ) );
    }
    if( bContrarrestado ) // el orden de los dos eventos no esta garantizado: se resuelve despues
        DelayCommand( 0.2, Devolver( oLanzador, nSpell, GetMetaMagicFeat() ) );
}
