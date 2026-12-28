// (12/2026) Las criaturas del RandomSpawn no se quedan quietas: cada encuentro camina junto, de a poco, hacia un punto al azar, descansa
// un rato y vuelve a caminar, sin alejarse mas de RSV_RADIO de donde aparecio. Mientras descansan, los humanoides hablan y gesticulan.
// Lo llama RS_onHeartbeat (cada 6 s por criatura, solo si hay jugadores en el area). El numero de encuentro lo pone RSV_agrupar.
// No se usa en ningun evento de mision (RSV_permitida), salvo los bandidos comunes de la entrega de la carta (area con QSTmsjCarta);
// el grupo del jefe de esa mision tiene su propio movimiento (QST_msjCruzarEmboscada).
// Variables. Criatura: RSVg (numero de encuentro), RSVpaso (ultimo tramo que ya camino). Area: RSVn (cuantos encuentros), RSVc_<x_y> (numero del
// encuentro creado en ese punto) y, por encuentro: RSVh<n> (donde aparecio), RSVd<n> (destino), RSVt<n> (numero de tramo), RSVf<n> (hora en que
// se decide de nuevo), RSVa<n> (rumbo), RSVq<n> (1 si le toca descansar).

const float RSV_RADIO     = 20.0; // metros
const int   RSV_CAMINAR   = 14;   // segundos por tramo
const int   RSV_DESCANSO  = 12;   // descanso minimo; se le suman de 0 a RSV_DESCANSO_MAS
const int   RSV_DESCANSO_MAS = 18;
const int   RSV_GESTO     = 50;   // % de que un humanoide haga un gesto en cada pulso de descanso

// Al crearla (RS_marcarCriatura): todas las que salen del mismo punto son un encuentro.
void RSV_agrupar( object area, object criatura, location lugar );
void RSV_agrupar( object area, object criatura, location lugar ) {
    vector v = GetPositionFromLocation( lugar );
    string sClave = "RSVc_" + FloatToString( v.x, 0, 1 ) + "_" + FloatToString( v.y, 0, 1 );
    int n = GetLocalInt( area, sClave );
    if( n == 0 || GetDistanceBetweenLocations( GetLocalLocation( area, "RSVh" + IntToString( n ) ), lugar ) != 0.0 ) {
        n = GetLocalInt( area, "RSVn" ) % 500 + 1;
        SetLocalInt( area, "RSVn", n );
        SetLocalInt( area, sClave, n );
        SetLocalLocation( area, "RSVh" + IntToString( n ), lugar );
        DeleteLocalInt( area, "RSVf" + IntToString( n ) );
        SetLocalInt( area, "RSVa" + IntToString( n ), Random( 360 ) );
    }
    SetLocalInt( criatura, "RSVg", n );
}

// Las que tienen que quedarse donde estan
int RSV_permitida( object area );
int RSV_permitida( object area ) {
    if( GetLocalInt( OBJECT_SELF, "RSVg" ) == 0 || GetLocalString( OBJECT_SELF, "QSTmiembro" ) != "" || GetLocalString( OBJECT_SELF, "QSTid" ) != "" )
        return FALSE;
    if( GetLocalInt( area, "QSTmsjCarta" ) )
        return TRUE;
    return !GetLocalInt( OBJECT_SELF, "QSTextra" ) && !GetLocalInt( OBJECT_SELF, "RSice" ) // RSice: puesta por un DM (RS_isCleanExempt_VN)
        && GetLocalString( area, "QSTid" ) == "" && GetLocalString( area, "TABid" ) == "" && GetLocalString( area, "QSTcaza" ) == ""
        && !GetLocalInt( area, "QSTcazaAlt" ) && GetLocalString( area, "QSTescDest" ) == "" && !GetLocalInt( area, "QSTescApag" )
        && !GetLocalInt( area, "ARNactivo" ) && !GetIsObjectValid( GetLocalObject( area, "NINnino" ) )
        && !GetIsObjectValid( GetLocalObject( area, "MERlider" ) ) && !GetIsObjectValid( GetLocalObject( area, "ASEherido" ) );
}

int RSV_ahora();
int RSV_ahora() { // segundos de juego; vuelve a cero cada mes
    return ( GetCalendarDay() * 24 + GetTimeHour() ) * FloatToInt( HoursToSeconds( 1 ) ) + GetTimeMinute() * 60 + GetTimeSecond();
}

int RSV_esHumanoide();
int RSV_esHumanoide() {
    switch( GetRacialType( OBJECT_SELF ) ) {
        case RACIAL_TYPE_DWARF: case RACIAL_TYPE_ELF: case RACIAL_TYPE_GNOME: case RACIAL_TYPE_HALFLING: case RACIAL_TYPE_HALFELF:
        case RACIAL_TYPE_HALFORC: case RACIAL_TYPE_HUMAN: case RACIAL_TYPE_HUMANOID_GOBLINOID: case RACIAL_TYPE_HUMANOID_MONSTROUS:
        case RACIAL_TYPE_HUMANOID_ORC: case RACIAL_TYPE_HUMANOID_REPTILIAN: case RACIAL_TYPE_GIANT:
            return TRUE;
    }
    return FALSE;
}

