// rdo_ia_dragon - (12/2026) Decision de combate de los dragones (la pone rdo_ia_perfil). Los conjuros se eligen como en los
// demas perfiles; lo propio del dragon:
//   coletazo  : de regalo, cada 1d4 asaltos, a los enemigos que tiene a la espalda
//   alas      : de regalo, un golpe por ala y por asalto, mientras no tenga 3 o mas encima, y no en la ronda del aleteo
//   aleteo    : (wing buffet, j_ai_wingbuffet) con 3 o mas rodeandolo; cada 1d4 asaltos. Si el aliento esta listo y
//               un cono los agarra a todos, prefiere el aliento
//   aliento   : cada 1d4 asaltos, apuntado adonde agarra mas enemigos sin tocar a nadie que no lo sea
//   vuelo     : (j_ai_wingflying) solo a dar caza a quien le guarda rencor y esta lejos; cada 3 asaltos como mucho
//   interes   : ataca apenas ve. Al que se escapa (se aleja) sin haberle hecho dolor, casi siempre lo deja ir
//               (1 de cada 4 veces no). Vuelve a atacarlo si se arrima o le pega.
//               El rencor es el danio recibido (nw_c2_default6 lo anota en "RDOenc_<quien>")
#include "rdo_ia_magia_inc"

const float DRG_LEJOS = 8.0;    // a partir de aca puede volar hasta el
const float DRG_ALETEO = 6.7;   // radio del wing buffet (RADIUS_SIZE_GARGANTUAN)
const float DRG_COLA = 7.0;     // alcance del coletazo
const float DRG_CONO = 14.0;    // largo del aliento
const float DRG_HUIDA = 6.0;    // metros que hay que sacarle para que cuente como escaparse

int DRG_listo( string s ) { return !GetLocalInt( OBJECT_SELF, s ); }

void DRG_esperar( string s, float f ) {
    SetLocalInt( OBJECT_SELF, s, TRUE );
    DelayCommand( f, DeleteLocalInt( OBJECT_SELF, s ) );
}

// grados entre dos direcciones
float DRG_desvio( float a, float b ) {
    float d = fabs( a - b );
    return d > 180.0 ? 360.0 - d : d;
}

// enemigos percibidos a menos de f metros que un golpe de viento o de cola puede mover
int DRG_cerca( float f ) {
    int n, c = 0;
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > f )
            break;
        if( GetCreatureSize( o ) < CREATURE_SIZE_HUGE )
            c++;
    }
    return c;
}

// porcentaje de sus puntos de golpe que le saco o
int DRG_rencor( object o ) {
    return GetLocalInt( OBJECT_SELF, "RDOenc_" + ObjectToString( o ) ) * 100 / ( GetMaxHitPoints() + 1 );
}

// lo quiere matar? Cada dragon tiene su genio (5 a 15%); malherido se enoja con la mitad
int DRG_caza( object o ) {
    int nGenio = GetLocalInt( OBJECT_SELF, "RDOgenio" );
    if( !nGenio ) {
        nGenio = 5 + Random( 11 );
        SetLocalInt( OBJECT_SELF, "RDOgenio", nGenio );
    }
    if( GetCurrentHitPoints() < GetMaxHitPoints() / 2 )
        nGenio /= 2;
    return DRG_rencor( o ) >= nGenio;
}

// Se le esta escapando y lo deja ir? El capricho se tira una vez por escapada.
int DRG_suelta( object o ) {
    string s = ObjectToString( o );
    float d = GetDistanceToObject( o );
    float fMin = GetLocalFloat( OBJECT_SELF, "RDOmin_" + s );
    if( fMin == 0.0 || d < fMin || d <= DRG_LEJOS || GetLocalInt( OBJECT_SELF, "RDOpega_" + s ) || DRG_caza( o ) ) {
        SetLocalFloat( OBJECT_SELF, "RDOmin_" + s, d );
        if( d <= DRG_LEJOS || GetLocalInt( OBJECT_SELF, "RDOpega_" + s ) || DRG_caza( o ) )
            DeleteLocalInt( OBJECT_SELF, "RDOfue_" + s );
    } else if( d > fMin + DRG_HUIDA && !GetLocalInt( OBJECT_SELF, "RDOfue_" + s ) )
        SetLocalInt( OBJECT_SELF, "RDOfue_" + s, d4() == 1 ? 2 : 1 ); // 2: hoy no, lo corre
    return GetLocalInt( OBJECT_SELF, "RDOfue_" + s ) == 1;
}

