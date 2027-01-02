// rdo_ia_beholder - (1/2027) Combate del beholder (la pone rdo_ia_perfil). Para la IA es un cuerpo a cuerpo sin
// aptitudes: los rayos y el ojo central los hace este script (las aptitudes de la ficha quedan para los shifters).
// Por asalto:
//   vuelo  : si desde otro punto (hasta 12 m) puede tirar MAS rayos, vuela ahi (a igualdad manda el valor); no muerde
//   ojo    : se decide una vez cada 6 s (le sirve o no: conjuros, objetos y potenciadores que niega, que en un
//            lanzador pesan mucho; y el danio que se ahorra del que le pega mientras mata a los demas). Abierto es un ESTADO: cada 2 s se mira quien esta en el cono
//            hacia donde el beholder mira en ese momento; el grupo puede girarlo y aprovecharlo
//   rayos  : los diez de 3.5, cada uno una vez, hasta 3 por lado (adelante, atras y costados); CD 10 + DG/2 + Car
//   mordida: al blanco que elige la IA comun
#include "rdo_ia_inc"
#include "IPS_inc"

const float BEH_ALCANCE = 45.0;
const float BEH_VUELO = 12.0;
const int BEH_MAX = 6; // blancos que considera

// 0 hechizar persona, 1 hechizar monstruo, 2 dormir, 3 petrificar, 4 desintegrar, 5 miedo, 6 lentitud,
// 7 infligir heridas, 8 dedo de la muerte, 9 telequinesis
string BEH_nombre( int r ) {
    switch( r ) {
        case 0: return "hechizar persona";
        case 1: return "hechizar monstruo";
        case 2: return "dormir";
        case 3: return "petrificar";
        case 4: return "desintegrar";
        case 5: return "miedo";
        case 6: return "lentitud";
        case 7: return "infligir heridas";
        case 8: return "dedo de la muerte";
    }
    return "telequinesis";
}

int BEH_CD() { return 10 + GetHitDice( OBJECT_SELF ) / 2 + GetAbilityModifier( ABILITY_CHARISMA ); }

int BEH_tag( object o, string sTag ) {
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == sTag )
            return TRUE;
        e = GetNextEffect( o );
    }
    return FALSE;
}

// 0 libre, 1 lento, 2 fuera de juego, 3 piedra
int BEH_estado( object o ) {
    int n = 0;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        int t = GetEffectType( e );
        if( t == EFFECT_TYPE_PETRIFY )
            return 3;
        if( t == EFFECT_TYPE_SLEEP || t == EFFECT_TYPE_CHARMED || t == EFFECT_TYPE_DAZED || t == EFFECT_TYPE_FRIGHTENED ||
            t == EFFECT_TYPE_PARALYZE || t == EFFECT_TYPE_STUNNED )
            n = 2;
        else if( t == EFFECT_TYPE_SLOW && n < 1 )
            n = 1;
        e = GetNextEffect( o );
    }
    return n;
}

int BEH_humanoide( object o ) {
    int r = GetRacialType( o );
    return r == RACIAL_TYPE_HUMAN || r == RACIAL_TYPE_ELF || r == RACIAL_TYPE_DWARF || r == RACIAL_TYPE_HALFELF ||
           r == RACIAL_TYPE_HALFORC || r == RACIAL_TYPE_HALFLING || r == RACIAL_TYPE_GNOME ||
           r == RACIAL_TYPE_HUMANOID_GOBLINOID || r == RACIAL_TYPE_HUMANOID_MONSTROUS ||
           r == RACIAL_TYPE_HUMANOID_ORC || r == RACIAL_TYPE_HUMANOID_REPTILIAN;
}

