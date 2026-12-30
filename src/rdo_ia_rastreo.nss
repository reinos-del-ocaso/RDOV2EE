// rdo_ia_rastreo - (12/2026) Busqueda de un jugador perdido (lo arranca IA_rastrear): cada 3 s, durante 30 s, corre en una
// direccion al azar; si lo oye (Escuchar contra Moverse en silencio, -1 cada 3 m) corre hacia donde esta, y si llega a
// 3 m lo ataca aunque no lo vea.
#include "rdo_ia_inc"

void main() {
    object o = GetLocalObject( OBJECT_SELF, "RDObuscaA" );
    int t = GetLocalInt( OBJECT_SELF, "RDObuscaT" );
    // si lo vuelven a atacar manda rdo_ia_rastro, que al perderlo arranca la busqueda de nuevo
    if( t >= 10 || !GetIsObjectValid( o ) || GetIsDead( o ) || GetIsDead( OBJECT_SELF ) ||
        GetArea( o ) != GetArea( OBJECT_SELF ) || GetLocalInt( OBJECT_SELF, "RDOhuyo" ) ||
        GetLocalInt( OBJECT_SELF, "RDOrastroOn" ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDObusca" );
        return;
    }
    float d = GetDistanceBetween( OBJECT_SELF, o );
    if( GetObjectSeen( o ) ) { // lo encontro: decide como siempre
        DeleteLocalInt( OBJECT_SELF, "RDObusca" );
        DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" );
        ExecuteScript( GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" ), OBJECT_SELF );
        return;
    }
    SetLocalInt( OBJECT_SELF, "RDObuscaT", t + 1 );
    int a = GetCurrentAction();
    int bLibre = GetCommandable() && a != ACTION_CASTSPELL && a != ACTION_ATTACKOBJECT &&
                 !GetLocalInt( OBJECT_SELF, "RDOpasoP" );
    if( bLibre && d <= 3.0 ) { // se lo topo: ataca (y rdo_ia_rastro lo sigue como a cualquiera)
        DeleteLocalInt( OBJECT_SELF, "RDObusca" );
        ClearAllActions();
        ActionAttack( o );
        SetLocalObject( OBJECT_SELF, "RDOrastroDe", o );
        ExecuteScript( "rdo_ia_rastro", OBJECT_SELF );
        return;
    }
    DelayCommand( 3.0, ExecuteScript( "rdo_ia_rastreo", OBJECT_SELF ) );
    if( !bLibre )
        return;
    int nDC = GetActionMode( o, ACTION_MODE_STEALTH ) ? d20() + GetSkillRank( SKILL_MOVE_SILENTLY, o ) : 10;
    int bOye = d <= 20.0 && d20() + GetSkillRank( SKILL_LISTEN ) >= nDC + FloatToInt( d / 3.0 );
    vector v;
    if( bOye )
        v = GetPosition( o );
    else {
        float fDir = IntToFloat( Random( 360 ) );
        v = GetPositionFromLocation( GetLocalLocation( OBJECT_SELF, "RDObuscaL" ) ) +
            AngleToVector( fDir ) * IntToFloat( 4 + Random( 9 ) );
    }
    location l = Location( GetArea( OBJECT_SELF ), v, GetFacing( OBJECT_SELF ) );
    if( IA_zonaBuscando( l ) )
        return;
    ClearAllActions();
    ActionMoveToLocation( l, TRUE );
}
