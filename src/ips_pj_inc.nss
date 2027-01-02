/******************* Item Properties System - Pj handlers **********************
package: Item Properties System - include
Autor: Inquisidor
Descripcion: handlers de para PJs
*******************************************************************************/
#include "IPS_inc"
#include "IPS_Features_inc"
#include "CIB_frente"

// (12/2026) Fusion retroactiva de ataque + dano fisico en encantamiento, para items ya generados (la regla de generacion esta en IPS_Item_generateRandomProperties).
// Si el item tiene un bono de ataque y un bono de dano fisico con una diferencia de a lo sumo 1 nivel, reemplaza ambos descriptores del tag por un encantamiento del nivel mayor
// (siempre hacia arriba). Solo toca el tag: el llamador debe haber pasivado antes las propiedades dinamicas del item y reactivarlas despues.
// Con bSoloProbar devuelve TRUE si habria fusion, sin cambiar nada. Devuelve TRUE si el item cambio (o cambiaria).
int IPS_Pj_fusionarAtaqueDano( object item, int bSoloProbar = FALSE );
int IPS_Pj_fusionarAtaqueDano( object item, int bSoloProbar = FALSE ) {
    if( !IPS_Item_getIsAdept( item ) )
        return FALSE;
    string sTag = GetTag( item );
    int nLargo = GetStringLength( sTag );
    int iAtk = -1;
    int iDmg = -1;
    int nAtk = 0;
    int nDmg = 0;
    int p;
    for( p = IPS_ITEM_TAG_PROPERTIES_OFFSET; p + IPS_ItemProperty_TOTAL_WIDTH <= nLargo; p += IPS_ItemProperty_TOTAL_WIDTH ) {
        string sD = GetSubString( sTag, p, IPS_ItemProperty_TOTAL_WIDTH );
        int nIdx = B62_toInt( GetSubString( sD, IPS_ItemProperty_INDEX_OFFSET, IPS_ItemProperty_INDEX_WIDTH ) );
        if( nIdx == IPS_ItemProperty_Index_ATTACK_BONUS ) {
            iAtk = p;
            nAtk = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
        }
        else if( nIdx == IPS_ItemProperty_Index_DAMAGE_BONUS ) {
            int nTipo = 99 - StringToInt( GetSubString( sD, 2, 2 ) );
            if( nTipo <= IP_CONST_DAMAGETYPE_PHYSICAL ) { // fisico (no elemental)
                iDmg = p;
                nDmg = B62_toInt( GetSubString( sD, 4, 1 ) );
            }
        }
    }
    if( iAtk < 0 || iDmg < 0 || abs( nAtk - nDmg ) > 1 )
        return FALSE;
    int nEnc = nAtk > nDmg ? nAtk : nDmg;
    if( nEnc < 1 || IPS_Feature_EnhancementBonus_getCostParams( GetBaseItemType( item ) ).maxLevel < nEnc )
        return FALSE;
    if( bSoloProbar )
        return TRUE;
    // se quitan los dos descriptores (primero el de mayor posicion) y se agrega el encantamiento al final
    int iMayor = iAtk > iDmg ? iAtk : iDmg;
    int iMenor = iAtk > iDmg ? iDmg : iAtk;
    string sNuevo = GetStringLeft( sTag, iMenor )
        + GetSubString( sTag, iMenor + IPS_ItemProperty_TOTAL_WIDTH, iMayor - iMenor - IPS_ItemProperty_TOTAL_WIDTH )
        + GetStringRight( sTag, nLargo - iMayor - IPS_ItemProperty_TOTAL_WIDTH )
        + IPS_ItemProperty_EnhancementBonus_buildDescriptor( nEnc );
    SetTag( item, sNuevo );
    return TRUE;
}



