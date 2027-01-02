// Al examinar el amuleto del culto (rdo_ev_exam). OBJECT_SELF = quien examina; CULamu = el amuleto.
#include "qst_inc"
void main() {
    CUL_examinar( OBJECT_SELF, GetLocalObject( OBJECT_SELF, "CULamu" ) );
}
