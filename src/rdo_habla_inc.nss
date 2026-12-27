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

// El gesto dura lo mismo que el ciclo, asi al cerrar la ventana se corta solo (sin borrar acciones del NPC).
void RDO_gestoCiclo( object npc, int nTok );
void RDO_gestoCiclo( object npc, int nTok ) {
    if( !GetIsObjectValid( npc ) || GetLocalInt( npc, "HABtok" ) != nTok || !RDO_hablando( npc ) || GetIsInCombat( npc ) || GetIsDead( npc ) )
        return;
    AssignCommand( npc, PlayAnimation( ANIMATION_LOOPING_TALK_NORMAL, 1.0, 2.0 ) );
    DelayCommand( 2.0, RDO_gestoCiclo( npc, nTok ) );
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
