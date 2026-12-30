// rdo_ia_dragon - (12/2026) Decision de combate de los dragones (la pone rdo_ia_perfil). Los conjuros se eligen como en los
// demas perfiles; lo propio del dragon:
//   coletazo  : de regalo, una vez por asalto, a los enemigos que tiene a la espalda
//   aleteo    : (wing buffet, j_ai_wingbuffet) con 3 o mas encima, o 2 sin aliento listo; cada 3 asaltos como mucho
//   aliento   : cada 1d4 asaltos, apuntado adonde agarra mas enemigos sin tocar a nadie que no lo sea
//   vuelo     : (j_ai_wingflying) solo si el blanco esta lejos; cada 3 asaltos como mucho
#include "rdo_ia_magia_inc"

const float DRG_LEJOS = 8.0;    // a partir de aca puede volar hasta el
const float DRG_ALETEO = 6.7;   // radio del wing buffet (RADIUS_SIZE_GARGANTUAN)
const float DRG_COLA = 7.0;     // alcance del coletazo
const float DRG_CONO = 14.0;    // largo del aliento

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

// Coletazo (regla 3.5: dano por tamanio + Fuerza y media, Reflejos para la mitad). No gasta el turno.
void DRG_coletazo() {
    if( GetCreatureSize( OBJECT_SELF ) < CREATURE_SIZE_LARGE || !DRG_listo( "RDOcola" ) )
        return;
    int nHD = GetHitDice( OBJECT_SELF ), n, bPego = FALSE;
    int nDC = 10 + nHD / 2 + GetAbilityModifier( ABILITY_CONSTITUTION );
    float fMira = GetFacing( OBJECT_SELF );
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > DRG_COLA )
            break;
        if( GetCreatureSize( o ) >= CREATURE_SIZE_HUGE ||
            DRG_desvio( fMira, VectorToAngle( GetPosition( o ) - GetPosition( OBJECT_SELF ) ) ) < 100.0 ) // solo atras
            continue;
        int nDado = nHD < 19 ? d8() : nHD < 29 ? d6( 2 ) : d8( 2 );
        int nDano = GetReflexAdjustedDamage( nDado + GetAbilityModifier( ABILITY_STRENGTH ) * 3 / 2, o, nDC );
        SendMessageToPC( o, GetName( OBJECT_SELF ) + " barre con la cola." );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_PULSE_WIND ), o );
        if( nDano > 0 )
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( nDano, DAMAGE_TYPE_BLUDGEONING ), o );
        bPego = TRUE;
    }
    if( bPego )
        DRG_esperar( "RDOcola", 5.5 );
}

int DRG_aleteo() {
    if( GetCreatureSize( OBJECT_SELF ) < CREATURE_SIZE_HUGE || !DRG_listo( "RDOaleteo" ) ||
        ( GetLocalInt( OBJECT_SELF, "AI_COMBAT_MASTER" ) & 0x40000000 ) ) // AI_FLAG_COMBAT_NO_WING_BUFFET
        return FALSE;
    int c = DRG_cerca( DRG_ALETEO );
    if( c < 2 || ( c < 3 && DRG_listo( "RDOaliento" ) ) )
        return FALSE;
    DRG_esperar( "RDOaleteo", 18.0 );
    DRG_esperar( "RDOvolando", 2.5 ); // que otra decision no le pise el aleteo
    ExecuteScript( "j_ai_wingbuffet", OBJECT_SELF );
    return TRUE;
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

// vuela hasta un blanco lejano; entre los lejanos, primero el que lanza o el que tira
int DRG_volar( object o ) {
    if( GetDistanceToObject( o ) <= DRG_LEJOS || !DRG_listo( "RDOvuelo" ) ||
        !( GetLocalInt( OBJECT_SELF, "AI_COMBAT_MASTER" ) & 0x00000008 ) ) // AI_FLAG_COMBAT_FLYING
        return FALSE;
    int n;
    for( n = 1; n <= 6; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) )
            break;
        if( GetDistanceToObject( x ) > DRG_LEJOS && ( IA_deRango( x ) || GetLevelByClass( CLASS_TYPE_WIZARD, x ) +
            GetLevelByClass( CLASS_TYPE_SORCERER, x ) + GetLevelByClass( CLASS_TYPE_CLERIC, x ) > 0 ) ) {
            o = x;
            break;
        }
    }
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
        IA_buscar();
        return;
    }
    IA_anotar( o );
    if( IA_zona( o ) )
        return;
    IA_grito();
    DRG_coletazo();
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
    // lejos y con el vuelo listo: a veces vuela aunque tenga con que tirarle de ahi
    if( GetDistanceToObject( o ) > DRG_LEJOS && d2() == 1 && DRG_volar( o ) )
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
    if( DRG_volar( o ) || IA_dote( o ) )
        return;
    IA_pegar( o );
}
