// rdo_atq_inc - (12/2026) Que caracteristica suma al golpe segun el arma (IA). Cuerpo a cuerpo: Fuerza, o Destreza con
// Sutileza y un arma que la admita. A distancia y arrojadizas: Destreza (Sabiduria con Tiro zen; Fuerza en las
// arrojadizas con Brutal Throw del PRC). La Fuerza de las arrojadizas va al dano, no al golpe.
int RDO_modCuerpo( object c ) {
    int nFue = GetAbilityModifier( ABILITY_STRENGTH, c ), nDes = GetAbilityModifier( ABILITY_DEXTERITY, c );
    if( nDes <= nFue || !GetHasFeat( FEAT_WEAPON_FINESSE, c ) )
        return nFue;
    object w = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, c );
    if( !GetIsObjectValid( w ) || GetWeaponRanged( w ) ) // sin arma de mano puesta: se supone una que la admite
        return nDes;
    string s = Get2DAString( "baseitems", "WeaponFinesseMinimumCreatureSize", GetBaseItemType( w ) );
    return s != "" && GetCreatureSize( c ) >= StringToInt( s ) ? nDes : nFue;
}

int RDO_modTiro( object c, object oArma ) {
    int nMod = GetAbilityModifier( ABILITY_DEXTERITY, c ), nSab = GetAbilityModifier( ABILITY_WISDOM, c );
    if( nSab > nMod && GetHasFeat( FEAT_ZEN_ARCHERY, c ) )
        nMod = nSab;
    int nBase = GetBaseItemType( oArma ), nFue = GetAbilityModifier( ABILITY_STRENGTH, c );
    if( nFue > nMod && GetHasFeat( 2689, c ) && // FEAT_BRUTAL_THROW
        ( nBase == BASE_ITEM_DART || nBase == BASE_ITEM_SHURIKEN || nBase == BASE_ITEM_THROWINGAXE ) )
        nMod = nFue;
    return nMod;
}

// con el arma que tiene ahora en la mano
int RDO_modAtaque( object c ) {
    object w = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, c );
    return GetIsObjectValid( w ) && GetWeaponRanged( w ) ? RDO_modTiro( c, w ) : RDO_modCuerpo( c );
}
