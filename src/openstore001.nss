#include "store_inc"
void main()
{
    object oStore = GetNearestObjectByTag("Custom1002");
    if (GetObjectType(oStore) == OBJECT_TYPE_STORE)
    {
        Store_abrir( oStore, GetPCSpeaker() );
    }
    else
    {
        ActionSpeakStringByStrRef(53090, TALKVOLUME_TALK);
    }
}
