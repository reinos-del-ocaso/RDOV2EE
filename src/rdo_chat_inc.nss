/************************ Radio de voz e idiomas (NWNX Chat) *****************************
Autor: Claude para Reinos del Ocaso (12/2026).

RADIO DE VOZ (solo con el plugin Chat de NWNX, RDO_nwnxChat):
 - Hablar normal se oye hasta RCH_DIST_HABLA (40 m, unas 3 bolas de fuego de diametro); susurro hasta RCH_DIST_SUSURRO (1 m); grito en toda el area.
   El plugin entrega solo a los que estan dentro de esas distancias y en la misma area (RCH_cargaModulo las fija).
 - Pasado el limite, quien escucha tira d20 + Escuchar: CD 5 + metros de exceso (hablar) o 10 + 5 x metros de exceso (susurro).
   La tirada se hace como mucho una vez por minuto por hablante, oyente y canal y se guarda ese minuto (tabla rch_cache, en memoria del modulo).
   Si pasa, el script de chat (rdo_chat, RCH_scriptChat) le entrega el mensaje con NWNX_Chat_SendMessage.
 - Los DM no entran en el sistema: oyen todo lo que se dice en su area.

IDIOMAS: el jugador escribe /elfico, /enano... (ver rdo_idioma_inc) y todo lo que hable, susurre o grite sale en jerga (TranslateCommonToLanguage);
/comun lo deja de nuevo en comun. El idioma activo vive en el PJ (RDOidioma) y se borra al entrar. Quien conoce el idioma y oye el mensaje recibe ademas
"X dice en <idioma>: texto"; quien no, con una tirada de Lore, sabe que idioma se habla. mod_onplayerchat guarda el texto original (RCHorig) y el idioma (RCHidi) en el
hablante y el script de chat los reparte. Sin el plugin Chat, mod_onplayerchat reparte la traduccion al hablar (sin tiradas de Escuchar).
*********************************************************************************/

#include "rdo_sabmax_inc"
#include "rdo_nwnx_inc"
#include "rdo_idioma_inc"
#include "rdo_nom_inc"
#include "dmfi_voice_inc"

const float RCH_DIST_HABLA   = 40.0;
const float RCH_DIST_SUSURRO = 1.0;

const string RCH_IDIOMA_VN = "RDOidioma"; // idioma que habla el PJ (0/sin variable = comun)
const string RCH_ORIG_VN   = "RCHorig";   // texto original del ultimo mensaje (antes de pasarlo a jerga)
const string RCH_IDIMSG_VN = "RCHidi";    // idioma del ultimo mensaje (0 = comun)

// Segundos reales (reloj de SQLite).
int RCH_ahora();
int RCH_ahora() {
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT CAST(strftime('%s','now') AS INTEGER);" );
    return SqlStep( q ) ? SqlGetInt( q, 0 ) : 0;
}

// Arranque del modulo (rdo_chat_load): distancias, tabla de tiradas y script de chat.
void RCH_cargaModulo();
void RCH_cargaModulo() {
    if( !RDO_nwnxChat() )
        return;
    sqlquery q = SqlPrepareQueryObject( GetModule(), "CREATE TABLE IF NOT EXISTS rch_cache(oyente TEXT, hablante TEXT, canal INTEGER, expira INTEGER, ok INTEGER, PRIMARY KEY(oyente,hablante,canal));" );
    SqlStep( q );
    NWNX_Chat_SetChatHearingDistance( RCH_DIST_HABLA, OBJECT_INVALID, NWNX_CHAT_CHANNEL_PLAYER_TALK );
    NWNX_Chat_SetChatHearingDistance( RCH_DIST_SUSURRO, OBJECT_INVALID, NWNX_CHAT_CHANNEL_PLAYER_WHISPER );
    NWNX_Chat_SetChatHearingDistance( RCH_DIST_HABLA, OBJECT_INVALID, NWNX_CHAT_CHANNEL_DM_TALK );
    NWNX_Chat_SetChatHearingDistance( RCH_DIST_SUSURRO, OBJECT_INVALID, NWNX_CHAT_CHANNEL_DM_WHISPER );
    NWNX_Chat_RegisterChatScript( "rdo_chat" );
}

// TRUE si oPC entiende el idioma (el comun siempre).
int RCH_conoce( object oPC, int nIdioma );
int RCH_conoce( object oPC, int nIdioma ) {
    if( nIdioma <= 0 )
        return TRUE;
    return GetIsObjectValid( GetItemPossessedBy( oPC, "hlslang_" + IntToString( nIdioma ) ) ) ||
           GetIsObjectValid( GetItemPossessedBy( oPC, "babelfish" ) ) ||
           nIdioma == GetDefaultRacialLanguage( oPC, 0 ) ||
           nIdioma == GetDefaultClassLanguage( oPC ) ||
           GetHasFeat( FEAT_MONK_TONGUE_SUN_MOON, oPC );
}