// (12/2026) Igual que la anterior, para las tres salvaciones especificas: con a lo sumo 1 nivel de diferencia pasan a ser la universal del nivel mayor.
int IPS_Pj_fusionarSalvaciones( object item, int bSoloProbar = FALSE );
int IPS_Pj_fusionarSalvaciones( object item, int bSoloProbar = FALSE ) {
    if( !IPS_Item_getIsAdept( item ) )
        return FALSE;
    string sTag = GetTag( item );
    int nLargo = GetStringLength( sTag );
    string sResto = GetStringLeft( sTag, IPS_ITEM_TAG_PROPERTIES_OFFSET );
    int nTipos = 0; // bits: 2 fortaleza, 4 voluntad, 8 reflejos
    int nMax = 0;
    int nMin = 99;
    int p;
    for( p = IPS_ITEM_TAG_PROPERTIES_OFFSET; p + IPS_ItemProperty_TOTAL_WIDTH <= nLargo; p += IPS_ItemProperty_TOTAL_WIDTH ) {
        string sD = GetSubString( sTag, p, IPS_ItemProperty_TOTAL_WIDTH );
        int nSalvacion = 9 - StringToInt( GetSubString( sD, 2, 1 ) );
        if( B62_toInt( GetSubString( sD, IPS_ItemProperty_INDEX_OFFSET, IPS_ItemProperty_INDEX_WIDTH ) ) == IPS_ItemProperty_Index_BONUS_SAVING_THROW
            && nSalvacion != IP_CONST_SAVEVS_UNIVERSAL ) {
            int nNivel = 99 - StringToInt( GetSubString( sD, 3, 2 ) );
            nTipos |= 1 << nSalvacion;
            if( nNivel > nMax ) nMax = nNivel;
            if( nNivel < nMin ) nMin = nNivel;
        } else
            sResto += sD;
    }
    if( nTipos != 14 || nMax - nMin > 1 )
        return FALSE;
    if( !bSoloProbar )
        SetTag( item, sResto + IPS_ItemProperty_BonusSavingThrow_buildDescriptor( IP_CONST_SAVEVS_UNIVERSAL, nMax ) );
    return TRUE;
}

// Todas las fusiones retroactivas. Con bSoloProbar devuelve TRUE si habria alguna.
int IPS_Pj_fusionar( object item, int bSoloProbar = FALSE );
int IPS_Pj_fusionar( object item, int bSoloProbar = FALSE ) {
    int bArma = IPS_Pj_fusionarAtaqueDano( item, bSoloProbar );
    int bSalvaciones = IPS_Pj_fusionarSalvaciones( item, bSoloProbar );
    return bArma || bSalvaciones;
}



// (12/2026) Conjuros extra: el anillo toma la clase lanzadora de quien lo tiene. TRUE si habia que cambiarlo.
int IPS_Pj_claseConjuros( object item, object pj, int bSoloProbar=FALSE );
int IPS_Pj_claseConjuros( object item, object pj, int bSoloProbar=FALSE ) {
    if( !IPS_Item_getIsAdept( item ) )
        return FALSE;
    string sTag = GetTag( item );
    int nPtr = IPS_ITEM_TAG_PROPERTIES_OFFSET;
    while( nPtr < GetStringLength( sTag ) ) {
        if( B62_toInt( GetSubString( sTag, nPtr, 1 ) ) == IPS_ItemProperty_Index_EXTRA_SLOTS ) {
            int paso = 99 - StringToInt( GetSubString( sTag, nPtr + 2, 2 ) );
            int nClase = IPS_ExtraSlots_claseDe( pj, paso );
            if( B62_toInt( GetSubString( sTag, nPtr + 4, 1 ) ) == nClase )
                return FALSE;
            if( !bSoloProbar )
                SetTag( item, GetStringLeft( sTag, nPtr + 4 ) + B62_build1( nClase ) + GetStringRight( sTag, GetStringLength( sTag ) - nPtr - 5 ) );
            return TRUE;
        }
        nPtr += IPS_ItemProperty_TOTAL_WIDTH;
    }
    return FALSE;
}

