#include "Listener_inc"

void main()
{
    object dm = GetLastOpenedBy();
    if (GetIsObjectValid(GetFirstItemInInventory(OBJECT_SELF))) {
        Listener_construct( OBJECT_SELF );
        Listener_filterByObject( OBJECT_SELF, dm );
        Listener_startListening( OBJECT_SELF );

        ActionStartConversation( dm, "tiendadm_nombrador", TRUE, FALSE );
    }
}
