// (12/2026) Intento de teleport (rdo_spellhook) de un PJ que lleva al nino perdido: si es el demonio, lo contrarresta. Ver qst_nino_inc.
#include "qst_inc"
void main() {
    SetLocalInt( GetModule(), "NINbloqueo", NIN_onTeleport( OBJECT_SELF ) );
}