// Con quien se ocupa: al que tiene al lado antes que a uno lejano. OBJECT_INVALID: no le interesa nadie.
object DRG_blanco( object o ) {
    int n;
    object oCerca = OBJECT_INVALID, oCaza = OBJECT_INVALID, oOtro = OBJECT_INVALID;
    for( n = 1; n <= 8; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) )
            break;
        if( DRG_suelta( x ) )
            continue;
        if( !GetIsObjectValid( oOtro ) )
            oOtro = x;
        if( GetDistanceToObject( x ) <= DRG_LEJOS ) {
            if( !GetIsObjectValid( oCerca ) || DRG_rencor( x ) > DRG_rencor( oCerca ) )
                oCerca = x;
        } else if( DRG_caza( x ) && ( !GetIsObjectValid( oCaza ) || DRG_rencor( x ) > DRG_rencor( oCaza ) ) )
            oCaza = x;
    }
    if( GetIsObjectValid( oCerca ) )
        return GetDistanceToObject( o ) <= DRG_LEJOS ? o : oCerca;
    if( GetIsObjectValid( oCaza ) )
        return oCaza;
    if( !DRG_suelta( o ) )
        return o;
    if( GetIsObjectValid( oOtro ) )
        return oOtro;
    ClearAllActions(); // se escapo: lo mira irse
    SetFacingPoint( GetPosition( o ) );
    return OBJECT_INVALID;
}

// Coletazo: dano por tamanio + Fuerza y media, Reflejos para la mitad. El que falla y es tres categorias mas chico, al piso.
// No gasta el turno.
void DRG_coletazo() {
    if( GetCreatureSize( OBJECT_SELF ) < CREATURE_SIZE_LARGE || !DRG_listo( "RDOcola" ) )
        return;
    int nHD = GetHitDice( OBJECT_SELF ), n, bPego = FALSE;
    int nDC = 10 + nHD / 2 + GetAbilityModifier( ABILITY_CONSTITUTION );
    float fMira = GetFacing( OBJECT_SELF );
    // categoria segun appearance.2da (los dragones llegan a 6 gargantuesco y 7 colosal)
    int nTam = StringToInt( Get2DAString( "appearance", "SIZECATEGORY", GetAppearanceType( OBJECT_SELF ) ) );
    if( !nTam )
        nTam = GetCreatureSize( OBJECT_SELF );
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > DRG_COLA )
            break;
        if( GetCreatureSize( o ) >= CREATURE_SIZE_HUGE ||
            DRG_desvio( fMira, VectorToAngle( GetPosition( o ) - GetPosition( OBJECT_SELF ) ) ) < 100.0 ) // solo atras
            continue;
        int nDado = nHD < 19 ? d8() : nHD < 29 ? d6( 2 ) : d8( 2 );
        int nBase = nDado + GetAbilityModifier( ABILITY_STRENGTH ) * 3 / 2;
        int nDano = GetReflexAdjustedDamage( nBase, o, nDC );
        if( nDano >= nBase && nTam - GetCreatureSize( o ) >= 3 ) // fallo la salvacion
            ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectKnockdown(), o, 6.0 );
        SendMessageToPC( o, GetName( OBJECT_SELF ) + " barre con la cola." );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_PULSE_WIND ), o );
        if( nDano > 0 )
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( nDano, DAMAGE_TYPE_BLUDGEONING ), o );
        bPego = TRUE;
    }
    if( bPego )
        DRG_esperar( "RDOcola", 6.0 * d4() - 0.5 ); // 1d4 asaltos
}

