// rdo_ia_carga - (12/2026) Lo llama mod_onmoduleload: calcula una sola vez los datos de cada conjuro de ataque y los
// deja en el modulo; en combate solo se consultan (IA_datos en rdo_ia_caster).
// Columnas: dano promedio x10 por nivel, tope de niveles, cuanto neutraliza (0-100), salvacion (1 fort, 2 reflejos,
// 3 voluntad), de area, mental, dano fijo x10.

void IA_d( int nSpell, int d, int t, int n, int s, int a, int m, int f ) {
    object oMod = GetModule();
    string k = IntToString( nSpell );
    SetLocalInt( oMod, "IAd" + k, d );
    SetLocalInt( oMod, "IAt" + k, t );
    SetLocalInt( oMod, "IAn" + k, n );
    SetLocalInt( oMod, "IAs" + k, s );
    SetLocalInt( oMod, "IAa" + k, a );
    SetLocalInt( oMod, "IAm" + k, m );
    SetLocalInt( oMod, "IAf" + k, f );
    SetLocalInt( oMod, "IAl" + k, StringToInt( Get2DAString( "spells", "Innate", nSpell ) ) );
    // de donde sale: 2 = pulso alrededor del propio lanzador, 1 = cono/aliento/aullido/mirada (sale de el, no lo agarra)
    string sNombre = Get2DAString( "spells", "Label", nSpell ), sForma = Get2DAString( "spells", "TargetShape", nSpell );
    int nSale = 0;
    if( GetStringLeft( sNombre, 6 ) == "Pulse_" )
        nSale = 2;
    else if( nSpell == SPELL_LIGHTNING_BOLT || nSpell == SPELL_CHAIN_LIGHTNING || sForma == "cone" || sForma == "hcone" || GetStringLeft( sNombre, 5 ) == "Cone_" ||
             GetStringLeft( sNombre, 14 ) == "Dragon_Breath_" || GetStringLeft( sNombre, 5 ) == "Howl_" ||
             GetStringLeft( sNombre, 5 ) == "Gaze_" )
        nSale = 1;
    SetLocalInt( oMod, "IAp" + k, nSale );
    if( !nSale && sForma == "sphere" && Get2DAString( "spells", "Range", nSpell ) != "P" ) // radio de las areas que se apuntan: se pueden tirar pasando al blanco
        SetLocalFloat( oMod, "IAr" + k, StringToFloat( Get2DAString( "spells", "TargetSizeX", nSpell ) ) );
}

// aptitudes de criatura: se reconocen por el nombre en spells.2da
void IA_aptitudes() {
    int i;
    for( i = 195; i <= 300; i++ ) {
        string s = Get2DAString( "spells", "Label", i );
        if( GetStringLeft( s, 5 ) == "Bolt_" )
            IA_d( i, 18, 20, 0, 2, 0, 0, 0 );
        else if( GetStringLeft( s, 5 ) == "Cone_" )
            IA_d( i, 15, 20, 0, 2, 1, 0, 0 );
        else if( GetStringLeft( s, 14 ) == "Dragon_Breath_" )
            IA_d( i, 30, 20, 0, 2, 1, 0, 0 );
        else if( GetStringLeft( s, 6 ) == "Pulse_" )
            IA_d( i, 10, 20, 0, 2, 1, 0, 0 );
        else if( GetStringLeft( s, 5 ) == "Howl_" || GetStringLeft( s, 5 ) == "Gaze_" )
            IA_d( i, 0, 0, 50, 3, 1, 1, 0 );
    }
    IA_d( SPELLABILITY_GOLEM_BREATH_GAS, 0, 0, 40, 1, 1, 0, 100 );
    IA_d( 775, 0, 0, 0, 2, 1, 0, 140 ); // roca de gigante
}

