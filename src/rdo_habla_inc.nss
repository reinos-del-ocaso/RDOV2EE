// (12/2026) Cuadro de conversacion abierto: el NPC hace el gesto de hablar (para que lo vean los demas) y los ciclos que
// llaman la atencion deben preguntar RDO_hablando antes de hablar o moverse. Se llama despues de NuiCreate.

// TRUE mientras el PJ con el que hablaba siga con esa ventana abierta y cerca.
int RDO_hablando( object npc );
int RDO_hablando( object npc ) {
    object pc = GetLocalObject( npc, "HABpc" );
    int nTok = GetLocalInt( npc, "HABtok" );
    return nTok != 0 && GetIsObjectValid( pc ) && GetArea( pc ) == GetArea( npc ) && GetDistanceBetween( pc, npc ) < 10.0
        && NuiFindWindow( pc, GetLocalString( npc, "HABven" ) ) == nTok;
}

// Mira cada 0,25 s si el cuadro sigue abierto: al cerrarlo (o alejarse) el gesto se corta en el momento, sin borrar las
// acciones del NPC. El gesto se repite cada 2 s (8 pasos).
void RDO_gestoCiclo( object npc, int nTok, int nPaso = 0 );
void RDO_gestoCiclo( object npc, int nTok, int nPaso = 0 ) {
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "HABtok" ) != nTok || GetIsInCombat( npc ) || GetIsDead( npc ) )
        return;
    if( !RDO_hablando( npc ) ) {
        DeleteLocalInt( npc, "HABtok" );
        if( GetCurrentAction( npc ) == ACTION_INVALID ) // si ya se esta yendo, no frenarlo
            AssignCommand( npc, PlayAnimation( ANIMATION_LOOPING_PAUSE, 1.0, 0.1 ) );
        return;
    }
    if( nPaso % 8 == 0 )
        AssignCommand( npc, PlayAnimation( ANIMATION_LOOPING_TALK_NORMAL, 1.0, 2.0 ) );
    DelayCommand( 0.25, RDO_gestoCiclo( npc, nTok, nPaso + 1 ) );
}

void RDO_gestoHablar( object npc, object pc, string sVentana );
void RDO_gestoHablar( object npc, object pc, string sVentana ) {
    int nTok = NuiFindWindow( pc, sVentana );
    if( nTok == 0 || !GetIsObjectValid( npc ) )
        return;
    SetLocalObject( npc, "HABpc", pc );
    SetLocalString( npc, "HABven", sVentana );
    SetLocalInt( npc, "HABtok", nTok );
    if( !GetIsInCombat( npc ) ) {
        AssignCommand( npc, ClearAllActions() );
        AssignCommand( npc, SetFacingPoint( GetPosition( pc ) ) );
    }
    DelayCommand( 0.2, RDO_gestoCiclo( npc, nTok ) );
}
