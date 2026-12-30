// rdo_ia_paso - (12/2026) Cada segundo mientras esquiva un area caminando (lo agenda IA_pasos): vuelve a mirar el camino
// y, apenas esta despejado, va al ataque sin esperar al turno.
#include "rdo_ia_inc"

void main() {
    DeleteLocalInt( OBJECT_SELF, "RDOpasoP" );
    string sIA = GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" );
    int a = GetCurrentAction(), n = GetLocalInt( OBJECT_SELF, "RDOpasoN" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOpasoN", n );
    if( GetStringLeft( sIA, 6 ) != "rdo_ia" || GetIsDead( OBJECT_SELF ) || !GetCommandable() || n > 20 ||
        GetLocalInt( OBJECT_SELF, "RDOhuyo" ) || ( a != ACTION_MOVETOPOINT && a != ACTION_INVALID ) ) {
        DeleteLocalInt( OBJECT_SELF, "RDOpasoN" );
        return;
    }
    object o = GetLocalObject( OBJECT_SELF, "RDOpasoA" );
    if( !GetIsObjectValid( o ) || GetIsDead( o ) )
        o = IA_blanco();
    if( GetIsObjectValid( o ) && GetObjectSeen( o ) ) {
        if( IA_zona( o ) )
            return; // sigue esquivando (ya quedo agendado) o decidio esperar
    } else {
        location l = GetLocalLocation( OBJECT_SELF, "RDOpasoL" );
        if( IA_zonaBuscando( l ) )
            return;
        ClearAllActions();
        ActionMoveToLocation( l, TRUE );
        DeleteLocalInt( OBJECT_SELF, "RDOpasoN" );
        return;
    }
    DeleteLocalInt( OBJECT_SELF, "RDOpasoN" );
    DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" ); // camino despejado: que decida ya
    ClearAllActions();
    ExecuteScript( sIA, OBJECT_SELF );
}
