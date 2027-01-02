// rdo_ia_inc - (12/2026) Comun a los perfiles de IA (rdo_ia_melee / rdo_ia_rango / rdo_ia_caster / rdo_ia_hibrido).
// Reemplazan a j_ai_detercombat en la criatura que los tiene puestos (ver rdo_ia_perfil).

#include "rdo_nwnx_inc"
#include "rdo_grupo_inc"
#include "rdo_marcas_inc"
#include "rdo_atq_inc"
#include "rdo_ia_buffs_inc"
#include "rdo_danza_inc"

// a veces, al atacar: grito si habla, rugido si no
void IA_grito() {
    if( Random( 8 ) || GetLocalInt( OBJECT_SELF, "RDOgrito" ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOgrito", TRUE );
    DelayCommand( 24.0, DeleteLocalInt( OBJECT_SELF, "RDOgrito" ) );
    SetLocalInt( OBJECT_SELF, "RDOvozTipo", 1 );
    ExecuteScript( "rdo_ia_voz", OBJECT_SELF );
}

// cada candado lleva su numero: un borrado viejo no saca uno nuevo
void IA_soltar( int n ) {
    if( GetLocalInt( OBJECT_SELF, "RDOiaEsp" ) == n )
        DeleteLocalInt( OBJECT_SELF, "RDOiaEsp" );
}

// TRUE si hay que dejarlo seguir con lo que hace (los eventos llaman muchas veces por ronda)
// (12/2026) lanzar a la defensiva: con un enemigo encima, si la prueba de Concentracion (CD 15 + nivel) sale al menos
// la mitad de las veces contra su conjuro mas alto (se estima como medio DG). Sin nadie encima se apaga.
void IA_defensivo() {
    int nRango = GetSkillRank( SKILL_CONCENTRATION );
    object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, TRUE );
    int nNivel = ( GetHitDice( OBJECT_SELF ) + 1 ) / 2;
    if( nNivel > 9 )
        nNivel = 9;
    if( GetHasFeat( FEAT_COMBAT_CASTING ) )
        nRango += 4;
    SetActionMode( OBJECT_SELF, ACTION_MODE_DEFENSIVE_CAST,
                   nRango > 0 && GetIsObjectValid( o ) && GetDistanceToObject( o ) <= 3.5 && nRango + 11 >= 15 + nNivel );
}

int IA_ocupado() {
    if( !GetCommandable() || GetIsDead( OBJECT_SELF ) )
        return TRUE;
    int a = GetCurrentAction();
    if( a == ACTION_CASTSPELL || a == ACTION_ITEMCASTSPELL ) // un conjuro o una pocion a medias no se cortan
        return TRUE;
    if( GetLocalInt( OBJECT_SELF, "RDOiaEsp" ) && ( a == ACTION_ATTACKOBJECT || a == ACTION_CASTSPELL || a == ACTION_MOVETOPOINT ) )
        return TRUE;
    int n = GetLocalInt( OBJECT_SELF, "RDOiaSeq" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOiaSeq", n );
    SetLocalInt( OBJECT_SELF, "RDOiaEsp", n );
    DelayCommand( 5.0, IA_soltar( n ) );
    IA_defensivo();
    return FALSE;
}

// El n-ésimo enemigo visto, del más cercano al más lejano; (12/2026) las armas danzantes van al final de la lista
object IA_enemigo( int n ) {
    int i, nVan = 0, bDanzantes;
    for( bDanzantes = FALSE; bDanzantes <= TRUE; bDanzantes++ ) {
        for( i = 1; ; i++ ) {
            object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, i,
                                           CREATURE_TYPE_PERCEPTION, PERCEPTION_SEEN );
            if( !GetIsObjectValid( o ) )
                break;
            if( RDO_esDanzante( o ) == bDanzantes && ++nVan == n )
                return o;
        }
    }
    return OBJECT_INVALID;
}

// alguien pegado a mi que me tiene de blanco
object IA_amenaza() {
    int n;
    for( n = 1; n <= 3; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 3.0 )
            break;
        if( !GetIsDead( o ) && !RDO_esDanzante( o ) && GetAttackTarget( o ) == OBJECT_SELF )
            return o;
    }
    return OBJECT_INVALID;
}

int IA_golpe( object o );
int IA_ataques( object o );
int IA_entra( int nAtaque, int nCA );
int IA_pesa( int v );
int IA_sinSalida( object oEnemigo );

// por pesos: distancia (mucho), cuanto de su vida le puedo sacar en una ronda, que tan facil le pego (CA), si me ataca y
// azar. Los 5 mas cercanos y el caido mas cercano: rematar sale de la cuenta (le falta poco y es facil pegarle) pero ya
// no pelea, asi que alguien que me esta encima pesa mas.
object IA_blanco() {
    object oMejor = OBJECT_INVALID, oAmenaza = IA_amenaza();
    // trabado: moverse regala un ataque; cuanto mas probable que pegue, mas seguido se queda
    int bQuieto = GetIsObjectValid( oAmenaza ) &&
                  Random( 20 ) < GetBaseAttackBonus( oAmenaza ) + 21 - GetAC( OBJECT_SELF );
    int bTonto = GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 2;
    int nAt = GetBaseAttackBonus( OBJECT_SELF ) + RDO_modAtaque( OBJECT_SELF );
    int nRonda = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF );
    int bFurtivo = ( GetLocalInt( OBJECT_SELF, "RDOdotes" ) & 131072 ) != 0;
    int n, nMejor = -100000;
    for( n = 0; n <= 5; n++ ) {
        object o = n ? IA_enemigo( n ) :
                   bTonto ? OBJECT_INVALID : // el caido
                   GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1, CREATURE_TYPE_IS_ALIVE, FALSE );
        if( !GetIsObjectValid( o ) ) {
            if( n )
                break;
            continue;
        }
        float d = GetDistanceToObject( o );
        int nVida = GetCurrentHitPoints( o ), bCaido = GetIsDead( o );
        if( ( bCaido && ( n || nVida <= -10 || d > 10.0 ) ) || ( bQuieto && d > 3.0 ) )
            continue;
        if( bTonto && !RDO_esDanzante( o ) )
            return o;
        int p = bCaido ? 19 : IA_entra( nAt, GetAC( o ) );
        int nSaco = nRonda * p * 5 / ( ( bCaido ? nVida + 10 : nVida ) + 1 ); // % de lo que le queda
        int nPuntos = 100 - FloatToInt( d * 6.0 )
                      + ( nSaco > 100 ? 100 : nSaco ) * 2 / 5
                      + p * 3 / 2
                      // al que tiene furtivo le conviene el que esta mirando a otro
                      + ( bCaido ? -25 : ( GetAttackTarget( o ) == OBJECT_SELF ) != bFurtivo ? 15 : 0 )
                      + ( GetLocalInt( o, "RDOprov" ) ? 15 : 0 ) // provocado: a ese
                      + Random( 15 )
                      - ( RDO_esDanzante( o ) ? 10000 : 0 ); // (12/2026) solo si no hay otro
        if( nPuntos > nMejor ) {
            nMejor = nPuntos;
            oMejor = o;
        }
    }
    return oMejor;
}

// pocion de curacion con menos del 40%: TRUE si la usa
int IA_pocion() {
    if( GetCurrentHitPoints() * 10 >= GetMaxHitPoints() * 4 )
        return FALSE;
    talent t = GetCreatureTalentBest( TALENT_CATEGORY_BENEFICIAL_HEALING_POTION, 20 );
    if( !GetIsTalentValid( t ) )
        return FALSE;
    ClearAllActions();
    ActionUseTalentOnObject( t, OBJECT_SELF );
    return TRUE;
}

int IA_trabado() {
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_ENTANGLE || GetEffectType( e ) == EFFECT_TYPE_CUTSCENEIMMOBILIZE )
            return TRUE;
        e = GetNextEffect( OBJECT_SELF );
    }
    return FALSE;
}

// ve dentro de la oscuridad magica
int IA_veOscuro() {
    effect e = GetFirstEffect( OBJECT_SELF );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_ULTRAVISION || GetEffectType( e ) == EFFECT_TYPE_TRUESEEING )
            return TRUE;
        e = GetNextEffect( OBJECT_SELF );
    }
    return FALSE;
}