void main() {
    IA_aptitudes();
    IA_d( SPELL_METEOR_SWARM, 0, 0, 0, 2, 1, 0, 700 );
    IA_d( SPELL_HORRID_WILTING, 45, 25, 0, 1, 1, 0, 0 );
    IA_d( SPELL_FIRE_STORM, 35, 20, 0, 2, 1, 0, 0 );
    IA_d( SPELL_CHAIN_LIGHTNING, 35, 20, 0, 2, 1, 0, 0 );
    IA_d( SPELL_FLAME_STRIKE, 35, 15, 0, 2, 1, 0, 0 );
    IA_d( SPELL_CONE_OF_COLD, 35, 15, 0, 2, 1, 0, 0 );
    IA_d( SPELL_ICE_STORM, 0, 0, 0, 0, 1, 0, 200 );
    IA_d( SPELL_FIREBALL, 35, 10, 0, 2, 1, 0, 0 );
    IA_d( SPELL_LIGHTNING_BOLT, 35, 10, 0, 2, 1, 0, 0 );
    IA_d( SPELL_BURNING_HANDS, 25, 5, 0, 2, 1, 0, 0 );
    IA_d( SPELL_SOUND_BURST, 0, 0, 50, 3, 1, 0, 45 );
    IA_d( SPELL_CONFUSION, 0, 0, 70, 3, 1, 1, 0 );
    IA_d( SPELL_FEAR, 0, 0, 65, 3, 1, 1, 0 );
    IA_d( SPELL_SLEEP, 0, 0, 75, 3, 1, 1, 0 );
    IA_d( SPELL_COLOR_SPRAY, 0, 0, 60, 3, 1, 1, 0 );
    IA_d( SPELL_SLOW, 0, 0, 40, 3, 1, 0, 0 );
    IA_d( SPELL_EVARDS_BLACK_TENTACLES, 0, 0, 60, 1, 1, 0, 100 );
    IA_d( SPELL_STINKING_CLOUD, 0, 0, 55, 1, 1, 0, 0 );
    IA_d( SPELL_ENTANGLE, 0, 0, 35, 2, 1, 0, 0 );
    IA_d( SPELL_WEB, 0, 0, 45, 2, 1, 0, 0 );
    IA_d( SPELL_GREASE, 0, 0, 25, 2, 1, 0, 0 );
    IA_d( SPELL_FINGER_OF_DEATH, 0, 0, 100, 1, 0, 0, 0 );
    IA_d( SPELL_SLAY_LIVING, 0, 0, 100, 1, 0, 0, 0 );
    IA_d( SPELL_HOLD_MONSTER, 0, 0, 90, 3, 0, 1, 0 );
    IA_d( SPELL_HOLD_PERSON, 0, 0, 90, 3, 0, 1, 0 );
    IA_d( SPELL_SEARING_LIGHT, 23, 10, 0, 0, 0, 0, 0 );
    IA_d( SPELL_FLAME_ARROW, 35, 20, 0, 2, 0, 0, 0 );
    IA_d( SPELL_MELFS_ACID_ARROW, 0, 0, 0, 0, 0, 0, 150 );
    IA_d( SPELL_BESTOW_CURSE, 0, 0, 30, 3, 0, 0, 0 );
    IA_d( SPELL_BLINDNESS_AND_DEAFNESS, 0, 0, 50, 1, 0, 0, 0 );
    IA_d( SPELL_MAGIC_MISSILE, 0, 0, 0, 0, 0, 0, 140 );
    IA_d( SPELL_NEGATIVE_ENERGY_RAY, 0, 0, 0, 3, 0, 0, 100 );
    IA_d( SPELL_DOOM, 0, 0, 15, 3, 0, 1, 0 );
    IA_d( SPELL_DAZE, 0, 0, 30, 3, 0, 1, 0 );
    IA_d( SPELL_FLARE, 0, 0, 8, 1, 0, 0, 0 );
    IA_d( SPELL_RAY_OF_FROST, 0, 0, 0, 0, 0, 0, 30 );
    IA_d( SPELL_ACID_SPLASH, 0, 0, 0, 0, 0, 0, 30 );
    IA_d( SPELL_ELECTRIC_JOLT, 0, 0, 0, 0, 0, 0, 30 );
}
