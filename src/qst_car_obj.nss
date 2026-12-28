// qst_car_obj - carreta rota (qst_car_inc): OnUsed de la carreta y sus cosas; OnConversation del mercader
#include "qst_inc"
void main() {
    if( GetObjectType( OBJECT_SELF ) == OBJECT_TYPE_CREATURE )
        CAR_ofrecer( GetLastSpeaker(), OBJECT_SELF );
    else
        CAR_usar( OBJECT_SELF, GetLastUsedBy() );
}
