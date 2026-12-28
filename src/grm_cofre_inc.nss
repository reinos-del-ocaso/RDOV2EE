/************************ Cofre del gremio *************************************
Autor: Claude para Reinos del Ocaso (12/2026). Ver grm_inc.

Junto al cofre personal de cada banco hay un "Cofre del gremio". Al usarlo se abre un contenedor invisible con los objetos
del gremio, que se arrastran como en el cofre personal. Hay UNO por gremio a la vez: si otro miembro lo está usando, se espera.
La base (grm_objeto) es un espejo del contenido del contenedor: se reescribe unos segundos despues de cada cambio y al
cerrar, asi un objeto devuelto (sin permiso, o por la balanza de intercambio del CIB) nunca queda duplicado.
BALANZA DE INTERCAMBIO (CIB): guardar la baja en el valor del objeto y retirar la sube, contra el tope del CIB; guardar y
retirar lo mismo queda en cero. El retiro se resuelve en CIB_retirarDelGremio (cib_frente).
*********************************************************************************/

#include "grm_inc"
#include "CIB_frente"
#include "rdo_oro_inc"

// Reescribe en la base lo que hay en el contenedor.
void GRM_sincronizar( object oCofre );
void GRM_sincronizar( object oCofre ) {
    if( !GetIsObjectValid( oCofre ) || GetLocalInt( oCofre, "GRMmuerto" ) )
        return;
    int nGrm = GetLocalInt( oCofre, "GRMg" );
    int nViejo = GRM_num( "SELECT COALESCE(MAX(id), 0) FROM grm_objeto WHERE grm = @a;", nGrm );
    int bOk = TRUE;
    object oItem = GetFirstItemInInventory( oCofre );
    while( GetIsObjectValid( oItem ) ) {
        sqlquery q = GRM_q( "INSERT INTO grm_objeto(grm, pj, quien, nombre, obj) VALUES(@g, @p, @q, @n, @o);" );
        SqlBindInt( q, "@g", nGrm );
        SqlBindString( q, "@p", GetLocalString( oItem, "GRMpj" ) );
        SqlBindString( q, "@q", GetLocalString( oItem, "GRMquien" ) );
        SqlBindString( q, "@n", GetName( oItem ) );
        SqlBindObject( q, "@o", oItem, TRUE );
        SqlStep( q );
        if( SqlGetError( q ) != "" )
            bOk = FALSE;
        oItem = GetNextItemInInventory( oCofre );
    }
    // si algo no se pudo guardar queda la copia anterior
    GRM_exec( bOk ? "DELETE FROM grm_objeto WHERE grm = @a AND id <= @b;" : "DELETE FROM grm_objeto WHERE grm = @a AND id > @b;", nGrm, nViejo );
}

void GRM_destruirCofre( object oCofre );
void GRM_destruirCofre( object oCofre ) {
    if( !GetIsObjectValid( oCofre ) )
        return;
    SetLocalInt( oCofre, "GRMmuerto", TRUE );
    object oItem = GetFirstItemInInventory( oCofre );
    while( GetIsObjectValid( oItem ) ) {
        DestroyObject( oItem );
        oItem = GetNextItemInInventory( oCofre );
    }
    SetPlotFlag( oCofre, FALSE );
    DestroyObject( oCofre, 0.2 );
}

// OnUsed del Cofre del gremio (OBJECT_SELF).
void GRM_usarCofre( object oPJ );
void GRM_usarCofre( object oPJ ) {
    if( !GetIsPC( oPJ ) || GetIsDM( oPJ ) )
        return;
    int nGrm = GRM_de( oPJ );
    if( !nGrm ) {
        SendMessageToPC( oPJ, "Este cofre es de los gremios. Se fundan en el Registrador, junto al banquero." );
        return;
    }
    string sVar = "GRMcofre_" + IntToString( nGrm );
    object oCofre = GetLocalObject( GetModule(), sVar );
    if( GetIsObjectValid( oCofre ) ) {
        object oOtro = GetLocalObject( oCofre, "GRMusa" );
        if( oOtro != oPJ && GetIsObjectValid( oOtro ) && GetArea( oOtro ) == GetArea( oCofre ) && GetDistanceBetween( oOtro, oCofre ) <= 13.0 ) {
            SendMessageToPC( oPJ, GRM_nombre( GetObjectUUID( oOtro ), oPJ ) + " está usando el cofre del gremio." );
            return;
        }
        GRM_sincronizar( oCofre );
        GRM_destruirCofre( oCofre );
    }
    vector v = GetPosition( OBJECT_SELF );
    oCofre = CreateObject( OBJECT_TYPE_PLACEABLE, "ppis_invis_store", Location( GetArea( OBJECT_SELF ), Vector( v.x, v.y, v.z - 10.0 ), GetFacing( OBJECT_SELF ) ), FALSE, "GRM_boveda" );
    if( !GetIsObjectValid( oCofre ) )
        return;
    SetName( oCofre, "Cofre del gremio" );
    SetLocalInt( oCofre, "GRMg", nGrm );
    SetLocalObject( oCofre, "GRMusa", oPJ );
    sqlquery q = GRM_q( "SELECT obj FROM grm_objeto WHERE grm = @g ORDER BY nombre;" );
    SqlBindInt( q, "@g", nGrm );
    while( SqlStep( q ) )
        if( !GetIsObjectValid( SqlGetObject( q, 0, GetLocation( oCofre ), oCofre, TRUE ) ) ) {
            GRM_destruirCofre( oCofre );
            SendMessageToPC( oPJ, "No se pudo abrir el cofre del gremio. Avisa a un DM." );
            return;
        }
    SetEventScript( oCofre, EVENT_SCRIPT_PLACEABLE_ON_INVENTORYDISTURBED, "grm_cofre_dist" );
    SetEventScript( oCofre, EVENT_SCRIPT_PLACEABLE_ON_CLOSED, "grm_cofre_cie" );
    SetLocalObject( GetModule(), sVar, oCofre );
    AssignCommand( oPJ, ActionInteractObject( oCofre ) );
}

