// Provocar: un NPC que esta pegando cuerpo a cuerpo pasa a atacar al que lo
// provoca durante 2 asaltos, mas 1 cada 5 rangos de Provocar. Ver rdo_ev_prov.

const string RDO_PROV_PJ    = "RDOprovPJ";    // [object] quien lo provoco
const string RDO_PROV_SERIE = "RDOprovSerie"; // [int] la ultima provocacion anula a las anteriores

// A quien esta obligado a atacar; invalido si no esta provocado o no lo percibe
object RDO_provocador( object oNpc )
{
    object oPj = GetLocalObject( oNpc, RDO_PROV_PJ );
    if( !GetIsObjectValid( oPj ) || GetIsDead( oPj ) || GetArea( oPj ) != GetArea( oNpc ) )
        return OBJECT_INVALID;
    if( !GetObjectSeen( oPj, oNpc ) && !GetObjectHeard( oPj, oNpc ) )
        return OBJECT_INVALID;
    return oPj;
}

// Fin de la provocacion (OBJECT_SELF = NPC). No toca sus acciones: la IA solo
// consulta RDO_provocador al elegir blanco, asi no interrumpe conjuros ni dotes.
void RDO_provFin( int nSerie )
{
    if( GetLocalInt( OBJECT_SELF, RDO_PROV_SERIE ) == nSerie )
        DeleteLocalObject( OBJECT_SELF, RDO_PROV_PJ );
}
