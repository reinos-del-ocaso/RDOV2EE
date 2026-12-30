// rdo_conc_inc - concentracion de los conjuros que duran mientras el conjurador se quede quieto
// (Tormenta de venganza, Implosion).

// Moverse, atacar, lanzar otro conjuro o quedar incapacitado corta la concentracion. Solo PJs: la IA de los NPC actua en cada asalto.
int RDO_concentrado( object oCaster, location lInicio );
int RDO_concentrado( object oCaster, location lInicio )
{
    if( !GetIsObjectValid( oCaster ) || GetIsDead( oCaster ) || GetArea( oCaster ) != GetAreaFromLocation( lInicio ) )
        return FALSE;
    if( !GetIsPC( oCaster ) )
        return TRUE;
    if( GetDistanceBetweenLocations( GetLocation( oCaster ), lInicio ) > 1.0 )
        return FALSE;
    effect e = GetFirstEffect( oCaster );
    while( GetIsEffectValid( e ) )
    {
        switch( GetEffectType( e ) )
        {
            case EFFECT_TYPE_STUNNED:  case EFFECT_TYPE_PARALYZE: case EFFECT_TYPE_SLEEP:     case EFFECT_TYPE_FRIGHTENED:
            case EFFECT_TYPE_PETRIFY:  case EFFECT_TYPE_CONFUSED: case EFFECT_TYPE_DOMINATED: case EFFECT_TYPE_POLYMORPH:
                return FALSE;
        }
        e = GetNextEffect( oCaster );
    }
    switch( GetCurrentAction( oCaster ) )
    {
        case ACTION_MOVETOPOINT:  case ACTION_ATTACKOBJECT: case ACTION_CASTSPELL:    case ACTION_ITEMCASTSPELL:
        case ACTION_COUNTERSPELL: case ACTION_DISABLETRAP:  case ACTION_FLAGTRAP:     case ACTION_PICKPOCKET:
        case ACTION_TAUNT:        case ACTION_REST:         case ACTION_FOLLOW:       case ACTION_PICKUPITEM:
        case ACTION_OPENLOCK:     case ACTION_HEAL:         case ACTION_KIDAMAGE:     case ACTION_SMITEGOOD:
            return FALSE;
    }
    return TRUE;
}
