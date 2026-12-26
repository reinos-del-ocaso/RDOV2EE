// (12/2026) Mensajero: mientras se lleva la correspondencia el cochero no vende viajes
int StartingConditional() {
    return GetIsObjectValid( GetItemPossessedBy( GetPCSpeaker(), "QSTcarta" ) );
}
