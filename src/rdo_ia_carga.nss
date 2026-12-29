// rdo_ia_carga - (12/2026) Lo llama mod_onmoduleload: calcula una sola vez los datos de cada conjuro de ataque y los
// deja en el modulo; en combate solo se consultan (IA_datos en rdo_ia_caster).
// Columnas: dano promedio x10 por nivel, tope de niveles, cuanto neutraliza (0-100), salvacion (1 fort, 2 reflejos,
// 3 voluntad), de area, mental, dano fijo x10. IA_e: que estado deja y por cuantos turnos (lo cuantifica
// IA_valorEstado): 1 paralizado/aturdido, 2 sin atacar, 3 dormido, 4 enredado, 5 lento, 6 derribado, 7 cegado,
// 8 confundido, 9 muerte, 10 penalizador menor.

void IA_e( int nSpell, int nTipo, int nTurnos ) {
    SetLocalInt( GetModule(), "IAe" + IntToString( nSpell ), nTipo );
    SetLocalInt( GetModule(), "IAq" + IntToString( nSpell ), nTurnos );
}

// las aptitudes que dejan un estado se reconocen por el nombre; 0 = solo dano
int IA_estadoNombre( string s ) {
    s = GetStringUpperCase( s );
    if( FindSubString( s, "PARALY" ) >= 0 || FindSubString( s, "STUN" ) >= 0 || FindSubString( s, "PETRIF" ) >= 0 )
        return 1;
    if( FindSubString( s, "DAZE" ) >= 0 || FindSubString( s, "FEAR" ) >= 0 || FindSubString( s, "CHARM" ) >= 0 ||
        FindSubString( s, "DOMIN" ) >= 0 )
        return 2;
    if( FindSubString( s, "SLEEP" ) >= 0 )
        return 3;
    if( FindSubString( s, "WEB" ) >= 0 )
        return 4;
    if( FindSubString( s, "SLOW" ) >= 0 )
        return 5;
    if( FindSubString( s, "KNOCKDOWN" ) >= 0 )
        return 6;
    if( FindSubString( s, "BLIND" ) >= 0 )
        return 7;
    if( FindSubString( s, "CONFUS" ) >= 0 )
        return 8;
    if( FindSubString( s, "DEATH" ) >= 0 )
        return 9;
    if( FindSubString( s, "DRAIN" ) >= 0 || FindSubString( s, "WEAKEN" ) >= 0 || FindSubString( s, "DOOM" ) >= 0 ||
        FindSubString( s, "DISEASE" ) >= 0 || FindSubString( s, "POISON" ) >= 0 )
        return 10;
    return 0;
}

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
    SetLocalInt( oMod, "IAk" + k, Get2DAString( "spells", "Range", nSpell ) == "T" ); // de toque
    if( !nSale && sForma == "sphere" && Get2DAString( "spells", "Range", nSpell ) != "P" ) // radio de las areas que se apuntan: se pueden tirar pasando al blanco
        SetLocalFloat( oMod, "IAr" + k, StringToFloat( Get2DAString( "spells", "TargetSizeX", nSpell ) ) );
}

// solo deja un estado
void IA_x( int nSpell, int nTipo, int nTurnos, int a, int s ) {
    IA_d( nSpell, 0, 0, 1, s, a, 0, 0 );
    IA_e( nSpell, nTipo, nTurnos );
}

