// rdo_ia_rastro - (12/2026) Despues de que lo atacan, la criatura no pierde al atacante aunque se haga invisible: 6 s lo
// ve seguro, otros 6 con 50% y otros 6 con 25%. Lo sigue y, cada vez que lo vuelve a encontrar, avisa a los suyos.
// Lo llaman los eventos de ataque, dano y conjuro (local RDOrastroDe); despues se llama solo cada segundo.
#include "rdo_ia_inc"

void main() {
    object oDe = GetLocalObject( OBJECT_SELF, "RDOrastroDe" );
    DeleteLocalObject( OBJECT_SELF, "RDOrastroDe" );
    string sIA = GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" );
    if( GetIsObjectValid( oDe ) ) { // lo acaban de atacar
        if( GetStringLeft( sIA, 6 ) != "rdo_ia" || !( GetIsPC( oDe ) || GetIsPC( GetMaster( oDe ) ) ) ||
            GetFactionEqual( oDe ) || IA_sinMente() )
            return;
        SetLocalObject( OBJECT_SELF, "RDOrastroA", oDe );
        SetLocalInt( OBJECT_SELF, "RDOrastroT", 0 ); // cada ataque vuelve a empezar la cuenta
        if( !GetLocalInt( OBJECT_SELF, "RDOrastroOn" ) ) {
            SetLocalInt( OBJECT_SELF, "RDOrastroOn", TRUE );
            DelayCommand( 0.1, ExecuteScript( "rdo_ia_rastro", OBJECT_SELF ) );
        }
        return;
    }
    object o = GetLocalObject( OBJECT_SELF, "RDOrastroA" );
    int t = GetLocalInt( OBJECT_SELF, "RDOrastroT" ), bFase = t % 6 == 0;
    if( !GetIsObjectValid( o ) || GetIsDead( o ) || GetIsDead( OBJECT_SELF ) || GetArea( o ) != GetArea( OBJECT_SELF ) ||
        GetLocalInt( OBJECT_SELF, "RDOhuyo" ) || t >= 18 ||
        ( bFase && Random( 100 ) >= ( t == 0 ? 100 : t == 6 ? 50 : 25 ) ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOrastroOn" );
        return;
    }
    SetLocalInt( OBJECT_SELF, "RDOrastroT", t + 1 );
    DelayCommand( 1.0, ExecuteScript( "rdo_ia_rastro", OBJECT_SELF ) );
    if( bFase ) {
        ApplyEffectToObject( DURATION_TYPE_TEMPORARY, SupernaturalEffect( EffectSeeInvisible() ), OBJECT_SELF, 6.0 );
        SetLocalObject( OBJECT_SELF, "RDOavisoA", o );
        ExecuteScript( "rdo_ia_aviso", OBJECT_SELF );
    }
    int a = GetCurrentAction();
    if( !GetCommandable() || a == ACTION_CASTSPELL || GetLocalInt( OBJECT_SELF, "RDOpasoP" ) ) // o esquivando un area
        return;
    if( GetObjectSeen( o ) ) {
        if( a != ACTION_ATTACKOBJECT ) {
            DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" );
            ExecuteScript( sIA, OBJECT_SELF );
        }
        return;
    }
    location l = GetLocation( o ); // escondido de otra forma: va a donde esta
    SetLocalInt( OBJECT_SELF, "RDOvisto", TRUE );
    SetLocalLocation( OBJECT_SELF, "RDOvistoLoc", l );
    if( IA_zonaBuscando( l ) )
        return;
    ClearAllActions();
    if( GetDistanceToObject( o ) > 3.0 )
        ActionMoveToLocation( l, TRUE );
    ActionAttack( o );
}
