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

// Corre sobre el NPC (OBJECT_SELF) cada segundo mientras dura
void RDO_provLatido( int nSerie, int nQuedan )
{
    if( GetLocalInt( OBJECT_SELF, RDO_PROV_SERIE ) != nSerie || GetIsDead( OBJECT_SELF ) )
        return;
    if( nQuedan <= 0 ) {
        DeleteLocalObject( OBJECT_SELF, RDO_PROV_PJ );
        return;
    }
    object oPj = RDO_provocador( OBJECT_SELF );
    if( GetIsObjectValid( oPj ) && GetCommandable()
            && GetAttackTarget() != oPj && GetAttemptedAttackTarget() != oPj ) {
        ClearAllActions( TRUE );
        ActionAttack( oPj );
    }
    DelayCommand( 1.0, RDO_provLatido( nSerie, nQuedan - 1 ) );
}
