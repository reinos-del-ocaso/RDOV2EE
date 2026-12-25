/*
rdo_arcana_inc - High Arcana del Archmage (12/2026).
Cada arcano superior elimina un espacio de conjuro de forma permanente (D&D 3.5, SRD):
  Fuego arcano 9, Maestria de los elementos 8, Maestria de formas 6,
  Maestria del contraconjuro 7,
  Poder de conjuro 5, Aptitud sortilega 5.
Si el personaje no tiene espacios de ese nivel se usa el siguiente mas alto (o el mas alto que tenga).
El motor no deja bajar el maximo: se vuelven a gastar despues de cada descanso y al entrar, y la
recuperacion gradual (inc_bat_hechizos) no los devuelve.
*/
#include "rdo_nwnx_inc"
#include "nwnx_creature"
#include "prc_class_const"
#include "prc_feat_const"

// Espacios totales de una clase y nivel. Los espontaneos necesitan NWNX Creature.
int RDO_ArcanaEspacios( object oPC, int nClase, int nNivel );
int RDO_ArcanaEspacios( object oPC, int nClase, int nNivel ) {
    if( nClase == CLASS_TYPE_WIZARD )
        return GetMemorizedSpellCountByLevel( oPC, nClase, nNivel );
    if( !RDO_nwnxCreature() )
        return 0;
    int n = NWNX_Creature_GetMaxSpellSlots( oPC, nClase, nNivel );
    return (n < 0 || n > 100) ? 0 : n;
}

// Clase arcana a la que se le cobran los arcanos: la que llega a un nivel de conjuro mas alto.
int RDO_ArcanaClase( object oPC );
int RDO_ArcanaClase( object oPC ) {
    int nMejor = CLASS_TYPE_INVALID;
    int nMejorValor = 0;
    int i;
    for( i = 0; i < 3; i++ ) {
        int nClase = i == 0 ? CLASS_TYPE_WIZARD : (i == 1 ? CLASS_TYPE_SORCERER : CLASS_TYPE_BARD);
        if( GetLevelByClass( nClase, oPC ) == 0 )
            continue;
        int nNivel = 9;
        while( nNivel > 0 && RDO_ArcanaEspacios( oPC, nClase, nNivel ) == 0 )
            nNivel--;
        int nValor = nNivel * 100 + GetLevelByClass( nClase, oPC );
        if( nNivel > 0 && nValor > nMejorValor ) {
            nMejor = nClase;
            nMejorValor = nValor;
        }
    }
    return nMejor;
}

// Cobra nVeces arcanos de costo nCosto, anotando en variables temporales.
void RDO_ArcanaCobrar( object oPC, int nClase, int nCosto, int nVeces );
void RDO_ArcanaCobrar( object oPC, int nClase, int nCosto, int nVeces ) {
    while( nVeces-- > 0 ) {
        int nElegido = 0;
        int nNivel;
        for( nNivel = nCosto; nNivel <= 9 && !nElegido; nNivel++ )
            if( RDO_ArcanaEspacios( oPC, nClase, nNivel ) > GetLocalInt( oPC, "RDOarc" + IntToString( nNivel ) ) )
                nElegido = nNivel;
        for( nNivel = nCosto - 1; nNivel > 0 && !nElegido; nNivel-- )
            if( RDO_ArcanaEspacios( oPC, nClase, nNivel ) > GetLocalInt( oPC, "RDOarc" + IntToString( nNivel ) ) )
                nElegido = nNivel;
        if( nElegido )
            SetLocalInt( oPC, "RDOarc" + IntToString( nElegido ), GetLocalInt( oPC, "RDOarc" + IntToString( nElegido ) ) + 1 );
    }
}

// Deja en el PJ, en "RDOarc1".."RDOarc9", los espacios perdidos por nivel. Devuelve la clase que paga.
int RDO_ArcanaCalcular( object oPC );
int RDO_ArcanaCalcular( object oPC ) {
    int i;
    for( i = 1; i <= 9; i++ )
        DeleteLocalInt( oPC, "RDOarc" + IntToString( i ) );
    int nMago = GetLevelByClass( CLASS_TYPE_ARCHMAGE, oPC );
    if( nMago == 0 )
        return CLASS_TYPE_INVALID;
    int nClase = RDO_ArcanaClase( oPC );
    if( nClase == CLASS_TYPE_INVALID )
        return nClase;

    RDO_ArcanaCobrar( oPC, nClase, 9, GetHasFeat( FEAT_ARCANE_FIRE, oPC, TRUE ) );
    RDO_ArcanaCobrar( oPC, nClase, 8, GetHasFeat( 3005, oPC, TRUE ) );
    RDO_ArcanaCobrar( oPC, nClase, 6, GetHasFeat( FEAT_MASTERY_SHAPES, oPC, TRUE ) );

    RDO_ArcanaCobrar( oPC, nClase, 7, GetHasFeat( 27151, oPC, TRUE ) ); // maestria del contraconjuro

    int nCinco = 0;
    for( i = FEAT_SPELL_POWER_I; i <= FEAT_SPELL_POWER_V; i++ )
        nCinco += GetHasFeat( i, oPC, TRUE );
    for( i = FEAT_SPELL_LIKE_ABILITY_1; i <= FEAT_SPELL_LIKE_ABILITY_5; i++ )
        nCinco += GetHasFeat( i, oPC, TRUE );
    if( nCinco > nMago ) // las aptitudes sortilegas tambien pueden venir de Hierofante
        nCinco = nMago;
    RDO_ArcanaCobrar( oPC, nClase, 5, nCinco );
    return nClase;
}

// Espacios perdidos de una clase y nivel (para la recuperacion de conjuros).
int RDO_ArcanaPerdidos( object oPC, int nClase, int nNivel );
int RDO_ArcanaPerdidos( object oPC, int nClase, int nNivel ) {
    if( GetLevelByClass( CLASS_TYPE_ARCHMAGE, oPC ) == 0 || RDO_ArcanaCalcular( oPC ) != nClase )
        return 0;
    return GetLocalInt( oPC, "RDOarc" + IntToString( nNivel ) );
}

// Gasta los espacios perdidos. Se puede llamar las veces que haga falta.
void RDO_ArcanaAjustar( object oPC );
void RDO_ArcanaAjustar( object oPC ) {
    if( !GetIsPC( oPC ) || GetLevelByClass( CLASS_TYPE_ARCHMAGE, oPC ) == 0 )
        return;
    int nClase = RDO_ArcanaCalcular( oPC );
    if( nClase == CLASS_TYPE_INVALID )
        return;
    int nNivel;
    for( nNivel = 1; nNivel <= 9; nNivel++ ) {
        int nPerdidos = GetLocalInt( oPC, "RDOarc" + IntToString( nNivel ) );
        if( nPerdidos == 0 )
            continue;
        int nTotal = RDO_ArcanaEspacios( oPC, nClase, nNivel );
        if( nClase == CLASS_TYPE_WIZARD ) {
            int i;
            for( i = nTotal - nPerdidos; i < nTotal; i++ )
                if( i >= 0 && GetMemorizedSpellId( oPC, nClase, nNivel, i ) >= 0 )
                    SetMemorizedSpellReady( oPC, nClase, nNivel, i, FALSE );
        } else {
            int nQuedan = NWNX_Creature_GetRemainingSpellSlots( oPC, nClase, nNivel );
            if( nQuedan > nTotal - nPerdidos )
                NWNX_Creature_SetRemainingSpellSlots( oPC, nClase, nNivel, nTotal - nPerdidos );
        }
    }
}
