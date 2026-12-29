// rdo_ia_aviso - (12/2026) OBJECT_SELF ve a un invisible (local RDOavisoA): si sabe hablar lo grita en su idioma y los
// suyos quedan sabiendo donde esta.
#include "dmfi_voice_inc"

void main() {
    object o = GetLocalObject( OBJECT_SELF, "RDOavisoA" );
    if( !GetIsObjectValid( o ) || GetLocalInt( OBJECT_SELF, "RDOaviso" ) || GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) < 6 )
        return;
    SetLocalInt( OBJECT_SELF, "RDOaviso", TRUE );
    DelayCommand( 18.0, DeleteLocalInt( OBJECT_SELF, "RDOaviso" ) );
    string s = "¡Está ahí!";
    int nRaza = GetRacialType( OBJECT_SELF ), nApa = GetAppearanceType( OBJECT_SELF );
    if( nApa == APPEARANCE_TYPE_GNOLL_WARRIOR || nApa == APPEARANCE_TYPE_GNOLL_WIZ )
        s = TranslateCommonToLanguage( IDIOMA_GNOLL, s );
    else if( nRaza == RACIAL_TYPE_HUMANOID_ORC || nRaza == RACIAL_TYPE_HALFORC )
        s = ProcessOrc( s );
    else if( nRaza == RACIAL_TYPE_HUMANOID_GOBLINOID )
        s = ProcessGoblin( s );
    SpeakString( s );
    int n;
    for( n = 1; n <= 6; n++ ) {
        object c = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n );
        if( !GetIsObjectValid( c ) || GetDistanceToObject( c ) > 20.0 )
            break;
        SetLocalInt( c, "RDOvisto", TRUE );
        SetLocalLocation( c, "RDOvistoLoc", GetLocation( o ) );
        SetLocalObject( c, "RDOinv", o );
        if( !GetIsInCombat( c ) )
            ExecuteScript( "nw_c2_default3", c ); // que se ponga en marcha
    }
}
