// rdo_knock_inc - (12/2026) Apertura forzada: destraba y abre todas las puertas del área, como el camino de una misión
// (rdo_ruta_inc), incluidas las de plot. No se autocierran mientras dure y, pasados 10 minutos y sin PJ en el área, vuelven
// a como estaban. Las que piden llave no ceden.
#include "rdo_ruta_inc"

const int KNOCK_DURA = 600; // segundos

void KNOCK_area( object oLanzador );
void KNOCK_area( object oLanzador ) {
    object area = GetArea( oLanzador );
    if( !GetIsObjectValid( area ) )
        return;
    int bLlave = FALSE;
    object o = GetFirstObjectInArea( area );
    while( GetIsObjectValid( o ) ) {
        if( GetObjectType( o ) == OBJECT_TYPE_DOOR ) {
            SignalEvent( o, EventSpellCastAt( oLanzador, SPELL_KNOCK ) );
            if( GetLocalInt( o, "X2_FLAG_DOOR_RESIST_KNOCK" ) )
                SetLocalInt( o, "RDOrutaNo", TRUE );
            else if( GetLocked( o ) ) {
                if( GetLockKeyRequired( o ) )
                    bLlave = TRUE;
                else
                    ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_KNOCK ), o );
            }
        }
        o = GetNextObjectInArea( area );
    }
    RUTA_marcarArea( area, RUTA_ahora() + KNOCK_DURA, OBJECT_INVALID, OBJECT_INVALID );
    if( bLlave )
        FloatingTextStringOnCreature( "Hay una cerradura que solo cede con su llave.", oLanzador, FALSE );
}