// Nuevo destino del encuentro, a la vista desde donde esta la criatura. FALSE si no encontro.
int RSV_sortear( object area, string g );
int RSV_sortear( object area, string g ) {
    location lCasa = GetLocalLocation( area, "RSVh" + g );
    vector vYo = GetPosition( OBJECT_SELF );
    int bInterior = GetIsAreaInterior( area );
    int nRumbo = GetLocalInt( area, "RSVa" + g );
    int i;
    for( i = 0; i < 4; i++ ) {
        int nProbar = nRumbo + ( Random( 91 ) - 45 ) + i * 90; // sigue mas o menos para el mismo lado
        float fLargo = bInterior ? 4.0 + IntToFloat( Random( 4 ) ) : 8.0 + IntToFloat( Random( 7 ) );
        vector v = vYo + AngleToVector( IntToFloat( nProbar % 360 ) ) * fLargo;
        if( v.x < 3.0 || v.y < 3.0 || v.x > IntToFloat( GetAreaSize( AREA_WIDTH, area ) * 10 - 3 ) || v.y > IntToFloat( GetAreaSize( AREA_HEIGHT, area ) * 10 - 3 ) )
            continue;
        location l = Location( area, v, 0.0 );
        float fZ = GetGroundHeight( l );
        if( fZ < vYo.z - 4.0 || fZ > vYo.z + 4.0 )
            continue; // sin suelo o demasiado desnivel
        v.z = fZ;
        l = Location( area, v, 0.0 );
        if( GetDistanceBetweenLocations( l, lCasa ) > RSV_RADIO && GetDistanceBetweenLocations( l, lCasa ) > GetDistanceBetweenLocations( GetLocation( OBJECT_SELF ), lCasa ) )
            continue; // se alejaria demasiado: prueba otro rumbo
        if( !LineOfSightVector( vYo + Vector( 0.0, 0.0, 1.0 ), v + Vector( 0.0, 0.0, 1.0 ) ) )
            continue;
        SetLocalInt( area, "RSVa" + g, nProbar % 360 );
        SetLocalLocation( area, "RSVd" + g, l );
        return TRUE;
    }
    return FALSE;
}

void RSV_gesto();
void RSV_gesto() {
    object oOtro = GetNearestObjectByTag( GetTag( OBJECT_SELF ) );
    if( GetIsObjectValid( oOtro ) && !GetIsDead( oOtro ) && GetLocalInt( oOtro, "RSVg" ) == GetLocalInt( OBJECT_SELF, "RSVg" ) && GetDistanceToObject( oOtro ) <= 6.0 ) {
        SetFacingPoint( GetPosition( oOtro ) );
        switch( Random( 5 ) ) {
            case 0: ActionPlayAnimation( ANIMATION_LOOPING_TALK_FORCEFUL, 1.0, 4.0 ); return;
            case 1: ActionPlayAnimation( ANIMATION_LOOPING_TALK_LAUGHING, 1.0, 3.0 ); return;
            case 2: ActionPlayAnimation( ANIMATION_LOOPING_LISTEN, 1.0, 4.0 ); return;
        }
        ActionPlayAnimation( ANIMATION_LOOPING_TALK_NORMAL, 1.0, 5.0 );
        return;
    }
    switch( Random( 4 ) ) {
        case 0: ActionPlayAnimation( ANIMATION_LOOPING_LOOK_FAR, 1.0, 4.0 ); return;
        case 1: ActionPlayAnimation( ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD ); return;
        case 2: ActionPlayAnimation( ANIMATION_FIREFORGET_PAUSE_BORED ); return;
    }
    ActionPlayAnimation( ANIMATION_FIREFORGET_HEAD_TURN_LEFT );
}

void RSV_pulso();
void RSV_pulso() {
    object area = GetArea( OBJECT_SELF );
    if( !RSV_permitida( area ) || GetIsDead( OBJECT_SELF ) || IsInConversation( OBJECT_SELF ) || GetIsDMPossessed( OBJECT_SELF )
        || GetIsObjectValid( GetMaster( OBJECT_SELF ) ) || GetPlotFlag( OBJECT_SELF ) || !GetCommandable( OBJECT_SELF )
        || GetCurrentAction( OBJECT_SELF ) != ACTION_INVALID
        || GetIsObjectValid( GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN ) ) )
        return;
    string g = IntToString( GetLocalInt( OBJECT_SELF, "RSVg" ) );
    int nAhora = RSV_ahora();
    int nFin = GetLocalInt( area, "RSVf" + g );
    if( nAhora >= nFin || nFin - nAhora > 120 ) { // la primera criatura del encuentro que llega aca decide por todas
        if( !GetLocalInt( area, "RSVq" + g ) && RSV_sortear( area, g ) ) {
            SetLocalInt( area, "RSVt" + g, GetLocalInt( area, "RSVt" + g ) + 1 );
            SetLocalInt( area, "RSVq" + g, TRUE );
            SetLocalInt( area, "RSVf" + g, nAhora + RSV_CAMINAR );
        }
        else {
            DeleteLocalInt( area, "RSVq" + g );
            SetLocalInt( area, "RSVf" + g, nAhora + RSV_DESCANSO + Random( RSV_DESCANSO_MAS + 1 ) );
        }
    }
    int nTramo = GetLocalInt( area, "RSVt" + g );
    if( GetLocalInt( area, "RSVq" + g ) && nTramo != GetLocalInt( OBJECT_SELF, "RSVpaso" ) ) {
        SetLocalInt( OBJECT_SELF, "RSVpaso", nTramo );
        location lDest = GetLocalLocation( area, "RSVd" + g );
        vector v = GetPositionFromLocation( lDest ) + AngleToVector( IntToFloat( Random( 360 ) ) ) * ( 0.5 + IntToFloat( Random( 25 ) ) / 10.0 ); // no todas al mismo punto
        ClearAllActions();
        ActionWait( IntToFloat( Random( 20 ) ) / 10.0 ); // no arrancan todas a la vez
        ActionMoveToLocation( Location( area, v, 0.0 ), FALSE );
        return;
    }
    if( RSV_esHumanoide() && Random( 100 ) < RSV_GESTO )
        RSV_gesto();
}
