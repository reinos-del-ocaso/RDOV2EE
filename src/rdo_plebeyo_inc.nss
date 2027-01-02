// (12/2026) Los plebeyos (solo clase Commoner) no pelean: al ver un enemigo gritan y huyen, y cuando
// pasa el peligro vuelven a su sitio. Con la variable local RDOvaliente = 1 la criatura queda como antes.
// Lo llama la IA de combate (j_inc_generic_ai, AI_AttemptMoraleFlee).

// TRUE si la criatura es un plebeyo y está huyendo de oEnemigo (no debe hacer nada más)
int RDO_plebeyoHuye( object oEnemigo );

int RDO_esPlebeyo( object o ) {
    return GetClassByPosition( 1, o ) == CLASS_TYPE_COMMONER
        && GetClassByPosition( 2, o ) == CLASS_TYPE_INVALID
        && !GetIsPC( o ) && !GetIsDMPossessed( o )
        && !GetIsObjectValid( GetMaster( o ) )
        && !GetLocalInt( o, "merc" )
        && !GetLocalInt( o, "RDOvaliente" );
}

// Cuando ya no hay enemigos a la vista ni al oído, vuelve a donde estaba
void RDO_plebeyoVuelve() {
    if( GetIsDead( OBJECT_SELF ) )
        return;
    object oEnemigo = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                          CREATURE_TYPE_IS_ALIVE, TRUE );
    if( GetIsObjectValid( oEnemigo ) && ( GetObjectSeen( oEnemigo ) || GetObjectHeard( oEnemigo ) ) ) {
        DelayCommand( 12.0, RDO_plebeyoVuelve() );
        return;
    }
    DeleteLocalInt( OBJECT_SELF, "RDOhuyendo" );
    ClearAllActions();
    ActionMoveToLocation( GetLocalLocation( OBJECT_SELF, "RDOhogar" ) );
}

int RDO_plebeyoHuye( object oEnemigo ) {
    if( !RDO_esPlebeyo( OBJECT_SELF ) || !GetIsObjectValid( oEnemigo ) || GetIsDead( oEnemigo ) )
        return FALSE;

    if( !GetLocalInt( OBJECT_SELF, "RDOhuyendo" ) ) {
        SetLocalInt( OBJECT_SELF, "RDOhuyendo", TRUE );
        SetLocalLocation( OBJECT_SELF, "RDOhogar", GetLocation( OBJECT_SELF ) );
        DelayCommand( 18.0, RDO_plebeyoVuelve() );

        string sGrito;
        switch( Random( 5 ) ) {
            case 0: sGrito = "¡Socorro!"; break;
            case 1: sGrito = "¡Auxilio! ¡Guardias!"; break;
            case 2: sGrito = "¡Corran! ¡Corran!"; break;
            case 3: sGrito = "¡No me hagas daño!"; break;
            default: sGrito = "¡Aaaah! ¡Que alguien ayude!"; break;
        }
        SpeakString( sGrito );
        PlayVoiceChat( VOICE_CHAT_HELP );
    }

    ClearAllActions();
    ActionMoveAwayFromObject( oEnemigo, TRUE, 40.0 );
    return TRUE;
}