// al empezar la pelea, una sola vez cada cosa: si ve en la oscuridad la tira sobre si y pelea adentro; y sus
// invocaciones de criatura
int IA_preparar( object o ) {
    if( GetDistanceToObject( o ) > 20.0 )
        return FALSE;
    if( !GetLocalInt( OBJECT_SELF, "RDOosc" ) ) {
        int nSpell = GetHasSpell( SPELL_DARKNESS ) > 0 ? SPELL_DARKNESS : GetHasSpell( 1958 ) > 0 ? 1958 : -1;
        if( nSpell >= 0 && IA_veOscuro() ) {
            SetLocalInt( OBJECT_SELF, "RDOosc", TRUE );
            DelayCommand( 60.0, DeleteLocalInt( OBJECT_SELF, "RDOosc" ) );
            ClearAllActions();
            ActionCastSpellAtLocation( nSpell, GetLocation( OBJECT_SELF ) );
            return TRUE;
        }
    }
    // un potenciador corto por pelea, sin nadie encima
    if( !GetLocalInt( OBJECT_SELF, "RDOcorto" ) && GetDistanceToObject( o ) > 3.0 ) {
        string s = GetStringRight( RDO_CORTOS, GetStringLength( RDO_CORTOS ) - 1 );
        int p = FindSubString( s, "," );
        while( p > 0 ) {
            int nCorto = StringToInt( GetStringLeft( s, p ) );
            if( GetHasSpell( nCorto ) > 0 && !GetHasSpellEffect( nCorto ) ) {
                SetLocalInt( OBJECT_SELF, "RDOcorto", TRUE );
                DelayCommand( 60.0, DeleteLocalInt( OBJECT_SELF, "RDOcorto" ) );
                ClearAllActions();
                ActionCastSpellAtObject( nCorto, OBJECT_SELF );
                return TRUE;
            }
            s = GetStringRight( s, GetStringLength( s ) - p - 1 );
            p = FindSubString( s, "," );
        }
    }
    if( !GetLocalInt( OBJECT_SELF, "RDOinvoco" ) ) {
        int i;
        for( i = 0; i < GetSpellAbilityCount( OBJECT_SELF ); i++ ) {
            int n = GetSpellAbilitySpell( OBJECT_SELF, i );
            if( RDO_esInvocacion( n ) && GetHasSpell( n ) > 0 ) {
                SetLocalInt( OBJECT_SELF, "RDOinvoco", TRUE );
                ClearAllActions();
                ActionCastSpellAtLocation( n, GetLocation( o ) );
                return TRUE;
            }
        }
    }
    return FALSE;
}

void IA_pegar( object o ) {
    ClearAllActions();
    ActionEquipMostDamagingMelee( o );
    ActionAttack( o );
}

void IA_disparar( object o ) {
    ClearAllActions();
    ActionEquipMostDamagingRanged( o );
    ActionAttack( o );
}

// datos del conjuro, precalculados al cargar el modulo (rdo_ia_carga)
int gDano10, gTope, gNeutral, gSalva, gArea, gMental, gFijo10, gNivel, gSale, gEstado, gTurnos;
float gRadio;

void IA_datos( int nSpell ) {
    object oMod = GetModule();
    string k = IntToString( nSpell );
    gDano10 = GetLocalInt( oMod, "IAd" + k );
    gTope = GetLocalInt( oMod, "IAt" + k );
    gNeutral = GetLocalInt( oMod, "IAn" + k );
    gSalva = GetLocalInt( oMod, "IAs" + k );
    gArea = GetLocalInt( oMod, "IAa" + k );
    gMental = GetLocalInt( oMod, "IAm" + k );
    gFijo10 = GetLocalInt( oMod, "IAf" + k );
    gNivel = GetLocalInt( oMod, "IAl" + k );
    gSale = GetLocalInt( oMod, "IAp" + k );
    gRadio = GetLocalFloat( oMod, "IAr" + k );
    gEstado = GetLocalInt( oMod, "IAe" + k );
    gTurnos = GetLocalInt( oMod, "IAq" + k );
}

// Aprender mirando: no se consultan las inmunidades del blanco. Si el conjuro de control que le tire no le quedo puesto,
// para ese blanco vale la mitad la proxima vez (y otra mitad por cada fallo). Los de dano no se pueden observar asi.
string IA_claveFallo( int nSpell, object o ) { return "RDOf" + IntToString( nSpell ) + "_" + ObjectToString( o ); }

// El cambio de estado no se apila (dos telaranas no valen mas que una; dos bolas de fuego si): TRUE si otro de
// los mios se lo acaba de tirar o si o esta parado en una zona de ese mismo conjuro.
int IA_yaPuesto( int nSpell, object o ) { // recien despues de IA_datos( nSpell )
    if( !gNeutral )
        return FALSE;
    if( GetLocalInt( o, "RDOya" + IntToString( nSpell ) ) )
        return TRUE;
    object oArea = GetArea( o );
    int i, n = GetLocalInt( oArea, "RDOzN" );
    for( i = 0; i < n; i++ ) {
        string k = IntToString( i );
        if( GetLocalInt( oArea, "RDOzS" + k ) == nSpell && GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + k ) ) &&
            GetDistanceBetweenLocations( GetLocation( o ), GetLocalLocation( oArea, "RDOzL" + k ) ) <= GetLocalFloat( oArea, "RDOzR" + k ) )
            return TRUE;
    }
    return FALSE;
}

// solo estado: no se repite. Mixto: se repite pero vale nada mas que el dano. Solo dano: siempre.
int IA_sirve( int nSpell, object o ) { // recien despues de IA_datos( nSpell )
    if( !gNeutral || !( GetHasSpellEffect( nSpell, o ) || IA_yaPuesto( nSpell, o ) ) )
        return TRUE;
    gNeutral = 0;
    return gDano10 || gFijo10;
}

void IA_probado( int nSpell, object o ) { // recien despues de IA_datos( nSpell )
    if( !gNeutral )
        return;
    string k = "RDOya" + IntToString( nSpell ); // los mios no le tiran otro por un turno y medio
    RDO_marcar( o, k, 9.0 );
    if( gDano10 || gFijo10 ) // los mixtos hacen dano igual: no se aprende de ellos
        return;
    SetLocalInt( OBJECT_SELF, "RDOult", nSpell + 1 );
    SetLocalObject( OBJECT_SELF, "RDOultO", o );
}

void IA_aprender() {
    int n = GetLocalInt( OBJECT_SELF, "RDOult" );
    if( !n )
        return;
    DeleteLocalInt( OBJECT_SELF, "RDOult" );
    object o = GetLocalObject( OBJECT_SELF, "RDOultO" );
    if( !GetIsObjectValid( o ) || GetIsDead( o ) || GetHasSpellEffect( n - 1, o ) )
        return;
    string k = IA_claveFallo( n - 1, o );
    SetLocalInt( OBJECT_SELF, k, GetLocalInt( OBJECT_SELF, k ) + 1 );
}

int IA_rebaja( int nValor, int nSpell, object o ) {
    int f = GetLocalInt( OBJECT_SELF, IA_claveFallo( nSpell, o ) );
    return f > 4 ? 0 : nValor / ( 1 << f );
}

int IA_golpe( object o ) { return 5 + GetAbilityModifier( ABILITY_STRENGTH, o ); }
int IA_ataques( object o ) { int n = 1 + ( GetBaseAttackBonus( o ) - 1 ) / 5; return n > 4 ? 4 : n; }

// Quien esta alrededor de o: una sola pasada de 6 m por decision, y todos (areas, estados, provocar, furtivo) la leen.
// Para elegir blanco no hay radio: GetNearestCreature llega tan lejos como haga falta.
object gCerca;                               // alrededor de quien se miro
int gMios3, gMios4, gMios5, gMios6, gSuyos5; // los de mi bando (sin contarme) y los del suyo, segun la distancia
int gSano3;                                  // hay uno de los mios a 3 m con vida para aguantarlo

void IA_mirar( object o ) {
    if( o == gCerca )
        return;
    gCerca = o;
    gMios3 = 0; gMios4 = 0; gMios5 = 0; gMios6 = 0; gSuyos5 = 0; gSano3 = FALSE;
    location l = GetLocation( o );
    object c = GetFirstObjectInShape( SHAPE_SPHERE, 6.0, l, FALSE, OBJECT_TYPE_CREATURE );
    while( GetIsObjectValid( c ) ) {
        if( c != o && c != OBJECT_SELF && !GetIsDead( c ) ) {
            float d = GetDistanceBetween( o, c );
            if( GetIsEnemy( c, o ) ) {
                if( d <= 6.0 ) gMios6++;
                if( d <= 5.0 ) gMios5++;
                if( d <= 4.0 ) gMios4++;
                if( d <= 3.0 ) {
                    gMios3++;
                    if( GetCurrentHitPoints( c ) * 4 > GetMaxHitPoints( c ) )
                        gSano3 = TRUE;
                }
            } else if( d <= 5.0 && GetIsFriend( c, o ) )
                gSuyos5++;
        }
        c = GetNextObjectInShape( SHAPE_SPHERE, 6.0, l, FALSE, OBJECT_TYPE_CREATURE );
    }
}

// Cuanto conviene un area sobre o, en medios blancos: +2 por enemigo adentro (hasta 4), -3 por cada uno de mi bando
// que quedaria dentro y -4 si me agarra a mi. Lo que da 0 o menos no se tira.
int IA_grupo( object o ) {
    IA_mirar( o );
    int nPuntos = 2 + 2 * ( gSuyos5 > 3 ? 3 : gSuyos5 ) - 3 * ( gMios6 > 3 ? 3 : gMios6 );
    if( GetDistanceToObject( o ) <= 6.0 )
        nPuntos -= 4;
    return nPuntos;
}

// ---- zonas peligrosas (las anota rdo_ia_zona) ----
// Todo lo vivo tiene instinto de supervivencia. Caminan igual por el peligro los no muertos y constructos de poca
// inteligencia, las plantas sin mente y los cienos.
// lo calculado al aparecer (rdo_ia_perfil): RDOinm = 1 fuego, 2 acido, 3 veneno, 4 mente, 5 enmaranar (bit del
// numero de tipo), bit 0 = no le importa ningun peligro. RDOinmC = conjuros a los que es inmune, ",192,".
int IA_sinMente() {
    return GetLocalInt( OBJECT_SELF, "RDOinm" ) & 1;
}

