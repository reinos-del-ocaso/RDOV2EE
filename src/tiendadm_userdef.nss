#include "Listener_inc"
#include "tiendadm_inc"

void main()
{
    int eventId = GetUserDefinedEventNumber();

    if (eventId == Listener_USER_DEFINED_NUMBER) {
        struct ChatMessage message = Listener_getLastMessage( OBJECT_SELF );

        int conversationStep = GetLocalInt(OBJECT_SELF, TiendaDM_conversationStep_VN);
        string descripcion = GetLocalString( OBJECT_SELF, TiendaDM_descripcion_VN );
        if (conversationStep == 1) {

            SetLocalString( OBJECT_SELF, TiendaDM_nombre_VN, message.content );
            SetCustomToken( 443, message.content );

        } else if (conversationStep == 2) {

            descripcion += message.content + "\n\n";
            SetLocalString( OBJECT_SELF, TiendaDM_descripcion_VN, descripcion );
            SetCustomToken( 443, descripcion );

        }
    }
}
