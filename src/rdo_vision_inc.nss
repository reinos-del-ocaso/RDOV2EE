// (12/2026) Vision Verdadera en Reinos del Ocaso: quien la tiene y que da la version "de mesa" (PRC_PNP_TRUESEEING).
// La usan la percepcion de ocultos (pct_obj_inc), Imagen multiple (rdo_img_inc), los nombres de polimorfizados (rdo_nom_inc)
// y el nino demonio (qst_nino_inc). Sin includes.

const string RDO_VISION_TAG = "RDOveVerdad";

// A lo que ya da la fuente (normalmente ver invisibilidad) suma ultravision y Combate a ciegas, y lo marca para reconocerlo.
effect RDO_visionVerdadera( effect eBase );
effect RDO_visionVerdadera( effect eBase ) {
    effect e = EffectLinkEffects( eBase, EffectUltravision() );
    e = EffectLinkEffects( e, EffectBonusFeat( FEAT_BLIND_FIGHT ) ); // repite la tirada de ocultacion
    return TagEffect( e, RDO_VISION_TAG );
}

int RDO_veVerdad( object o );
int RDO_veVerdad( object o ) {
    // conjuro (186), poder psionico (14186), arco simple (16404)
    if( GetHasSpellEffect( 186, o ) || GetHasSpellEffect( 14186, o ) || GetHasSpellEffect( 16404, o ) )
        return TRUE;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_TRUESEEING || GetEffectTag( e ) == RDO_VISION_TAG )
            return TRUE;
        e = GetNextEffect( o );
    }
    int i; // objetos equipados con la propiedad (voto de pobreza, discipulo del dragon...)
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ ) {
        object oItem = GetItemInSlot( i, o );
        if( GetIsObjectValid( oItem ) && GetItemHasItemProperty( oItem, ITEM_PROPERTY_TRUE_SEEING ) )
            return TRUE;
    }
    return FALSE;
}
