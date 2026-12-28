// Encargos del tablon: hablar con el NPC del punto (OnConversation) o usar el cajon o la planta (OnUsed). Ver qst_enc_inc.
#include "qst_inc"
void main() {
    object pc = GetObjectType( OBJECT_SELF ) == OBJECT_TYPE_CREATURE ? GetLastSpeaker() : GetLastUsedBy();
    ENC_usar( pc, OBJECT_SELF );
}