// cuanto vale el rayo sobre o, en puntos de golpe
int BEH_valor( int r, object o, int nEstado ) {
    if( nEstado == 3 )
        return 0;
    int raza = GetRacialType( o );
    int bDuro = raza == RACIAL_TYPE_CONSTRUCT || raza == RACIAL_TYPE_ELEMENTAL || raza == RACIAL_TYPE_OOZE;
    if( ( r <= 2 || r == 5 ) && GetIsImmune( o, IMMUNITY_TYPE_MIND_SPELLS ) )
        return 0;
    if( ( r == 0 && !BEH_humanoide( o ) ) || ( r == 1 && BEH_humanoide( o ) ) ||
        ( r <= 1 && GetIsImmune( o, IMMUNITY_TYPE_CHARM ) ) || ( r == 2 && GetIsImmune( o, IMMUNITY_TYPE_SLEEP ) ) ||
        ( r == 5 && GetIsImmune( o, IMMUNITY_TYPE_FEAR ) ) || ( r == 6 && GetIsImmune( o, IMMUNITY_TYPE_SLOW ) ) ||
        ( r == 8 && GetIsImmune( o, IMMUNITY_TYPE_DEATH ) ) || ( r == 3 && bDuro ) ||
        ( r == 7 && ( bDuro || raza == RACIAL_TYPE_UNDEAD ) ) )
        return 0;
    if( nEstado == 2 && ( r <= 3 || r == 5 || r == 6 || r == 9 ) )
        return 0;
    if( nEstado == 1 && r == 6 )
        return 0;
    int nSalva = ( r == 3 || r == 4 || r == 8 ) ? GetFortitudeSavingThrow( o ) : GetWillSavingThrow( o );
    int p = ( BEH_CD() - nSalva - 1 ) * 5;
    p = p < 5 ? 5 : p > 95 ? 95 : p;
    int hp = GetCurrentHitPoints( o ), v;
    switch( r ) {
        case 0:
        case 1: v = p * hp / 200; break;
        case 2: v = p * hp * 7 / 1000; break;
        case 3: v = p * hp * 9 / 1000; break;
        case 4: v = ( p * ( hp < 91 ? hp : 91 ) + ( 100 - p ) * ( hp < 17 ? hp : 17 ) ) / 100; break;
        case 5: v = p * hp * 45 / 10000; break;
        case 6: v = p * hp * 3 / 1000; break;
        case 7: v = ( p * 19 + ( 100 - p ) * 9 ) / 100; break;
        case 8: v = ( p * hp + ( 100 - p ) * ( hp < 23 ? hp : 23 ) ) / 100; break;
        default: v = p * hp * 15 / 10000;
    }
    int sr = GetSpellResistance( o );
    if( sr > 0 ) {
        int q = ( 34 - sr ) * 5; // d20 + 13 contra la resistencia
        v = v * ( q < 0 ? 0 : q > 100 ? 100 : q ) / 100;
    }
    return v;
}

float BEH_desvio( float a, float b ) {
    float d = fabs( a - b );
    return d > 180.0 ? 360.0 - d : d;
}

float BEH_rumbo( vector a, object o ) { return VectorToAngle( GetPosition( o ) - a ); }

// 0 adelante, 1 y 3 costados, 2 atras
int BEH_lado( float fMira, float fRumbo ) {
    float d = fRumbo - fMira + 45.0;
    while( d < 0.0 ) d += 360.0;
    while( d >= 360.0 ) d -= 360.0;
    return FloatToInt( d / 90.0 );
}

object BEH_blanco( int i ) { return GetLocalObject( OBJECT_SELF, "RDObo" + IntToString( i ) ); }

// le esta pegando cuerpo a cuerpo
int BEH_melee( object o ) {
    return GetDistanceToObject( o ) <= 5.0 && GetAttackTarget( o ) == OBJECT_SELF;
}

// asaltos que le quedan matando a los demas (0 = o es el unico: hay que matarlo a el)
int BEH_rondas( object o ) {
    int n, nHp = 0;
    for( n = 1; n <= 8; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) || GetDistanceToObject( x ) > BEH_ALCANCE )
            break;
        if( x != o && !GetIsDead( x ) )
            nHp += GetCurrentHitPoints( x );
    }
    if( !nHp )
        return 0;
    n = 1 + nHp / 60;
    return n > 5 ? 5 : n;
}

// blancos a la vista y cuanto vale cada rayo sobre cada uno
int BEH_juntar() {
    int n, c = 0, r;
    for( n = 1; n <= 10 && c < BEH_MAX; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > BEH_ALCANCE )
            break;
        if( GetIsDead( o ) ) // los que estan bajo el cono cuentan: si cierra el ojo se les puede tirar
            continue;
        string k = IntToString( c );
        SetLocalObject( OBJECT_SELF, "RDObo" + k, o );
        int nEstado = BEH_estado( o ), nTope = 0, nSirven = 0;
        for( r = 0; r < 10; r++ ) {
            int v = BEH_valor( r, o, nEstado );
            if( ( r == 4 || r == 7 || r == 8 ) && BEH_melee( o ) && BEH_rondas( o ) )
                v /= 2; // con otros para matar, del que le pega conviene defenderse mas que matarlo
            SetLocalInt( OBJECT_SELF, "RDObv" + k + "_" + IntToString( r ), v );
            if( v > nTope )
                nTope = v;
            if( v > 0 )
                nSirven |= 1 << r;
        }
        SetLocalInt( OBJECT_SELF, "RDObk" + k, nSirven );
        SetLocalInt( OBJECT_SELF, "RDObm" + k, nTope );
        c++;
    }
    SetLocalInt( OBJECT_SELF, "RDObn", c );
    return c;
}

