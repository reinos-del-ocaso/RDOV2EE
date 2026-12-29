// rdo_trabado - (12/2026) lo llama nw_c2_defaultb: el de cuerpo a cuerpo que quedo inmovilizado sin nadie a mano
// vuelve a decidir (j_inc_generic_ai elige el arma a distancia).
void main() {
    if( GetIsDead( OBJECT_SELF ) || GetLocalInt( OBJECT_SELF, "AI_TOGGLE" ) )
        return;
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) && GetEffectType( e ) != EFFECT_TYPE_ENTANGLE && GetEffectType( e ) != EFFECT_TYPE_CUTSCENEIMMOBILIZE )
        e = GetNextEffect( OBJECT_SELF );
    if( !GetIsEffectValid( e ) )
        return;
    object oCerca = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    if( !GetIsObjectValid( oCerca ) || GetDistanceToObject( oCerca ) <= 4.0 )
        return;
    ClearAllActions( TRUE );
    ExecuteScript( "nw_c2_default3", OBJECT_SELF );
}