// TRUE si ese tipo de peligro no le hace nada (ver IA_tipo en rdo_ia_zona)
int IA_leDaIgual( int nTipo, int nSpell ) {
    if( nTipo && ( GetLocalInt( OBJECT_SELF, "RDOinm" ) & ( 1 << nTipo ) ) )
        return TRUE;
    if( FindSubString( GetLocalString( OBJECT_SELF, "RDOinmC" ), "," + IntToString( nSpell ) + "," ) >= 0 )
        return TRUE;
    // lo unico que puede cambiar en plena pelea
    return nTipo == 5 && GetHasSpellEffect( SPELL_FREEDOM_OF_MOVEMENT );
}

// Ante un area hostil siempre hay que elegir: atacar de lejos, cruzarla o rodearla. Se pesa una vez (dano que se hace
// en los proximos 3 turnos menos lo que cuesta) y se sostiene mientras la zona exista: sin eso entraba, salia y volvia
// a entrar. 1 = de lejos, 2 = cruza, 3 = rodea, 5 y 6 = esperando en el borde. Las cifras son estimaciones.
int IA_decidido( int i ) {
    string k = IntToString( i );
    if( GetLocalObject( OBJECT_SELF, "RDOzDo" + k ) != GetLocalObject( GetArea( OBJECT_SELF ), "RDOzO" + k ) )
        return 0;
    return GetLocalInt( OBJECT_SELF, "RDOzD" + k );
}

void IA_decidir( int i, int nDecision ) {
    string k = IntToString( i );
    SetLocalObject( OBJECT_SELF, "RDOzDo" + k, GetLocalObject( GetArea( OBJECT_SELF ), "RDOzO" + k ) );
    SetLocalInt( OBJECT_SELF, "RDOzD" + k, nDecision );
}

// lo que o me mete por turno a distancia mientras estoy trabado; sin arma de disparo en la mano, nada
int IA_meTiran( object o ) {
    object w = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, o );
    if( !GetIsObjectValid( w ) || !GetWeaponRanged( w ) )
        return 0;
    int nBase = GetBaseItemType( w );
    int nDano = StringToInt( Get2DAString( "baseitems", "NumDice", nBase ) ) *
                ( StringToInt( Get2DAString( "baseitems", "DieToRoll", nBase ) ) + 1 ) / 2;
    itemproperty ip = GetFirstItemProperty( w );
    while( GetIsItemPropertyValid( ip ) ) {
        if( GetItemPropertyType( ip ) == ITEM_PROPERTY_MIGHTY ) {
            int nTope = GetItemPropertyCostTableValue( ip ), nFue = GetAbilityModifier( ABILITY_STRENGTH, o );
            nDano += nFue < nTope ? nFue : nTope;
        }
        ip = GetNextItemProperty( w );
    }
    return IA_ataques( o ) * nDano *
        IA_entra( GetBaseAttackBonus( o ) + RDO_modTiro( o, w ), GetAC( OBJECT_SELF ) ) / 20;
}

// lo que cuesta cruzar la zona i, en puntos de dano: el dano esperado, pesando mas cuanta menos vida queda, y los
// turnos que se pierden si no salva (lo que deja de pegar, nPega por turno)
int IA_costoCruzar( int i, int nPega, object o ) {
    string k = IntToString( i );
    object oArea = GetArea( OBJECT_SELF );
    int nTipo = GetLocalInt( oArea, "RDOzT" + k ), nSpell = GetLocalInt( oArea, "RDOzS" + k );
    int nSalva = nTipo == 3 ? GetFortitudeSavingThrow( OBJECT_SELF ) :
                 nTipo == 4 ? GetWillSavingThrow( OBJECT_SELF ) : GetReflexSavingThrow( OBJECT_SELF );
    int nFalla = ( 12 + StringToInt( Get2DAString( "spells", "Innate", nSpell ) ) - nSalva ) * 5;
    nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
    int nDano = nTipo == 1 ? 28 : nTipo == 2 ? 14 : nTipo == 0 || nSpell == SPELL_CLOUDKILL ? 20 : 0; // dos turnos adentro
    int nPierde = nTipo >= 3 ? nPega * 2 * nFalla / 100 : 0;              // trabado, mareado o envenenado
    if( nTipo >= 3 )
        nDano += IA_meTiran( o ) * 2 * nFalla / 100;                       // y mientras, me siguen tirando
    int nVida = GetCurrentHitPoints();
    return nDano * GetMaxHitPoints() / ( nVida > 0 ? nVida : 1 ) + nPierde;
}

// Mientras esquiva caminando vuelve a mirar cada segundo (rdo_ia_paso), sin esperar a su turno
void IA_pasos( object o ) {
    SetLocalObject( OBJECT_SELF, "RDOpasoA", o );
    if( GetLocalInt( OBJECT_SELF, "RDOpasoP" ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOpasoP", TRUE );
    DelayCommand( 1.0, ExecuteScript( "rdo_ia_paso", OBJECT_SELF ) );
}

// Donde va a estar o en los proximos segundos: si camina, unos metros mas adelante
vector IA_dondeVa( object o ) {
    vector p = GetPosition( o );
    if( GetCurrentAction( o ) == ACTION_MOVETOPOINT )
        p = p + AngleToVector( GetFacing( o ) ) * 8.0;
    return p;
}

// Por donde salir de un area redonda (centro c, radio r) estando en a, si lo que persigue va a estar en p. El proximo
// dano es recien en 6 s y en ese tiempo se cruza entera: conviene seguir hacia el en vez de salir por donde entro.
vector IA_salida( vector a, vector c, float r, vector p ) {
    c.z = a.z;
    p.z = a.z;
    vector v;
    if( VectorMagnitude( p - c ) > r ) { // derecho hacia el, hasta pasar el borde
        vector u = VectorNormalize( p - a ), f = a - c;
        float fu = f.x * u.x + f.y * u.y, q = fu * fu - ( f.x * f.x + f.y * f.y - r * r );
        if( q >= 0.0 ) {
            v = a + u * ( sqrt( q ) - fu + 1.5 );
            if( VectorMagnitude( v - a ) <= 15.0 )
                return v;
        }
    } else { // va a estar adentro: al borde del lado de el
        v = c + VectorNormalize( p - c ) * ( r + 2.0 );
        if( VectorMagnitude( v - a ) <= 15.0 )
            return v;
    }
    return c + VectorNormalize( a - c ) * ( r + 2.0 ); // muy lejos para un turno: por el lado mas corto
}

// Elige ante la zona i. fDesvio = metros de mas si se la rodea (negativo: el blanco esta adentro, no se puede).
// Devuelve 0 = cruza (sigue como si no hubiera zona), 1 = turno resuelto aca, 2 = de lejos con conjuros (su perfil).
int IA_anteZona( object o, int i, location lPunto, float fDesvio ) {
    int bArma = GetLocalInt( OBJECT_SELF, "RDOarma" );
    int bConj = GetStringLength( GetLocalString( OBJECT_SELF, "RDOiaConj" ) ) > 1;
    int d = IA_decidido( i ), bDentro = fDesvio < 0.0;
    string kZ = IntToString( i );
    // si el blanco salio del area (o se metio), lo decidido ya no vale: antes seguia esperando aunque pudiera rodearla
    if( d && GetLocalInt( OBJECT_SELF, "RDOzA" + kZ ) != bDentro )
        d = 0;
    if( !d || ( d == 1 && !bArma && !bConj ) ) {
        int nCA = GetAC( o ), nBase = GetBaseAttackBonus( OBJECT_SELF );
        int nCuerpo = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF ) *
            IA_entra( nBase + RDO_modCuerpo( OBJECT_SELF ), nCA ) / 20;
        int nLejos = bArma ? IA_ataques( OBJECT_SELF ) *
            ( GetLocalInt( OBJECT_SELF, "RDOdanoArco" ) ? GetLocalInt( OBJECT_SELF, "RDOdanoArco" ) : 5 ) *
            IA_entra( nBase + RDO_modTiro( OBJECT_SELF, OBJECT_INVALID ), nCA ) / 20 : 0;
        if( bConj && nLejos < 2 * GetHitDice( OBJECT_SELF ) )
            nLejos = 2 * GetHitDice( OBJECT_SELF );
        int nCosto = IA_costoCruzar( i, nCuerpo, o );
        if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 8 )
            nCosto /= 2; // el poco listo mide mal el riesgo
        int vCruza = IA_pesa( 2 * nCuerpo - nCosto ); // un turno se va en llegar
        int vLejos = IA_pesa( 3 * nLejos );
        int nTurnos = 1 + FloatToInt( fDesvio / 10.0 );
        int vRodea = fDesvio < 0.0 || nTurnos >= 3 ? 0 : IA_pesa( ( 3 - nTurnos ) * nCuerpo );
        if( vLejos > 0 && vLejos >= vCruza && vLejos >= vRodea )
            d = 1;
        else if( vRodea > 0 && vRodea >= vCruza )
            d = 3;
        else if( vCruza > 0 )
            d = 2;
        else
            d = fDesvio < 0.0 ? 5 : 3; // nada conviene: rodea, o espera si no se puede
        IA_decidir( i, d );
        SetLocalInt( OBJECT_SELF, "RDOzA" + kZ, bDentro );
        DeleteLocalInt( OBJECT_SELF, "RDOzHP" );
    }
    if( d == 2 )
        return 0;
    if( d == 1 ) {
        if( !bArma )
            return 2;
        ClearAllActions();
        ActionEquipMostDamagingRanged( o );
        ActionAttack( o );
        return 1;
    }
    if( d >= 5 ) {
        int nAntes = GetLocalInt( OBJECT_SELF, "RDOzHP" );
        SetLocalInt( OBJECT_SELF, "RDOzHP", GetCurrentHitPoints() );
        if( GetCurrentHitPoints() < GetMaxHitPoints() && IA_sinSalida( o ) )
            return 1;
        if( nAntes > GetCurrentHitPoints() && GetDistanceToObject( o ) > 4.0 ) { // le tiran mientras espera: se va
            ClearAllActions();
            ActionMoveAwayFromObject( o, TRUE, 30.0 );
            return 1;
        }
        IA_decidir( i, d > 5 ? 2 : 6 ); // espera dos turnos; si sigue adentro, cruza
    }
    ClearAllActions();
    ActionMoveToLocation( lPunto, TRUE );
    if( d == 3 && !bDentro && GetLocalInt( OBJECT_SELF, "RDOzDos" ) ) // segundo tramo del rodeo
        ActionMoveToLocation( GetLocalLocation( OBJECT_SELF, "RDOzSig" ), TRUE );
    if( d == 3 && !bDentro )
        IA_pasos( o );
    return 1;
}

