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

// Quita de oTarget los efectos de conjuros puestos por oPC. nSpell = RDO_CANCEL_TODOS para cualquiera.
void RDO_CancelQuitar( object oPC, object oTarget, int nSpell, int bSoloNegativos = FALSE ) {
    effect e = GetFirstEffect( oTarget );
    while( GetIsEffectValid( e ) ) {
        int nId = GetEffectSpellId( e );
        if( nId >= 0 && GetEffectCreator( e ) == oPC
            && ( nSpell == RDO_CANCEL_TODOS || nId == nSpell )
            && ( !bSoloNegativos || RDO_CancelEsNegativo( nId ) ) )
            RemoveEffect( oTarget, e );
        e = GetNextEffect( oTarget );
    }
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
        RDO_CancelRestosDeArea( oAoE );
        DestroyObject( oAoE );
    }
}