// Reparte los rayos mirando hacia fMira. Devuelve lo que vale; deja el plan en "<p>r/t". bOjo: nada adelante.
int BEH_planear( float fMira, int bOjo, string p ) {
    int n = GetLocalInt( OBJECT_SELF, "RDObn" ), i, r, k, nUsados = 0, nTotal = 0, nTiros = 0;
    int l0 = bOjo ? 3 : 0, l1 = 0, l2 = 0, l3 = 0;
    vector a = GetPosition( OBJECT_SELF );
    for( i = 0; i < n; i++ ) {
        string s = IntToString( i );
        SetLocalInt( OBJECT_SELF, "RDObl" + s, BEH_lado( fMira, BEH_rumbo( a, BEH_blanco( i ) ) ) );
        SetLocalInt( OBJECT_SELF, "RDObd" + s, 0 ); // danio ya planeado
        SetLocalInt( OBJECT_SELF, "RDObc" + s, 0 ); // control ya planeado: 2 = dormido
    }
    for( k = 0; k < 10; k++ ) {
        int nMejor = 0, mr = -1, mi = -1;
        for( i = 0; i < n; i++ ) {
            string s = IntToString( i );
            int l = GetLocalInt( OBJECT_SELF, "RDObl" + s );
            if( ( l == 0 ? l0 : l == 1 ? l1 : l == 2 ? l2 : l3 ) >= 3 )
                continue;
            int nQueda = GetCurrentHitPoints( BEH_blanco( i ) ) - GetLocalInt( OBJECT_SELF, "RDObd" + s );
            if( nQueda <= 0 )
                continue;
            int nCtrl = GetLocalInt( OBJECT_SELF, "RDObc" + s );
            for( r = 0; r < 10; r++ ) {
                if( nUsados & ( 1 << r ) )
                    continue;
                int v = GetLocalInt( OBJECT_SELF, "RDObv" + s + "_" + IntToString( r ) );
                if( r == 4 || r == 7 || r == 8 ) {
                    if( nCtrl == 2 )
                        v /= 4; // lo despierta
                    if( v > nQueda )
                        v = nQueda;
                } else if( nCtrl )
                    v /= 5;
                if( v > nMejor ) {
                    nMejor = v;
                    mr = r;
                    mi = i;
                }
            }
        }
        if( mr < 0 )
            break;
        string s = IntToString( mi ), q = IntToString( nTiros++ );
        SetLocalInt( OBJECT_SELF, p + "r" + q, mr );
        SetLocalInt( OBJECT_SELF, p + "t" + q, mi );
        nUsados |= 1 << mr;
        nTotal += nMejor;
        int l = GetLocalInt( OBJECT_SELF, "RDObl" + s );
        if( l == 0 ) l0++; else if( l == 1 ) l1++; else if( l == 2 ) l2++; else l3++;
        if( mr == 4 || mr == 7 || mr == 8 )
            SetLocalInt( OBJECT_SELF, "RDObd" + s, GetLocalInt( OBJECT_SELF, "RDObd" + s ) + nMejor );
        else if( mr != 6 )
            SetLocalInt( OBJECT_SELF, "RDObc" + s, mr == 2 ? 2 : 1 );
    }
    SetLocalInt( OBJECT_SELF, p + "n", nTiros );
    return nTotal;
}

// danio medio de un bono de danio (misma numeracion en efectos y en propiedades de objeto)
float BEH_dado( int c ) {
    if( c >= 16 )
        return IntToFloat( c - 10 );
    switch( c ) {
        case 6: return 2.5;
        case 7: return 3.5;
        case 8: return 4.5;
        case 9: return 5.5;
        case 10: return 7.0;
        case 11: return 9.0;
        case 12: return 5.0;
        case 13: return 11.0;
        case 14: return 6.5;
        case 15: return 13.0;
    }
    return IntToFloat( c );
}

// danio por asalto que se ahorra apagandole la magia a quien le pega
int BEH_evita( object o ) {
    float fExtra = 0.0; // por golpe
    int i, nMejora = 0;
    for( i = INVENTORY_SLOT_ARMS; i <= INVENTORY_SLOT_LEFTHAND; i++ ) {
        if( i != INVENTORY_SLOT_ARMS && i != INVENTORY_SLOT_RIGHTHAND && i != INVENTORY_SLOT_LEFTHAND )
            continue;
        if( i == INVENTORY_SLOT_ARMS && GetIsObjectValid( GetItemInSlot( INVENTORY_SLOT_RIGHTHAND, o ) ) )
            continue; // los guantes solo pegan a mano limpia
        object item = GetItemInSlot( i, o );
        if( !GetIsObjectValid( item ) || !IPS_Item_getIsAdept( item ) ) // el cono solo apaga objetos del IPS
            continue;
        itemproperty p = GetFirstItemProperty( item );
        while( GetIsItemPropertyValid( p ) ) {
            int t = GetItemPropertyType( p ), c = GetItemPropertyCostTableValue( p );
            if( t == ITEM_PROPERTY_ENHANCEMENT_BONUS && c > nMejora )
                nMejora = c;
            else if( t == ITEM_PROPERTY_DAMAGE_BONUS )
                fExtra += BEH_dado( c ); // p. ej. 1d8 de fuego
            p = GetNextItemProperty( item );
        }
    }
    int nPrisa = FALSE;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectType( e ) == EFFECT_TYPE_DAMAGE_INCREASE )
            fExtra += BEH_dado( GetEffectInteger( e, 0 ) );
        else if( GetEffectType( e ) == EFFECT_TYPE_HASTE )
            nPrisa = TRUE;
        e = GetNextEffect( o );
    }
    int nFue = ( GetAbilityScore( o, ABILITY_STRENGTH ) - GetAbilityScore( o, ABILITY_STRENGTH, TRUE ) ) / 2;
    if( nFue < 0 )
        nFue = 0;
    int nBase = 5 + GetAbilityModifier( ABILITY_STRENGTH, o ); // golpe sin magia, aproximado
    int nGolpes = 1 + ( GetBaseAttackBonus( o ) - 1 ) / 5;
    if( nGolpes > 4 )
        nGolpes = 4;
    // 60 % de aciertos; cada +1 al ataque que pierde es un 5 % menos de golpes
    float f = nGolpes * ( 0.6 * ( fExtra + nMejora + nFue ) + 0.05 * ( nMejora + nFue ) * nBase );
    if( nPrisa )
        f += 0.6 * ( nBase + fExtra + nMejora + nFue );
    return FloatToInt( f );
}

