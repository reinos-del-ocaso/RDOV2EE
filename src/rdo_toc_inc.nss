// rdo_toc_inc - Tocar un instrumento en las tabernas (12/2026). Prefijo TOC_.
// Los instrumentos llevan "poder único" y al usarlos en una taberna se corre rdo_tocar. El poder se agrega al adquirirlos
// (también al entrar al módulo), así vale para los que ya estaban comprados.

int TOC_esInstrumento( object item );
int TOC_esInstrumento( object item ) {
    string s = GetResRef( item );
    return s == "ips_harp" || s == "ips_lute" || s == "ips_pipes" || s == "ips_tambourine"
        || s == "ips_violinbow" || s == "ips_violinf" || s == "ips_violinm";
}

void TOC_dotar( object item );
void TOC_dotar( object item ) {
    if( !TOC_esInstrumento( item ) || GetItemHasItemProperty( item, ITEM_PROPERTY_CAST_SPELL ) )
        return;
    AddItemProperty( DURATION_TYPE_PERMANENT,
        ItemPropertyCastSpell( IP_CONST_CASTSPELL_UNIQUE_POWER_SELF_ONLY, IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE ), item );
}
