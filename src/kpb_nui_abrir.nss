// Dialogo kpb_banker: abre la ventana de la cuenta personal.
#include "kpb_nui_inc"
void main() {
    object oPC = GetPCSpeaker();
    SetLocalObject( oPC, "KPBnpc", OBJECT_SELF );
    KPB_ventana( oPC );
}