// lo que gana apagandole la magia, sin contar lo que se ahorra en melee (eso queda en "RDOconoD", por asalto)
int BEH_base( object o ) {
    int hp = GetMaxHitPoints( o ), nHD = GetHitDice( o ), i;
    DeleteLocalInt( o, "RDOconoD" );
    if( nHD < 1 )
        return 0;
    // lanzador: se queda sin conjuros
    int nLanza = GetLevelByClass( CLASS_TYPE_WIZARD, o ) + GetLevelByClass( CLASS_TYPE_SORCERER, o ) +
                 GetLevelByClass( CLASS_TYPE_CLERIC, o ) + GetLevelByClass( CLASS_TYPE_DRUID, o ) +
                 GetLevelByClass( CLASS_TYPE_BARD, o ) +
                 ( GetLevelByClass( CLASS_TYPE_PALADIN, o ) + GetLevelByClass( CLASS_TYPE_RANGER, o ) ) / 3;
    if( nLanza > nHD )
        nLanza = nHD;
    // pesa mucho: el doble de su vida si es lanzador puro, mas los conjuros que deja de tirar (abajo, por asalto)
    int v = hp * nLanza * 2 / nHD;
    int bLanzador = nLanza * 2 >= nHD; // a este se le cuentan SIEMPRE objetos y potenciadores, pegue o no
    if( bLanzador )
        SetLocalInt( o, "RDOconoD", nLanza * 4 );
    if( !bLanzador && BEH_melee( o ) )
        SetLocalInt( o, "RDOconoD", BEH_evita( o ) ); // del que pega se mide el danio, no el precio de sus cosas
    else {
        // objetos: el valor en oro que les pone el IPS es proporcional a su nivel
        int nOro = 0;
        for( i = 0; i < INVENTORY_SLOT_CWEAPON_L; i++ )
            nOro += GetGoldPieceValue( GetItemInSlot( i, o ) );
        int nPct = nOro / ( nHD * 10 );
        v += hp * ( nPct > 100 ? 100 : nPct ) * 8 / 1000;
        // potenciadores que se le apagan
        int nBuffs = 0, nAnt = -1;
        effect e = GetFirstEffect( o );
        while( GetIsEffectValid( e ) ) {
            int s = GetEffectSpellId( e );
            if( s >= 0 && s != nAnt && GetEffectDurationType( e ) == DURATION_TYPE_TEMPORARY ) {
                nBuffs += 8;
                nAnt = s;
            }
            e = GetNextEffect( o );
        }
        v += nBuffs > hp / 2 ? hp / 2 : nBuffs;
    }
    // y lo que le saca de encima: curarlo de sus propios rayos
    int nEstado = BEH_estado( o );
    if( nEstado >= 2 )
        v -= hp * 6 / 10;
    else if( nEstado == 1 )
        v -= hp / 5;
    return v;
}

// cuanto gana anulando la magia de o, en puntos de golpe
int BEH_antimagia( object o ) {
    // ya en el cono, sus cosas estan apagadas: vale lo anotado al entrar, por lo que quede de pelea
    int v = BEH_tag( o, "RDOcono" ) ? GetLocalInt( o, "RDOconoV" ) : BEH_base( o );
    // lo que se ahorra por asalto: golpes del que le pega, o conjuros del lanzador (a este aunque sea el unico)
    int nRondas = BEH_rondas( o );
    if( !nRondas && ( GetLevelByClass( CLASS_TYPE_WIZARD, o ) || GetLevelByClass( CLASS_TYPE_SORCERER, o ) ||
                      GetLevelByClass( CLASS_TYPE_CLERIC, o ) || GetLevelByClass( CLASS_TYPE_DRUID, o ) ||
                      GetLevelByClass( CLASS_TYPE_BARD, o ) ) )
        nRondas = 1;
    return v + GetLocalInt( o, "RDOconoD" ) * nRondas;
}

