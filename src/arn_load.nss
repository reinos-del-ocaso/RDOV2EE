// Al cargar el modulo (lo llama QST_onModuleLoad): conecta a Gloin con el reto de la arena.
void main() {
    object oGloin = GetObjectByTag( "LastRestGLOIN" );
    if( !GetIsObjectValid( oGloin ) )
        return;
    SetPlotFlag( oGloin, TRUE );
    SetEventScript( oGloin, EVENT_SCRIPT_CREATURE_ON_DIALOGUE, "arn_gloin" );
}
