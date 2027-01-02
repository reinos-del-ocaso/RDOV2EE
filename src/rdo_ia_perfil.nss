// rdo_ia_perfil - (12/2026) Al final de nw_c2_default9: le pone a la criatura su script de decision en combate.
// Los dragones van con rdo_ia_dragon. Sin perfil (queda la IA de siempre): aptitudes no contempladas, plot, seguidores, civiles y los que ya
// traen uno propio.
#include "x2_inc_switches"
#include "rdo_ia_ficha_inc"

// los dragones van todos con su perfil: lo que no tengan cargado simplemente no lo usan
void IA_dragon() {
    SetLocalInt( OBJECT_SELF, "RDOdragon", TRUE ); // nw_c2_default6 anota quien le hace danio
    IA_fichaDotes();
    SetLocalInt( OBJECT_SELF, "RDOmarcial", TRUE ); // sin conjuros no huye: pelea
    SetLocalString( OBJECT_SELF, "RDOiaConj", IA_tiene() );
    int nMod = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
    nMod = nSab > nMod ? nSab : nMod;
    SetLocalInt( OBJECT_SELF, "RDOiaMod", nCar > nMod ? nCar : nMod );
    IA_fichaAptitudes();
    // los alientos los maneja rdo_ia_dragon, con su propia espera
    string s = GetLocalString( OBJECT_SELF, "RDOiaApt" ), sQueda = "";
    int p = FindSubString( s, "," );
    while( p > 0 ) {
        int n = StringToInt( GetStringLeft( s, p ) );
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
        if( n != 771 && FindSubString( Get2DAString( "spells", "Label", n ), "Breath" ) < 0 )
            sQueda += IntToString( n ) + ",";
    }
    SetLocalString( OBJECT_SELF, "RDOiaApt", sQueda );
    SetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT", "rdo_ia_dragon" );
}

