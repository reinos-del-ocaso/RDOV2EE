//::////////////////////////////////////////////////////////////////////////////
// (12/2026) Viste un guardia generado segun su ciudad (local "RDOciudad").
// Se usa la ropa de la guardia sin sus propiedades. Los de Benzor (CR 4+) y los
// de Mror (CR 4+) ya vienen vestidos y no se tocan.
//::////////////////////////////////////////////////////////////////////////////

void RDO_asegurar( object oNueva, object oVieja, int nSlot, int nVeces ) {
    if( !GetIsObjectValid( oNueva ) )
        return;
    if( GetItemInSlot( nSlot ) == oNueva ) {
        if( GetIsObjectValid( oVieja ) && oVieja != oNueva ) {
            SetPlotFlag( oVieja, FALSE );
            DestroyObject( oVieja );
        }
        return;
    }
    ActionEquipItem( oNueva, nSlot );
    if( nVeces > 0 )
        DelayCommand( 6.0, RDO_asegurar( oNueva, oVieja, nSlot, nVeces - 1 ) );
}

void RDO_vestir( string sResref, int nSlot ) {
    if( sResref == "" )
        return;
    object oNueva = CreateItemOnObject( sResref, OBJECT_SELF );
    if( !GetIsObjectValid( oNueva ) )
        return;
    itemproperty ip = GetFirstItemProperty( oNueva );
    while( GetIsItemPropertyValid( ip ) ) {
        RemoveItemProperty( oNueva, ip );
        ip = GetNextItemProperty( oNueva );
    }
    SetIdentified( oNueva, TRUE );
    SetDroppableFlag( oNueva, FALSE );
    SetPickpocketableFlag( oNueva, FALSE );
    object oVieja = GetItemInSlot( nSlot );
    ActionEquipItem( oNueva, nSlot );
    // al aparecer puede estar paralizado o entrar en combate: reintenta
    DelayCommand( 7.0, RDO_asegurar( oNueva, oVieja, nSlot, 3 ) );
}

void main() {
    string sCiudad = GetLocalString( OBJECT_SELF, "RDOciudad" );
    // (12/2026) todo guardia generado se comporta como los demas: latido de guardia (arma desenvainada, reconocer infames,
    // arresto) y no da XP, botin ni oro (ver spc_cre_ondeath)
    SetEventScript( OBJECT_SELF, EVENT_SCRIPT_CREATURE_ON_HEARTBEAT, "dw_weaponcheck" );
    SetLocalInt( OBJECT_SELF, "SPCsinPremio", TRUE );
    SetLocalInt( OBJECT_SELF, "Boss", 1 ); // vida completa: RS_vida_inc no la baja al promedio
    TakeGoldFromCreature( GetGold( OBJECT_SELF ), OBJECT_SELF, TRUE );
    int bRecluta = GetStringLeft( GetResRef( OBJECT_SELF ), 8 ) == "rdoguard";
    string sNombre, sArmadura, sCasco, sCapa;
    if( sCiudad == "benz" ) {
        sNombre = "Guardia de Benzor"; sArmadura = "mbenguardarmor1"; sCasco = "mbenguardhelm1"; sCapa = "mbenguardcloak0";
    }
    else if( sCiudad == "bro" ) {
        sNombre = "Mercenario del Puño Silencioso"; sArmadura = "cloth011"; sCasco = "arhe004";
    }
    else if( sCiudad == "tob" ) {
        sNombre = "Soldado de la Orden de Torm"; sArmadura = "aarcl004";
    }
    else if( sCiudad == "bria" ) {
        sNombre = "Guardia de Bria"; sArmadura = "briacota";
    }
    else if( sCiudad == "trom" ) {
        sNombre = "Guardia del Cruce de Trommel"; sArmadura = "aarcl03tromm001";
    }
    else if( sCiudad == "mror" ) {
        sNombre = "Guardia de Mror"; sArmadura = "mmrorarmor01"; sCapa = "mmrorcloak01";
    }
    else
        return;
    // los que ya traen el uniforme de su ciudad quedan como estan
    if( !bRecluta && ( sCiudad == "benz" || sCiudad == "mror" ) )
        return;
    SetName( OBJECT_SELF, sNombre + ( bRecluta ? " (recluta)" : "" ) );
    if( bRecluta && sCiudad != "benz" ) {
        object oCasco = GetItemInSlot( INVENTORY_SLOT_HEAD );
        if( GetIsObjectValid( oCasco ) )
            DestroyObject( oCasco );
    }
    RDO_vestir( sArmadura, INVENTORY_SLOT_CHEST );
    RDO_vestir( sCasco, INVENTORY_SLOT_HEAD );
    RDO_vestir( sCapa, INVENTORY_SLOT_CLOAK );
}