// Debe ser llamado desde el Mod_onWorldEnter handler para actualizar las propiedades de los ítems al momento de entrar al mundo.
void IPS_Pj_onWorldEnter( object pj );
void IPS_Pj_onWorldEnter( object pj ) {
    // Para todos los ítems en el inventario: poner el ítem en estado no equipado.
    object itemIterator = GetFirstItemInInventory( pj );
    while( itemIterator != OBJECT_INVALID ) {
        if( IPS_Item_getIsAdept( itemIterator ) ) {
            IPS_Item_enableProperties( itemIterator, OBJECT_INVALID ); // (1/2027) borrar la marca sola perdia las fijas
            SetIdentified( itemIterator, TRUE );
            // poner el items como si estuviera desequipado. Si esta equipado, luego se disparará el onEquip que lo volverá a poner como equipado. Esto es necesario para refrescar el estado de los items despues de una caida del servidor.
            IPS_Item_pasivateChosenProperties( itemIterator, pj, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
            IPS_Pj_fusionar( itemIterator ); // (12/2026) ataque + dano fisico -> encantamiento (items ya generados)
            IPS_Item_marcarCaEscudo( itemIterator );
            IPS_Pj_claseConjuros( itemIterator, pj );
            if( IPS_Item_getIsKnown( itemIterator ) )
                IPS_Item_activateChosenProperties( itemIterator, OBJECT_INVALID, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
        }
        itemIterator = GetNextItemInInventory( pj );
    }
    // Para todos los items equipados: resetear variables del ítem, desequipar virtualmente el ítem, y actualizar el flag de identificado
    int slotIdIterator = NUM_INVENTORY_SLOTS;
    while( --slotIdIterator >= 0 ) {
        itemIterator = GetItemInSlot( slotIdIterator, pj );
        if( IPS_Item_getIsAdept( itemIterator ) ) {
            // por las dudas la la variable isDisabled haya quedado guardada, borrarla. La macana de esto es que relogueando se reabilitan las propiedades.
            IPS_Item_enableProperties( itemIterator, pj ); // (1/2027) idem
            IPS_Item_pasivateChosenProperties( itemIterator, pj, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
            IPS_Pj_fusionar( itemIterator ); // (12/2026) ataque + dano fisico -> encantamiento (items ya generados)
            IPS_Item_marcarCaEscudo( itemIterator );
            IPS_Pj_claseConjuros( itemIterator, pj );
            SetIdentified( itemIterator, IPS_Item_getIsKnown( itemIterator ) );
        }
    }
    // Para todos los items equipados: equipar virtualmente el ítem.
    slotIdIterator = NUM_INVENTORY_SLOTS;
    while( --slotIdIterator >= 0 ) {
        itemIterator = GetItemInSlot( slotIdIterator, pj );
        if( IPS_Item_getIsAdept( itemIterator ) ) {
            if( IPS_Item_getIsVirgin( itemIterator ) ) {
                IPS_Item_setIsVirgin( itemIterator, FALSE );
                IPS_Item_activateChosenProperties( itemIterator, pj, IPS_ItemProperty_Attribute_IS_IRREMOVABLE, IPS_ItemProperty_Attribute_IS_IRREMOVABLE );
            }
            IPS_Item_activateChosenProperties( itemIterator, pj, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
        }
    }

}


// Debe ser llamada desde el onAquireItem event handler cuando un PJ adquiere un item
// adepto al IPS
// Hace que los items pierdan su estado de conocido cuando lo recibe un sujeto que no
// tiene UMD suficiente para para usarlo, o no tenga el lore necesario para identificar
// el item.
// IMPORTANTE: solo debe ser llamada si 'item' es adepto al IPS
void IPS_Pj_onAcquire( object acquirer, object item, object giver );
void IPS_Pj_onAcquire( object acquirer, object item, object giver ) {
    // (12/2026) item ya generado con ataque + dano fisico parejos: se fusiona en encantamiento (pasivando antes y reactivando despues si esta conocido)
    if( IPS_Pj_fusionar( item, TRUE ) || IPS_Pj_claseConjuros( item, acquirer, TRUE ) ) {
        IPS_Item_pasivateChosenProperties( item, OBJECT_INVALID, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
        IPS_Pj_fusionar( item );
        IPS_Pj_claseConjuros( item, acquirer );
        if( IPS_Item_getIsKnown( item ) )
            IPS_Item_activateChosenProperties( item, OBJECT_INVALID, IPS_ItemProperty_Attribute_IS_DYNAMIC, IPS_ItemProperty_Attribute_IS_DYNAMIC );
    }
    IPS_Item_marcarCaEscudo( item ); // (12/2026) armas dobles ya creadas

    if(
        GetObjectType( giver ) != OBJECT_TYPE_STORE
        && GetTag( giver ) != IPS_TEMPORARY_CONTAINER_TAG
        && GetResRef(giver) != "ppis_invis_store"
    ) {
//        SendMessageToPC( GetFirstPC(), "IPS_Pj_onAcquire: giver="+GetTag( giver )+", acquirer="+GetTag(acquirer)+", item="+GetTag(item) );

        // Todo item adepto al IPS debe ser invendible excepto cuando el poseedor esta en una tienda adepta al IPS. Las tiendas adeptas al IPS, ajustan el preco de todos los items adeptos al IPS cuando el poseedor entra a una tienda. Los items adeptos al IPS adquiridos mientras se esta en una tienda cualquiera, que no provengan de la tienda, tambien deben ser invendibles.
        SetStolenFlag( item, TRUE );

        // Desempaquetar las municiones. Esto esta porque es posible soltar paquetes mientras se esta en una tienda.
        if( Item_getIsAmmo(item) && GetStringLeft( GetName(item), IPS_PACKET_NAME_PREFIX_LENGTH ) == IPS_PACKET_NAME_PREFIX ) {
            IPS_Item_unpacketize( item );
            IPS_Subject_refreshWeight( acquirer );
        }

        // Si el ítem adquirido esta en estado conocido, mantenerlo conocido si el receptor es capaz de identificarlo o de usarlo.
        if( IPS_Item_getIsKnown( item ) && CIB_getNombrePropietario( item ) != GetName( acquirer ) && Mod_isPcInitialized( acquirer ) ) {
            // Asi que para mantener identificado un item recibido, seria:
            struct IPS_ItemInspectionReport report = IPS_Item_inspect( item, 60, IPS_Subject_getInspectSkill( acquirer, TRUE ) ); // EL DC para mantener identificado se busca sea cercano un 60% del CR del encuentro cuyas criaturas dropearon el item. Notar que el modificador es 60% en lugar de 75% como es para identificarlo desde cero (ver 'IPS_Subject_onInspectItem(..)')
            if( report.successfulIdentificationsCounter < report.propertiesCounter )
                IPS_Item_setAsUnknown( item, OBJECT_INVALID );
        }
    }
}


// Debe ser llamada desde el onUnaquireItem event handler cuando un PJ desadquiere un item.
// Hace dos cosas:
// 1) Poner el valor genuino a los items vendidos (tenia el valor aparente que
// que es funcion del apraise del cliente).
// 2) Hacer que pierdan su estado de conocidos los items tirados al suelo
// IMPORTANTE: solo debe ser llamada si 'item' es adepto al IPS
void IPS_Pj_onUnacquire( object subject, object item );
void IPS_Pj_onUnacquire( object subject, object item ) {
    if( IPS_Item_getIsAdept( item ) ) {

        // si se esta en una tienda
        if( GetLocalInt( subject, IPS_Subject_isInAStore_VN ) ) {
            // poner el valor genuino a los items vendidos. Si lo tira al piso no importa porque se ajusta antes de poder ser vendido.
            IPS_Item_adjustGoldValue( item, OBJECT_INVALID );
        }

        // hacer que pierdan su estado de conocidos despues de pasado un tiempo en el suelo
        if( IPS_Item_getIsKnown( item ) )
            AssignCommand( item, DelayCommand( 120.0, IPS_Item_setAsUnknownIfNotPossessed() ) );
    }
}


// Debe ser llamado desde el handler del evento onModuleEnter.
void IPS_Pj_onModuleEnter( object subject );
void IPS_Pj_onModuleEnter( object subject ) {
    // quitar permiso de quite de Items malditos que pudo haber quedado despues de una caida del servidor.
    DeleteLocalInt( subject, IPS_Subject_isAutoReequipDisabled_VN );

    // borrar flag de item maldito que puediera quedar despues de una caida de servidor.
    object itemIterator = GetFirstItemInInventory( subject );
    while( itemIterator != OBJECT_INVALID ) {
        if( IPS_Item_getIsAdept( itemIterator ) )
            SetItemCursedFlag( itemIterator, FALSE );
        if( GetResRef( itemIterator ) == IPS_FLEETING_ITEM_RESREF ) {
            SetPlotFlag( itemIterator, FALSE );
            DestroyObject( itemIterator );
        }
        itemIterator = GetNextItemInInventory( subject );
    }
}


// Desequipa todos los ítems de OBJECT_SELF.
// debe ser llamado al menos una vez (al entrar por ejemplo) cuando el PJ 'OBJECT_SELF'
// esta en el área donde se espere para volver a la vida.
void IPS_Pj_onFugueEnter();
void IPS_Pj_onFugueEnter() {

    // permitir el quite de Items malditos aqui en el fugue
    SetLocalInt( OBJECT_SELF, IPS_Subject_isAutoReequipDisabled_VN, TRUE );

    // por las dudas se haya interrumpido un handler de maldicion mientras se esta con la pantalla oscura.
    FadeFromBlack( OBJECT_SELF );

    int slotIdIterator = NUM_INVENTORY_SLOTS;
    while( --slotIdIterator >= 0 ) {
        if( slotIdIterator != INVENTORY_SLOT_CARMOUR ) {
            object item = GetItemInSlot( slotIdIterator, OBJECT_SELF );
             ActionUnequipItem( item );
        }
    }
}

