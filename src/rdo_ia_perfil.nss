// rdo_ia_perfil - (12/2026) Al final de nw_c2_default9: le pone a la criatura su script de decision en combate.
// Sin perfil (queda la IA de siempre): dragones, aptitudes especiales, plot, seguidores, civiles, los que ya traen uno
// propio y las clases que no estan aca.
int IA_nivel( int a, int b = CLASS_TYPE_INVALID, int c = CLASS_TYPE_INVALID ) {
    return GetLevelByClass( a ) + ( b == CLASS_TYPE_INVALID ? 0 : GetLevelByClass( b ) ) +
           ( c == CLASS_TYPE_INVALID ? 0 : GetLevelByClass( c ) );
}

void main() {
    if( GetRacialType( OBJECT_SELF ) == RACIAL_TYPE_DRAGON || GetPlotFlag() || GetIsObjectValid( GetMaster() ) ||
        GetLocalInt( OBJECT_SELF, "INFcivil" ) || GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" ) != "" )
        return;
    // solo con aptitudes que sabe usar (ataques y auras); con otras (furia, invocar...) sigue la IA de siempre
    int i;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        string sApt = Get2DAString( "spells", "Label", GetSpellAbilitySpell( OBJECT_SELF, i ) );
        if( GetStringLeft( sApt, 5 ) != "Bolt_" && GetStringLeft( sApt, 5 ) != "Cone_" && GetStringLeft( sApt, 6 ) != "Pulse_" &&
            GetStringLeft( sApt, 5 ) != "Howl_" && GetStringLeft( sApt, 5 ) != "Gaze_" && GetStringLeft( sApt, 5 ) != "Aura_" &&
            GetStringLeft( sApt, 13 ) != "Dragon_Breath" )
            return;
    }
    int nHD = GetHitDice( OBJECT_SELF );
    int nLanza = IA_nivel( CLASS_TYPE_WIZARD, CLASS_TYPE_SORCERER, CLASS_TYPE_CLERIC ) + IA_nivel( CLASS_TYPE_DRUID, CLASS_TYPE_BARD );
    int nPelea = IA_nivel( CLASS_TYPE_FIGHTER, CLASS_TYPE_ROGUE, CLASS_TYPE_HUMANOID ) +
                 IA_nivel( CLASS_TYPE_MONSTROUS, CLASS_TYPE_ANIMAL, CLASS_TYPE_VERMIN ) +
                 IA_nivel( CLASS_TYPE_GIANT, CLASS_TYPE_UNDEAD, CLASS_TYPE_COMMONER ) +
                 IA_nivel( CLASS_TYPE_BARBARIAN, CLASS_TYPE_MONK );
    int f = ( GetHasFeat( FEAT_POWER_ATTACK ) ? 1 : 0 ) | ( GetHasFeat( FEAT_KNOCKDOWN ) ? 2 : 0 ) |
            ( GetHasFeat( FEAT_BARBARIAN_RAGE ) ? 4 : 0 ) | ( GetHasFeat( FEAT_SMITE_GOOD ) ? 8 : 0 ) |
            ( GetHasFeat( FEAT_RAPID_SHOT ) ? 16 : 0 ) | ( GetHasFeat( FEAT_FLURRY_OF_BLOWS ) ? 32 : 0 ) |
            ( GetHasFeat( FEAT_TURN_UNDEAD ) ? 64 : 0 ) | ( GetHasFeat( FEAT_BARD_SONGS ) ? 128 : 0 );
    SetLocalInt( OBJECT_SELF, "RDOdotes", f );
    string s = "";
    if( nLanza * 2 > nHD ) {
        s = "rdo_ia_caster";
        int nMod = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
        nMod = nSab > nMod ? nSab : nMod;
        SetLocalInt( OBJECT_SELF, "RDOiaMod", nCar > nMod ? nCar : nMod ); // para la CD de sus conjuros
        DelayCommand( 2.0, ExecuteScript( "rdo_ia_buff", OBJECT_SELF ) ); // ya estan sus aliados
    } else if( !nLanza && nPelea == nHD ) {
        s = GetLocalInt( OBJECT_SELF, "RDOarma" ) == 2 ? "rdo_ia_rango" : "rdo_ia_melee";
    }
    if( s != "" )
        SetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT", s );
}
