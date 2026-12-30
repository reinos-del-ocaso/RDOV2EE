// rdo_ia_rastro - (12/2026) Despues de que lo atacan, la criatura no pierde enseguida al atacante aunque se haga invisible:
// 3 s lo sigue seguro, otros 3 con 50% y otros 3 con 25%. Mientras lo tenga pegado (3 m) no lo pierde, y solo el de melee
// avisa a los suyos; los de rango que no lo ven lo pierden si no hay otro de su grupo a melee con el.
// Lo llaman los eventos de ataque, dano y conjuro (local RDOrastroDe) y el aviso; despues se llama solo cada medio segundo.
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
        SetLocalInt( OBJECT_SELF, "RDOrastroT", 0 ); // cada ataque vuelve a empezar la cuenta (en medios segundos)
        DeleteLocalInt( OBJECT_SELF, "RDOrastroAli" );
        if( !GetLocalInt( OBJECT_SELF, "RDOrastroOn" ) ) {
            SetLocalInt( OBJECT_SELF, "RDOrastroOn", TRUE );
            DelayCommand( 0.1, ExecuteScript( "rdo_ia_rastro", OBJECT_SELF ) );
        }
        return;
    }
    object o = GetLocalObject( OBJECT_SELF, "RDOrastroA" );
    int t = GetLocalInt( OBJECT_SELF, "RDOrastroT" ), bFase = t % 6 == 0; // se revisa cada 3 s (dos veces por ronda)
    int bAliado = GetLocalInt( OBJECT_SELF, "RDOrastroAli" ); // solo le avisaron: lo sigue 3 s
    float d = GetDistanceBetween( OBJECT_SELF, o );
    int bPegado = GetIsObjectValid( o ) && GetArea( o ) == GetArea( OBJECT_SELF ) && d <= 3.0;
    if( bFase && bPegado ) { // lo tiene al lado: lo encontro, vuelve a empezar y avisa
        t = 0;
        bAliado = FALSE;
        DeleteLocalInt( OBJECT_SELF, "RDOrastroAli" );
    }
    if( !GetIsObjectValid( o ) || GetIsDead( o ) || GetIsDead( OBJECT_SELF ) || GetArea( o ) != GetArea( OBJECT_SELF ) ||
        GetLocalInt( OBJECT_SELF, "RDOhuyo" ) || t >= ( bAliado ? 6 : 18 ) ||
        ( bFase && Random( 100 ) >= ( t == 0 ? 100 : t == 6 ? 50 : 25 ) ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOrastroOn" );
        if( GetIsObjectValid( o ) && GetArea( o ) == GetArea( OBJECT_SELF ) && !GetIsDead( OBJECT_SELF ) &&
            !GetLocalInt( OBJECT_SELF, "RDOhuyo" ) && !GetObjectSeen( o ) ) // se le acabo la pista: a buscarlo
            IA_rastrear( o, GetLocation( OBJECT_SELF ) );
        return;
    }
    int bRango = IA_deRango( OBJECT_SELF );
    // de rango, sin verlo y sin nadie del grupo encima: pierde el blanco (le queda ir a buscarlo)
    if( bRango && !bPegado && !GetObjectSeen( o ) && !IA_hayMelee( o ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOrastroOn" );
        DeleteLocalObject( OBJECT_SELF, "RDOinv" );
        if( GetAttackTarget() == o )
            ClearAllActions();
        IA_rastrear( o, GetLocation( OBJECT_SELF ) );
        return;
    }
    SetLocalInt( OBJECT_SELF, "RDOrastroT", t + 1 );
    DelayCommand( 0.5, ExecuteScript( "rdo_ia_rastro", OBJECT_SELF ) );
    if( bFase && bPegado && !bRango ) { // solo el que lo tiene a melee llama y dice donde esta
        IA_pedirAyuda();
        SetLocalObject( OBJECT_SELF, "RDOavisoA", o );
        ExecuteScript( "rdo_ia_aviso", OBJECT_SELF );
    }
    int a = GetCurrentAction();
    if( !GetCommandable() || a == ACTION_CASTSPELL || GetLocalInt( OBJECT_SELF, "RDOpasoP" ) ) // o esquivando un area
        return;
    // apenas lo tiene a tiro (pegado, o a cualquier distancia si es de rango) ataca ya, sin esperar al turno
    int bTiro = bPegado || bRango;
    if( a == ACTION_ATTACKOBJECT )
        return;
    if( bTiro ) {
        DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" );
        ClearAllActions();
        ActionAttack( o );
        return;
    }
    if( GetObjectSeen( o ) ) {
        if( bFase || a == ACTION_INVALID ) {
            DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" );
            ExecuteScript( sIA, OBJECT_SELF );
        }
        return;
    }
    if( !bFase ) // va a donde lo ubico en la ultima revision, no lo sigue paso a paso
        return;
    location l = GetLocation( o ); // escondido de otra forma: va a donde esta
    SetLocalInt( OBJECT_SELF, "RDOvisto", TRUE );
    SetLocalLocation( OBJECT_SELF, "RDOvistoLoc", l );
    if( a == ACTION_MOVETOPOINT && GetDistanceBetweenLocations( l, GetLocalLocation( OBJECT_SELF, "RDOrastroL" ) ) <= 2.0 )
        return; // ya va para ahi
    if( IA_zonaBuscando( l ) )
        return;
    SetLocalLocation( OBJECT_SELF, "RDOrastroL", l );
    ClearAllActions();
    ActionMoveToLocation( l, TRUE );
}
