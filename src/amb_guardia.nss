// Mercenarios del mercader ambulante (qst_amb_inc): no conversan ni se contratan.
// Las primeras 1 o 2 veces que les hablan contestan que están de guardia; después, solo "....".
void main()
{
    if( GetListenPatternNumber() != -1 )
        return; // oyó un grito, no le hablaron
    object pc = GetLastSpeaker();
    if( !GetIsPC( pc ) || GetIsEnemy( pc ) || GetIsInCombat() )
        return;
    int nMax = GetLocalInt( OBJECT_SELF, "AMBcharlas" );
    if( !nMax )
    {
        nMax = 1 + Random( 2 );
        SetLocalInt( OBJECT_SELF, "AMBcharlas", nMax );
    }
    int n = GetLocalInt( OBJECT_SELF, "AMBhablado" ) + 1;
    SetLocalInt( OBJECT_SELF, "AMBhablado", n );
    string s = "....";
    if( n <= nMax )
    {
        switch( Random( 4 ) )
        {
            case 0:  s = "Estoy de guardia ahora mismo."; break;
            case 1:  s = "Ahora no, estoy vigilando la carreta."; break;
            case 2:  s = "Estoy de servicio. Sigue tu camino."; break;
            default: s = "No puedo charlar mientras hago guardia."; break;
        }
    }
    SetFacingPoint( GetPosition( pc ) );
    SpeakString( s );
}
