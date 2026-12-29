// rdo_ia_buff - (12/2026) Caster recien aparecido: se echa al instante sus conjuros largos. Gasta el conjuro y usa su
// nivel de lanzador (no es trampa). Bless y Aid solo si tiene 3 o mas aliados cerca.

int IA_largo( int i ) {
    switch( i ) {
        case 0: return SPELL_MAGE_ARMOR;
        case 1: return SPELL_STONESKIN;
        case 2: return SPELL_GREATER_STONESKIN;
        case 3: return SPELL_PREMONITION;
        case 4: return SPELL_SHADOW_SHIELD;
        case 5: return SPELL_ETHEREAL_VISAGE;
        case 6: return SPELL_GHOSTLY_VISAGE;
        case 7: return SPELL_ENERGY_BUFFER;
        case 8: return SPELL_PROTECTION_FROM_ELEMENTS;
        case 9: return SPELL_RESIST_ELEMENTS;
        case 10: return SPELL_ENDURE_ELEMENTS;
        case 11: return SPELL_DEATH_WARD;
        case 12: return SPELL_FREEDOM_OF_MOVEMENT;
        case 13: return SPELL_BARKSKIN;
        case 14: return SPELL_BULLS_STRENGTH;
        case 15: return SPELL_CATS_GRACE;
        case 16: return SPELL_ENDURANCE;
        case 17: return SPELL_EAGLE_SPLEDOR;
        case 18: return SPELL_FOXS_CUNNING;
        case 19: return SPELL_OWLS_WISDOM;
        case 20: return SPELL_MAGIC_VESTMENT;
        case 21: return SPELL_GREATER_MAGIC_WEAPON;
        case 22: return SPELL_MAGIC_FANG;
        case 23: return SPELL_SEE_INVISIBILITY;
        case 24: return SPELL_DARKVISION;
        case 25: return SPELL_SPELL_MANTLE;
    }
    return -1;
}

void IA_ya( int nSpell ) {
    if( GetHasSpell( nSpell ) > 0 && !GetHasSpellEffect( nSpell ) )
        ActionCastSpellAtObject( nSpell, OBJECT_SELF, METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE );
}

void main() {
    if( GetIsDead( OBJECT_SELF ) || GetIsInCombat() )
        return;
    int i, nSpell;
    for( i = 0; ( nSpell = IA_largo( i ) ) >= 0; i++ )
        IA_ya( nSpell );
    object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, 3 );
    if( GetIsObjectValid( o ) && GetDistanceToObject( o ) <= 10.0 ) {
        IA_ya( SPELL_BLESS );
        IA_ya( SPELL_AID );
    }
}