// TRUE si la zona ya se ocupo del turno: salir (siempre primero) o rodear para llegar a o
int IA_zona( object o ) {
    object oArea = GetArea( OBJECT_SELF );
    int n = GetLocalInt( oArea, "RDOzN" );
    if( !n || IA_sinMente() )
        return FALSE;
    vector a = GetPosition( OBJECT_SELF ), b = GetPosition( o );
    int i;
    for( i = 0; i < n; i++ ) {
        string k = IntToString( i );
        float r = GetLocalFloat( oArea, "RDOzR" + k );
        if( r == 0.0 || !GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + k ) ) ||
            IA_leDaIgual( GetLocalInt( oArea, "RDOzT" + k ), GetLocalInt( oArea, "RDOzS" + k ) ) )
            continue;
        vector c = GetPositionFromLocation( GetLocalLocation( oArea, "RDOzL" + k ) );
        c.z = a.z;
        b.z = a.z;
        DeleteLocalInt( OBJECT_SELF, "RDOzDos" );
        float fAncho = GetLocalFloat( oArea, "RDOzW" + k );
        if( fAncho > 0.0 ) { // pared: rectangulo
            float fFondo = GetLocalFloat( oArea, "RDOzF" + k );
            vector f = Vector( GetLocalFloat( oArea, "RDOzX" + k ), GetLocalFloat( oArea, "RDOzY" + k ), 0.0 ); // frente
            vector l = Vector( -f.y, f.x, 0.0 ); // a lo largo
            float ax = ( a.x - c.x ) * f.x + ( a.y - c.y ) * f.y, ay = ( a.x - c.x ) * l.x + ( a.y - c.y ) * l.y;
            float bx = ( b.x - c.x ) * f.x + ( b.y - c.y ) * f.y, by = ( b.x - c.x ) * l.x + ( b.y - c.y ) * l.y;
            float fLadoA = ax < 0.0 ? -1.0 : 1.0;
            if( fabs( ax ) <= fFondo + 0.5 && fabs( ay ) <= fAncho + 0.5 ) { // adentro: salir por la cara hacia donde va el blanco
                if( IA_decidido( i ) == 2 )
                    continue;
                vector p = IA_dondeVa( o );
                float fSale = ( p.x - c.x ) * f.x + ( p.y - c.y ) * f.y < 0.0 ? -1.0 : 1.0;
                ClearAllActions();
                ActionMoveToLocation( Location( oArea, a + f * ( fSale * ( fFondo + 2.0 ) - ax ), 0.0 ), TRUE );
                IA_pasos( o );
                return TRUE;
            }
            if( fabs( bx ) <= fFondo + 0.5 && fabs( by ) <= fAncho + 0.5 ) { // el blanco esta adentro
                int q = IA_anteZona( o, i, Location( oArea, c + l * ay + f * ( fLadoA * ( fFondo + 2.0 ) ), 0.0 ), -1.0 );
                if( q )
                    return q == 1;
                continue;
            }
            if( ax * bx >= 0.0 ) // los dos del mismo lado: no la cruza
                continue;
            float y = ay + ( by - ay ) * ax / ( ax - bx ); // por donde la cruzaria
            if( fabs( y ) > fAncho + 0.5 )
                continue;
            float fPunta = y < 0.0 ? -1.0 : 1.0;
            vector v = c + l * ( fPunta * ( fAncho + 2.0 ) ) + f * ( fLadoA * 2.0 );
            int q = IA_anteZona( o, i, Location( oArea, v, 0.0 ),
                                 VectorMagnitude( v - a ) + VectorMagnitude( b - v ) - VectorMagnitude( b - a ) );
            if( q )
                return q == 1;
            continue;
        }
        if( VectorMagnitude( a - c ) <= r ) { // adentro: salir hacia donde va el blanco
            if( IA_decidido( i ) == 2 )
                continue;
            ClearAllActions();
            ActionMoveToLocation( Location( oArea, IA_salida( a, c, r, IA_dondeVa( o ) ), 0.0 ), TRUE );
            IA_pasos( o );
            return TRUE;
        }
        if( VectorMagnitude( b - c ) <= r ) { // el blanco esta adentro
            int q = IA_anteZona( o, i, Location( oArea, c + VectorNormalize( a - c ) * ( r + 2.0 ), 0.0 ), -1.0 );
            if( q )
                return q == 1;
            continue;
        }
        vector d = b - a;
        float fLargo = VectorMagnitude( d );
        if( fLargo < 0.1 )
            continue;
        vector u = VectorNormalize( d );
        float t = ( c.x - a.x ) * u.x + ( c.y - a.y ) * u.y; // punto del camino mas cercano al centro
        if( t <= 0.0 || t >= fLargo || VectorMagnitude( a + u * t - c ) > r )
            continue;
        vector lado = Vector( -u.y, u.x, 0.0 );
        if( ( a.x + u.x * t - c.x ) * lado.x + ( a.y + u.y * t - c.y ) * lado.y < 0.0 )
            lado = lado * -1.0;
        // dos tramos: un solo punto al costado hacia que la linea recta cortara el borde del area
        vector v = c + lado * ( r + 3.0 );
        vector w = c + VectorNormalize( VectorNormalize( a - c ) + lado ) * ( r + 3.0 );
        SetLocalInt( OBJECT_SELF, "RDOzDos", TRUE );
        SetLocalLocation( OBJECT_SELF, "RDOzSig", Location( oArea, v, 0.0 ) );
        int q = IA_anteZona( o, i, Location( oArea, w, 0.0 ),
                             VectorMagnitude( w - a ) + VectorMagnitude( v - w ) + VectorMagnitude( b - v ) - fLargo );
        if( q )
            return q == 1;
    }
    return FALSE;
}

// ---- dotes: se anotan al aparecer (rdo_ia_perfil) y se usan si convienen; GetHasFeat ya dice si quedan usos ----
// 1 ataque poderoso, 2 derribo, 4 furia, 8 castigar, 16 disparo rapido, 32 rafaga, 64 expulsar, 128 cancion,
// 256 pericia, 512 pericia mayor, 1024 poderoso mayor, 2048 derribo mayor, 4096 desarmar, 8192 desarmar mayor,
// 16384 punetazo aturdidor, 32768 disparo certero, 65536 provocar, 131072 ataque furtivo, 262144 esconderse a plena vista (propio)
void IA_modo( int nModo, int bOn ) {
    if( GetActionMode( OBJECT_SELF, nModo ) != bOn )
        SetActionMode( OBJECT_SELF, nModo, bOn );
}

// de 20, cuantas tiradas aciertan
int IA_entra( int nAtaque, int nCA ) {
    int n = nAtaque + 21 - nCA;
    return n < 1 ? 1 : n > 19 ? 19 : n;
}

int IA_pesa( int v ) { return v * ( 90 + Random( 21 ) ) / 100; }

