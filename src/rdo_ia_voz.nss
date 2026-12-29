// rdo_ia_voz - (12/2026) Lo que grita una criatura. Local RDOvozTipo: 1 grito de guerra, 2 aviso de invisible, 3 huida.
// Gente (humanos, elfos, enanos...): frases en castellano. Orcos, trasgos, gnolls, reptilianos y gigantes: su grito o
// algo en su idioma, nunca en claro. Sin idioma: solo rugen al atacar; ni avisan ni gritan al huir (la logica corre igual).
#include "dmfi_voice_inc"

string RDO_frase( int nTipo, int i ) {
    if( nTipo == 1 )
        switch( i ) {
            case 0: return "¡A por ellos!";
            case 1: return "¡No dejen a ninguno!";
            case 2: return "¡Sin piedad!";
            case 3: return "¡Que no escapen!";
            case 4: return "¡Hasta el último!";
            default: return "¡Sangre!";
        }
    if( nTipo == 2 )
        switch( i ) {
            case 0: return "¡Está ahí!";
            case 1: return "¡Ahí, delante mío!";
            case 2: return "¡No lo ven, pero está acá!";
            case 3: return "¡Aquí! ¡Pégenle aquí!";
            case 4: return "¡Se esconde! ¡Vengan!";
            default: return "¡Lo tengo, es invisible!";
        }
    switch( i ) {
        case 0: return "¡Huyamos!";
        case 1: return "¡Sálvese quien pueda!";
        case 2: return "¡Esto está perdido!";
        case 3: return "¡Atrás, atrás!";
        case 4: return "¡Yo me voy!";
        default: return "¡Corran!";
    }
    return "";
}

void main() {
    int nTipo = GetLocalInt( OBJECT_SELF, "RDOvozTipo" );
    int nRaza = GetRacialType( OBJECT_SELF ), nApa = GetAppearanceType( OBJECT_SELF );
    int nRugido = nTipo == 3 ? VOICE_CHAT_FLEE : Random( 3 ) == 0 ? VOICE_CHAT_BATTLECRY1 : Random( 2 ) ? VOICE_CHAT_BATTLECRY2 : VOICE_CHAT_BATTLECRY3;
    int nLengua = 0;
    if( nApa == APPEARANCE_TYPE_GNOLL_WARRIOR || nApa == APPEARANCE_TYPE_GNOLL_WIZ )
        nLengua = IDIOMA_GNOLL;
    else if( nRaza == RACIAL_TYPE_HUMANOID_ORC )
        nLengua = 5;
    else if( nRaza == RACIAL_TYPE_HUMANOID_GOBLINOID )
        nLengua = 6;
    else if( nRaza == RACIAL_TYPE_HUMANOID_REPTILIAN )
        nLengua = 7;
    else if( nRaza == RACIAL_TYPE_GIANT )
        nLengua = 18;
    int bGente = !nLengua && ( nRaza == RACIAL_TYPE_HUMAN || nRaza == RACIAL_TYPE_HALFELF || nRaza == RACIAL_TYPE_ELF ||
                 nRaza == RACIAL_TYPE_DWARF || nRaza == RACIAL_TYPE_HALFLING || nRaza == RACIAL_TYPE_GNOME || nRaza == RACIAL_TYPE_HALFORC );
    if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) < 6 || ( !bGente && !nLengua ) ) {
        if( nTipo == 1 ) // sin idioma no grita nada; solo el rugido al atacar
            PlayVoiceChat( nRugido );
    }
    else if( bGente )
        SpeakString( RDO_frase( nTipo, Random( 6 ) ) );
    else if( Random( 2 ) )
        PlayVoiceChat( nRugido );
    else
        SpeakString( TranslateCommonToLanguage( nLengua, RDO_frase( nTipo, Random( 6 ) ) ) );
}
