// rdo_ia_salir - (12/2026) Lo llama nw_c2_default6 cuando el dano viene de un area (AOE): sale de ahi en el momento,
// sin esperar a su turno y con cualquier IA. Si el area no estaba anotada (rdo_ia_zona no conoce ese conjuro) la anota,
// para que despues la rodee. Deja RDOsaliendo = TRUE si se movio.
#include "rdo_ia_inc"

void main() {
    DeleteLocalInt( OBJECT_SELF, "RDOsaliendo" );
    object oAoe = GetLocalObject( OBJECT_SELF, "RDOaoe" ), oArea = GetArea( OBJECT_SELF );
    if( !GetIsObjectValid( oAoe ) || IA_sinMente() || !GetCommandable() || GetIsDead( OBJECT_SELF ) ||
        GetCurrentAction() == ACTION_CASTSPELL || GetAreaOfEffectCreator( oAoe ) == OBJECT_SELF ||
        GetStringLeft( GetTag( oAoe ), 7 ) == "VFX_MOB" ) // las auras se mueven con su duenio
        return;
    int i, n = GetLocalInt( oArea, "RDOzN" );
    for( i = 0; i < n; i++ )
        if( GetLocalObject( oArea, "RDOzO" + IntToString( i ) ) == oAoe )
            break;
    if( i == n ) {
        for( i = 0; i < n && i < 8; i++ ) // un lugar libre
            if( !GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + IntToString( i ) ) ) )
                break;
        if( i == 8 )
            i = 0;
        string k = IntToString( i );
        SetLocalLocation( oArea, "RDOzL" + k, GetLocation( oAoe ) );
        SetLocalFloat( oArea, "RDOzR" + k, 6.0 );
        SetLocalObject( oArea, "RDOzO" + k, oAoe );
        SetLocalInt( oArea, "RDOzT" + k, 0 );
        SetLocalInt( oArea, "RDOzS" + k, 0 );
        SetLocalFloat( oArea, "RDOzW" + k, 0.0 );
        SetLocalFloat( oArea, "RDOzF" + k, 0.0 );
        if( i >= n )
            SetLocalInt( oArea, "RDOzN", i + 1 );
    }
    string k = IntToString( i );
    if( IA_leDaIgual( GetLocalInt( oArea, "RDOzT" + k ), GetLocalInt( oArea, "RDOzS" + k ) ) )
        return;
    // si ya decidio cruzar y esta pegandole a alguien, sigue mientras le quede mas de media vida
    object oBlanco = GetAttackTarget();
    if( IA_decidido( i ) == 2 && GetIsObjectValid( oBlanco ) && GetDistanceToObject( oBlanco ) <= 3.0 &&
        2 * GetCurrentHitPoints() > GetMaxHitPoints() )
        return;
    if( !GetIsObjectValid( oBlanco ) )
        oBlanco = IA_blanco();
    int bVe = GetIsObjectValid( oBlanco ) && GetObjectSeen( oBlanco ); // sale hacia donde va el que persigue
    vector a = GetPosition( OBJECT_SELF ), c = GetPositionFromLocation( GetLocalLocation( oArea, "RDOzL" + k ) ), v, p;
    if( bVe )
        p = IA_dondeVa( oBlanco );
    c.z = a.z;
    if( GetLocalFloat( oArea, "RDOzW" + k ) > 0.0 ) { // pared: por la cara mas cercana
        vector f = Vector( GetLocalFloat( oArea, "RDOzX" + k ), GetLocalFloat( oArea, "RDOzY" + k ), 0.0 );
        float ax = ( a.x - c.x ) * f.x + ( a.y - c.y ) * f.y;
        float s = bVe ? ( p.x - c.x ) * f.x + ( p.y - c.y ) * f.y : ax;
        v = a + f * ( ( s < 0.0 ? -1.0 : 1.0 ) * ( GetLocalFloat( oArea, "RDOzF" + k ) + 2.0 ) - ax );
    } else {
        vector u = a - c;
        u = VectorMagnitude( u ) < 0.1 ? AngleToVector( IntToFloat( Random( 360 ) ) ) : VectorNormalize( u );
        float r = GetLocalFloat( oArea, "RDOzR" + k );
        v = bVe ? IA_salida( a, c, r, p ) : c + u * ( r + 2.0 );
    }
    ClearAllActions( TRUE );
    ActionMoveToLocation( Location( oArea, v, GetFacing( OBJECT_SELF ) ), TRUE );
    // que el turno siguiente no le corte la salida
    int s = GetLocalInt( OBJECT_SELF, "RDOiaSeq" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOiaSeq", s );
    SetLocalInt( OBJECT_SELF, "RDOiaEsp", s );
    DelayCommand( 4.0, IA_soltar( s ) );
    SetLocalInt( OBJECT_SELF, "RDOsaliendo", TRUE );
    SetLocalLocation( OBJECT_SELF, "RDOpasoL", GetLocation( OBJECT_SELF ) );
    IA_pasos( oBlanco );
}