// Todo se mide en dano por ronda x20, con lo que la criatura puede ver: CA, ataque, fuerza, tamano, arma, disciplina.
// Devuelve el mejor ataque especial contra o (-1 si no conviene) y deja puesto el modo que mas rinde.
int IA_tactica( int f, object o, float d ) {
    int nAt = GetBaseAttackBonus( OBJECT_SELF ) + RDO_modAtaque( OBJECT_SELF ), nCA = GetAC( o );
    int nDano = IA_golpe( OBJECT_SELF ), nGolpes = IA_ataques( OBJECT_SELF );
    int p = IA_entra( nAt, nCA ), nBase = nGolpes * p * nDano;
    int nSuyo = 0; // lo que me pega el por ronda
    if( d <= 3.0 )
        nSuyo = IA_ataques( o ) * IA_entra( GetBaseAttackBonus( o ) + RDO_modAtaque( o ), GetAC( OBJECT_SELF ) ) * IA_golpe( o );

    // Modos (uno solo y sin espera: se vuelven a decidir cada turno): dano que hago mas dano que me ahorro. Si no le
    // puedo pegar (o le pego siempre) la penalidad casi no cuesta. Cada opcion varia +-10%: si estan parejas alterna.
    int nModo = 0, nMejor = IA_pesa( nBase ), v;
    if( f & 1 ) {
        v = IA_pesa( nGolpes * IA_entra( nAt - 5, nCA ) * ( nDano + 5 ) );
        if( v > nMejor ) { nMejor = v; nModo = 1; }
    }
    if( f & 1024 ) {
        v = IA_pesa( nGolpes * IA_entra( nAt - 10, nCA ) * ( nDano + 10 ) );
        if( v > nMejor ) { nMejor = v; nModo = 1024; }
    }
    if( ( f & ( 256 | 512 ) ) && nSuyo && GetAttackTarget( o ) == OBJECT_SELF ) { // pericia
        // su ataque contra mi CA sin la pericia que ya tenga puesta
        int nMiCA = GetAC( OBJECT_SELF ) - ( GetActionMode( OBJECT_SELF, ACTION_MODE_EXPERTISE ) ? 5 : 0 ) -
                    ( GetActionMode( OBJECT_SELF, ACTION_MODE_IMPROVED_EXPERTISE ) ? 10 : 0 );
        int nEl = GetBaseAttackBonus( o ) + RDO_modAtaque( o ), pe = IA_entra( nEl, nMiCA );
        // herido, sobrevivir pesa mas
        int nVida = GetCurrentHitPoints() * 100 / ( GetMaxHitPoints() + 1 );
        int nPorPunto = IA_ataques( o ) * IA_golpe( o ) * ( nVida < 25 ? 3 : nVida < 50 ? 2 : 1 );
        if( f & 256 ) {
            v = IA_pesa( nGolpes * IA_entra( nAt - 5, nCA ) * nDano + ( pe - IA_entra( nEl, nMiCA + 5 ) ) * nPorPunto );
            if( v > nMejor ) { nMejor = v; nModo = 256; }
        }
        if( f & 512 ) {
            v = IA_pesa( nGolpes * IA_entra( nAt - 10, nCA ) * nDano + ( pe - IA_entra( nEl, nMiCA + 10 ) ) * nPorPunto );
            if( v > nMejor ) { nMejor = v; nModo = 512; }
        }
    }
    if( f & 1 )
        IA_modo( ACTION_MODE_POWER_ATTACK, nModo == 1 );
    if( f & 1024 )
        IA_modo( ACTION_MODE_IMPROVED_POWER_ATTACK, nModo == 1024 );
    if( f & 256 )
        IA_modo( ACTION_MODE_EXPERTISE, nModo == 256 );
    if( f & 512 )
        IA_modo( ACTION_MODE_IMPROVED_EXPERTISE, nModo == 512 );

    // ataques especiales: solo pegado y y despues 1d4 rondas sin otro
    if( d > 3.0 || GetIsDead( o ) || !( f & ( 2 | 8 | 2048 | 4096 | 8192 | 16384 | 32768 | 65536 ) ) || GetLocalInt( OBJECT_SELF, "RDOesp" ) )
        return -1;
    int nFeat = -1, nValor = 0, q;
    if( f & ( 2 | 2048 ) ) { // derribo: -4; si entra y falla disciplina pierde su ronda y yo le pego mas facil
        int bMayor = f & 2048;
        if( GetCreatureSize( o ) <= GetCreatureSize( OBJECT_SELF ) + ( bMayor ? 1 : 0 ) ) {
            q = IA_entra( nAt - 4, nCA );
            int nCae = nAt - 4 + 14 - GetSkillRank( SKILL_DISCIPLINE, o ) - 11; // de 20
            nCae = nCae < 0 ? 0 : nCae > 20 ? 20 : nCae;
            v = q * nCae * ( nSuyo + nGolpes * 4 * nDano ) / 400 - ( p - q ) * nDano;
            if( v > nValor ) { nValor = v; nFeat = bMayor ? FEAT_IMPROVED_KNOCKDOWN : FEAT_KNOCKDOWN; }
        }
    }
    if( ( f & ( 4096 | 8192 ) ) && GetIsCreatureDisarmable( o ) &&
        GetIsObjectValid( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, o ) ) ) { // desarmar: sin arma pega mucho menos 2 rondas
        int bMayor = f & 8192;
        q = IA_entra( nAt - ( bMayor ? 4 : 6 ), nCA );
        int nSaca = nAt - ( bMayor ? 4 : 6 ) + 14 - GetSkillRank( SKILL_DISCIPLINE, o ) - 11;
        nSaca = nSaca < 0 ? 0 : nSaca > 20 ? 20 : nSaca;
        v = q * nSaca * nSuyo / 200 - ( p - q ) * nDano;
        if( v > nValor ) { nValor = v; nFeat = bMayor ? FEAT_IMPROVED_DISARM : FEAT_DISARM; }
    }
    if( f & 16384 ) { // aturdidor: -4 y fortaleza
        q = IA_entra( nAt - 4, nCA );
        int nFalla = 10 + GetHitDice( OBJECT_SELF ) / 2 + GetAbilityModifier( ABILITY_WISDOM ) - GetFortitudeSavingThrow( o ) - 1;
        nFalla = nFalla < 1 ? 1 : nFalla > 19 ? 19 : nFalla;
        v = q * nFalla * ( nSuyo + nGolpes * 3 * nDano ) / 400 - ( p - q ) * nDano;
        if( v > nValor ) { nValor = v; nFeat = FEAT_STUNNING_FIST; }
    }
    if( f & 32768 ) { // certero: -4, le baja el golpe o el paso unas rondas
        q = IA_entra( nAt - 4, nCA );
        v = q * nSuyo * 3 / 200 - ( p - q ) * nDano;
        if( v > nValor ) { nValor = v; nFeat = FEAT_CALLED_SHOT; }
    }
    int nAlin = GetAlignmentGoodEvil( o ); // castigar el bien o el mal, segun la dote que tenga
    int nCastigo = nAlin == ALIGNMENT_GOOD && GetHasFeat( FEAT_SMITE_GOOD ) ? FEAT_SMITE_GOOD :
                   nAlin == ALIGNMENT_EVIL && GetHasFeat( FEAT_SMITE_EVIL ) ? FEAT_SMITE_EVIL : 0;
    if( ( f & 8 ) && nCastigo ) { // acierta mas y suma el nivel
        v = IA_entra( nAt + GetAbilityModifier( ABILITY_CHARISMA ), nCA ) * ( nDano + GetHitDice( OBJECT_SELF ) ) - p * nDano;
        if( v > nValor ) { nValor = v; nFeat = nCastigo; }
    }
    // provocar: cuesta la ronda y le baja la CA (hasta 6) unas 3 rondas. Vale mas cuantos mas de los mios le pegan,
    // que ademas pasan a preferirlo. Si ya lo provocaron, nadie repite.
    if( ( f & 65536 ) && !GetLocalInt( o, "RDOprov" ) ) {
        int nGana = GetSkillRank( SKILL_TAUNT, OBJECT_SELF ) - GetSkillRank( SKILL_CONCENTRATION, o );
        nGana = nGana > 6 ? 6 : nGana;
        if( nGana > 0 ) {
            IA_mirar( o ); // los mios que estan encima de el
            int nMios = 1 + ( gMios4 > 4 ? 4 : gMios4 );
            v = nGana * nGolpes * nDano * 3 * nMios - nBase;
            if( v > nValor ) { nValor = v; nFeat = -2; }
        }
    }
    if( nFeat == -1 || ( nFeat >= 0 && !GetHasFeat( nFeat ) ) || Random( 5 ) < 2 ) // aunque convenga, no siempre
        return -1;
    SetLocalInt( OBJECT_SELF, "RDOesp", TRUE );
    DelayCommand( 6.0 * d4(), DeleteLocalInt( OBJECT_SELF, "RDOesp" ) ); // 1d4 rondas
    return nFeat;
}

