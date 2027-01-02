// rdo_amagia_inc - (1/2027) Anular la magia de una criatura SIN quitarsela (cono del beholder; reutilizable, p. ej.
// zonas de magia muerta). Los efectos magicos se sacan y cada uno queda esperando (con su creador, conjuro, nivel de
// lanzador, tag y duracion restante) para volver; el tiempo corre igual mientras esta apagado, como en mesa. Apaga las
// propiedades IPS de sus objetos (las repone rdo_cono_fin) y deja fallo de conjuros 100% con tag "RDOcono".
// Uso: RDO_antimagia(o). El que muere debe subir "RDOconoGen" (ya lo hace fugue) para que no le vuelvan.
#include "IPS_inc"
#include "rdo_cono_inc"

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

// espera a que salga del cono y lo vuelve a poner. La muerte (fugue sube "RDOconoGen") lo descarta.
void CONO_esperar( effect e, int nDur, float fResta, int nGen ) {
    object o = OBJECT_SELF;
    if( GetIsDead( o ) || GetLocalInt( o, "RDOconoGen" ) != nGen || ( nDur == DURATION_TYPE_TEMPORARY && fResta <= 0.0 ) )
        return;
    if( RDO_bajoCono( o ) ) {
        DelayCommand( 0.5, CONO_esperar( e, nDur, fResta - 0.5, nGen ) );
        return;
    }
    ApplyEffectToObject( nDur, e, o, fResta );
}

// una parte del efecto con sus datos originales
effect CONO_copia( effect e ) {
    effect c = SetEffectCreator( e, GetEffectCreator( e ) );
    c = SetEffectCasterLevel( c, GetEffectCasterLevel( e ) );
    return SetEffectSpellId( c, GetEffectSpellId( e ) );
}

// saca un efecto magico por vez (con todo lo que tenga enlazado) y lo deja en espera
void CONO_apagarEfectos( object o ) {
    string sVistos = "|";
    int nGen = GetLocalInt( o, "RDOconoGen" ), n;
    for( n = 0; n < 60; n++ ) {
        effect e = GetFirstEffect( o );
        while( GetIsEffectValid( e ) &&
               ( !CONO_esMagia( e ) || GetEffectTag( e ) == "RDOcono" ||
                 ( GetEffectType( e ) == EFFECT_TYPE_DOMINATED && !GetIsPC( o ) ) || // invocados y hordas: no se sueltan FindSubString( sVistos, "|" + GetEffectLinkId( e ) + "|" ) >= 0 ) )
            e = GetNextEffect( o );
        if( !GetIsEffectValid( e ) )
            return;
        string sLink = GetEffectLinkId( e ), sTag = GetEffectTag( e );
        sVistos += sLink + "|";
        int nDur = GetEffectDurationType( e );
        float fResta = IntToFloat( GetEffectDurationRemaining( e ) );
        effect eTodo, eParte = GetFirstEffect( o ), ePrimero = e;
        int bHay = FALSE;
        while( GetIsEffectValid( eParte ) ) {
            if( GetEffectLinkId( eParte ) == sLink ) {
                eTodo = bHay ? EffectLinkEffects( CONO_copia( eParte ), eTodo ) : CONO_copia( eParte );
                bHay = TRUE;
                ePrimero = eParte;
            }
            eParte = GetNextEffect( o );
        }
        if( sTag != "" )
            eTodo = TagEffect( eTodo, sTag );
        RemoveEffect( o, ePrimero );
        AssignCommand( o, DelayCommand( 0.5, CONO_esperar( eTodo, nDur, fResta - 0.5, nGen ) ) );
    }
}

// Anula la magia de o durante fDura segundos. Para mantenerlo (una zona, una mirada) se vuelve a llamar antes de
// que venza; al dejar de llamarla vuelve todo solo. RDO_bajoCono(o) dice si esta anulado.
void RDO_antimagia( object o, float fDura = 2.6 ) {
    // un invocado se esfuma mientras dure (como en mesa) y vuelve al salir; si tiene resistencia, hay que vencerla
    int bInvocado = GetLocalInt( o, "RDOinvocado" );
    if( bInvocado && !RDO_bajoCono( o ) && GetSpellResistance( o ) > 0 ) {
        if( GetLocalInt( o, "RDOconoResiste" ) )
            return;
        if( d20() + 13 < GetSpellResistance( o ) ) { // nivel de lanzador 13, el del beholder
            SetLocalInt( o, "RDOconoResiste", TRUE );
            AssignCommand( o, DelayCommand( 6.0, DeleteLocalInt( o, "RDOconoResiste" ) ) );
            return;
        }
    }
    // el fallo anterior del cono se cambia por uno nuevo
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOcono" )
            RemoveEffect( o, e );
        e = GetNextEffect( o );
    }
    CONO_apagarEfectos( o );
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ )
        CONO_apagarItem( GetItemInSlot( i, o ), o );
    object item = GetFirstItemInInventory( o );
    while( GetIsObjectValid( item ) ) {
        CONO_apagarItem( item, OBJECT_INVALID );
        item = GetNextItemInInventory( o );
    }
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY,
                         TagEffect( SupernaturalEffect( EffectSpellFailure( 100 ) ), "RDOcono" ), o, fDura );
    if( bInvocado ) {
        effect eFuera = EffectLinkEffects( EffectCutsceneParalyze(), EffectVisualEffect( VFX_DUR_CUTSCENE_INVISIBILITY ) );
        eFuera = EffectLinkEffects( EffectCutsceneGhost(), eFuera );
        ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( SupernaturalEffect( eFuera ), "RDOcono" ), o, fDura );
    }
    AssignCommand( GetModule(), DelayCommand( fDura + 0.1, ExecuteScript( "rdo_cono_fin", o ) ) );
}
