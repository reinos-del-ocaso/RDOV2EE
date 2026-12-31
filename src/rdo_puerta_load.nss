// (12/2026) Al arrancar: las puertas que se autotraban (sc_autolockdoor) avisan cuando un PJ las destraba (rdo_puerta_dest).
void PUERTA_area( object area ) {
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR && GetEventScript( o, EVENT_SCRIPT_DOOR_ON_OPEN ) == "sc_autolockdoor"
            && GetEventScript( o, EVENT_SCRIPT_DOOR_ON_UNLOCK ) == "" )
            SetEventScript( o, EVENT_SCRIPT_DOOR_ON_UNLOCK, "rdo_puerta_dest" );
        o = GetNextObjectInArea( area );
    }
}

void main() {
    object area = GetFirstArea();
    while( GetIsObjectValid( area ) ) {
        DelayCommand( 1.0, PUERTA_area( area ) ); // un área por vez, para no agotar instrucciones
        area = GetNextArea();
    }
}
