// (12/2026) Clicks en el libro de conjuros para las clases del juego (ver rdo_libro_inc). Lo llama prc_nui_sb_event.
#include "rdo_libro_inc"

int RDO_libroTipos( int nConjuro ) { // TargetType de spells.2da a tipos de objeto del cursor
    int n = HexToInt( Get2DACache( "spells", "TargetType", nConjuro ) );
    int nTipos = 0;
    if( n & 0x03 ) nTipos = nTipos | OBJECT_TYPE_CREATURE;
    if( n & 0x04 ) nTipos = nTipos | OBJECT_TYPE_TILE;
    if( n & 0x08 ) nTipos = nTipos | OBJECT_TYPE_ITEM;
    if( n & 0x10 ) nTipos = nTipos | OBJECT_TYPE_DOOR;
    if( n & 0x20 ) nTipos = nTipos | OBJECT_TYPE_PLACEABLE;
    return nTipos;
}

void main() {
    object oPC = NuiGetEventPlayer();
    string sId = NuiGetEventElement();
    int nBoton = JsonGetInt( JsonObjectGet( NuiGetEventPayload(), "mouse_btn" ) );

    if( GetStringLeft( sId, GetStringLength( RDO_LIBRO_METAB ) ) == RDO_LIBRO_METAB ) {
        int nMeta = StringToInt( GetStringRight( sId, GetStringLength( sId ) - GetStringLength( RDO_LIBRO_METAB ) ) );
        SetLocalInt( oPC, RDO_LIBRO_META, GetLocalInt( oPC, RDO_LIBRO_META ) == nMeta ? 0 : nMeta );
        ExecuteScript( "prc_nui_sb_view", oPC );
        return;
    }

    int i = StringToInt( GetStringRight( sId, GetStringLength( sId ) - GetStringLength( RDO_LIBRO_SPELL ) ) );
    json jDato = JsonArrayGet( GetLocalJson( oPC, RDO_LIBRO_BOTONES ), i );
    if( jDato == JsonNull() )
        return;
    int nConjuro = JsonGetInt( JsonArrayGet( jDato, 0 ) );
    int nClase = GetLocalInt( oPC, PRC_SPELLBOOK_SELECTED_CLASSID_VAR );

    if( nBoton == NUI_PAYLOAD_BUTTON_RIGHT_CLICK ) {
        CreateSpellDescriptionNUI( oPC, 0, nConjuro, nConjuro, nClase );
        return;
    }
    if( nBoton != NUI_PAYLOAD_BUTTON_LEFT_CLICK )
        return;

    // conjuro radial: primero se elige la opción
    if( !JsonGetInt( JsonArrayGet( jDato, 3 ) ) && Get2DACache( "spells", "SubRadSpell1", nConjuro ) != "" ) {
        SetLocalJson( oPC, RDO_LIBRO_RADIAL, jDato );
        ExecuteScript( "prc_nui_sb_view", oPC );
        return;
    }

    SetLocalInt( oPC, "RDOLibroS", nConjuro );
    SetLocalInt( oPC, "RDOLibroM", JsonGetInt( JsonArrayGet( jDato, 1 ) ) );
    SetLocalInt( oPC, "RDOLibroD", JsonGetInt( JsonArrayGet( jDato, 2 ) ) );
    SetLocalInt( oPC, "RDOLibroC", nClase );
    SetLocalInt( oPC, "RDOLibroE", JsonGetInt( JsonArrayGet( jDato, 3 ) ) == 2 );

    string sRango = GetStringUpperCase( Get2DACache( "spells", "Range", nConjuro ) );
    if( sRango == "P" ) {
        RDO_libroLanzar( oPC, oPC, GetLocation( oPC ) );
        return;
    }
    int nFila = sRango == "T" ? 1 : sRango == "S" ? 2 : sRango == "M" ? 3 : 4;
    string sForma = GetStringUpperCase( Get2DACache( "spells", "TargetShape", nConjuro ) );
    int nForma = sForma == "CONE" ? SPELL_TARGETING_SHAPE_CONE : sForma == "SPHERE" ? SPELL_TARGETING_SHAPE_SPHERE :
                 sForma == "RECTANGLE" ? SPELL_TARGETING_SHAPE_RECT : sForma == "HSPHERE" ? SPELL_TARGETING_SHAPE_HSPHERE : SPELL_TARGETING_SHAPE_NONE;
    SetLocalString( oPC, NUI_SPELLBOOK_ON_TARGET_ACTION_VAR, "RDO_LIBRO" );
    SetEnterTargetingModeData( oPC, nForma, StringToFloat( Get2DACache( "spells", "TargetSizeX", nConjuro ) ),
        StringToFloat( Get2DACache( "spells", "TargetSizeY", nConjuro ) ), StringToInt( Get2DACache( "spells", "TargetFlags", nConjuro ) ),
        StringToFloat( Get2DACache( "ranges", "PrimaryRange", nFila ) ) );
    EnterTargetingMode( oPC, RDO_libroTipos( nConjuro ) );
}
