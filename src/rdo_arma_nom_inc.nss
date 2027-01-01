// (12/2026) Nombre propio de cada arma inteligente (se elige la primera vez y queda en el arma), quién es, y cómo le
// habla a su portador: sabe su nombre y lo usa.
const int ARMA_INTEL_NOMBRES = 12;

string ArmaIntel_dato( int i, int bHistoria ) {
    string n, h;
    switch( i ) {
        case 0:  n = "Aldara";   h = "Me forjaron para la guardia de una reina que ya nadie recuerda. La sobreviví a ella y a su reino."; break;
        case 1:  n = "Fenris";   h = "Dentro de mí duerme el hambre de un lobo del norte. Cazamos juntos o no cazamos."; break;
        case 2:  n = "Morgana";  h = "Una hechicera me dejó su voz antes de morir. Todavía me quedan sus secretos y su mal genio."; break;
        case 3:  n = "Talos";    h = "Nací en la fragua de un templo, entre truenos. No me gustan los cobardes."; break;
        case 4:  n = "Vesper";   h = "Siempre me desenvainaron al caer la tarde. He visto más noches que cualquier centinela."; break;
        case 5:  n = "Dagmar";   h = "Fui el arma de una capitana mercenaria. Cobraba bien y peleaba mejor."; break;
        case 6:  n = "Elarion";  h = "Los elfos me dieron conciencia para vigilar un bosque que hoy es ceniza. Ahora vigilo a quien me lleva."; break;
        case 7:  n = "Ishara";   h = "Crucé desiertos en manos de peregrinos. Sé escuchar, y sé cuándo hay que callar."; break;
        case 8:  n = "Jorund";   h = "Un herrero enano me templó tres veces y en la última se le fue el alma en el golpe. Aquí la llevo."; break;
        case 9:  n = "Hesper";   h = "He tenido diecisiete portadores. Del mejor aprendí a pelear; del peor, a elegir."; break;
        case 10: n = "Umbra";    h = "Salí de un lugar sin luz del que prefiero no hablar. Contigo estaré mejor."; break;
        default: n = "Zarathel"; h = "Guardo el juramento de una orden que ya no existe. Alguien tiene que seguir cumpliéndolo."; break;
    }
    return bHistoria ? h : n;
}

// índice guardado en el arma más uno (0: todavía no tiene)
int ArmaIntel_indice( object oArma ) {
    int i = GetLocalInt( oArma, "RDOarmaNombre" );
    if( i == 0 ) {
        i = Random( ARMA_INTEL_NOMBRES ) + 1;
        SetLocalInt( oArma, "RDOarmaNombre", i );
    }
    return i - 1;
}

string ArmaIntel_nombre( object oArma ) {
    return ArmaIntel_dato( ArmaIntel_indice( oArma ), FALSE );
}

string ArmaIntel_historia( object oArma ) {
    return ArmaIntel_dato( ArmaIntel_indice( oArma ), TRUE );
}

// El primer nombre del portador
string ArmaIntel_portador( object oPC ) {
    string s = GetName( oPC );
    int n = FindSubString( s, " " );
    return n >= 3 ? GetSubString( s, 0, n ) : s;
}

// La frase dirigida al portador: "Nombre, frase" (respetando el signo de apertura)
string ArmaIntel_dirigida( object oPC, string sFrase ) {
    string sSigno = GetSubString( sFrase, 0, 1 );
    if( sSigno != "¡" && sSigno != "¿" )
        sSigno = "";
    string sResto = GetSubString( sFrase, GetStringLength( sSigno ), GetStringLength( sFrase ) );
    return sSigno + ArmaIntel_portador( oPC ) + ", " + GetStringLowerCase( GetSubString( sResto, 0, 1 ) ) +
           GetSubString( sResto, 1, GetStringLength( sResto ) );
}

// Lo que el arma dice: lo ve y lo oye solo el portador
void ArmaIntel_decir( object oPC, object oArma, string sFrase ) {
    string sTexto = ArmaIntel_nombre( oArma ) + ": " + ArmaIntel_dirigida( oPC, sFrase );
    FloatingTextStringOnCreature( sTexto, oPC, FALSE );
    SendMessageToPC( oPC, sTexto );
}

// El alma (nombre y a quién conoce) viaja con la propiedad: del arma a la gema al extraerla y de la gema al arma nueva.
// Al llegar a un arma queda la marca RDOarmaCuerpo para que se queje la primera vez que la empuñen.
void ArmaIntel_mudar( object oDe, object oA, int bArmaNueva ) {
    int nAlma = GetLocalInt( oDe, "RDOarmaNombre" );
    if( nAlma == 0 ) // nunca se presentó: no hay nada que llevar
        return;
    SetLocalInt( oA, "RDOarmaNombre", nAlma );
    SetLocalString( oA, "RDOarmaConoce", GetLocalString( oDe, "RDOarmaConoce" ) );
    if( bArmaNueva )
        SetLocalInt( oA, "RDOarmaCuerpo", TRUE );
}

void ArmaIntel_olvidar( object oArma ) {
    DeleteLocalInt( oArma, "RDOarmaNombre" );
    DeleteLocalString( oArma, "RDOarmaConoce" );
    DeleteLocalInt( oArma, "RDOarmaCuerpo" );
}

// Lo que dice al despertar en otro cuerpo
string ArmaIntel_queja( object oPC ) {
    string s = ArmaIntel_portador( oPC );
    switch( Random( 6 ) ) {
        case 0: return s + "... ¿cómo te atreves a cambiarme de cuerpo? En fin. Haré lo que pueda con esto.";
        case 1: return "¿Se puede saber qué has hecho conmigo, " + s + "? Este cuerpo me queda raro. Bueno, ya me acostumbraré.";
        case 2: return "Me arrancas de mi acero, me metes en otro y ni siquiera preguntas. Muy bonito, " + s + ". Trataré de sacarle partido.";
        case 3: return s + ", yo tenía un cuerpo perfectamente bueno. Esto habrá que trabajarlo.";
        case 4: return "¡Otro cuerpo! " + s + ", la próxima vez avisa. Mientras tanto, haré lo mejor que pueda.";
    }
    return "Cierro los ojos en un arma y despierto en otra. Tienes suerte de que no guarde rencor, " + s + ". Casi nunca.";
}