// Furtivo: si el que me marca esta trabado con otro de los mios (no me va a poder seguir), a veces vale la pena salirse,
// aun comiendo un ataque de oportunidad (acrobacias CD 15), para volver cuando mire al otro. Solo, nunca se escapa.
int IA_desenganche() {
    if( !( GetLocalInt( OBJECT_SELF, "RDOdotes" ) & 131072 ) || GetLocalInt( OBJECT_SELF, "RDOesc" ) )
        return FALSE;
    object oEl = IA_amenaza();
    if( !GetIsObjectValid( oEl ) )
        return FALSE;
    IA_mirar( oEl ); // hace falta otro de los mios que lo aguante
    if( !gSano3 )
        return FALSE;
    // gana: los dados de furtivo en lo que pegue; pierde: la chance del ataque de oportunidad
    int nFalla = 14 - GetSkillRank( SKILL_TUMBLE, OBJECT_SELF ); // de 20
    nFalla = nFalla < 0 ? 0 : nFalla > 20 ? 20 : nFalla;
    int nPega = IA_entra( GetBaseAttackBonus( oEl ) + RDO_modAtaque( oEl ), GetAC( OBJECT_SELF ) );
    int nCuesta = nFalla * nPega * IA_golpe( oEl ) / 400;
    int nGana = ( GetHitDice( OBJECT_SELF ) + 1 ) / 2 * 7 / 2 *
                IA_entra( GetBaseAttackBonus( OBJECT_SELF ) + RDO_modTiro( OBJECT_SELF, OBJECT_INVALID ), GetAC( oEl ) ) / 20;
    if( GetCurrentHitPoints() * 2 < GetMaxHitPoints() ) // herido: sacarselo de encima vale mas
        nGana *= 2;
    if( nGana <= nCuesta || GetCurrentHitPoints() <= IA_golpe( oEl ) || !Random( 3 ) )
        return FALSE;
    SetLocalInt( OBJECT_SELF, "RDOesc", TRUE );
    DelayCommand( 6.0 * d4(), DeleteLocalInt( OBJECT_SELF, "RDOesc" ) );
    ClearAllActions();
    ActionMoveAwayFromObject( oEl, TRUE, 6.0 );
    ActionAttack( oEl ); // vuelve; para entonces el otro lo tiene ocupado
    return TRUE;
}

// Con esconderse a plena vista propio: apartarse, ocultarse y volver, si lo que suma el golpe escondido lo vale.
int IA_esconderse( object o ) {
    if( !( GetLocalInt( OBJECT_SELF, "RDOdotes" ) & 262144 ) || GetLocalInt( OBJECT_SELF, "RDOesc" ) ||
        GetActionMode( OBJECT_SELF, ACTION_MODE_STEALTH ) )
        return FALSE;
    // de 20: que no me vea
    int nOculto = GetSkillRank( SKILL_HIDE, OBJECT_SELF ) - GetSkillRank( SKILL_SPOT, o ) + 10;
    nOculto = nOculto < 0 ? 0 : nOculto > 20 ? 20 : nOculto;
    object oEl = IA_amenaza();
    int nCuesta = 0;
    if( GetIsObjectValid( oEl ) ) // me come un ataque de oportunidad al apartarme
        nCuesta = IA_entra( GetBaseAttackBonus( oEl ) + RDO_modAtaque( oEl ), GetAC( OBJECT_SELF ) ) *
                  IA_golpe( oEl ) / 20;
    // gana: el golpe desde oculto (furtivo si tiene) y, herido, que no le peguen
    int nGana = IA_golpe( OBJECT_SELF );
    if( GetLocalInt( OBJECT_SELF, "RDOdotes" ) & 131072 )
        nGana += ( GetHitDice( OBJECT_SELF ) + 1 ) / 2 * 7 / 2;
    if( GetCurrentHitPoints() * 2 < GetMaxHitPoints() )
        nGana *= 2;
    nGana = nGana * nOculto / 20;
    if( nGana <= nCuesta || GetCurrentHitPoints() <= nCuesta * 2 || !Random( 3 ) )
        return FALSE;
    SetLocalInt( OBJECT_SELF, "RDOesc", TRUE );
    DelayCommand( 6.0 * d4(), DeleteLocalInt( OBJECT_SELF, "RDOesc" ) );
    ClearAllActions();
    ActionMoveAwayFromObject( o, TRUE, 5.0 );
    ActionDoCommand( SetActionMode( OBJECT_SELF, ACTION_MODE_STEALTH, TRUE ) );
    ActionAttack( o );
    return TRUE;
}

// TRUE si la dote se llevo el turno (los modos solo se ponen o se sacan)
int IA_dote( object o ) {
    // paladin herido: imponer manos
    if( GetCurrentHitPoints() * 2 < GetMaxHitPoints() && GetHasFeat( FEAT_LAY_ON_HANDS ) ) {
        ClearAllActions();
        ActionUseFeat( FEAT_LAY_ON_HANDS, OBJECT_SELF );
        return TRUE;
    }
    int f = GetLocalInt( OBJECT_SELF, "RDOdotes" );
    if( !f )
        return FALSE;
    float d = GetDistanceToObject( o );
    if( f & ( 16 | 32 ) ) {
        int bFacil = IA_entra( GetBaseAttackBonus( OBJECT_SELF ) + RDO_modAtaque( OBJECT_SELF ), GetAC( o ) ) >= 9;
        if( f & 16 )
            IA_modo( ACTION_MODE_RAPID_SHOT, bFacil );
        if( f & 32 )
            IA_modo( ACTION_MODE_FLURRY_OF_BLOWS, bFacil );
    }
    int nFeat = -1;
    object oSobre = OBJECT_SELF;
    if( ( f & 4 ) && d <= 10.0 && !GetHasFeatEffect( FEAT_BARBARIAN_RAGE ) && GetHasFeat( FEAT_BARBARIAN_RAGE ) )
        nFeat = FEAT_BARBARIAN_RAGE; // antes de llegar, asi rinde toda la pelea
    else if( ( f & 128 ) && !GetHasFeatEffect( FEAT_BARD_SONGS ) && GetHasFeat( FEAT_BARD_SONGS ) )
        nFeat = FEAT_BARD_SONGS;
    else if( ( f & 64 ) && d <= 10.0 && GetRacialType( o ) == RACIAL_TYPE_UNDEAD && GetHasFeat( FEAT_TURN_UNDEAD ) )
        nFeat = FEAT_TURN_UNDEAD;
    else {
        nFeat = IA_tactica( f, o, d );
        oSobre = o;
    }
    if( nFeat == -1 )
        return FALSE;
    ClearAllActions();
    if( nFeat == -2 ) {
        RDO_marcar( o, "RDOprov", 18.0 );
        ActionUseSkill( SKILL_TAUNT, o );
        ActionAttack( o );
        return TRUE;
    }
    ActionUseFeat( nFeat, oSobre );
    if( oSobre == OBJECT_SELF )
        ActionAttack( o );
    return TRUE;
}

// medios blancos de un area (recien despues de IA_datos). IA_grupo descuenta que la propia area me agarre: lo que sale
// de mi (conos, alientos, pulsos...) no me toca, y el pulso solo sirve si el blanco esta a su alcance.
// Cuanto vale dejar a o en el estado del conjuro (si entra), en puntos de golpe: el dano que le saco, mas el que
// suman los mios porque le baja la CA, mas lo que le pego si lo freno cuando se esta yendo.
object gEstO;      // se mide una vez por blanco
int gSuDano, gMios, gHuye;

int IA_valorEstado( object o ) { // recien despues de IA_datos( nSpell )
    if( !gNeutral || !gEstado )
        return 0;
    if( o != gEstO ) {
        gEstO = o;
        gSuDano = IA_ataques( o ) * IA_golpe( o ) / 2;
        int n = IA_meTiran( o );
        if( n > gSuDano )
            gSuDano = n;
        n = 3 * ( GetLevelByClass( CLASS_TYPE_WIZARD, o ) + GetLevelByClass( CLASS_TYPE_SORCERER, o ) +
                  GetLevelByClass( CLASS_TYPE_CLERIC, o ) + GetLevelByClass( CLASS_TYPE_DRUID, o ) ); // lo que dejaria de lanzar
        if( n > gSuDano )
            gSuDano = n;
        IA_mirar( o ); // los mios que lo tienen al lado, conmigo
        gMios = gMios5 + ( GetDistanceToObject( o ) <= 5.0 );
        if( gMios > 3 )
            gMios = 3;
        gHuye = GetDistanceToObject( o ) > 5.0 && GetCurrentAction( o ) == ACTION_MOVETOPOINT &&
                VectorMagnitude( AngleToVector( GetFacing( o ) ) + VectorNormalize( GetPosition( o ) - GetPosition( OBJECT_SELF ) ) ) > 1.7;
    }
    int nNiega = 100, nCA = 0, nTurnos = gTurnos;
    int nDes = GetAbilityModifier( ABILITY_DEXTERITY, o );
    if( nDes < 0 )
        nDes = 0;
    switch( gEstado ) {
        case 1: nCA = nDes + 2; break;
        case 3: if( gMios ) nTurnos = 1; break; // el primer golpe lo despierta
        case 4: nCA = 2; nNiega = gMios || IA_meTiran( o ) ? 10 : 100; break; // trabado lejos no llega a nadie
        case 5: nCA = 2; nNiega = 50; break;
        case 6: nCA = 4; break;
        case 7: nCA = nDes + 2; nNiega = 50; break;
        case 8: nNiega = 60; break;
        case 10: nNiega = 15; break;
    }
    int nValor = gSuDano * nNiega / 100 * nTurnos;
    if( gEstado == 9 )
        return nValor + GetCurrentHitPoints( o );
    int nAtacan = gMios > 0 ? gMios : 1; // si no hay nadie pegado, al menos el que se acerque
    int nPorTurno = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF );
    int nExtra = 0;
    if( nCA > 0 ) {
        int nAtaque = GetHitDice( OBJECT_SELF ) + 3, ac = GetAC( o );
        nExtra = nAtacan * nPorTurno * ( IA_entra( nAtaque, ac - nCA ) - IA_entra( nAtaque, ac ) ) / 20 * nTurnos;
    }
    if( gHuye && ( gEstado == 1 || gEstado == 3 || gEstado == 4 || gEstado == 6 ) )
        nExtra += nPorTurno / 2 * nTurnos; // si no lo freno se va
    int nVida = GetCurrentHitPoints( o );
    return nValor + ( nExtra > nVida ? nVida : nExtra );
}

