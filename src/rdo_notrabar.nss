// (12/2026) Evento OnLock de puertas de paso y objetos de uso comun (lo pone RDO_noTrabar, rdo_traba_inc): se destraba solo.
// Un DM si puede trabarlos.
void main() {
    object pc = GetLastLocked();
    if( GetIsDM( pc ) || GetIsDMPossessed( pc ) )
        return;
    SetLocked( OBJECT_SELF, FALSE );
    if( GetIsPC( pc ) )
        FloatingTextStringOnCreature( "Esto no se puede trabar.", pc, FALSE );
}
