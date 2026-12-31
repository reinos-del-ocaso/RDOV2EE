// Un sectario del ritual es atacado, herido o hechizado (qst_cul_inc): el ritual se corta.
void main() {
    int nEv = GetCurrentlyRunningEvent();
    object culpable = nEv == EVENT_SCRIPT_CREATURE_ON_DAMAGED ? GetLastDamager()
        : ( nEv == EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT ? GetLastSpellCaster() : GetLastAttacker() );
    if( nEv == EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT && ( !GetLastSpellHarmful() || GetLocalInt( culpable, "CULsectario" ) ) )
        return;
    object area = GetArea( OBJECT_SELF );
    SetLocalObject( area, "CULculpable", culpable );
    SetLocalInt( area, "CULroto", TRUE );
}