void main() {
    if( GetPlotFlag() || GetIsObjectValid( GetMaster() ) ||
        GetLocalInt( OBJECT_SELF, "INFcivil" ) || GetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT" ) != "" )
        return;
    // (1/2027) beholder grande: IA propia (los rayos los hace el script), sin la del juego base
    if( ( GetAppearanceType( OBJECT_SELF ) == 401 || GetAppearanceType( OBJECT_SELF ) == 402 ) && GetHitDice( OBJECT_SELF ) >= 8 ) {
        DeleteLocalString( OBJECT_SELF, "X2_SPECIAL_COMBAT_AI_SCRIPT" );
        IA_fichaDotes();
        SetLocalInt( OBJECT_SELF, "RDOmarcial", TRUE );
        DelayCommand( 3.0, IA_inmunidades() );
        SetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT", "rdo_ia_beholder" );
        return;
    }
    DelayCommand( 1.0, ExecuteScript( "rdo_ia_buff", OBJECT_SELF ) ); // potenciadores y auras, con cualquier IA
    DelayCommand( 3.0, IA_inmunidades() ); // con los buffs iniciales ya puestos
    if( GetRacialType( OBJECT_SELF ) == RACIAL_TYPE_DRAGON ) {
        IA_dragon();
        return;
    }
    // solo si sabe usar todas sus aptitudes (ataque o estado con datos, apoyo, potenciador, aura, invocacion); con
    // otras (cambiar de forma aparte, que se ignora) sigue la IA de siempre
    int i, bApoya = FALSE;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        int n = GetSpellAbilitySpell( OBJECT_SELF, i );
        string sApt = Get2DAString( "spells", "Label", n ), k = IntToString( n );
        object oMod = GetModule();
        if( IA_aptApoyo( sApt ) )
            bApoya = TRUE;
        else if( !( GetLocalInt( oMod, "IAd" + k ) + GetLocalInt( oMod, "IAn" + k ) + GetLocalInt( oMod, "IAf" + k ) ) &&
                 !RDO_esBuff( n ) && !RDO_esInvocacion( n ) && GetStringLeft( sApt, 5 ) != "Aura_" &&
                 FindSubString( ",Darkness,Race_Darkness,Continual_Flame,Light,Identify,Legend_Lore,Race_Clair,Clairaudience_and_Clairvoyance,Etherealness,Polymorph_Self,Animate_Dead,Create_Undead,Remove_Curse,Remove_Fear,Heal,GWildShape_DriderDarkness,Invisibility_Sphere,EyeballRay0,Wilder_WildSurge_6-10_RadialMaster,", "," + sApt + "," ) < 0 )
            return;
    }
    int nHD = GetHitDice( OBJECT_SELF );
    int nLanza = IA_nivel( CLASS_TYPE_WIZARD, CLASS_TYPE_SORCERER, CLASS_TYPE_CLERIC ) + IA_nivel( CLASS_TYPE_DRUID, CLASS_TYPE_BARD );
    int nPelea = IA_nivel( CLASS_TYPE_FIGHTER, CLASS_TYPE_ROGUE, CLASS_TYPE_HUMANOID ) +
                 IA_nivel( CLASS_TYPE_MONSTROUS, CLASS_TYPE_ANIMAL, CLASS_TYPE_VERMIN ) +
                 IA_nivel( CLASS_TYPE_GIANT, CLASS_TYPE_UNDEAD, CLASS_TYPE_COMMONER ) +
                 IA_nivel( CLASS_TYPE_BARBARIAN, CLASS_TYPE_MONK ) +
                 IA_nivel( CLASS_TYPE_PALADIN, CLASS_TYPE_RANGER, CLASS_TYPE_ABERRATION ) +
                 IA_nivel( CLASS_TYPE_CONSTRUCT, CLASS_TYPE_ELEMENTAL, CLASS_TYPE_FEY ) +
                 IA_nivel( CLASS_TYPE_BEAST, CLASS_TYPE_MAGICAL_BEAST, CLASS_TYPE_OUTSIDER ) +
                 IA_nivel( CLASS_TYPE_SHAPECHANGER, CLASS_TYPE_ASSASSIN, CLASS_TYPE_BLACKGUARD ) +
                 IA_nivel( 38 /* cieno */, 52 /* Battlerager */, 56 /* Warpriest */ ); // dragones no
    int f = IA_fichaDotes();
    string s = "";
    int bPelea = !nLanza && nPelea == nHD;
    // paladines y exploradores van siempre al hibrido, tengan o no conjuros
    if( IA_nivel( CLASS_TYPE_PALADIN, CLASS_TYPE_RANGER ) )
        bApoya = TRUE;
    // lanzador: mas de la mitad de sus niveles; hibrido: pelea y ademas conjuros o apoyo (y las mezclas y clases que no
    // entran en lo demas); el resto, cuerpo a cuerpo o a distancia segun el arma
    if( nLanza * 2 > nHD )
        s = "rdo_ia_caster";
    else if( !bPelea || bApoya )
        s = "rdo_ia_hibrido";
    else
        s = GetLocalInt( OBJECT_SELF, "RDOarma" ) == 2 ? "rdo_ia_rango" : "rdo_ia_melee";
    if( s == "rdo_ia_caster" || s == "rdo_ia_hibrido" ) {
        SetLocalInt( OBJECT_SELF, "RDOmarcial", s == "rdo_ia_hibrido" );
        SetLocalString( OBJECT_SELF, "RDOiaConj", IA_tiene() );
        int nMod = GetAbilityModifier( ABILITY_INTELLIGENCE ), nSab = GetAbilityModifier( ABILITY_WISDOM ), nCar = GetAbilityModifier( ABILITY_CHARISMA );
        nMod = nSab > nMod ? nSab : nMod;
        SetLocalInt( OBJECT_SELF, "RDOiaMod", nCar > nMod ? nCar : nMod ); // para la CD de sus conjuros
    }
    if( s != "" ) {
        SetLocalString( OBJECT_SELF, "AI_CUSTOM_AI_SCRIPT", s );
        IA_fichaAptitudes();
        // entrenado en sigilo: espera escondido
        // Sin "esconderse a plena vista" se la presta un segundo: aparece escondido aunque ya lo esten mirando.
        if( GetSkillRank( SKILL_HIDE ) + GetSkillRank( SKILL_MOVE_SILENTLY ) > 2 * GetHitDice( OBJECT_SELF ) ) {
            if( !GetHasFeat( FEAT_HIDE_IN_PLAIN_SIGHT ) )
                ApplyEffectToObject( DURATION_TYPE_TEMPORARY, SupernaturalEffect( EffectBonusFeat( FEAT_HIDE_IN_PLAIN_SIGHT ) ),
                                     OBJECT_SELF, 1.0 );
            else // lo tiene de verdad: puede volver a esconderse en plena pelea (IA_esconderse)
                SetLocalInt( OBJECT_SELF, "RDOdotes", f | 262144 );
            DelayCommand( 0.1, SetActionMode( OBJECT_SELF, ACTION_MODE_STEALTH, TRUE ) );
        }
    }
}
