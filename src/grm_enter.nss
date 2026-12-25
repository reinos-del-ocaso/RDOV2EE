// Al entrar un PJ (mod_onenter): actualiza sus datos en el gremio (ver grm_inc).
#include "grm_inc"
void main() {
    if( GetIsPC( OBJECT_SELF ) && !GetIsDM( OBJECT_SELF ) ) {
        GRM_vincularRehecho( OBJECT_SELF );
        GRM_refrescar( OBJECT_SELF );
    }
}