int BEH_enCono( float fMira, object o ) {
    return GetDistanceToObject( o ) <= BEH_ALCANCE && BEH_desvio( fMira, BEH_rumbo( GetPosition( OBJECT_SELF ), o ) ) < 45.0;
}

int BEH_valorCono( float fMira ) {
    int n, v = 0;
    for( n = 1; n <= 8; n++ ) {
        object o = IA_enemigo( n );
        if( !GetIsObjectValid( o ) )
            break;
        if( !GetIsDead( o ) && BEH_enCono( fMira, o ) )
            v += BEH_antimagia( o );
    }
    return v;
}

// saca a o del cono ya, sin esperar a que venza
void BEH_soltar( object o ) {
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        if( GetEffectTag( e ) == "RDOcono" )
            RemoveEffect( o, e );
        e = GetNextEffect( o );
    }
    DeleteLocalObject( o, "RDOconoDe" );
    SetLocalInt( o, "RDOconoYa", TRUE );
    ExecuteScript( "rdo_cono_fin", o );
}

// quien entra al cono (hacia donde mira AHORA) queda anulado; quien sale, o si cerro el ojo, se recupera
void BEH_revisar() {
    int n, bAbierto = GetLocalInt( OBJECT_SELF, "RDOojo" ) && !GetIsDead( OBJECT_SELF );
    float fMira = GetFacing( OBJECT_SELF );
    for( n = 1; n <= 40; n++ ) {
        object o = GetNearestObject( OBJECT_TYPE_CREATURE, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > BEH_ALCANCE + 15.0 )
            break;
        if( bAbierto && !GetIsDead( o ) && !GetIsDM( o ) && ( GetIsPC( o ) || !GetPlotFlag( o ) ) &&
            BEH_enCono( fMira, o ) && LineOfSightObject( OBJECT_SELF, o ) ) {
            if( !BEH_tag( o, "RDOcono" ) ) {
                SetLocalInt( o, "RDOconoV", BEH_base( o ) ); // antes de apagarle nada
                if( GetIsPC( o ) )
                    FloatingTextStringOnCreature( "El ojo central del beholder anula tu magia.", o, FALSE );
            }
            SetLocalObject( o, "RDOconoDe", OBJECT_SELF );
            ExecuteScript( "rdo_cono", o );
        } else if( BEH_tag( o, "RDOcono" ) && GetLocalObject( o, "RDOconoDe" ) == OBJECT_SELF )
            BEH_soltar( o );
    }
}

void BEH_latido( int nGen ) {
    if( nGen != GetLocalInt( OBJECT_SELF, "RDOojoGen" ) )
        return;
    int nQueda = GetLocalInt( OBJECT_SELF, "RDOojoT" ) - 1; // sin nueva decision en 12 s se cierra solo
    SetLocalInt( OBJECT_SELF, "RDOojoT", nQueda );
    if( nQueda <= 0 || GetIsDead( OBJECT_SELF ) )
        DeleteLocalInt( OBJECT_SELF, "RDOojo" );
    BEH_revisar();
    if( GetLocalInt( OBJECT_SELF, "RDOojo" ) )
        DelayCommand( 2.0, BEH_latido( nGen ) );
}

void BEH_abrir() {
    if( GetIsDead( OBJECT_SELF ) )
        return;
    SetLocalInt( OBJECT_SELF, "RDOojoT", 6 );
    if( GetLocalInt( OBJECT_SELF, "RDOojo" ) ) {
        BEH_revisar();
        return;
    }
    int n;
    float fMira = GetFacing( OBJECT_SELF );
    vector a = GetPosition( OBJECT_SELF );
    for( n = 0; n < 9; n++ ) { // el cono que se ve
        vector v = a + AngleToVector( fMira + ( n % 3 - 1 ) * 30.0 ) * ( 5.0 + ( n / 3 ) * 6.0 );
        DelayCommand( 0.15 * ( n / 3 ), ApplyEffectAtLocation( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_BREACH ),
                                                              Location( GetArea( OBJECT_SELF ), v, 0.0 ) ) );
    }
    for( n = 1; n <= 30; n++ ) {
        object o = GetNearestObject( OBJECT_TYPE_CREATURE, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > BEH_ALCANCE )
            break;
        if( GetIsPC( o ) )
            FloatingTextStringOnCreature( "El beholder abre su ojo central.", o, FALSE );
    }
    SetLocalInt( OBJECT_SELF, "RDOojo", TRUE );
    int nGen = GetLocalInt( OBJECT_SELF, "RDOojoGen" ) + 1;
    SetLocalInt( OBJECT_SELF, "RDOojoGen", nGen );
    BEH_latido( nGen );
}

void BEH_cerrar() {
    if( !GetLocalInt( OBJECT_SELF, "RDOojo" ) )
        return;
    DeleteLocalInt( OBJECT_SELF, "RDOojo" );
    SetLocalInt( OBJECT_SELF, "RDOojoGen", GetLocalInt( OBJECT_SELF, "RDOojoGen" ) + 1 );
    BEH_revisar();
}

