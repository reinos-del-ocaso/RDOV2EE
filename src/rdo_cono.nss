// rdo_cono - (1/2027) Cono antimagia (ojo central del beholder) sobre OBJECT_SELF, se renueva cada 2 s: saca los efectos
// magicos (buenos y malos), apaga las propiedades IPS de sus objetos y le deja fallo de conjuros 100% (x2_inc_spellhook
// ademas corta lo que salga de objetos). Lo repone rdo_cono_fin.
#include "IPS_inc"

void CONO_apagarItem( object item, object equiper ) {
    if( !IPS_Item_getIsAdept( item ) || GetLocalInt( item, IPS_Item_isDisabled_VN ) )
        return; // ya apagado (magia muerta u otro cono): no es de esta cuenta
    IPS_Item_disableProperties( item, equiper );
    int n = GetLocalInt( OBJECT_SELF, "RDOconoI" );
    SetLocalObject( OBJECT_SELF, "RDOconoI" + IntToString( n ), item );
    SetLocalInt( OBJECT_SELF, "RDOconoI", n + 1 );
}

// Lo que no es magia se queda: los efectos de reglas del modulo (velocidad, disciplina...) no tienen conjuro.
int CONO_esMagia( effect e ) {
    int d = GetEffectDurationType( e );
    if( d != DURATION_TYPE_TEMPORARY && d != DURATION_TYPE_PERMANENT )
        return FALSE;
    string s = GetEffectTag( e );
    if( s == "RDOrayo" || s == "RDOcono" )
        return TRUE;
    int t = GetEffectType( e );
    return GetEffectSpellId( e ) >= 0 || t == EFFECT_TYPE_PETRIFY || t == EFFECT_TYPE_CHARMED || t == EFFECT_TYPE_SLEEP ||
           t == EFFECT_TYPE_SLOW || t == EFFECT_TYPE_FRIGHTENED;
}

void main() {
    object o = OBJECT_SELF;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( CONO_esMagia( e ) )
            RemoveEffect( o, e );
        e = GetNextEffect( o );
    }
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ )
        CONO_apagarItem( GetItemInSlot( i, o ), o );
    object item = GetFirstItemInInventory( o );
    while( GetIsObjectValid( item ) ) {
        CONO_apagarItem( item, OBJECT_INVALID );
        item = GetNextItemInInventory( o );
    }
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY,
                         TagEffect( SupernaturalEffect( EffectSpellFailure( 100 ) ), "RDOcono" ), o, 2.6 );
    AssignCommand( GetModule(), DelayCommand( 2.7, ExecuteScript( "rdo_cono_fin", o ) ) );
}
