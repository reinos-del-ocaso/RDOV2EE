// rdo_ia_buff - (12/2026) Recien aparecida (lo llama rdo_ia_perfil, menos dragones): se prende al instante todos los
// potenciadores y auras que tiene, solo si es hostil a los jugadores. Gasta el conjuro y usa su nivel de lanzador (no es trampa).
#include "rdo_ia_buffs_inc"

void IA_ya( int nSpell ) {
    if( GetHasSpell( nSpell ) > 0 && !GetHasSpellEffect( nSpell ) )
        ActionCastSpellAtObject( nSpell, OBJECT_SELF, METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE );
}

// Solo se potencian al aparecer las que ya son hostiles a algun jugador (los del area; si no hay, los conectados)
int IA_hostilAJugadores() {
    int bEnArea = FALSE, bAlguno = FALSE;
    object oPC = GetFirstPC();
    while( GetIsObjectValid( oPC ) ) {
        if( !GetIsDM( oPC ) ) {
            if( GetArea( oPC ) == GetArea( OBJECT_SELF ) ) {
                if( GetIsEnemy( oPC ) )
                    return TRUE;
                bEnArea = TRUE;
            } else if( GetIsEnemy( oPC ) )
                bAlguno = TRUE;
        }
        oPC = GetNextPC();
    }
    return !bEnArea && bAlguno;
}

void main() {
    if( GetIsDead( OBJECT_SELF ) || !IA_hostilAJugadores() )
        return;
    string s = GetStringRight( RDO_BUFFS, GetStringLength( RDO_BUFFS ) - 1 );
    int p = FindSubString( s, "," );
    while( p > 0 ) {
        IA_ya( StringToInt( GetStringLeft( s, p ) ) );
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
    }
    int i;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        int n = GetSpellAbilitySpell( OBJECT_SELF, i );
        if( GetStringLeft( Get2DAString( "spells", "Label", n ), 5 ) == "Aura_" && !RDO_esBuff( n ) )
            IA_ya( n );
    }
}
