/************************ Idiomas: comandos y nombres ***********************************
Autor: Claude para Reinos del Ocaso (12/2026). Sin dependencias, para poder incluirlo desde cualquier script.
El jugador habla un idioma escribiendo /elfico, /enano... en el chat y vuelve al comun con /comun (ver rdo_chat_inc).
Los numeros son los IDIOMA_* de dmfi_voice_inc (0 = comun).
*********************************************************************************/

// Comando (sin la barra y sin tilde) del idioma n; "" si no existe.
string RCH_idiomaComando( int n );
string RCH_idiomaComando( int n ) {
    if( n == 1 ) return "elfico";
    if( n == 2 ) return "gnomico";
    if( n == 3 ) return "mediano";
    if( n == 4 ) return "enano";
    if( n == 5 ) return "orco";
    if( n == 6 ) return "goblin";
    if( n == 7 ) return "draconico";
    if( n == 8 ) return "druidico";
    if( n == 9 ) return "ladron";
    if( n == 10 ) return "celestial";
    if( n == 11 ) return "abyssal";
    if( n == 12 ) return "infernal";
    if( n == 13 ) return "drow";
    if( n == 14 ) return "aquan";
    if( n == 15 ) return "auran";
    if( n == 16 ) return "ignan";
    if( n == 17 ) return "terran";
    if( n == 18 ) return "gigante";
    if( n == 19 ) return "gnoll";
    if( n == 20 ) return "silvano";
    if( n == 21 ) return "bajocomun";
    return "";
}

// Nombre para mostrar del idioma n.
string RCH_idiomaNombre( int n );
string RCH_idiomaNombre( int n ) {
    if( n == 0 ) return "Común";
    if( n == 1 ) return "Élfico";
    if( n == 2 ) return "Gnómico";
    if( n == 3 ) return "Mediano";
    if( n == 4 ) return "Enano";
    if( n == 5 ) return "Orco";
    if( n == 6 ) return "Goblin";
    if( n == 7 ) return "Dracónico";
    if( n == 8 ) return "Druídico";
    if( n == 9 ) return "Jerga de Ladrón";
    if( n == 10 ) return "Celestial";
    if( n == 11 ) return "Abyssal";
    if( n == 12 ) return "Infernal";
    if( n == 13 ) return "Drow";
    if( n == 14 ) return "Aquan";
    if( n == 15 ) return "Auran";
    if( n == 16 ) return "Ignan";
    if( n == 17 ) return "Terran";
    if( n == 18 ) return "Gigante";
    if( n == 19 ) return "Gnoll";
    if( n == 20 ) return "Silvano";
    if( n == 21 ) return "Bajo Común";
    return "Idioma desconocido";
}

// Idioma del comando s (minusculas, sin barra): 0 = comun, -1 = no es un idioma.
int RCH_idiomaDeComando( string s );
int RCH_idiomaDeComando( string s ) {
    if( s == "comun" ) return 0;
    if( s == "elfico" ) return 1;
    if( s == "gnomico" ) return 2;
    if( s == "mediano" ) return 3;
    if( s == "enano" ) return 4;
    if( s == "orco" ) return 5;
    if( s == "goblin" ) return 6;
    if( s == "draconico" ) return 7;
    if( s == "druidico" ) return 8;
    if( s == "ladron" ) return 9;
    if( s == "celestial" ) return 10;
    if( s == "abyssal" ) return 11;
    if( s == "infernal" ) return 12;
    if( s == "drow" ) return 13;
    if( s == "aquan" ) return 14;
    if( s == "auran" ) return 15;
    if( s == "ignan" ) return 16;
    if( s == "terran" ) return 17;
    if( s == "gigante" ) return 18;
    if( s == "gnoll" ) return 19;
    if( s == "silvano" ) return 20;
    if( s == "bajocomun" ) return 21;
    return -1;
}

// Aviso al usar el item de un idioma (dmfi_activate).
string RCH_avisoItem( int nIdioma );
string RCH_avisoItem( int nIdioma ) {
    return "Usa /" + RCH_idiomaComando( nIdioma ) + " para hablar en " + RCH_idiomaNombre( nIdioma ) + " y /comun para no hacerlo más.";
}