int IA_medios( int nGrupo, object o ) {
    if( gMios6 && GetLocalInt( OBJECT_SELF, "RDOnoAliados" ) ) // mercenario cuidando a los suyos
        return 0;
    float d = GetDistanceToObject( o );
    if( !gSale ) // la que se apunta se tira detras del blanco y no me agarra
        return gRadio > 0.0 && d >= 1.5 && d <= 6.0 ? nGrupo + 4 : nGrupo;
    if( gSale == 2 && d > 5.0 )
        return 0;
    return d <= 6.0 ? nGrupo + 4 : nGrupo;
}

// Aptitudes sortilegas (aliento, escupitajo, aullido...). Se comparan con un turno de golpes; nunca con alguien encima,
// despues 1d4 rondas sin otra, y con azar: aunque rindan no siempre, y aunque no rindan alguna vez.
// tira un conjuro o aptitud ofensiva (recien despues de IA_datos). Si el area me agarraria, apunta pasando al blanco:
// lo alcanza igual y yo quedo afuera.
// Potenciar de los espontaneos (lo elige IA_mejor): gMetaClase es la clase que paga la ranura
int gMeta, gMetaClase, gMetaRanura;

// clase espontanea con la dote y una ranura libre dos niveles arriba; 0 si no puede
int IA_claseQuePotencia( int nNivel ) {
    if( nNivel > 7 || !GetHasFeat( FEAT_EMPOWER_SPELL ) || !RDO_nwnxCreature() )
        return 0;
    if( GetLevelByClass( CLASS_TYPE_SORCERER ) && NWNX_Creature_GetRemainingSpellSlots( OBJECT_SELF, CLASS_TYPE_SORCERER, nNivel + 2 ) > 0 )
        return CLASS_TYPE_SORCERER;
    if( GetLevelByClass( CLASS_TYPE_BARD ) && NWNX_Creature_GetRemainingSpellSlots( OBJECT_SELF, CLASS_TYPE_BARD, nNivel + 2 ) > 0 )
        return CLASS_TYPE_BARD;
    return 0;
}

void IA_lanzar( int nSpell, object o ) {
    float d = GetDistanceToObject( o );
    if( gRadio > 0.0 && d >= 1.5 && d < gRadio + 0.5 ) {
        vector v = GetPosition( o );
        v = v + VectorNormalize( v - GetPosition( OBJECT_SELF ) ) * ( gRadio + 0.5 - d );
        location l = Location( GetArea( o ), v, 0.0 );
        if( gMeta )
            ActionCastSpellAtLocation( nSpell, l, gMeta, TRUE );
        else
            ActionCastSpellAtLocation( nSpell, l );
    } else if( gMeta )
        ActionCastSpellAtObject( nSpell, o, gMeta, TRUE );
    else
        ActionCastSpellAtObject( nSpell, o );
    // el motor no cobra la ranura en un lanzamiento forzado: se descuenta al terminar
    if( gMeta )
        ActionDoCommand( NWNX_Creature_DecrementRemainingSpellSlots( OBJECT_SELF, gMetaClase, gMetaRanura ) );
    gMeta = 0;
}

int IA_aptitud( object o ) {
    IA_aprender();
    string s = GetLocalString( OBJECT_SELF, "RDOiaApt" );
    if( s == "" || GetLocalInt( OBJECT_SELF, "RDOapt" ) )
        return FALSE;
    int bCerca = GetDistanceToObject( o ) <= 3.0; // trabado solo lo que sale de uno (conos, alientos, pulsos) o es de toque
    int nHD = GetHitDice( OBJECT_SELF ), nVida = GetCurrentHitPoints( o ), nGrupo = IA_grupo( o );
    int nMejor = -1, nValorMejor = 0, p = FindSubString( s, "," );
    while( p > 0 ) {
        int nSpell = StringToInt( GetStringLeft( s, p ) );
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
        IA_datos( nSpell );
        if( bCerca && !gSale && !GetLocalInt( GetModule(), "IAk" + IntToString( nSpell ) ) )
            continue;
        int nCuantos = gArea ? IA_medios( nGrupo, o ) : 2; // en medios blancos
        if( nCuantos <= 0 || !GetHasSpell( nSpell ) || !IA_sirve( nSpell, o ) )
            continue;
        int nFalla = 100;
        if( gSalva ) {
            int nSalva = gSalva == 1 ? GetFortitudeSavingThrow( o ) : gSalva == 2 ? GetReflexSavingThrow( o ) : GetWillSavingThrow( o );
            nFalla = ( 9 + nHD / 2 - nSalva ) * 5 + 5 * GetAbilityModifier( ABILITY_CONSTITUTION );
            nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        }
        int nDano = ( gDano10 * ( nHD < gTope ? nHD : gTope ) + gFijo10 ) / 10 * ( 100 + nFalla ) / 200;
        if( nDano > nVida )
            nDano = nVida;
        int nValor = IA_rebaja( ( nDano + IA_valorEstado( o ) * nFalla / 100 ) * nCuantos / 2, nSpell, o );
        if( nValor > nValorMejor ) {
            nValorMejor = nValor;
            nMejor = nSpell;
        }
    }
    if( nMejor < 0 )
        return FALSE;
    // un turno de golpes (la mitad entra); si tiene que caminar hasta el, casi nada
    int nGolpes = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF ) / 2;
    if( GetDistanceToObject( o ) > 8.0 )
        nGolpes /= 4;
    int nGanas = ( nValorMejor > nGolpes ? 60 : 12 ) >> GetLocalInt( OBJECT_SELF, IA_claveFallo( nMejor, o ) ); // si ya le fallo, menos ganas
    if( Random( 100 ) >= nGanas )
        return FALSE;
    SetLocalInt( OBJECT_SELF, "RDOapt", TRUE );
    DelayCommand( 6.0 * d4(), DeleteLocalInt( OBJECT_SELF, "RDOapt" ) ); // 1d4 rondas
    ClearAllActions();
    IA_datos( nMejor );
    IA_probado( nMejor, o );
    IA_lanzar( nMejor, o );
    return TRUE;
}

// avisa a los de cerca (lo oyen tambien los que siguen con la IA de siempre), a lo sumo cada 30 s
void IA_pedirAyuda() {
    if( GetLocalInt( OBJECT_SELF, "RDOayuda" ) ) // todos piden ayuda, animales incluidos
        return;
    SetLocalInt( OBJECT_SELF, "RDOayuda", TRUE );
    DelayCommand( 30.0, DeleteLocalInt( OBJECT_SELF, "RDOayuda" ) );
    SpeakString( "CALL_TO_ARMS", TALKVOLUME_SILENT_TALK );
}

// sin nadie a la vista: ir a donde lo oye o donde estaba la ultima vez, mirando lo invisible si puede
// sin nada util que hacer (no lo alcanza y quedarse es que lo maten): gasta moral; TRUE si decidio irse
int IA_sinSalida( object oEnemigo ) {
    SetLocalObject( OBJECT_SELF, "RDOmoralEnemigo", oEnemigo );
    SetLocalInt( OBJECT_SELF, "RDOsinSalida", TRUE );
    ExecuteScript( "rdo_moral", OBJECT_SELF );
    return GetLocalInt( OBJECT_SELF, "RDOhuyo" );
}