// Guarda en la base ahora y vuelve a revisar mas tarde (un objeto devuelto puede tardar en llegar).
void GRM_guardarCofre();
void GRM_guardarCofre() {
    DelayCommand( 0.5, GRM_sincronizar( OBJECT_SELF ) );
    DelayCommand( 4.0, GRM_sincronizar( OBJECT_SELF ) );
    DelayCommand( 12.0, GRM_sincronizar( OBJECT_SELF ) );
}

// Exporta el PJ enseguida para que la mochila guardada coincida con la base (si esta transformado, en el heartbeat).
void GRM_exportar( object oPJ );
void GRM_exportar( object oPJ ) {
    effect e = GetFirstEffect( oPJ );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_POLYMORPH ) {
            SetLocalInt( oPJ, "isExportPending", TRUE );
            return;
        }
        e = GetNextEffect( oPJ );
    }
    ExportSingleCharacter( oPJ );
}

// OnInventoryDisturbed del contenedor (OBJECT_SELF).
void GRM_cofreCambio();
void GRM_cofreCambio() {
    object oPJ = GetLastDisturbed();
    object oItem = GetInventoryDisturbItem();
    if( !GetIsPC( oPJ ) || !GetIsObjectValid( oItem ) ) {
        GRM_guardarCofre();
        return;
    }
    int nGrm = GetLocalInt( OBJECT_SELF, "GRMg" );
    int bMiembro = GRM_de( oPJ ) == nGrm;

    if( GetInventoryDisturbType() == INVENTORY_DISTURB_TYPE_ADDED ) {
        if( RDO_oroDevolverDelBaul( oPJ, oItem ) ) {
            GRM_guardarCofre();
            return;
        }
        if( !GetLocalInt( oItem, "GRMen" ) ) { // con la marca es uno del cofre que vuelve
            string sNo = "";
            if( !bMiembro )
                sNo = "No perteneces a este gremio.";
            else if( GetTag( oItem ) == "ENCparte" ) // (12/2026) partes de criaturas de los encargos
                sNo = "¡Ay, por Dios! Esa asquerosidad aquí no.";
            else if( GetResRef( oItem ) == CIB_Oro_item_RR )
                sNo = "El oro va al banco del gremio: habla con el Registrador.";
            else if( GetHasInventory( oItem ) )
                sNo = "No puedes guardar bolsas.";
            else if( GetPlotFlag( oItem ) || GetItemCursedFlag( oItem ) )
                sNo = "Ese objeto no se puede guardar.";
            else {
                int n = 0;
                object o = GetFirstItemInInventory();
                while( GetIsObjectValid( o ) ) {
                    n++;
                    o = GetNextItemInInventory();
                }
                if( n > GRM_MAX_OBJ )
                    sNo = "El cofre del gremio está lleno.";
            }
            if( sNo != "" ) {
                SendMessageToPC( oPJ, sNo );
                if( GetHasInventory( oItem ) ) {
                    SetLocalInt( oItem, "GRMrech", TRUE );
                    ActionGiveItem( oItem, oPJ );
                }
                else if( GetIsObjectValid( CopyItem( oItem, oPJ, TRUE ) ) )
                    DestroyObject( oItem );
                GRM_guardarCofre();
                return;
            }
            SetLocalInt( oItem, "GRMen", nGrm );
            SetLocalString( oItem, "GRMpj", GetObjectUUID( oPJ ) );
            SetLocalString( oItem, "GRMquien", GetName( oPJ ) );
            if( CIB_getNombrePropietario( oItem ) == "" )
                CIB_asignarPropietario( oItem, oPJ );
            // guardar baja la balanza de intercambio del propietario (retirar la sube: CIB_retirarDelGremio)
            int nValor = CIB_getItemGenuineGoldValue( oItem );
            struct CIB_Balance balance = CIB_getBalance( CIB_getNombrePropietario( oItem ) );
            int nPorc = CIB_getBalancePorcentual( CIB_registrarPerdida( balance, nValor ), balance );
            SendMessageToPC( oPJ, "Tu balanza de intercambio quedó en " + IntToString( nPorc ) + "%." );
            GRM_exec( "UPDATE grm_miembro SET balanza = balanza - @a, obj_dep = obj_dep + @a WHERE pj = @s;", nValor, 0, GetObjectUUID( oPJ ) );
            GRM_avisarDe( nGrm, GetObjectUUID( oPJ ), " guardó " + GetName( oItem ) + " en el cofre." );
        }
    }
    else if( GetInventoryDisturbType() == INVENTORY_DISTURB_TYPE_REMOVED ) {
        // permiso, tope y balanza se resuelven al adquirirlo (CIB_retirarDelGremio)
        if( GetLocalInt( oItem, "GRMrech" ) ) {
            DeleteLocalInt( oItem, "GRMrech" );
            return;
        }
        if( bMiembro && ( GRM_permisos( oPJ ) & GRM_P_BOVEDA ) )
            GRM_avisarDe( nGrm, GetObjectUUID( oPJ ), " saca " + GetName( oItem ) + " del cofre." );
    }
    GRM_sincronizar( OBJECT_SELF );
    GRM_guardarCofre();
    DelayCommand( 1.0, GRM_exportar( oPJ ) );
}
