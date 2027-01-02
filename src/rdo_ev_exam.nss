// NWNX_ON_EXAMINE_OBJECT_BEFORE (lo suscribe rdo_ev_init). OBJECT_SELF = quien examina. Reemplaza a la lupa. Ver ips_examen_inc. (12/2026)
#include "ips_examen_inc"

void main() {
    // (12/2026) amuleto del culto: la descripcion depende de quien lo mira (qst_cul_inc)
    object o = StringToObject( NWNX_Events_GetEventData( "EXAMINEE_OBJECT_ID" ) );
    if( GetResRef( o ) == "amuleto_culto" ) {
        SetLocalObject( OBJECT_SELF, "CULamu", o );
        ExecuteScript( "qst_cul_exam", OBJECT_SELF );
        return;
    }
    IPS_examenEvento();
}