// Ataques de ala (3.5: secundarios, a -5, dano por tamanio + media Fuerza), a los de adelante o a los costados. Con 3 o
// mas encima no: ahi va el aletazo (salvo que no pueda aletear). No gastan el turno.
void DRG_alas() {
    if( GetCreatureSize( OBJECT_SELF ) < CREATURE_SIZE_LARGE || !DRG_listo( "RDOalas" ) ||
        ( GetCreatureSize( OBJECT_SELF ) >= CREATURE_SIZE_HUGE && DRG_cerca( DRG_ALETEO ) >= 3 ) )
        return;
    int nTam = StringToInt( Get2DAString( "appearance", "SIZECATEGORY", GetAppearanceType( OBJECT_SELF ) ) );
    if( !nTam )
        nTam = GetCreatureSize( OBJECT_SELF );
    int nStr = GetAbilityModifier( ABILITY_STRENGTH );
    int nBono = GetBaseAttackBonus( OBJECT_SELF ) + nStr - 5 - ( nTam >= 7 ? 8 : nTam == 6 ? 4 : nTam == 5 ? 2 : 1 );
    float fMira = GetFacing( OBJECT_SELF );
    object oUno = OBJECT_INVALID, oDos = OBJECT_INVALID;
    int n;
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > DRG_ALETEO )
            break;
        if( DRG_desvio( fMira, VectorToAngle( GetPosition( o ) - GetPosition( OBJECT_SELF ) ) ) >= 100.0 ) // atras: la cola
            continue;
        if( !GetIsObjectValid( oUno ) )
            oUno = o;
        else {
            oDos = o;
            break;
        }
    }
    if( !GetIsObjectValid( oUno ) )
        return;
    if( !GetIsObjectValid( oDos ) )
        oDos = oUno; // las dos alas al mismo
    for( n = 0; n < 2; n++ ) {
        object o = n ? oDos : oUno;
        int nTiro = d20();
        if( nTiro == 1 || ( nTiro < 20 && nTiro + nBono < GetAC( o ) ) ) {
            SendMessageToPC( o, GetName( OBJECT_SELF ) + " falla un golpe de ala." );
            continue;
        }
        int nDado = nTam >= 7 ? d8( 2 ) : nTam == 6 ? d6( 2 ) : nTam == 5 ? d8() : d6();
        SendMessageToPC( o, GetName( OBJECT_SELF ) + " golpea con el ala." );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( nDado + nStr / 2, DAMAGE_TYPE_BLUDGEONING ), o );
    }
    DRG_esperar( "RDOalas", 5.5 );
}

// a cuantos enemigos agarra un cono hacia o; -1 si toca a alguien que no es enemigo
int DRG_enCono( object o ) {
    float fDir = VectorToAngle( GetPosition( o ) - GetPosition( OBJECT_SELF ) );
    int n, c = 0;
    for( n = 1; n <= 14; n++ ) {
        object x = GetNearestObject( OBJECT_TYPE_CREATURE, OBJECT_SELF, n );
        if( !GetIsObjectValid( x ) || GetDistanceToObject( x ) > DRG_CONO )
            break;
        if( GetIsDead( x ) || DRG_desvio( fDir, VectorToAngle( GetPosition( x ) - GetPosition( OBJECT_SELF ) ) ) > 30.0 )
            continue;
        if( !GetIsEnemy( x ) )
            return -1;
        c++;
    }
    return c;
}

int DRG_aleteo() {
    if( GetCreatureSize( OBJECT_SELF ) < CREATURE_SIZE_HUGE || !DRG_listo( "RDOaleteo" ) ||
        ( GetLocalInt( OBJECT_SELF, "AI_COMBAT_MASTER" ) & 0x40000000 ) ) // AI_FLAG_COMBAT_NO_WING_BUFFET
        return FALSE;
    int c = DRG_cerca( DRG_ALETEO ), n;
    if( c < 3 )
        return FALSE;
    if( DRG_listo( "RDOaliento" ) ) // todos adelante: mejor el cono
        for( n = 1; n <= c; n++ )
            if( DRG_enCono( IA_enemigo( n ) ) >= c )
                return FALSE;
    DRG_esperar( "RDOaleteo", 6.0 * d4() - 0.5 ); // 1d4 asaltos
    DRG_esperar( "RDOalas", 5.5 ); // en la ronda del aleteo no pega con las alas
    DRG_esperar( "RDOvolando", 2.5 ); // que otra decision no le pise el aleteo
    ExecuteScript( "j_ai_wingbuffet", OBJECT_SELF );
    return TRUE;
}

