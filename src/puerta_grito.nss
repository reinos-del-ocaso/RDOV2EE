/*****************************************************************************
puerta_grito (12/2026)
Evento OnFailToOpen de las puertas de ciudad cerradas (tags "puertaciudad_###" y "puertasur*"). Esta puesto en
el evento de cada puerta (areas .git).
Al hacerle clic, el PJ dice exactamente la frase que espera el oyente que crea el trigger de la puerta
(puertas_onenter / onenterrid*: patron "ABRAN LA PUERTA"), asi que la puerta se abre por el mecanismo de siempre
(userdefrid), con sus mismas condiciones. Si no hay oyente cerca (nadie paso por el trigger), se abre aca con la
misma condicion que usa el trigger para crearlo (el PJ no esta marcado como asesino en PVP).
*****************************************************************************/
void PuertaGrito_abrir( object oPuerta ) {
    if( !GetIsOpen( oPuerta ) ) {
        SetLocked( oPuerta, FALSE );
        AssignCommand( oPuerta, ActionOpenDoor( oPuerta ) );
    }
}

void main() {
    object oPuerta = OBJECT_SELF;
    object oPC = GetClickingObject();
    if( !GetIsPC( oPC ) || GetIsDM( oPC ) || GetIsOpen( oPuerta ) )
        return;
    if( GetLocalInt( oPuerta, "PGgrito" ) ) // evita repetir el grito con varios clics seguidos
        return;
    SetLocalInt( oPuerta, "PGgrito", TRUE );
    DelayCommand( 3.0, DeleteLocalInt( oPuerta, "PGgrito" ) );

    AssignCommand( oPC, SpeakString( "ABRAN LA PUERTA" ) ); // igual al patron de escucha (SetListenPattern en puertas_onenter)

    object oOyente = GetNearestObjectByTag( "listener", oPuerta );
    int bHayOyente = GetIsObjectValid( oOyente ) && GetDistanceBetween( oOyente, oPuerta ) < 20.0;
    if( !bHayOyente && GetCampaignInt( "PVP", "Assasin", oPC ) == 0 )
        DelayCommand( 1.5, PuertaGrito_abrir( oPuerta ) );
}
