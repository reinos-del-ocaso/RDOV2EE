// (12/2026) Atacar a un guardia anota UN incidente en su ciudad al empezar la pelea (las ofensas de guardia_inc: suben la
// multa y la dificultad de las tiradas durante un mes); los golpes siguientes no suman. Matarlo da ademas infamia en la
// ciudad de ese guardia (no en las otras).
// Lo llaman x2_def_attacked, x2_def_spellcast y x2_def_ondeath (OBJECT_SELF = la criatura; local GRDagresor).
#include "guardia_inc"

// (12/2026) Gente pacifica (mercaderes, civiles, clerigos): matarla tambien da infamia. Fuera hostiles, animales,
// no muertos, asociados y lo generado por los SGE.
int GRD_esCivil( object o ) {
    // (12/2026) mercenarios de la carreta y grupos errantes: civiles aunque ya se hayan vuelto hostiles al atacarlos
    if( GetLocalInt( o, "INFcivil" ) )
        return !GetIsPC( o ) && !GetIsObjectValid( GetMaster( o ) );
    if( GetIsPC( o ) || GetIsObjectValid( GetMaster( o ) ) || GetLocalInt( o, "merc" ) || GetLocalFloat( o, "RSfae" ) > 0.0 )
        return FALSE;
    int nRaza = GetRacialType( o );
    if( nRaza == RACIAL_TYPE_ANIMAL || nRaza == RACIAL_TYPE_VERMIN || nRaza == RACIAL_TYPE_UNDEAD || nRaza == RACIAL_TYPE_CONSTRUCT )
        return FALSE;
    return GetStandardFactionReputation( STANDARD_FACTION_DEFENDER, o ) >= 50;
}

// La infamia solo cuenta tres ciudades: Brosna (con Sholo), Tobaro y Benzor (el resto).
string GRD_infamiaDeArea( object oArea ) {
    string s = GetName( oArea );
    if( FindSubString( s, "Brosna" ) >= 0 || FindSubString( s, "Sholo" ) >= 0 )
        return "bro";
    if( FindSubString( s, "Tobaro" ) >= 0 )
        return "tob";
    return "benz";
}

void main() {
    object pc = GetLocalObject( OBJECT_SELF, "GRDagresor" );
    int bMato = GetLocalInt( OBJECT_SELF, "GRDmato" );
    DeleteLocalObject( OBJECT_SELF, "GRDagresor" );
    DeleteLocalInt( OBJECT_SELF, "GRDmato" );
    int bGuardia = INF_esGuardia( OBJECT_SELF );
    if( !bGuardia && !( bMato && GRD_esCivil( OBJECT_SELF ) ) )
        return;
    while( GetIsObjectValid( GetMaster( pc ) ) )
        pc = GetMaster( pc );
    if( !GetIsPC( pc ) || GetIsDM( pc ) || GetIsDMPossessed( pc ) )
        return;
    if( !bGuardia ) { // civil muerto: solo infamia
        INF_sumarMuerte( pc, OBJECT_SELF, GRD_infamiaDeArea( GetArea( OBJECT_SELF ) ), INF_PVP_MIN + Random( INF_PVP_VAR + 1 ) );
        return;
    }
    if( bMato )
        INF_sumarMuerte( pc, OBJECT_SELF, INF_ciudadDeGuardia( OBJECT_SELF ), INF_PVP_MIN + Random( INF_PVP_VAR + 1 ) );
    string sCiudad = GRD_ciudad( GetArea( OBJECT_SELF ) );
    int nAhora = GRD_ahora();
    int bEnPelea = GetLocalInt( pc, "GRDagr" + sCiudad ) > nAhora;
    SetLocalInt( pc, "GRDagr" + sCiudad, nAhora + FloatToInt( GRD_ENOJO_SEG ) ); // sigue en rojo mientras pelea
    if( bEnPelea )
        return;
    GRD_anotar( pc, sCiudad, 0 );
    SendMessageToPC( pc, "La guardia de " + sCiudad + " anota un incidente (" + IntToString( GRD_contar( pc, sCiudad, 0 ) ) + " en el último mes)." );
}