void BEH_rayo( int r, object o ) {
    if( !GetIsObjectValid( o ) || GetIsDead( o ) || GetIsDead( OBJECT_SELF ) || GetArea( o ) != GetArea( OBJECT_SELF ) ||
        !LineOfSightObject( OBJECT_SELF, o ) || BEH_tag( o, "RDOcono" ) )
        return;
    int nHaz = r == 4 || r == 3 ? VFX_BEAM_DISINTEGRATE : r == 8 || r == 7 ? VFX_BEAM_EVIL :
               r == 5 || r == 6 ? VFX_BEAM_ODD : r == 9 ? VFX_BEAM_LIGHTNING : VFX_BEAM_MIND;
    int bPega = TouchAttackRanged( o, TRUE );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, EffectBeam( nHaz, OBJECT_SELF, BODY_NODE_HAND, !bPega ), o, 1.0 );
    string sRayo = "el rayo de " + BEH_nombre( r );
    if( !bPega )
        return;
    if( GetSpellResistance( o ) > 0 && d20() + 13 < GetSpellResistance( o ) ) {
        SendMessageToPC( o, "Resistes " + sRayo + "." );
        return;
    }
    SendMessageToPC( o, "Te alcanza " + sRayo + " del beholder." );
    int nCD = BEH_CD();
    int bFort = r == 3 || r == 4 || r == 8;
    int nTipo = r == 8 ? SAVING_THROW_TYPE_DEATH : r == 5 ? SAVING_THROW_TYPE_FEAR :
                r <= 2 ? SAVING_THROW_TYPE_MIND_SPELLS : SAVING_THROW_TYPE_SPELL;
    int nSalva = bFort ? FortitudeSave( o, nCD, nTipo, OBJECT_SELF ) : WillSave( o, nCD, nTipo, OBJECT_SELF );
    if( nSalva == 2 )
        return;
    effect e;
    float fDura = 0.0;
    if( r == 4 || r == 7 || r == 8 ) { // danio y muerte
        if( r == 8 && !nSalva ) {
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectVisualEffect( VFX_IMP_DEATH ), o );
            ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDeath( TRUE ), o );
            return;
        }
        int nDano = r == 4 ? ( nSalva ? d6( 5 ) : d6( 26 ) ) : r == 8 ? d6( 3 ) + 13 : ( d8( 2 ) + 10 ) / ( nSalva ? 2 : 1 );
        ApplyEffectToObject( DURATION_TYPE_INSTANT, EffectDamage( nDano, DAMAGE_TYPE_MAGICAL ), o );
        return;
    }
    if( nSalva )
        return;
    switch( r ) {
        case 0:
        case 1: e = EffectLinkEffects( EffectCharmed(), EffectDazed() ); fDura = RoundsToSeconds( 3 ); break;
        case 2: e = EffectSleep(); fDura = RoundsToSeconds( 5 ); break;
        case 3: e = EffectPetrify(); fDura = RoundsToSeconds( nCD ); break;
        case 5: e = EffectLinkEffects( EffectFrightened(), EffectVisualEffect( VFX_DUR_MIND_AFFECTING_FEAR ) );
                fDura = RoundsToSeconds( 1 + d4() ); break;
        case 6: e = EffectSlow(); fDura = RoundsToSeconds( 13 ); break;
        default: e = EffectKnockdown(); fDura = 6.0;
    }
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, TagEffect( e, "RDOrayo" ), o, fDura );
}

// danio medio de la mordida por asalto contra o con el ojo abierto (sin la armadura magica, que el cono apaga)
float BEH_mordida( object o ) {
    int i, ac = GetAC( o );
    for( i = 0; i < INVENTORY_SLOT_CWEAPON_L; i++ ) {
        object item = GetItemInSlot( i, o );
        if( !GetIsObjectValid( item ) || !IPS_Item_getIsAdept( item ) )
            continue;
        itemproperty p = GetFirstItemProperty( item );
        while( GetIsItemPropertyValid( p ) ) {
            if( GetItemPropertyType( p ) == ITEM_PROPERTY_AC_BONUS )
                ac -= GetItemPropertyCostTableValue( p );
            p = GetNextItemProperty( item );
        }
    }
    // ataque base, Fuerza y -1 por tamanio grande; dos golpes (el segundo a -5) de 5 de danio medio
    int ab = GetBaseAttackBonus( OBJECT_SELF ) + GetAbilityModifier( ABILITY_STRENGTH ) - 1, n;
    float f = 0.0;
    for( n = 0; n < 2; n++ ) {
        int p = 21 + ab - 5 * n - ac;
        p = p < 1 ? 1 : p > 19 ? 19 : p;
        f += p * 5 / 20.0;
    }
    return f;
}

