// (12/2026) Mision del nino perdido: vuelve a generar el spawn del area (OBJECT_SELF) como si entrara el PJ NINrsPj. Ver qst_nino_inc.
#include "RS_onEnter"
void main() {
    RS_onPcEntersArea( GetLocalObject( OBJECT_SELF, "NINrsPj" ) );
}
