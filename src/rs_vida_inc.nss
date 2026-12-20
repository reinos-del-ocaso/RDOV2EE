/**************** RandomSpawn - Vida promedio de las criaturas ****************
Package: RandomSpawn
Descripcion:
  Las plantillas del modulo tienen la vida casi siempre en el maximo de sus dados
  de golpe. Esta funcion la lleva al promedio de sus dados al spawnear, bajando la
  Constitucion con una propiedad en la piel de la criatura (no se puede disipar ni
  curar por encima). La Fortaleza perdida se compensa en la misma piel.
  Si la Constitucion no alcanza (piso de 3 o tope de -10), la criatura queda algo por encima del promedio:
  no se baja la vida actual para que no aparezca lastimada.

  (12/2026) Con NWNX (plugin Creature) la vida de los niveles se baja directamente al promedio, sin tocar la Constitucion
  ni la Fortaleza. Si NWNX no esta cargado, o no hizo efecto, se usa el metodo de la piel descrito arriba (respaldo);
  el respaldo tambien termina de bajar lo que el plugin no pudo (cada nivel conserva al menos 1 PV).

  Excluir una criatura: poner en la plantilla la variable int "Boss" = 1.
******************************************************************************/

#include "rdo_nwnx_inc"

const string RS_VIDA_EXCLUIR_PN  = "Boss";
const string RS_VIDA_PIEL_RESREF = "x2_it_emptyskin";
const int    RS_VIDA_CON_MINIMA  = 3;
const int    RS_VIDA_MAX_REDUCCION_IP = 10; // maximo que admite ItemPropertyDecreaseAbility


// Dado de golpe de una clase (sale de classes.2da, incluye las clases raciales de monstruo).
int RS_vida_dadoClase( int nClase );
int RS_vida_dadoClase( int nClase ) {
    int nDado = StringToInt( Get2DAString( "classes", "HitDie", nClase ) );
    if( nDado <= 0 )
        nDado = 8;
    return nDado;
}


// Busca la piel de la criatura: la equipada o, si todavia no la equipo, una piel (objeto de criatura) en su inventario.
object RS_vida_buscarPiel( object oCriatura );
object RS_vida_buscarPiel( object oCriatura ) {
    object oPiel = GetItemInSlot( INVENTORY_SLOT_CARMOUR, oCriatura );
    if( GetIsObjectValid( oPiel ) )
        return oPiel;
    object oItem = GetFirstItemInInventory( oCriatura );
    while( GetIsObjectValid( oItem ) ) {
        if( GetBaseItemType( oItem ) == BASE_ITEM_CREATUREITEM )
            return oItem;
        oItem = GetNextItemInInventory( oCriatura );
    }
    return OBJECT_INVALID;
}


// Se asegura de que la piel quede equipada y despues deja a la criatura con el mismo danio que tenia antes del ajuste
// (normalmente ninguno), sobre su nueva vida maxima. No la cura: solo evita que el cambio de Constitucion la deje lastimada.
void RS_vida_finalizar( object oCriatura, object oPiel, int nIntentos, int nDanioPrevio );
void RS_vida_finalizar( object oCriatura, object oPiel, int nIntentos, int nDanioPrevio ) {
    if( !GetIsObjectValid( oCriatura ) || GetIsDead( oCriatura ) )
        return;
    if( GetIsObjectValid( oPiel ) && GetItemInSlot( INVENTORY_SLOT_CARMOUR, oCriatura ) != oPiel && nIntentos > 0 ) {
        AssignCommand( oCriatura, ActionEquipItem( oPiel, INVENTORY_SLOT_CARMOUR ) );
        DelayCommand( 1.0, RS_vida_finalizar( oCriatura, oPiel, nIntentos - 1, nDanioPrevio ) );
        return;
    }
    // solo si nadie la lastimo desde el spawn (variable SEdTA del sistema de premios)
    if( GetLocalInt( oCriatura, "SEdTA" ) == 0 ) {
        int nObjetivo = GetMaxHitPoints( oCriatura ) - nDanioPrevio;
        if( nObjetivo < 1 )
            nObjetivo = 1;
        if( GetCurrentHitPoints( oCriatura ) != nObjetivo )
            SetCurrentHitPoints( oCriatura, nObjetivo );
    }
}


