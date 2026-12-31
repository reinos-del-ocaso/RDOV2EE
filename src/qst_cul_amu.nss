// Dialogo de los clerigos de Tyr: el que habla trae el amuleto del culto.
int StartingConditional() {
    return FindSubString( GetName( GetArea( OBJECT_SELF ) ), "Tyr" ) >= 0 && GetIsObjectValid( GetItemPossessedBy( GetPCSpeaker(), "amuleto_culto" ) );
}
