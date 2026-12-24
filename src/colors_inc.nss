/******************************************************************************
08-12-08 Script by dragoncin base on Rich Dersheimer's Custom Text Colors mod

Agrega funciones para colorear cadenas de caracteres
******************************************************************************/

const string Colors_colorHolder_VN      = "color_";
const string Colors_colorManagerTag_RN  = "color_manager";

const string Colors_CLOSE_TAG           = "</c>";

const string COLOR_WHITE        = "<cÿÿÿ>";
const string COLOR_YELLOW       = "<cÿÿ >";
const string COLOR_MAGENTA      = "<cÿ ÿ>";
const string COLOR_CYAN         = "<c ÿÿ>";
const string COLOR_RED          = "<cÿ  >";
const string COLOR_GREEN        = "<c ÿ >";
const string COLOR_BLUE         = "<c  ÿ>";
const string COLOR_LIME         = "<c¡Òd>";
const string COLOR_PALEBLUE     = "<cdd¡>";
const string COLOR_VIOLET       = "<c¡dÑ>";
const string COLOR_PURPLE       = "<c¢Gd>";
const string COLOR_SANDY        = "<c¢dG>";
const string COLOR_DARKRED      = "<c¡*0>";
const string COLOR_PINK         = "<cÒdd>";
const string COLOR_LIGHTPINK    = "<cÒdd>";
const string COLOR_GREY         = "<c¡¡±>";

// Colorea la cadena de caracteres cadena con el color color
// Los colores disponibles son:
//            COLOR_WHITE
//            COLOR_YELLOW
//            COLOR_MAGENTA
//            COLOR_CYAN
//            COLOR_RED
//            COLOR_GREEN
//            COLOR_BLUE
//            COLOR_LIME
//            COLOR_PALEBLUE
//            COLOR_VIOLET
//            COLOR_PURPLE
//            COLOR_SANDY
//            COLOR_DARKRED
//            COLOR_PINK
//            COLOR_LIGHTPINK
//            COLOR_GREY
string ColorString( string cadena, string color );
string ColorString( string cadena, string color )
{
    return color+cadena+Colors_CLOSE_TAG;
}

// RDO: colores del CEP
const string ColorArray = "	 !##$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]]^_`abcdefghijklmnopqrstuvwxyz{|}~€‚ƒ„…†‡ˆ‰Š‹Œ‘’“”•–—˜™š›œŸ ¡¢£¤¥¦§¨©ª«¬­®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏĞÑÒÓÔÕÖ×ØÙÚÛÜİŞßàáâãäåæçèéêëìíîïğñòóôõö÷øùúûüışş";
string ColorToken(int nRed, int nGreen, int nBlue)
{
    return "<c" + GetSubString(ColorArray, nRed, 1) +
            GetSubString(ColorArray, nGreen, 1) +
            GetSubString(ColorArray, nBlue, 1) + ">";
}
string ColorTokenEnd()
{
 return "</c>";
}
string ColorTokenBlack()
{
    return "<c" + GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}
string ColorTokenBlue()
{
    return "<c" + GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray,   0, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenGray()
{
    return "<c" + GetSubString(ColorArray, 127, 1) +
            GetSubString(ColorArray, 127, 1) +
            GetSubString(ColorArray, 127, 1) + ">";
}
string ColorTokenGreen()
{
    return "<c" + GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray,   0, 1) + ">";
}
string ColorTokenLightPurple()
{
    return "<c" + GetSubString(ColorArray, 175, 1) +
            GetSubString(ColorArray,  48, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenOrange()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 127, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}
string ColorTokenPink()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray,   0, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenPurple()
{
    return "<c" + GetSubString(ColorArray, 127, 1) +
            GetSubString(ColorArray,   0, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenRed()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}
string ColorTokenWhite()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenYellow()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray,   0, 1) + ">";
}
string ColorTokenCombat()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray,   0, 1) + ">";
}
string ColorTokenDialog()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenDialogAction()
{
    return "<c" + GetSubString(ColorArray, 1, 1) +
            GetSubString(ColorArray, 254, 1) +
            GetSubString(ColorArray,   1, 1) + ">";
}
string ColorTokenDialogCheck()
{
    return "<c" + GetSubString(ColorArray, 254, 1) +
            GetSubString(ColorArray, 1, 1) +
            GetSubString(ColorArray, 1, 1) + ">";
}
string ColorTokenDialogHighlight()
{
    return "<c" + GetSubString(ColorArray, 1, 1) +
            GetSubString(ColorArray,   1, 1) +
            GetSubString(ColorArray, 254, 1) + ">";
}
string ColorTokenDialogReply()
{
    return "<c" + GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 178, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenDM()
{
    return "<c" + GetSubString(ColorArray, 16, 1) +
            GetSubString(ColorArray, 223, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenGameEngine()
{
    return "<c" + GetSubString(ColorArray, 204, 1) +
            GetSubString(ColorArray, 119, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenSavingThrow()
{
    return "<c" + GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 204, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenScript()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}
string ColorTokenServer()
{
    return "<c" + GetSubString(ColorArray, 176, 1) +
            GetSubString(ColorArray, 176, 1) +
            GetSubString(ColorArray, 176, 1) + ">";
}
string ColorTokenShout()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 239, 1) +
            GetSubString(ColorArray,  80, 1) + ">";
}
string ColorTokenSkillCheck()
{
    return "<c" + GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}
string ColorTokenTalk()
{
    return "<c" + GetSubString(ColorArray, 240, 1) +
            GetSubString(ColorArray, 240, 1) +
            GetSubString(ColorArray, 240, 1) + ">";
}
string ColorTokenTell()
{
    return "<c" + GetSubString(ColorArray,  32, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray,  32, 1) + ">";
}
string ColorTokenWhisper()
{
    return "<c" + GetSubString(ColorArray, 128, 1) +
            GetSubString(ColorArray, 128, 1) +
            GetSubString(ColorArray, 128, 1) + ">";
}