// aptitudes de criatura: se reconocen por el nombre en spells.2da
void IA_aptitudes() {
    int i;
    for( i = 195; i <= 300; i++ ) {
        string s = Get2DAString( "spells", "Label", i );
        int e = IA_estadoNombre( s );
        if( !e && ( GetStringLeft( s, 5 ) == "Gaze_" || ( GetStringLeft( s, 5 ) == "Howl_" && s != "Howl_Sonic" ) ) )
            e = 2;
        if( e && ( GetStringLeft( s, 5 ) == "Bolt_" || GetStringLeft( s, 5 ) == "Cone_" || GetStringLeft( s, 5 ) == "Howl_" ||
                   GetStringLeft( s, 5 ) == "Gaze_" || GetStringLeft( s, 6 ) == "Pulse_" || GetStringLeft( s, 14 ) == "Dragon_Breath_" ) ) {
            // no hacen dano: valen por lo que dejan
            int nArea = GetStringLeft( s, 5 ) != "Bolt_";
            IA_d( i, 0, 0, 1, e == 1 || e == 9 || e == 10 ? 1 : e == 4 || e == 6 ? 2 : 3, nArea, e == 2 || e == 8, 0 );
            IA_e( i, e, e == 6 ? 1 : 2 );
        } else if( GetStringLeft( s, 5 ) == "Bolt_" )
            IA_d( i, 18, 20, 0, 2, 0, 0, 0 );
        else if( GetStringLeft( s, 5 ) == "Cone_" )
            IA_d( i, 15, 20, 0, 2, 1, 0, 0 );
        else if( GetStringLeft( s, 14 ) == "Dragon_Breath_" )
            IA_d( i, 30, 20, 0, 2, 1, 0, 0 );
        else if( GetStringLeft( s, 6 ) == "Pulse_" )
            IA_d( i, 10, 20, 0, 2, 1, 0, 0 );
        else if( s == "Howl_Sonic" )
            IA_d( i, 10, 20, 0, 1, 1, 0, 0 );
    }
    IA_d( SPELLABILITY_GOLEM_BREATH_GAS, 0, 0, 40, 1, 1, 0, 100 );
    IA_e( SPELLABILITY_GOLEM_BREATH_GAS, 10, 3 );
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
    IA_d( 1970, 0, 0, 35, 2, 1, 0, 0 ); // enmaranar racial
    IA_d( SPELL_DARKNESS, 0, 0, 30, 0, 1, 0, 0 );
    IA_e( 1970, 4, 2 );
    IA_e( SPELL_DARKNESS, 7, 2 );
    // aptitudes y conjuros que usan las criaturas de las tablas (valores estimados)
    IA_x( 16, 2, 2, 0, 3 );
    IA_x( 15, 2, 2, 0, 3 );
    IA_x( 43, 2, 2, 0, 3 );
    IA_x( 45, 2, 2, 0, 3 );
    IA_x( 44, 2, 2, 0, 3 );
    IA_x( 155, 2, 2, 0, 3 );
    IA_x( 129, 10, 3, 0, 1 );
    IA_x( 132, 1, 2, 0, 0 );
    IA_x( 87, 9, 2, 0, 1 );
    IA_x( 75, 6, 1, 1, 1 );
    IA_x( 805, 10, 3, 1, 1 );
    IA_x( 306, 10, 3, 1, 1 );
    IA_x( 686, 2, 2, 1, 3 );
    IA_x( 276, 2, 2, 1, 3 );
    IA_x( 190, 9, 2, 1, 1 );
    IA_x( 194, 1, 1, 1, 3 );
    IA_x( 3222, 1, 1, 1, 3 );
    IA_x( 713, 1, 2, 1, 3 );
    IA_x( 551, 1, 2, 1, 3 );
    IA_x( 552, 2, 2, 0, 3 );
    IA_x( 763, 1, 1, 1, 3 );
    IA_d( 76, 25, 10, 0, 2, 1, 0, 0 );
    IA_d( 498, 0, 0, 0, 2, 1, 0, 120 );
    IA_d( 135, 0, 0, 0, 2, 1, 0, 300 );
    IA_d( 188, 35, 20, 0, 0, 0, 0, 0 );
    IA_d( 278, 0, 0, 0, 2, 1, 0, 70 );
    IA_d( 279, 0, 0, 0, 2, 1, 0, 70 );
    IA_d( 264, 0, 0, 0, 2, 1, 0, 100 );
    IA_d( 370, 0, 0, 0, 3, 1, 0, 150 );
    IA_d( 3179, 20, 10, 0, 3, 1, 0, 0 );
    IA_d( 518, 35, 10, 0, 2, 0, 0, 0 );
    IA_d( 5, 35, 20, 0, 2, 1, 0, 0 );      // barrera de cuchillas
    IA_d( 191, 0, 0, 0, 2, 1, 0, 150 );    // muro de fuego
    IA_x( 18, 9, 2, 1, 1 );                // circulo de muerte
    IA_x( 110, 7, 3, 1, 1 );               // ceguera y sordera en masa
    IA_x( 497, 1, 3, 1, 1 );               // mirada petrificante
    IA_x( 127, 9, 2, 0, 3 );               // asesino fantasmal
    IA_x( 566, 10, 3, 1, 3 );              // plaga maligna
    IA_x( 731, 4, 2, 1, 2 );               // telarana de bebilith
    IA_d( 11, 35, 10, 0, 2, 1, 0, 0 ); // Call_Lightning
    IA_d( 60, 0, 0, 0, 2, 0, 0, 140 ); // Flame_Lash
    IA_d( 516, 35, 15, 0, 2, 0, 0, 0 ); // Ball_Lightning
    IA_x( 437, 9, 2, 0, 1 ); // Drown
    IA_x( 569, 2, 2, 1, 1 ); // Cloud_of_Bewilderment
    IA_d( 3147, 0, 0, 0, 0, 0, 0, 150 ); // Lesser_Fire_Orb
    IA_d( 3103, 35, 15, 0, 0, 0, 0, 0 ); // Fire_Orb
    IA_d( 3109, 0, 0, 0, 0, 0, 0, 90 ); // Burning_Bolt
    IA_d( 3178, 35, 5, 0, 2, 1, 0, 0 ); // Snillocs_Snowball
    IA_d( 521, 0, 0, 0, 1, 0, 0, 60 ); // Horizikauls_Boom
    IA_d( 520, 18, 10, 0, 2, 1, 0, 0 ); // Gedlees_Electric_Loop
    IA_x( 366, 9, 2, 0, 1 ); // Destruction
    IA_x( 485, 1, 3, 0, 1 ); // Flesh_to_stone
    IA_x( 64, 1, 2, 0, 1 ); // Ghoul_Touch
    SetLocalInt( GetModule(), "IAp805", 2 ); // hedor y niebla salen del cuerpo
    SetLocalInt( GetModule(), "IAp306", 2 );
    IA_e( SPELL_CONFUSION, 8, 2 );
    IA_e( SPELL_FEAR, 2, 2 );
    IA_e( SPELL_SLEEP, 3, 2 );
    IA_e( SPELL_COLOR_SPRAY, 3, 2 );
    IA_e( SPELL_SOUND_BURST, 1, 1 );
    IA_e( SPELL_SLOW, 5, 3 );
    IA_e( SPELL_EVARDS_BLACK_TENTACLES, 1, 2 );
    IA_e( SPELL_STINKING_CLOUD, 2, 2 );
    IA_e( SPELL_ENTANGLE, 4, 2 );
    IA_e( SPELL_WEB, 4, 2 );
    IA_e( SPELL_GREASE, 6, 1 );
    IA_e( SPELL_FINGER_OF_DEATH, 9, 2 );
    IA_e( SPELL_SLAY_LIVING, 9, 2 );
    IA_e( SPELL_HOLD_MONSTER, 1, 3 );
    IA_e( SPELL_HOLD_PERSON, 1, 3 );
    IA_e( SPELL_BESTOW_CURSE, 10, 3 );
    IA_e( SPELL_BLINDNESS_AND_DEAFNESS, 7, 3 );
    IA_e( SPELL_DOOM, 10, 3 );
    IA_e( SPELL_DAZE, 2, 1 );
    IA_e( SPELL_FLARE, 10, 2 );
}
