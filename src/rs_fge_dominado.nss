// (12/2026) onCreatureGenerated: siervo dominado por los contempladores (Karak Kadrim).
// Pasa a su faccion y queda atento a los conjuros que lo liberan (rdo_liberar).
#include "karak_fac_inc"

void main() {
    int bMujer = GetGender( OBJECT_SELF ) == GENDER_FEMALE;
    string nombre = GetName( OBJECT_SELF );
    if( GetRacialType( OBJECT_SELF ) == RACIAL_TYPE_DWARF )
        nombre = ( bMujer ? "Enana" : "Enano" ) + " de Karak Kadrim";
    SetLocalString( OBJECT_SELF, "RDOnombreLibre", nombre );
    SetName( OBJECT_SELF, nombre + ( bMujer ? " (dominada)" : " (dominado)" ) );
    SetLocalInt( OBJECT_SELF, "RDOdominado", TRUE );
    KK_faccion( OBJECT_SELF, "rdo_fac_beh" );
    SetLocalString( OBJECT_SELF, "RDOspellAt", GetEventScript( OBJECT_SELF, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT ) );
    SetEventScript( OBJECT_SELF, EVENT_SCRIPT_CREATURE_ON_SPELLCASTAT, "rdo_liberar" );
}
