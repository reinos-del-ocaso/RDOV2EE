// (12/2026) Mision del nino perdido y mercader ambulante: la llama RS_onPcEntersArea antes del spawn (area = OBJECT_SELF). Ver qst_nino_inc.
#include "qst_inc"
void main() {
    object pc = GetLocalObject( OBJECT_SELF, "NINpjEntra" );
    DeleteLocalObject( OBJECT_SELF, "NINpjEntra" );
    // el area quedo activa sin spawn (el nino la habia apagado y ya no habia nadie): arranca de nuevo
    if( GetLocalInt( OBJECT_SELF, "NINsinSpawn" ) && !GetLocalInt( OBJECT_SELF, "NINapagada" ) && GetLocalString( OBJECT_SELF, "QSTid" ) == "" ) {
        DeleteLocalInt( OBJECT_SELF, "NINsinSpawn" );
        if( GetLocalInt( OBJECT_SELF, RS_estado_VN ) == RS_Estado_ACTIVO ) {
            SetLocalInt( OBJECT_SELF, RS_estado_VN, RS_Estado_PASIVO );
            DeleteLocalInt( OBJECT_SELF, RS_numeroEncuentroSucesivo_VN );
            DeleteLocalInt( OBJECT_SELF, RS_hostilArmado_VN );
        }
    }
    ENC_onEnter( OBJECT_SELF, pc ); // (12/2026) encargos: sin enemigos donde se retira la carga
    if( ASE_alEntrar( OBJECT_SELF, pc ) ) // (12/2026) llevando al mercenario herido: posible emboscada y ningun otro encuentro
        return;
    if( EMB_onEnter( OBJECT_SELF, pc ) ) // (12/2026) emboscada de represalia (qst_emb_inc)
        return;
    NIN_onEnter( OBJECT_SELF, pc );
    CAR_onEnter( OBJECT_SELF, pc ); // (12/2026) carreta rota (qst_car_inc); si sale, ocupa el area
    AMB_onEnter( OBJECT_SELF, pc ); // (12/2026) mercader ambulante (qst_amb_inc); no sale si ya aparecio el nino
    ASE_onEnter( OBJECT_SELF, pc ); // (12/2026) mercenario herido entre bandidos (qst_ase_inc), en mapas que no son ruta
    MER_onEnter( OBJECT_SELF, pc ); // (12/2026) grupo de mercenarios (qst_mer_inc), en mapas que no son ruta
    CUL_onEnter( OBJECT_SELF, pc ); // (12/2026) ritual de los sectarios (qst_cul_inc), mapas exteriores
}
