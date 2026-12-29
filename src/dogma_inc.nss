// (12/2026) Un solo libro de dogma: se borran los que sobren (se queda el del dios actual).
#include "deity_include"

void RDO_unSoloDogma( object oPC );
void RDO_unSoloDogma( object oPC ) {
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) )
        return;
    string sMio = GetStringLowerCase( GetDeityBook( GetDeityIndex( oPC ) ) );
    object oQueda = OBJECT_INVALID;
    object it = GetFirstItemInInventory( oPC );
    while( GetIsObjectValid( it ) ) {
        string sTag = GetStringLowerCase( GetTag( it ) );
        if( GetStringLeft( sTag, 7 ) == "dogmas_" && ( !GetIsObjectValid( oQueda ) || ( sTag == sMio && GetStringLowerCase( GetTag( oQueda ) ) != sMio ) ) )
            oQueda = it;
        it = GetNextItemInInventory( oPC );
    }
    if( !GetIsObjectValid( oQueda ) )
        return;
    it = GetFirstItemInInventory( oPC );
    while( GetIsObjectValid( it ) ) {
        if( it != oQueda && GetStringLeft( GetStringLowerCase( GetTag( it ) ), 7 ) == "dogmas_" ) {
            SetPlotFlag( it, FALSE );
            DestroyObject( it );
        }
        it = GetNextItemInInventory( oPC );
    }
}
