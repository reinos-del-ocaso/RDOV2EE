/************************ Reputacion de los animales hacia los PJ ******************
Autor: Claude para Reinos del Ocaso (12/2026).
mod_onenter resta 100 de reputacion con las facciones de animales a los PJ que no son druidas, pero solo al entrar al modulo.
Un PJ que gana su nivel de druida despues (por ejemplo en el area de inicio) conservaba esa hostilidad. Esta funcion deja la
reputacion como corresponde segun sea druida o no ahora: la usan gatein y gateout, los eventos del area de inicio.
*********************************************************************************/

void Druida_ajustarAnimales( object oPC );
void Druida_ajustarAnimales( object oPC ) {
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) )
        return;
    int nObjetivo = GetLevelByClass( CLASS_TYPE_DRUID, oPC ) > 0 ? 100 : 0; // druida: amistad; el resto: hostiles
    string sFacciones = "Osos,Animales,Felinos,Serpientes,Alimanias";
    int nIni = 0;
    while( nIni < GetStringLength( sFacciones ) ) {
        int nFin = FindSubString( sFacciones, ",", nIni );
        if( nFin < 0 )
            nFin = GetStringLength( sFacciones );
        object oFaccion = GetObjectByTag( GetSubString( sFacciones, nIni, nFin - nIni ) );
        if( GetIsObjectValid( oFaccion ) ) {
            int nRep = GetReputation( oFaccion, oPC );
            if( nRep != nObjetivo )
                AdjustReputation( oPC, oFaccion, nObjetivo - nRep );
        }
        nIni = nFin + 1;
    }
}