// Alcance en metros del canal (hablar, susurro); -1 = toda el area (grito).
float RCH_alcance( int nCanal );
float RCH_alcance( int nCanal ) {
    if( nCanal == NWNX_CHAT_CHANNEL_PLAYER_TALK )
        return RCH_DIST_HABLA;
    if( nCanal == NWNX_CHAT_CHANNEL_PLAYER_WHISPER )
        return RCH_DIST_SUSURRO;
    return -1.0;
}

// Canal del plugin segun el volumen de OnPlayerChat; 0 si no es hablar, susurro ni grito.
int RCH_canalDeVolumen( int nVolumen );
int RCH_canalDeVolumen( int nVolumen ) {
    if( nVolumen == TALKVOLUME_TALK )
        return NWNX_CHAT_CHANNEL_PLAYER_TALK;
    if( nVolumen == TALKVOLUME_WHISPER )
        return NWNX_CHAT_CHANNEL_PLAYER_WHISPER;
    if( nVolumen == TALKVOLUME_SHOUT )
        return NWNX_CHAT_CHANNEL_PLAYER_SHOUT;
    return 0;
}

// Tirada de Escuchar de oOyente para oir a oHablante mas alla del alcance. fExceso = metros por encima del limite.
// Se guarda el resultado un minuto por (oyente, hablante, canal).
int RCH_oyeAlejado( object oOyente, object oHablante, int nCanal, float fExceso );
int RCH_oyeAlejado( object oOyente, object oHablante, int nCanal, float fExceso ) {
    int nAhora = RCH_ahora();
    string sO = ObjectToString( oOyente );
    string sH = ObjectToString( oHablante );
    sqlquery q = SqlPrepareQueryObject( GetModule(), "SELECT ok FROM rch_cache WHERE oyente=@o AND hablante=@h AND canal=@c AND expira>@t;" );
    SqlBindString( q, "@o", sO );
    SqlBindString( q, "@h", sH );
    SqlBindInt( q, "@c", nCanal );
    SqlBindInt( q, "@t", nAhora );
    if( SqlStep( q ) )
        return SqlGetInt( q, 0 );
    int nExc = FloatToInt( fExceso + 0.999 );
    int nCd = ( nCanal == NWNX_CHAT_CHANNEL_PLAYER_WHISPER ) ? 10 + 5 * nExc : 5 + nExc;
    int nOk = ( d20() + GetSkillRank( SKILL_LISTEN, oOyente ) ) >= nCd;
    q = SqlPrepareQueryObject( GetModule(), "DELETE FROM rch_cache WHERE expira<=@t;" );
    SqlBindInt( q, "@t", nAhora );
    SqlStep( q );
    q = SqlPrepareQueryObject( GetModule(), "INSERT OR REPLACE INTO rch_cache(oyente,hablante,canal,expira,ok) VALUES(@o,@h,@c,@e,@k);" );
    SqlBindString( q, "@o", sO );
    SqlBindString( q, "@h", sH );
    SqlBindInt( q, "@c", nCanal );
    SqlBindInt( q, "@e", nAhora + 60 );
    SqlBindInt( q, "@k", nOk );
    SqlStep( q );
    return nOk;
}

// Nombre con el que oOyente ve a oHablante.
string RCH_nombreVisto( object oHablante, object oOyente );
string RCH_nombreVisto( object oHablante, object oOyente ) {
    if( GetIsDM( oOyente ) || !RDO_nomActivo() )
        return GetName( oHablante );
    string s = RDO_nomNombreVisible( oHablante, oOyente );
    return s == "" ? "Desconocido" : s;
}

// Reparte un mensaje de oHablante en nCanal: a los que estan mas alla del alcance y pasan la tirada de Escuchar (y a los DM del area) les entrega
// sMsg (solo si bPlugin), y a todos los que lo oyen les manda la traduccion si nIdi > 0 (sOrig = texto original).
void RCH_repartir( object oHablante, int nCanal, string sMsg, string sOrig, int nIdi, int bPlugin );
void RCH_repartir( object oHablante, int nCanal, string sMsg, string sOrig, int nIdi, int bPlugin ) {
    float fLim = RCH_alcance( nCanal );
    string sIdioma = RCH_idiomaNombre( nIdi );
    object oArea = GetArea( oHablante );
    // (12/2026) quien habla en un idioma tambien recibe la traduccion, como los demas oyentes que lo conocen
    if( nIdi > 0 && GetIsPC( oHablante ) )
        SendMessageToPC( oHablante, "Dices en " + sIdioma + ": " + sOrig );
    object oP = GetFirstPC();
    while( GetIsObjectValid( oP ) ) {
        if( oP != oHablante ) {
            int bOye = FALSE;
            int bExtra = FALSE;
            int bMismaArea = ( GetArea( oP ) == oArea );
            float fDist = bMismaArea ? GetDistanceBetween( oHablante, oP ) : 0.0;
            if( GetIsDM( oP ) ) {
                bOye = TRUE; // los DM oyen todo (el chat de otras areas ya les llega por DMSpy)
                bExtra = bMismaArea && fLim >= 0.0 && fDist > fLim;
            } else if( bMismaArea ) {
                if( fLim < 0.0 || fDist <= fLim )
                    bOye = TRUE;
                else if( bPlugin && RCH_oyeAlejado( oP, oHablante, nCanal, fDist - fLim ) ) {
                    bOye = TRUE;
                    bExtra = TRUE;
                }
            }
            if( bOye ) {
                if( bExtra && bPlugin )
                    NWNX_Chat_SendMessage( nCanal, sMsg, oHablante, oP );
                if( nIdi > 0 ) {
                    if( GetIsDM( oP ) || RCH_conoce( oP, nIdi ) )
                        SendMessageToPC( oP, RCH_nombreVisto( oHablante, oP ) + " dice en " + sIdioma + ": " + sOrig );
                    else if( nIdi != 9 && d20() + RDO_SaberRango(oP) > 20 )
                        SendMessageToPC( oP, RCH_nombreVisto( oHablante, oP ) + " esta hablando en " + sIdioma );
                }
            }
        }
        oP = GetNextPC();
    }
}