// si o es el unico que queda: lo remata a mordidas (ojo abierto) o a rayos?
int BEH_remataMordiendo( object o, int nRayos ) {
    int n, nVivos = 0;
    for( n = 1; n <= 8; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) || GetDistanceToObject( x ) > BEH_ALCANCE )
            break;
        if( !GetIsDead( x ) )
            nVivos++;
    }
    if( nVivos != 1 )
        return TRUE; // hay mas: decide la cuenta de siempre
    float fMorder = IntToFloat( GetCurrentHitPoints( o ) ) / BEH_mordida( o ); // asaltos
    if( nRayos <= 0 )
        return TRUE; // los rayos no le hacen nada
    int bLanzador = GetLevelByClass( CLASS_TYPE_WIZARD, o ) + GetLevelByClass( CLASS_TYPE_SORCERER, o ) +
                    GetLevelByClass( CLASS_TYPE_CLERIC, o ) + GetLevelByClass( CLASS_TYPE_DRUID, o ) +
                    GetLevelByClass( CLASS_TYPE_BARD, o ) >= GetHitDice( o ) / 2;
    // contra un lanzador vale la pena tardar algo mas con tal de que no lance
    return bLanzador && fMorder <= 4.0;
}

void BEH_disparar( int bMorder ) {
    if( GetIsDead( OBJECT_SELF ) || !GetCommandable() )
        return;
    object o = IA_blanco();
    if( !GetIsObjectValid( o ) || !BEH_juntar() )
        return;
    vector a = GetPosition( OBJECT_SELF );
    float fFrente = BEH_rumbo( a, o ), fOjo = fFrente, fMira = fFrente;
    object oOjo = o;
    // adonde apuntaria el ojo: donde mas magia anula
    int n, nCono = 0;
    for( n = 1; n <= 5; n++ ) {
        object x = IA_enemigo( n );
        if( !GetIsObjectValid( x ) || GetDistanceToObject( x ) > BEH_ALCANCE )
            break;
        int v = BEH_valorCono( BEH_rumbo( a, x ) );
        if( v > nCono ) {
            nCono = v;
            fOjo = BEH_rumbo( a, x );
            oOjo = x;
        }
    }
    string p = "RDObc_";
    int nCerrado = BEH_planear( fFrente, FALSE, p );
    int bOjo = nCono > 0 && BEH_planear( fOjo, TRUE, "RDObo_" ) + nCono > nCerrado;
    if( bOjo )
        bOjo = BEH_remataMordiendo( oOjo, nCerrado ); // a un blindado que no puede morder, a rayos
    if( bOjo ) {
        p = "RDObo_";
        fMira = fOjo;
        o = oOjo; // muerde hacia donde apunta el ojo: si no, al atacar giraria el cono
        SetLocalObject( OBJECT_SELF, "RDOojoA", o );
    } else
        BEH_cerrar(); // antes de los rayos: los que estaban anulados vuelven a ser blanco
    ClearAllActions();
    SetFacing( fMira );
    ActionPlayAnimation( ANIMATION_LOOPING_CONJURE1, 1.0, 1.0 );
    if( bMorder )
        ActionAttack( o );
    SetLocalInt( OBJECT_SELF, "RDOanim", TRUE );
    DelayCommand( 1.2, DeleteLocalInt( OBJECT_SELF, "RDOanim" ) );
    if( bOjo )
        DelayCommand( 0.4, BEH_abrir() );
    int nTiros = GetLocalInt( OBJECT_SELF, p + "n" );
    for( n = 0; n < nTiros; n++ ) {
        string q = IntToString( n );
        DelayCommand( 0.7 + 0.1 * n, BEH_rayo( GetLocalInt( OBJECT_SELF, p + "r" + q ),
                                               BEH_blanco( GetLocalInt( OBJECT_SELF, p + "t" + q ) ) ) );
    }
}