int DRG_aliento() {
    if( !DRG_listo( "RDOaliento" ) )
        return FALSE;
    // adonde: el enemigo que, apuntandole, mete mas gente en el cono
    object oMejor = OBJECT_INVALID;
    int n, nMas = 0;
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > DRG_CONO )
            break;
        int c = DRG_enCono( o );
        if( c > nMas ) {
            nMas = c;
            oMejor = o;
        }
    }
    if( !nMas )
        return FALSE;
    // cual: el de dano vale por el dano; el de estado, por lo que deja (si ya lo tienen puesto, no)
    int nHD = GetHitDice( OBJECT_SELF ), i, nSpell = -1, nValor = 0;
    for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
        int s = GetSpellAbilitySpell( OBJECT_SELF, i );
        if( s == nSpell || GetHasSpell( s ) <= 0 ||
            ( s != 771 && FindSubString( Get2DAString( "spells", "Label", s ), "Breath" ) < 0 ) )
            continue;
        IA_datos( s );
        int v;
        if( gNeutral && gEstado ) {
            if( GetHasSpellEffect( s, oMejor ) )
                continue;
            v = IA_valorEstado( oMejor ) / 2;
        } else
            v = gDano10 ? gDano10 * ( nHD < gTope ? nHD : gTope ) / 10 : nHD * 3;
        v = v * ( 85 + Random( 31 ) ) / 100 + 1;
        if( v > nValor ) {
            nValor = v;
            nSpell = s;
        }
    }
    if( nSpell < 0 )
        return FALSE;
    DRG_esperar( "RDOaliento", 6.0 * d4() ); // 1d4 asaltos
    ClearAllActions();
    ActionCastSpellAtLocation( nSpell, GetLocation( oMejor ) );
    return TRUE;
}

// Vuela a dar caza: solo a quien le guarda rencor y esta lejos. Con dos o mas encima pelea ahi; con uno, se va solo
// si el de lejos le hizo mas del doble de danio.
int DRG_volar() {
    if( !DRG_listo( "RDOvuelo" ) || !( GetLocalInt( OBJECT_SELF, "AI_COMBAT_MASTER" ) & 0x00000008 ) ) // AI_FLAG_COMBAT_FLYING
        return FALSE;
    int n, nCerca = 0, nAca = 0, nMas = 0;
    object o = OBJECT_INVALID;
    for( n = 1; n <= 8; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) )
            break;
        if( GetDistanceToObject( x ) <= DRG_LEJOS ) {
            nCerca++;
            nAca += DRG_rencor( x );
        } else if( DRG_caza( x ) && DRG_rencor( x ) >= nMas ) {
            nMas = DRG_rencor( x );
            o = x;
        }
    }
    if( !GetIsObjectValid( o ) || nCerca > 1 || ( nCerca == 1 && nMas <= 2 * nAca ) )
        return FALSE;
    float fDura = 4.5 + GetDistanceToObject( o ) / 10.0;
    DRG_esperar( "RDOvuelo", 18.0 );
    DRG_esperar( "RDOvolando", fDura );
    SetLocalObject( OBJECT_SELF, "AI_OBJECT_AI_FLYING_TARGET", o );
    ExecuteScript( "j_ai_wingflying", OBJECT_SELF );
    return TRUE;
}

void main() {
    if( !DRG_listo( "RDOvolando" ) || IA_ocupado() || IA_purga() )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) ) {
        if( GetCurrentHitPoints() < GetMaxHitPoints() * 9 / 10 ) // solo sale a buscar si le dolio
            IA_buscar();
        return;
    }
    o = DRG_blanco( o );
    if( !GetIsObjectValid( o ) )
        return;
    IA_anotar( o );
    if( IA_zona( o ) )
        return;
    IA_grito();
    DRG_coletazo();
    DRG_alas();
    if( IA_preparar( o ) || DRG_aleteo() || DRG_aliento() )
        return;
    gApoyo = -1;
    gValor = 0;
    bZona = FALSE;
    IA_curas();
    if( !GetIsObjectValid( IA_amenaza() ) )
        IA_apoyo();
    int nEscudo = IA_escudo( o );
    IA_disipar( o, nEscudo );
    IA_toque( o, nEscudo );
    int nArma = IA_valorArma( o );
    int nPiso = gValor > nArma ? gValor : nArma;
    // a veces sale a cazar aunque tenga con que tirarle desde aca
    if( d2() == 1 && DRG_volar() )
        return;
    if( IA_aptitud( o ) || IA_atacar( o, nPiso, nEscudo ) )
        return;
    if( gApoyo >= 0 && gValor >= nArma ) {
        ClearAllActions();
        if( bZona )
            ActionCastSpellAtLocation( gApoyo, gZona );
        else
            ActionCastSpellAtObject( gApoyo, oApoyo );
        return;
    }
    if( DRG_volar() || IA_dote( o ) )
        return;
    IA_pegar( o );
}
