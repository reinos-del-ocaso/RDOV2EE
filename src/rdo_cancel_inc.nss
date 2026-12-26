// (12/2026) Cancelar conjuros propios: sobre uno mismo, sobre otra criatura o sobre un área (radio de bola de fuego).
// Flujo: prc_remo_spell (cursor) -> rdo_nom_tgt -> rdo_cancel_tgt -> en combate borra directo, si no prc_remo_spl_cv.

const float RDO_CANCEL_RADIO   = RADIUS_SIZE_HUGE; // bola de fuego
const int   RDO_CANCEL_TODOS   = -1;
const string RDO_CANCEL_OBJ_LO = "RDOCancelObj";   // criatura elegida
const string RDO_CANCEL_LOC_LL = "RDOCancelLoc";   // punto elegido
const string RDO_CANCEL_AREA_LN = "RDOCancelArea"; // 1 = se eligió el suelo

// Conjuro hostil según spells.2da (lo que se considera efecto negativo)
int RDO_CancelEsNegativo( int nSpell ) {
    return Get2DAString( "spells", "HostileSetting", nSpell ) == "1";
}

// Conjuro que creó el área; -1 si no se sabe
int RDO_CancelSpellDeArea( object oAoE ) {
    if( !GetLocalInt( oAoE, "X2_AoE_BaseSaveDC" ) )
        return -1;
    return GetLocalInt( oAoE, "X2_AoE_SpellID" );
}

// El área mía que puso este efecto (telaraña, grasa...), o OBJECT_INVALID
object RDO_CancelAreaDelEfecto( object oPC, effect e ) {
    object o = GetEffectCreator( e );
    if( GetIsObjectValid( o ) && GetObjectType( o ) == OBJECT_TYPE_AREA_OF_EFFECT && GetAreaOfEffectCreator( o ) == oPC )
        return o;
    return OBJECT_INVALID;
}

// Conjuro del efecto si es mío (lanzado directo o desde un área mía); -1 si no lo es
int RDO_CancelSpellMio( object oPC, effect e ) {
    object oAoE = RDO_CancelAreaDelEfecto( oPC, e );
    if( GetEffectCreator( e ) != oPC && !GetIsObjectValid( oAoE ) )
        return -1;
    int nId = GetEffectSpellId( e );
    if( nId < 0 && GetIsObjectValid( oAoE ) )
        nId = RDO_CancelSpellDeArea( oAoE );
    return nId;
}

// Quita lo que el área le dejó puesto a las criaturas cercanas
void RDO_CancelRestosDeArea( object oAoE ) {
    location l = GetLocation( oAoE );
    object o = GetFirstObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO * 2.0, l );
    while( GetIsObjectValid( o ) ) {
        effect e = GetFirstEffect( o );
        while( GetIsEffectValid( e ) ) {
            if( GetEffectCreator( e ) == oAoE )
                RemoveEffect( o, e );
            e = GetNextEffect( o );
        }
        o = GetNextObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO * 2.0, l );
    }
}

// Termina un área: saca lo que dejó puesto y la borra
void RDO_CancelTerminarArea( object oAoE ) {
    if( !GetIsObjectValid( oAoE ) )
        return;
    RDO_CancelRestosDeArea( oAoE );
    DestroyObject( oAoE );
}

// Quita de oTarget los efectos de conjuros míos. nSpell = RDO_CANCEL_TODOS para cualquiera.
// Si el efecto viene de un área mía (o hay una del mismo conjuro encima), el área también se termina.
// Las áreas se terminan con DelayCommand: así se puede llamar dentro de un recorrido de formas.
void RDO_CancelQuitar( object oPC, object oTarget, int nSpell, int bSoloNegativos = FALSE ) {
    effect e = GetFirstEffect( oTarget );
    while( GetIsEffectValid( e ) ) {
        int nId = RDO_CancelSpellMio( oPC, e );
        if( nId >= 0 && ( nSpell == RDO_CANCEL_TODOS || nId == nSpell )
            && ( !bSoloNegativos || RDO_CancelEsNegativo( nId ) ) ) {
            object oAoE = RDO_CancelAreaDelEfecto( oPC, e );
            if( GetIsObjectValid( oAoE ) )
                DelayCommand( 0.0, RDO_CancelTerminarArea( oAoE ) );
            int i = 1;
            oAoE = GetNearestObject( OBJECT_TYPE_AREA_OF_EFFECT, oTarget, i );
            while( GetIsObjectValid( oAoE ) && GetDistanceBetween( oTarget, oAoE ) <= RDO_CANCEL_RADIO ) {
                if( GetAreaOfEffectCreator( oAoE ) == oPC && RDO_CancelSpellDeArea( oAoE ) == nId )
                    DelayCommand( 0.0, RDO_CancelTerminarArea( oAoE ) );
                oAoE = GetNearestObject( OBJECT_TYPE_AREA_OF_EFFECT, oTarget, ++i );
            }
            RemoveEffect( oTarget, e );
        }
        e = GetNextEffect( oTarget );
    }
}

// Borra las áreas de oPC cercanas al punto
void RDO_CancelQuitarAreas( object oPC, location l, int nSpell ) {
    // primero se anotan: limpiar los restos usa otra búsqueda de formas, que cortaría este recorrido
    int n = 0;
    object oAoE = GetFirstObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT );
    while( GetIsObjectValid( oAoE ) ) {
        if( GetAreaOfEffectCreator( oAoE ) == oPC
            && ( nSpell == RDO_CANCEL_TODOS || RDO_CancelSpellDeArea( oAoE ) == nSpell ) )
            SetLocalObject( oPC, "RDOCancelA" + IntToString( n++ ), oAoE );
        oAoE = GetNextObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT );
    }
    while( n > 0 ) {
        string sVar = "RDOCancelA" + IntToString( --n );
        oAoE = GetLocalObject( oPC, sVar );
        DeleteLocalObject( oPC, sVar );
        RDO_CancelTerminarArea( oAoE );
    }
}