// rayos que puede tirar desde a mirando a o (cada uno una vez, hasta 3 por lado). Deja en "RDObw" cuanto valen.
int BEH_desde( vector a, object o ) {
    int n = GetLocalInt( OBJECT_SELF, "RDObn" ), i, r, l;
    int m0 = 0, m1 = 0, m2 = 0, m3 = 0, v0 = 0, v1 = 0, v2 = 0, v3 = 0;
    float fMira = BEH_rumbo( a, o );
    for( i = 0; i < n; i++ ) {
        string k = IntToString( i );
        int v = GetLocalInt( OBJECT_SELF, "RDObm" + k ), m = GetLocalInt( OBJECT_SELF, "RDObk" + k );
        l = BEH_lado( fMira, BEH_rumbo( a, BEH_blanco( i ) ) );
        if( l == 0 ) { m0 |= m; if( v > v0 ) v0 = v; }
        else if( l == 1 ) { m1 |= m; if( v > v1 ) v1 = v; }
        else if( l == 2 ) { m2 |= m; if( v > v2 ) v2 = v; }
        else { m3 |= m; if( v > v3 ) v3 = v; }
    }
    SetLocalInt( OBJECT_SELF, "RDObw", v0 + v1 + v2 + v3 );
    // reparto: primero los rayos que sirven en un solo lado, despues el resto al lado menos cargado
    int c0 = 0, c1 = 0, c2 = 0, c3 = 0, nTiros = 0, nPasada;
    for( nPasada = 0; nPasada < 2; nPasada++ )
        for( r = 0; r < 10; r++ ) {
            int b = 1 << r;
            int b0 = ( m0 & b ) != 0, b1 = ( m1 & b ) != 0, b2 = ( m2 & b ) != 0, b3 = ( m3 & b ) != 0;
            int nLados = b0 + b1 + b2 + b3;
            if( !nLados || ( nLados == 1 ) != ( nPasada == 0 ) )
                continue;
            int nMin = 3, lm = -1;
            if( b0 && c0 < nMin ) { nMin = c0; lm = 0; }
            if( b1 && c1 < nMin ) { nMin = c1; lm = 1; }
            if( b2 && c2 < nMin ) { nMin = c2; lm = 2; }
            if( b3 && c3 < nMin ) { nMin = c3; lm = 3; }
            if( lm < 0 )
                continue;
            if( lm == 0 ) c0++; else if( lm == 1 ) c1++; else if( lm == 2 ) c2++; else c3++;
            nTiros++;
        }
    return nTiros;
}

// se puede bajar ahi? (caminable y a la vista)
int BEH_libre( vector v ) {
    location l = Location( GetArea( OBJECT_SELF ), v, 0.0 );
    int m = GetSurfaceMaterial( l );
    return StringToInt( Get2DAString( "surfacemat", "Walk", m ) ) &&
           LineOfSightVector( GetPosition( OBJECT_SELF ) + Vector( 0.0, 0.0, 1.0 ), v + Vector( 0.0, 0.0, 1.0 ) );
}

// TRUE si se va volando a donde puede tirar mas rayos (gasta el asalto; al bajar los tira)
int BEH_volar( object o ) {
    int n = BEH_juntar(), i, j;
    if( n < 2 )
        return FALSE;
    vector a = GetPosition( OBJECT_SELF ), vMejor = a;
    int nAca = BEH_desde( a, o ), nMejor = nAca, nValor = GetLocalInt( OBJECT_SELF, "RDObw" ), nPares = n * n;
    // candidatos: puntos medios entre pares de blancos y dos anillos alrededor (6 y 11 m)
    for( i = 0; i < nPares + 16; i++ ) {
        vector v;
        if( i < nPares ) {
            j = i % n;
            if( i / n >= j )
                continue;
            v = ( GetPosition( BEH_blanco( i / n ) ) + GetPosition( BEH_blanco( j ) ) ) * 0.5;
        } else {
            j = i - nPares;
            v = a + AngleToVector( ( j % 8 ) * 45.0 ) * ( j < 8 ? 6.0 : 11.0 );
        }
        if( VectorMagnitude( v - a ) > BEH_VUELO || !BEH_libre( v ) )
            continue;
        int r = BEH_desde( v, o ), w = GetLocalInt( OBJECT_SELF, "RDObw" );
        if( r > nMejor || ( r == nMejor && w > nValor && nMejor > nAca ) ) {
            nMejor = r;
            nValor = w;
            vMejor = v;
        }
    }
    if( nMejor <= nAca ) // sin ganar rayos no deja de morder
        return FALSE;
    ClearAllActions();
    SetLocalInt( OBJECT_SELF, "RDOvolando", TRUE );
    DelayCommand( 2.6, DeleteLocalInt( OBJECT_SELF, "RDOvolando" ) );
    ApplyEffectToObject( DURATION_TYPE_TEMPORARY,
                         EffectDisappearAppear( Location( GetArea( OBJECT_SELF ), vMejor, GetFacing( OBJECT_SELF ) ) ),
                         OBJECT_SELF, 1.5 );
    DelayCommand( 2.7, BEH_disparar( FALSE ) );
    return TRUE;
}

void main() {
    if( GetLocalInt( OBJECT_SELF, "RDOvolando" ) || GetLocalInt( OBJECT_SELF, "RDOanim" ) || IA_ocupado() )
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
    if( !GetLocalInt( OBJECT_SELF, "RDOojos" ) && GetDistanceToObject( o ) <= BEH_ALCANCE ) { // una vez por asalto
        SetLocalInt( OBJECT_SELF, "RDOojos", TRUE );
        DelayCommand( 5.8, DeleteLocalInt( OBJECT_SELF, "RDOojos" ) );
        if( !BEH_volar( o ) )
            DelayCommand( 0.1, BEH_disparar( TRUE ) );
        return;
    }
    object x = GetLocalObject( OBJECT_SELF, "RDOojoA" ); // con el ojo abierto sigue a quien miraba
    if( GetLocalInt( OBJECT_SELF, "RDOojo" ) && GetIsObjectValid( x ) && !GetIsDead( x ) )
        o = x;
    IA_pegar( o );
}
