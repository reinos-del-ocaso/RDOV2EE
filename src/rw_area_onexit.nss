/*************** RandomWay - area onExit event handler  ***********************
Package: RandomWay - area onExit event handler
Author: Inquisidor
*******************************************************************************/
#include "RW_facade_inc"

void main() {
//    SendMessageToPC( GetFirstPC(), "RW_Area_onExit: begin" );
    object exitingObject = GetExitingObject();
    // (12/2026) la marca vale para una sola salida: antes no se borraba nunca
    if( GetIsPC( exitingObject ) && GetLocalInt( exitingObject, RW_PC_hasToIgnoreAreaOnExitEvent_VN ) )
        DeleteLocalInt( exitingObject, RW_PC_hasToIgnoreAreaOnExitEvent_VN );
    else
        ExecuteScript( RW_COMMON_AREA_ON_EXIT_SCRIPT, OBJECT_SELF );

//    SendMessageToPC( GetFirstPC(), "RW_Area_onExit: end" );
}