// Buscando a quien no ve tambien se pesan las areas hostiles (IA_zona necesita un blanco a la vista). Sale de la que
// lo agarra; si el lugar esta adentro, entra solo si lo que puede pegar a ciegas compensa, o le tira un area desde
// afuera, o se queda en el borde; si el area esta en el camino, la rodea. TRUE si ya resolvio el turno.
int IA_zonaBuscando( location lDest ) {
    object oArea = GetArea( OBJECT_SELF );
    int n = GetLocalInt( oArea, "RDOzN" );
    if( !n || IA_sinMente() )
        return FALSE;
    vector a = GetPosition( OBJECT_SELF ), b = GetPositionFromLocation( lDest );
    int i;
    for( i = 0; i < n; i++ ) {
        string k = IntToString( i );
        float r = GetLocalFloat( oArea, "RDOzR" + k );
        if( r == 0.0 || !GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + k ) ) ||
            IA_leDaIgual( GetLocalInt( oArea, "RDOzT" + k ), GetLocalInt( oArea, "RDOzS" + k ) ) || IA_decidido( i ) == 2 )
            continue;
        if( GetLocalFloat( oArea, "RDOzW" + k ) > r ) // pared: se la trata como un circulo de su largo
            r = GetLocalFloat( oArea, "RDOzW" + k );
        vector c = GetPositionFromLocation( GetLocalLocation( oArea, "RDOzL" + k ) );
        c.z = a.z;
        b.z = a.z;
        location lBorde = Location( oArea, c + VectorNormalize( a - c ) * ( r + 2.0 ), 0.0 );
        if( VectorMagnitude( a - c ) <= r ) {
            ClearAllActions();
            ActionMoveToLocation( Location( oArea, IA_salida( a, c, r, b ), 0.0 ), TRUE );
            SetLocalLocation( OBJECT_SELF, "RDOpasoL", lDest );
            IA_pasos( OBJECT_INVALID );
            return TRUE;
        }
        if( VectorMagnitude( b - c ) <= r ) { // lo que busca esta adentro
            int nPega = IA_ataques( OBJECT_SELF ) * IA_golpe( OBJECT_SELF ) *
                IA_entra( GetBaseAttackBonus( OBJECT_SELF ) + RDO_modAtaque( OBJECT_SELF ), 15 ) / 20;
            int nCosto = IA_costoCruzar( i, nPega, OBJECT_INVALID );
            if( GetAbilityScore( OBJECT_SELF, ABILITY_INTELLIGENCE ) <= 8 )
                nCosto /= 2;
            if( IA_pesa( nPega ) > nCosto ) { // a ciegas pega la mitad y un turno se va en llegar: se cuenta un golpe
                IA_decidir( i, 2 );
                continue;
            }
            ClearAllActions();
            string s = GetLocalString( OBJECT_SELF, "RDOiaConj" );
            int p = FindSubString( s, "," );
            while( p > 0 ) {
                int nSpell = StringToInt( GetStringLeft( s, p ) );
                s = GetStringRight( s, GetStringLength( s ) - p - 1 );
                p = FindSubString( s, "," );
                IA_datos( nSpell );
                object oAliado = GetNearestObjectToLocation( OBJECT_TYPE_CREATURE, lDest );
                if( gArea && ( gDano10 || gFijo10 ) && GetHasSpell( nSpell ) > 0 && !( GetIsObjectValid( oAliado ) &&
                    !GetIsEnemy( oAliado ) && GetDistanceBetweenLocations( GetLocation( oAliado ), lDest ) <= 6.0 ) ) {
                    ActionCastSpellAtLocation( nSpell, lDest );
                    return TRUE;
                }
            }
            object oQuien = GetLocalObject( OBJECT_SELF, "RDOinv" );
            if( !GetIsObjectValid( oQuien ) )
                oQuien = GetLastDamager();
            if( GetCurrentHitPoints() < GetMaxHitPoints() && IA_sinSalida( oQuien ) )
                return TRUE;
            ActionMoveToLocation( lBorde, TRUE ); // no le conviene: se queda afuera
            return TRUE;
        }
        vector d = b - a;
        float fLargo = VectorMagnitude( d );
        if( fLargo < 0.1 )
            continue;
        vector u = VectorNormalize( d );
        float t = ( c.x - a.x ) * u.x + ( c.y - a.y ) * u.y;
        if( t <= 0.0 || t >= fLargo || VectorMagnitude( a + u * t - c ) > r )
            continue;
        vector lado = Vector( -u.y, u.x, 0.0 );
        if( ( a.x + u.x * t - c.x ) * lado.x + ( a.y + u.y * t - c.y ) * lado.y < 0.0 )
            lado = lado * -1.0;
        ClearAllActions();
        ActionMoveToLocation( Location( oArea, c + lado * ( r + 2.0 ), 0.0 ), TRUE );
        ActionMoveToLocation( lDest, TRUE );
        SetLocalLocation( OBJECT_SELF, "RDOpasoL", lDest );
        IA_pasos( OBJECT_INVALID );
        return TRUE;
    }
    return FALSE;
}

// (12/2026) con arma a distancia
int IA_deRango( object o ) { return GetWeaponRanged( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, o ) ); }

// Hay alguno de su grupo peleando a melee con o: recien ahi los de rango saben donde tirarle a quien no ven
int IA_hayMelee( object o ) {
    int n;
    for( n = 1; n <= 8; n++ ) {
        object c = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, o, n );
        if( !GetIsObjectValid( c ) || GetDistanceBetween( c, o ) > 3.0 )
            break;
        if( c != OBJECT_SELF && GetFactionEqual( c ) && RDO_mismoGrupo( OBJECT_SELF, c ) && !IA_deRango( c ) )
            return TRUE;
    }
    return FALSE;
}

// (12/2026) Perdio a un jugador y no se queda quieta: 30 s buscandolo alrededor de l (rdo_ia_rastreo)
void IA_rastrear( object o, location l ) {
    if( !GetIsObjectValid( o ) || GetIsDead( o ) || !( GetIsPC( o ) || GetIsPC( GetMaster( o ) ) ) || IA_sinMente() ||
        ( GetLocalInt( OBJECT_SELF, "RDOdragon" ) && GetCurrentHitPoints() >= GetMaxHitPoints() * 9 / 10 ) ) // ni lo rasco
        return;
    SetLocalObject( OBJECT_SELF, "RDObuscaA", o );
    SetLocalLocation( OBJECT_SELF, "RDObuscaL", l );
    SetLocalInt( OBJECT_SELF, "RDObuscaT", 0 );
    if( !GetLocalInt( OBJECT_SELF, "RDObusca" ) ) {
        SetLocalInt( OBJECT_SELF, "RDObusca", TRUE );
        DelayCommand( 3.0, ExecuteScript( "rdo_ia_rastreo", OBJECT_SELF ) );
    }
}

void IA_buscar() {
    // cerca (sin caminar casi) se le pega aunque no se lo vea, si sabe que esta: se lo avisaron, lo ataco o lo vio.
    // Vale para arqueros (disparan); el 50% de ocultacion lo pone el juego.
    object oInv = GetLocalObject( OBJECT_SELF, "RDOinv" );
    if( !GetIsObjectValid( oInv ) || GetIsDead( oInv ) ) {
        oInv = OBJECT_INVALID;
        if( GetLocalInt( OBJECT_SELF, "RDOvisto" ) )
            oInv = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                       CREATURE_TYPE_IS_ALIVE, TRUE );
    }
    if( GetIsObjectValid( oInv ) && GetDistanceToObject( oInv ) <= 5.0 &&
        ( !IA_deRango( OBJECT_SELF ) || GetObjectSeen( oInv ) || IA_hayMelee( oInv ) ) ) {
        if( IA_zona( oInv ) )
            return;
        ClearAllActions();
        ActionAttack( oInv );
        SetLocalObject( OBJECT_SELF, "RDOavisoA", oInv );
        ExecuteScript( "rdo_ia_aviso", OBJECT_SELF ); // que vengan los demas
        return;
    }
    if( GetLocalInt( OBJECT_SELF, "RDObusca" ) ) // ya lo esta rastreando: no le pisa el camino
        return;
    object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                   CREATURE_TYPE_PERCEPTION, PERCEPTION_HEARD );
    location l;
    if( GetIsObjectValid( o ) )
        l = GetLocation( o );
    else if( GetLocalInt( OBJECT_SELF, "RDOvisto" ) )
        l = GetLocalLocation( OBJECT_SELF, "RDOvistoLoc" );
    else {
        IA_zonaBuscando( GetLocation( OBJECT_SELF ) ); // sin nada que buscar: igual sale del area que lo agarra
        if( GetCurrentHitPoints() < GetMaxHitPoints() ) // le estan dando y no sabe de donde
            IA_sinSalida( GetLastDamager() );
        return;
    }
    DeleteLocalInt( OBJECT_SELF, "RDOvisto" ); // va a donde lo vio; despues sigue rastreando
    IA_rastrear( GetIsObjectValid( o ) ? o : oInv, l );
    if( IA_zonaBuscando( l ) ) {
        // un area le corta el paso: no se olvida, asi cuando desaparece sigue (antes quedaba parada para siempre)
        SetLocalInt( OBJECT_SELF, "RDOvisto", TRUE );
        SetLocalLocation( OBJECT_SELF, "RDOvistoLoc", l );
        return;
    }
    ClearAllActions();
    // casi siempre ya lo tiene puesto (son buffs largos); si no, se lo echa antes de ir
    if( !GetHasSpellEffect( SPELL_TRUE_SEEING ) && !GetHasSpellEffect( SPELL_SEE_INVISIBILITY ) ) {
        if( GetHasSpell( SPELL_TRUE_SEEING ) )
            ActionCastSpellAtObject( SPELL_TRUE_SEEING, OBJECT_SELF );
        else if( GetHasSpell( SPELL_SEE_INVISIBILITY ) )
            ActionCastSpellAtObject( SPELL_SEE_INVISIBILITY, OBJECT_SELF );
        else if( GetHasSpell( SPELL_INVISIBILITY_PURGE ) )
            ActionCastSpellAtObject( SPELL_INVISIBILITY_PURGE, OBJECT_SELF );
    }
    ActionMoveToLocation( l, TRUE );
}

// deja anotado donde esta el blanco
void IA_anotar( object o ) {
    SetLocalInt( OBJECT_SELF, "RDOvisto", TRUE );
    SetLocalLocation( OBJECT_SELF, "RDOvistoLoc", GetLocation( o ) );
    IA_pedirAyuda();
    DeleteLocalObject( OBJECT_SELF, "RDOinv" ); // ya lo tengo a la vista
    // si lo veo y esta invisible, aviso a los mios donde esta
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        int t = GetEffectType( e );
        if( t == EFFECT_TYPE_INVISIBILITY || t == EFFECT_TYPE_IMPROVEDINVISIBILITY ) {
            SetLocalObject( OBJECT_SELF, "RDOavisoA", o );
            ExecuteScript( "rdo_ia_aviso", OBJECT_SELF );
            return;
        }
        e = GetNextEffect( o );
    }
}
