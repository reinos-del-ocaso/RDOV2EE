// (12/2026) Objetivo elegido para cancelar conjuros (lo anota rdo_nom_tgt). Ver rdo_cancel_inc.
#include "rdo_cancel_inc"
#include "inc_dynconv"

int EsAliado( object oPC, object o ) {
    return o == oPC || GetMaster( o ) == oPC || GetFactionEqual( o, oPC ) || GetIsFriend( o, oPC );
}

void main() {
    object oPC = OBJECT_SELF;

    if( !GetIsInCombat( oPC ) ) {
        StartDynamicConversation( "prc_remo_spl_cv", oPC );
        return;
    }

    // En combate no se pregunta: mis áreas cerca del punto, y sólo lo negativo sobre mí y mis aliados
    location l = GetLocalInt( oPC, RDO_CANCEL_AREA_LN )
                 ? GetLocalLocation( oPC, RDO_CANCEL_LOC_LL )
                 : GetLocation( GetLocalObject( oPC, RDO_CANCEL_OBJ_LO ) );
    RDO_CancelQuitarAreas( oPC, l, RDO_CANCEL_TODOS );

    RDO_CancelQuitar( oPC, oPC, RDO_CANCEL_TODOS, TRUE );
    object o = GetFirstObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO, l );
    while( GetIsObjectValid( o ) ) {
        if( EsAliado( oPC, o ) )
            RDO_CancelQuitar( oPC, o, RDO_CANCEL_TODOS, TRUE );
        o = GetNextObjectInShape( SHAPE_SPHERE, RDO_CANCEL_RADIO, l );
    }
    object oElegido = GetLocalObject( oPC, RDO_CANCEL_OBJ_LO );
    if( !GetLocalInt( oPC, RDO_CANCEL_AREA_LN ) && EsAliado( oPC, oElegido ) )
        RDO_CancelQuitar( oPC, oElegido, RDO_CANCEL_TODOS, TRUE );

    FloatingTextStringOnCreature( "Conjuros cancelados.", oPC, FALSE );
}