// Script de chat del plugin (rdo_chat): corre una vez por mensaje, OBJECT_SELF = quien habla.
void RCH_scriptChat();
void RCH_scriptChat() {
    object oHablante = OBJECT_SELF;
    if( !GetIsObjectValid( oHablante ) || !GetIsPC( oHablante ) || GetIsDM( oHablante ) )
        return;
    int nCanal = NWNX_Chat_GetChannel();
    if( nCanal != NWNX_CHAT_CHANNEL_PLAYER_TALK && nCanal != NWNX_CHAT_CHANNEL_PLAYER_WHISPER && nCanal != NWNX_CHAT_CHANNEL_PLAYER_SHOUT )
        return;
    RCH_repartir( oHablante, nCanal, NWNX_Chat_GetMessage(), GetLocalString( oHablante, RCH_ORIG_VN ), GetLocalInt( oHablante, RCH_IDIMSG_VN ), TRUE );
}

// Comando /<idioma> o /comun (el mensaje no se muestra). Devuelve TRUE si era un comando de idioma.
int RCH_comando( object oPJ, string sMsg );
int RCH_comando( object oPJ, string sMsg ) {
    string s = GetStringLowerCase( sMsg );
    while( GetStringRight( s, 1 ) == " " )
        s = GetStringLeft( s, GetStringLength( s ) - 1 );
    if( GetStringLeft( s, 1 ) != "/" || GetIsDM( oPJ ) )
        return FALSE;
    int n = RCH_idiomaDeComando( GetStringRight( s, GetStringLength( s ) - 1 ) );
    if( n < 0 )
        return FALSE;
    if( n == 0 ) {
        DeleteLocalInt( oPJ, RCH_IDIOMA_VN );
        SendMessageToPC( oPJ, "Hablas en común." );
    } else if( !RCH_conoce( oPJ, n ) ) {
        SendMessageToPC( oPJ, "No conoces ese idioma." );
    } else {
        SetLocalInt( oPJ, RCH_IDIOMA_VN, n );
        SendMessageToPC( oPJ, "Hablas en " + RCH_idiomaNombre( n ) + ". Escribe /comun para dejar de hacerlo." );
    }
    return TRUE;
}

// Pasa el mensaje a jerga si el hablante tiene un idioma activo (llamar al final de mod_onplayerchat, con mensajes que no sean fuera de personaje).
struct ChatMessage RCH_aplicar( struct ChatMessage message );
struct ChatMessage RCH_aplicar( struct ChatMessage message ) {
    object oHa = message.speaker;
    DeleteLocalString( oHa, RCH_ORIG_VN );
    DeleteLocalInt( oHa, RCH_IDIMSG_VN );
    int n = GetLocalInt( oHa, RCH_IDIOMA_VN );
    int nCanal = RCH_canalDeVolumen( message.volume );
    if( n <= 0 || GetIsDM( oHa ) || nCanal == 0 || message.content == "" )
        return message;
    if( !RCH_conoce( oHa, n ) ) {
        DeleteLocalInt( oHa, RCH_IDIOMA_VN );
        return message;
    }
    string sOrig = message.content;
    if( n == 9 && GetStringLength( sOrig ) > 25 ) // jerga de ladron: tope de 25 caracteres
        sOrig = GetStringLeft( sOrig, 25 );
    SetLocalString( oHa, RCH_ORIG_VN, sOrig );
    SetLocalInt( oHa, RCH_IDIMSG_VN, n );
    message.content = TranslateCommonToLanguage( n, sOrig );
    if( !RDO_nwnxChat() )
        RCH_repartir( oHa, nCanal, message.content, sOrig, n, FALSE );
    return message;
}