// Hace el ajuste (ver RS_vida_ajustarAPromedio).
void RS_vida_aplicar( object oCriatura );
void RS_vida_aplicar( object oCriatura ) {
    if( !GetIsObjectValid( oCriatura ) || GetIsPC( oCriatura ) )
        return;
    if( GetLocalInt( oCriatura, RS_VIDA_EXCLUIR_PN ) )
        return;

    // 1) Dados de golpe y vida promedio de los dados
    int nHD = 0;
    float fPromedio = 0.0;
    int i;
    for( i = 1; i <= 8; i++ ) {
        int nClase = GetClassByPosition( i, oCriatura );
        if( nClase == CLASS_TYPE_INVALID )
            break;
        int nNivel = GetLevelByPosition( i, oCriatura );
        nHD += nNivel;
        fPromedio += IntToFloat( nNivel * ( RS_vida_dadoClase( nClase ) + 1 ) ) / 2.0;
    }
    if( nHD <= 0 )
        return;

    // 2) Vida de los dados que tiene hoy la plantilla (sin Constitucion ni Dureza)
    int nMaxActual = GetMaxHitPoints( oCriatura );
    int nModCon = GetAbilityModifier( ABILITY_CONSTITUTION, oCriatura );
    int nBase = nMaxActual - nModCon * nHD;
    if( GetHasFeat( FEAT_TOUGHNESS, oCriatura ) )
        nBase -= nHD;

    int nSobrante = nBase - FloatToInt( fPromedio + 0.5 );
    int bNx = GetLocalInt( oCriatura, "RSvidaNx" ); // 1 = ya se intento con NWNX
    if( nSobrante <= 0 ) {
        if( bNx ) // NWNX hizo su trabajo: dejar a la criatura con el mismo danio que tenia
            RS_vida_finalizar( oCriatura, OBJECT_INVALID, 0, GetLocalInt( oCriatura, "RSvidaDan" ) );
        return;
    }
    if( !bNx && RDO_nwnxCreature() ) {
        // (12/2026) NWNX: bajar la vida de los niveles; a los 0.3 s se vuelve a calcular y, si no alcanzo, sigue el respaldo.
        SetLocalInt( oCriatura, "RSvidaNx", 1 );
        SetLocalInt( oCriatura, "RSvidaDan", nMaxActual - GetCurrentHitPoints( oCriatura ) );
        RDO_vidaCambiar( oCriatura, -nSobrante );
        DelayCommand( 0.3, RS_vida_aplicar( oCriatura ) );
        return;
    }
    int nObjetivoMax = nMaxActual - nSobrante;

    // 3) Puntos de Constitucion a quitar: cada punto de modificador = 1 PV por dado
    int nPasos = ( nSobrante + nHD / 2 ) / nHD; // redondeo al mas cercano
    int nCon = GetAbilityScore( oCriatura, ABILITY_CONSTITUTION );
    int nReduccion = 0;
    if( nPasos > 0 ) {
        int nModObjetivo = nModCon - nPasos;
        int nConObjetivo = 2 * nModObjetivo + 11; // la Con mas alta con ese modificador
        nReduccion = nCon - nConObjetivo;
        if( nCon - nReduccion < RS_VIDA_CON_MINIMA )
            nReduccion = nCon - RS_VIDA_CON_MINIMA;
        if( nReduccion > RS_VIDA_MAX_REDUCCION_IP )
            nReduccion = RS_VIDA_MAX_REDUCCION_IP;
    }

    if( nReduccion > 0 ) {
        int nModNuevo = ( nCon - nReduccion ) / 2 - 5;
        int nPasosReales = nModCon - nModNuevo;

        // 4) Piel: se trabaja sobre la piel que la criatura ya tiene equipada. Si no la tiene equipada se busca en su
        // inventario, y solo si no tiene ninguna se crea una vacia. Si la piel ya trae una reduccion de Constitucion
        // o un bono de Fortaleza, se suma el delta a esos valores (se reemplaza la propiedad por una con el total).
        int nDanioPrevio = GetMaxHitPoints( oCriatura ) - GetCurrentHitPoints( oCriatura );
        if( bNx )
            nDanioPrevio = GetLocalInt( oCriatura, "RSvidaDan" );
        object oPiel = RS_vida_buscarPiel( oCriatura );
        if( !GetIsObjectValid( oPiel ) )
            oPiel = CreateItemOnObject( RS_VIDA_PIEL_RESREF, oCriatura );
        if( GetIsObjectValid( oPiel ) ) {
            SetDroppableFlag( oPiel, FALSE );

            int nConPrevia = 0;
            int nFortPrevia = 0;
            itemproperty ip = GetFirstItemProperty( oPiel );
            while( GetIsItemPropertyValid( ip ) ) {
                if( GetItemPropertyDurationType( ip ) == DURATION_TYPE_PERMANENT ) {
                    int nTipo = GetItemPropertyType( ip );
                    if( nTipo == ITEM_PROPERTY_DECREASED_ABILITY_SCORE && GetItemPropertySubType( ip ) == IP_CONST_ABILITY_CON ) {
                        nConPrevia += GetItemPropertyCostTableValue( ip );
                        RemoveItemProperty( oPiel, ip );
                    }
                    else if( nTipo == ITEM_PROPERTY_SAVING_THROW_BONUS && GetItemPropertySubType( ip ) == IP_CONST_SAVEBASETYPE_FORTITUDE ) {
                        nFortPrevia += GetItemPropertyCostTableValue( ip );
                        RemoveItemProperty( oPiel, ip );
                    }
                }
                ip = GetNextItemProperty( oPiel );
            }

            int nConTotal = nConPrevia + nReduccion;
            if( nConTotal > RS_VIDA_MAX_REDUCCION_IP )
                nConTotal = RS_VIDA_MAX_REDUCCION_IP;
            int nFortTotal = nFortPrevia + nPasosReales;
            if( nFortTotal > 20 )
                nFortTotal = 20;

            AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyDecreaseAbility( IP_CONST_ABILITY_CON, nConTotal ), oPiel );
            if( nFortTotal > 0 )
                AddItemProperty( DURATION_TYPE_PERMANENT, ItemPropertyBonusSavingThrow( IP_CONST_SAVEBASETYPE_FORTITUDE, nFortTotal ), oPiel );

            if( GetItemInSlot( INVENTORY_SLOT_CARMOUR, oCriatura ) != oPiel )
                AssignCommand( oCriatura, ActionEquipItem( oPiel, INVENTORY_SLOT_CARMOUR ) );

            // 5) Con la piel equipada, dejar a la criatura con el mismo danio que tenia antes del ajuste (hasta 5 reintentos de equipar).
            AssignCommand( oCriatura, DelayCommand( 1.0, RS_vida_finalizar( oCriatura, oPiel, 5, nDanioPrevio ) ) );
        }
    }
}


// Lleva la vida de la criatura al promedio de sus dados de golpe.
// CORREGIDO (12/2026): se espera medio segundo para que la criatura termine de equipar lo que trae su plantilla
// (incluida su piel) antes de buscar la piel y calcular la vida.
void RS_vida_ajustarAPromedio( object oCriatura );
void RS_vida_ajustarAPromedio( object oCriatura ) {
    if( !GetIsObjectValid( oCriatura ) || GetIsPC( oCriatura ) )
        return;
    if( GetLocalInt( oCriatura, RS_VIDA_EXCLUIR_PN ) )
        return;
    AssignCommand( oCriatura, DelayCommand( 0.5, RS_vida_aplicar( oCriatura ) ) );
}
