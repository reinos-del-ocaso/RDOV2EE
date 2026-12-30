// rdo_ia_magia_inc - (12/2026) Pesar curas, apoyo, disipar y conjuros contra pegar con el arma. Lo comparten
// rdo_ia_caster y rdo_ia_hibrido.
#include "rdo_ia_inc"

// Apoyo: cuanto dano EXTRA rinde en lo que queda de pelea, en puntos de golpe. Se compara con el mejor ataque, que es
// lo que se pierde por gastar el turno. +1 al golpe = 5% mas por ataque: sobre uno solo tarda unos 10 turnos en
// pagarse; sobre un grupo de 5, unos 2.
int gApoyo;          // conjuro de apoyo elegido
object oApoyo;       // sobre quien

int gValor;          // su valor

// (12/2026) Conversion espontanea del clerigo: nivel 1 a 4 si puede sacar ese conjuro gastando otro preparado (no de
// dominio). Buenos y neutrales convierten en curas; malignos, en infligir. Con bGastar quema la ranura.
int IA_espontaneo( int nSpell, int bGastar = FALSE ) {
    int bMalo = GetAlignmentGoodEvil( OBJECT_SELF ) == ALIGNMENT_EVIL;
    int nNivel =
        nSpell == ( bMalo ? SPELL_INFLICT_LIGHT_WOUNDS : SPELL_CURE_LIGHT_WOUNDS ) ? 1 :
        nSpell == ( bMalo ? SPELL_INFLICT_MODERATE_WOUNDS : SPELL_CURE_MODERATE_WOUNDS ) ? 2 :
        nSpell == ( bMalo ? SPELL_INFLICT_SERIOUS_WOUNDS : SPELL_CURE_SERIOUS_WOUNDS ) ? 3 :
        nSpell == ( bMalo ? SPELL_INFLICT_CRITICAL_WOUNDS : SPELL_CURE_CRITICAL_WOUNDS ) ? 4 : 0;
    if( !nNivel || GetLevelByClass( CLASS_TYPE_CLERIC ) <= 0 )
        return FALSE;
    int j = GetMemorizedSpellCountByLevel( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel );
    while( --j >= 0 ) {
        if( GetMemorizedSpellReady( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j ) != TRUE ||
            GetMemorizedSpellIsDomainSpell( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j ) == TRUE )
            continue;
        if( bGastar )
            SetMemorizedSpellReady( OBJECT_SELF, CLASS_TYPE_CLERIC, nNivel, j, FALSE );
        return TRUE;
    }
    return FALSE;
}

void IA_proponer( int nSpell, object o, int nValor ) {
    nValor = nValor * ( 85 + Random( 31 ) ) / 100;
    if( nValor > gValor && ( GetHasSpell( nSpell ) > 0 || IA_espontaneo( nSpell ) ) && !GetHasSpellEffect( nSpell, o ) ) {
        gValor = nValor;
        gApoyo = nSpell;
        oApoyo = o;
    }
}

location gZona;      // si el apoyo es al suelo (disipar una zona)
int bZona;

int gHechizo;
int IA_mejor( object o, int nPiso, int nEscudo );

// manto o globo a la vista: hasta que nivel de conjuro se come
int IA_escudo( object o ) {
    if( GetHasSpellEffect( SPELL_SPELL_MANTLE, o ) || GetHasSpellEffect( SPELL_GREATER_SPELL_MANTLE, o ) ||
        GetHasSpellEffect( SPELL_LESSER_SPELL_MANTLE, o ) )
        return 99;
    if( GetHasSpellEffect( SPELL_GLOBE_OF_INVULNERABILITY, o ) )
        return 4;
    return GetHasSpellEffect( SPELL_MINOR_GLOBE_OF_INVULNERABILITY, o ) ? 3 : -1;
}

// Disipar pesa como el resto: que le saco, por la probabilidad de arrancarlo, contra lo mejor que puedo tirarle. Con
// pocos conjuros encima casi nunca gana. Con manto o globo vale lo que hoy no le puedo tirar (y Breach no falla).
// Sobre una zona: los mios atrapados menos los otros.
void IA_disipar( object o, int nEscudo ) {
    int nSpell = -1, nTope = 0;
    if( GetHasSpell( SPELL_GREATER_DISPELLING ) > 0 )      { nSpell = SPELL_GREATER_DISPELLING; nTope = 15; }
    else if( GetHasSpell( SPELL_DISPEL_MAGIC ) > 0 )       { nSpell = SPELL_DISPEL_MAGIC; nTope = 10; }
    else if( GetHasSpell( SPELL_LESSER_DISPEL ) > 0 )      { nSpell = SPELL_LESSER_DISPEL; nTope = 5; }
    int nBreach = -1;
    if( nEscudo >= 0 ) {
        if( GetHasSpell( SPELL_GREATER_SPELL_BREACH ) > 0 )     nBreach = SPELL_GREATER_SPELL_BREACH;
        else if( GetHasSpell( SPELL_LESSER_SPELL_BREACH ) > 0 ) nBreach = SPELL_LESSER_SPELL_BREACH;
    }
    if( nSpell < 0 && nBreach < 0 )
        return;
    int nHD = GetHitDice( OBJECT_SELF );
    int p = ( nHD < nTope ? nHD : nTope ) + 10 - GetHitDice( o ); // d20 + mi nivel contra 11 + el suyo, de 20
    p = p < 1 ? 1 : p > 19 ? 19 : p;

    int nSuma = 0, nAntes = -1;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        int s = GetEffectSpellId( e );
        if( s >= 0 && s != nAntes ) {
            nAntes = s;
            if( Get2DAString( "spells", "HostileSetting", s ) != "1" )
                nSuma += 1 + 2 * StringToInt( Get2DAString( "spells", "Innate", s ) );
        }
        e = GetNextEffect( o );
    }
    int nValor = nSuma - 9, nCon = nSpell;
    if( nEscudo >= 0 ) {
        nValor = IA_mejor( o, 0, -1 ) + nSuma + 10; // lo que volveria a poder tirarle
        if( nBreach >= 0 ) {
            nCon = nBreach;
            p = 20;
        }
    }
    nValor = nValor * p / 20;
    if( nCon >= 0 && nValor > gValor ) {
        gValor = nValor;
        gApoyo = nCon;
        oApoyo = o;
    }
    if( nSpell < 0 )
        return;

    object oArea = GetArea( OBJECT_SELF );
    int i, n = GetLocalInt( oArea, "RDOzN" );
    for( i = 0; i < n; i++ ) {
        string k = IntToString( i );
        float r = GetLocalFloat( oArea, "RDOzR" + k );
        if( r == 0.0 || !GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + k ) ) )
            continue;
        location l = GetLocalLocation( oArea, "RDOzL" + k );
        int nAdentro = 0, j;
        for( j = 0; j <= 4; j++ ) { // yo (0) y los 4 mas cercanos a la zona de cualquier bando
            object c = j ? GetNearestObjectToLocation( OBJECT_TYPE_CREATURE, l, j ) : OBJECT_SELF;
            if( !GetIsObjectValid( c ) || ( j && c == OBJECT_SELF ) || GetIsDead( c ) ||
                GetDistanceBetweenLocations( GetLocation( c ), l ) > r )
                continue;
            nAdentro += GetIsEnemy( c ) ? -1 : 1;
        }
        nValor = nAdentro * ( 12 + 5 * StringToInt( Get2DAString( "spells", "Innate", GetLocalInt( oArea, "RDOzS" + k ) ) ) ) * p / 20;
        if( nValor > gValor ) {
            gValor = nValor;
            gApoyo = nSpell;
            gZona = l;
            bZona = TRUE;
        }
    }
}

// Curar e infligir cambian de signo segun el blanco: curar sana a los vivos y dana a los no muertos; infligir al reves.
// A los constructos no les hace nada ninguno de los dos.
int IA_noMuerto( object o ) { return GetRacialType( o ) == RACIAL_TYPE_UNDEAD; }
int IA_constructo( object o ) { return GetRacialType( o ) == RACIAL_TYPE_CONSTRUCT; }

// i: 0 a 3 = heridas leves a criticas; 4 = Sanar / Danar
int IA_conjuroCura( int i ) {
    return i == 0 ? SPELL_CURE_LIGHT_WOUNDS : i == 1 ? SPELL_CURE_MODERATE_WOUNDS :
           i == 2 ? SPELL_CURE_SERIOUS_WOUNDS : i == 3 ? SPELL_CURE_CRITICAL_WOUNDS : SPELL_HEAL;
}
int IA_conjuroInfligir( int i ) {
    return i == 0 ? SPELL_INFLICT_LIGHT_WOUNDS : i == 1 ? SPELL_INFLICT_MODERATE_WOUNDS :
           i == 2 ? SPELL_INFLICT_SERIOUS_WOUNDS : i == 3 ? SPELL_INFLICT_CRITICAL_WOUNDS : SPELL_HARM;
}
int IA_puntos( int i, int nCL ) {
    int nTope = 5 * ( i + 1 );
    return 9 * ( i + 1 ) / 2 + ( nCL < nTope ? nCL : nTope );
}

// Mercenarios: RDOmodo (lo pone rdo_ia_hench) 1 = con cuidado, 2 = por defecto, 3 = moderado,
// 4 = a todo su poder; 0 = no es mercenario. Cuanta mas moderacion, mas pesa gastar.

// cuanto resta usar una ranura: 3 por nivel y 5 mas por cada nivel sobre el 3
int IA_costoRanura( int nRanura ) {
    int m = GetLocalInt( OBJECT_SELF, "RDOmodo" );
    if( m == 4 )
        return nRanura * 3;
    int n = nRanura * 3 + ( nRanura > 3 ? ( nRanura - 3 ) * 5 : 0 );
    return m == 1 ? n * 2 : m == 2 ? n * 3 / 2 : n;
}

// lo que el resto del grupo le saca en un turno al blanco (rematar es trabajo de ellos); con mas
// moderacion se confia mas en el grupo
int IA_aporteGrupo( object o ) {
    int m = GetLocalInt( OBJECT_SELF, "RDOmodo" );
    if( !m || m == 4 )
        return 0;
    object oAmo = GetMaster();
    if( !GetIsPC( oAmo ) )
        return 0;
    int nSuma = 0, bPJ;
    for( bPJ = 0; bPJ <= 1; bPJ++ ) {
        object a = GetFirstFactionMember( oAmo, bPJ );
        while( GetIsObjectValid( a ) ) {
            if( a != OBJECT_SELF && !GetIsDead( a ) && GetArea( a ) == GetArea( o ) &&
                ( GetAttackTarget( a ) == o || GetDistanceBetween( a, o ) <= 3.0 ) )
                nSuma += IA_ataques( a ) * IA_golpe( a ) / 2; // pega la mitad de las veces
            a = GetNextFactionMember( oAmo, bPJ );
        }
    }
    return nSuma * ( m == 1 ? 3 : m == 2 ? 2 : 1 ) / 2;
}

// vida que vale la pena sacarle con un conjuro a un solo blanco
int IA_vidaUtil( object o ) {
    int n = GetCurrentHitPoints( o ) - IA_aporteGrupo( o );
    return n > 0 ? n : 0;
}

// para un area cuenta el mas sano del monton: que el elegido este por caer no quita los de al lado
int IA_vidaUtilArea( object o ) {
    int nMejor = IA_vidaUtil( o ), i;
    if( !GetLocalInt( OBJECT_SELF, "RDOmodo" ) )
        return nMejor;
    for( i = 1; i <= 6; i++ ) {
        object e = GetNearestCreature( CREATURE_TYPE_IS_ALIVE, TRUE, o, i );
        if( !GetIsObjectValid( e ) || GetDistanceBetween( o, e ) > 5.0 )
            break;
        if( GetIsEnemy( e ) && IA_vidaUtil( e ) > nMejor )
            nMejor = IA_vidaUtil( e );
    }
    return nMejor;
}

// como ataque sobre el enemigo: infligir a los vivos, curar a los no muertos. Toque (3 de 4) y salvando hace la mitad.
void IA_toque( object o, int nEscudo ) {
    if( IA_constructo( o ) )
        return;
    int bNoMuerto = IA_noMuerto( o );
    int nCL = GetHitDice( OBJECT_SELF ), nVida = IA_vidaUtil( o ), i;
    int nMod = GetLocalInt( OBJECT_SELF, "RDOiaMod" );
    for( i = 0; i < 5; i++ ) {
        int nNivel = i == 4 ? 6 : i + 1;
        if( nNivel <= nEscudo )
            continue;
        int nFalla = ( 9 + nNivel + nMod - GetWillSavingThrow( o ) ) * 5;
        nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        int nDano = i == 4 ? ( 10 * nCL < 150 ? 10 * nCL : 150 ) : IA_puntos( i, nCL );
        nDano = nDano * ( 100 + nFalla ) / 200;
        int nSobra = nDano > nVida ? nDano - nVida : 0; // sobrematar resta
        nDano -= nSobra;
        IA_proponer( bNoMuerto ? IA_conjuroCura( i ) : IA_conjuroInfligir( i ), o, ( nDano * 3 - nSobra ) / 4 - nNivel * 3 );
    }
}

// curar y sacar estados pesan como el resto: lo que se recupera (el doble si esta por caer) o los turnos que se
// devuelven. Vale tambien con alguien encima.
// Lo que vale curar con i: lo que se recupera (el doble si esta por caer), menos la mitad de
// lo que sobra y el costo del nivel. Sanar cura 10 por nivel: con poco dano sale negativo.
int IA_valorCura( int i, int nCL, int nFalta, int nPeso ) {
    int nCura = i == 4 ? ( 10 * nCL < 150 ? 10 * nCL : 150 ) : IA_puntos( i, nCL );
    int nSobra = nCura > nFalta ? nCura - nFalta : 0;
    return ( nCura - nSobra ) * nPeso - nSobra / 2 - ( i + 1 ) * 2;
}

// Propone curas y quita estados de un aliado (nUmbral 3 = recien con un tercio de la vida perdido)
void IA_curarA( object o, int nCL, int nUmbral ) {
    int nFalta = GetMaxHitPoints( o ) - GetCurrentHitPoints( o );
    if( nFalta * nUmbral > GetMaxHitPoints( o ) && !IA_constructo( o ) ) { // perdio mas de 1/nUmbral
        int bNoMuerto = IA_noMuerto( o ); // a un aliado no muerto se lo sana infligiendo
        int nPeso = GetCurrentHitPoints( o ) * 10 < GetMaxHitPoints( o ) * 3 ? 2 : 1;
        int i;
        for( i = 0; i < 5; i++ ) {
            IA_proponer( bNoMuerto ? IA_conjuroInfligir( i ) : IA_conjuroCura( i ), o,
                         IA_valorCura( i, nCL, nFalta, nPeso ) );
        }
        if( bNoMuerto )
            IA_proponer( SPELL_NEGATIVE_ENERGY_RAY, o, ( nFalta < 3 * nCL ? nFalta : 3 * nCL ) * nPeso - 3 );
    }
    // estados: lo que ese deja de pegar en unos 3 turnos, mas un fijo por dejarlo indefenso
    int nVuelve = IA_ataques( o ) * IA_golpe( o ) * 3 / 2 + 10;
    effect e = GetFirstEffect( o );
    while( GetIsEffectValid( e ) ) {
        int t = GetEffectType( e );
        if( t == EFFECT_TYPE_PARALYZE )
            IA_proponer( SPELL_REMOVE_PARALYSIS, o, nVuelve * 2 );
        else if( t == EFFECT_TYPE_BLINDNESS )
            IA_proponer( SPELL_REMOVE_BLINDNESS_AND_DEAFNESS, o, nVuelve );
        else if( t == EFFECT_TYPE_FRIGHTENED )
            IA_proponer( SPELL_REMOVE_FEAR, o, nVuelve );
        else if( t == EFFECT_TYPE_POISON )
            IA_proponer( SPELL_NEUTRALIZE_POISON, o, nVuelve / 2 );
        else if( t == EFFECT_TYPE_DISEASE )
            IA_proponer( SPELL_REMOVE_DISEASE, o, nVuelve / 3 );
        else if( t == EFFECT_TYPE_NEGATIVELEVEL || t == EFFECT_TYPE_ABILITY_DECREASE )
            IA_proponer( SPELL_RESTORATION, o, nVuelve / 2 );
        e = GetNextEffect( o );
    }
}

void IA_curas() {
    int nCL = GetHitDice( OBJECT_SELF ), n;
    for( n = 0; n <= 5; n++ ) {
        object o = n ? GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n ) : OBJECT_SELF;
        if( !GetIsObjectValid( o ) || ( n && GetDistanceToObject( o ) > 15.0 ) )
            break;
        IA_curarA( o, nCL, 3 );
    }
}

// lo que rinde la criatura llamada (unos 2 DG por nivel del conjuro) medida contra uno mismo: con menos de un cuarto
// de mis DG no vale nada.
int IA_valorInvocar( int i, int nTurnos ) {
    int nSuyo = 2 * i, nMio = GetHitDice( OBJECT_SELF );
    if( nSuyo * 4 < nMio )
        return 0;
    int nParte = 100 * nSuyo / ( nMio > 0 ? nMio : 1 );
    if( nParte > 100 )
        nParte = 100;
    return ( 3 + 2 * i ) * ( nTurnos - 1 ) * nParte / 100 - i * 3;
}

// solo sin nadie encima. Turnos que quedan: 2 mas los enemigos a la vista (hasta 8).
void IA_apoyo() {
    int nTurnos = 2;
    while( nTurnos < 8 && GetIsObjectValid( IA_enemigo( nTurnos - 1 ) ) )
        nTurnos++;
    int n, nGrupo = 0; // suma de lo que rinde un +1 en cada uno de mi bando que pelea cerca
    object oMejor = OBJECT_INVALID;
    for( n = 1; n <= 6; n++ ) {
        object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_FRIEND, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 10.0 )
            break;
        if( !GetIsInCombat( o ) )
            continue;
        nGrupo += IA_ataques( o ) * IA_golpe( o ) * 5; // en centesimos
        if( !GetHasSpellEffect( SPELL_HASTE, o ) && GetBaseAttackBonus( o ) > GetBaseAttackBonus( oMejor ) )
            oMejor = o;
    }
    if( GetIsObjectValid( oMejor ) ) {
        // haste: un ataque mas (mitad de las veces pega) y algo de defensa
        IA_proponer( SPELL_HASTE, oMejor, IA_golpe( oMejor ) * nTurnos * 3 / 4 );
        // aid: +1 a uno y unos puntos de vida temporales
        IA_proponer( SPELL_AID, oMejor, IA_ataques( oMejor ) * IA_golpe( oMejor ) * 5 * nTurnos / 100 + 4 );
    }
    IA_proponer( SPELL_BLESS, OBJECT_SELF, nGrupo * nTurnos / 100 );
    IA_proponer( SPELL_PRAYER, OBJECT_SELF, nGrupo * nTurnos * 2 / 100 ); // suma a los mios y resta a los otros
    // invocar: cuanto antes, mas turnos rinde. Con uno ya llamado, no.
    if( !GetIsObjectValid( GetAssociate( ASSOCIATE_TYPE_SUMMONED ) ) ) {
        int i;
        for( i = 1; i <= 9; i++ )
            IA_proponer( i == 1 ? SPELL_SUMMON_CREATURE_I : i == 2 ? SPELL_SUMMON_CREATURE_II : i == 3 ? SPELL_SUMMON_CREATURE_III :
                         i == 4 ? SPELL_SUMMON_CREATURE_IV : i == 5 ? SPELL_SUMMON_CREATURE_V : i == 6 ? SPELL_SUMMON_CREATURE_VI :
                         i == 7 ? SPELL_SUMMON_CREATURE_VII : i == 8 ? SPELL_SUMMON_CREATURE_VIII : SPELL_SUMMON_CREATURE_IX,
                         OBJECT_SELF, IA_valorInvocar( i, nTurnos ) );
    }
    // favor divino (solo yo): +1 cada 3 niveles al golpe y al dano
    int nBono = GetHitDice( OBJECT_SELF ) / 3;
    nBono = nBono < 1 ? 1 : nBono > 5 ? 5 : nBono;
    IA_proponer( SPELL_DIVINE_FAVOR, OBJECT_SELF, IA_ataques( OBJECT_SELF ) * nBono * ( IA_golpe( OBJECT_SELF ) * 5 + 50 ) * nTurnos / 100 );
}

// el conjuro que mas vale ahora, medido en puntos de golpe: dano (sin pasarse de la vida del blanco) mas la parte
// del blanco que deja fuera de juego, por la probabilidad de que no salve, por cuantos toma. Cuesta 3 por nivel.
// deja en gHechizo el ataque que mas vale (o -1) y devuelve cuanto vale; nEscudo = nivel de conjuro que o absorbe
int IA_mejor( object o, int nPiso, int nEscudo ) {
    gHechizo = -1; // sin conjuros de ataque no queda el 0, que es un conjuro
    gMeta = 0;
    string s = GetLocalString( OBJECT_SELF, "RDOiaConj" ); // cargado al aparecer
    int p = FindSubString( s, "," );
    if( p <= 0 )
        return nPiso;
    int nHD = GetHitDice( OBJECT_SELF ), nGrupo = IA_grupo( o );
    int nUno = IA_vidaUtil( o ), nMonton = IA_vidaUtilArea( o );
    int nMod = GetLocalInt( OBJECT_SELF, "RDOiaMod" );
    int nMejor = -1, nValorMejor = nPiso;
    while( p > 0 ) {
        int nSpell = StringToInt( GetStringLeft( s, p ) );
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
        IA_datos( nSpell );
        int nCuantos = gArea ? IA_medios( nGrupo, o ) : 2; // en medios blancos (ver IA_grupo)
        if( gNivel <= nEscudo ) // a el no le entra; un area todavia sirve por los de al lado
            nCuantos = gArea ? nCuantos - 2 : 0;
        if( ( nSpell == SPELL_NEGATIVE_ENERGY_RAY || nSpell == SPELL_SLAY_LIVING || nSpell == SPELL_FINGER_OF_DEATH ) &&
            ( IA_noMuerto( o ) || IA_constructo( o ) ) )
            continue; // energia negativa y muerte no les hacen dano
        if( nCuantos <= 0 || GetHasSpell( nSpell ) <= 0 || !IA_sirve( nSpell, o ) )
            continue;
        int nFalla = 100; // % de que no salve
        if( gSalva ) {
            int nSalva = gSalva == 1 ? GetFortitudeSavingThrow( o ) : gSalva == 2 ? GetReflexSavingThrow( o ) : GetWillSavingThrow( o );
            nFalla = ( 9 + gNivel + nMod - nSalva ) * 5;
            nFalla = nFalla < 5 ? 5 : nFalla > 95 ? 95 : nFalla;
        }
        int nBase = ( gDano10 * ( nHD < gTope ? nHD : gTope ) + gFijo10 ) / 10;
        int nAzar = 85 + Random( 31 ); // el mismo para la version normal y la potenciada
        int nClasePot = nBase ? IA_claseQuePotencia( gNivel ) : 0;
        int bPot;
        for( bPot = 0; bPot <= ( nClasePot != 0 ); bPot++ ) {
            int nDano = bPot ? nBase * 3 / 2 : nBase;
            nDano = nDano * ( 100 + nFalla ) / 200; // salvando hace la mitad
            int nVida = gArea ? nMonton : nUno;
            int nSobra = nDano > nVida ? nDano - nVida : 0; // sobrematar resta
            nDano -= nSobra;
            if( gArea ) // en un area lo que sobra en uno le sirve contra los otros
                nSobra = 0;
            // las ranuras altas se cuidan (IA_costoRanura)
            int nRanura = gNivel + 2 * bPot;
            int nValor = ( nDano + IA_valorEstado( o ) * nFalla / 100 ) * nCuantos / 2 - nSobra / 4 - IA_costoRanura( nRanura );
            if( gArea && nCuantos <= 2 ) // un area sobre uno solo se desperdicia: la ranura pesa doble
                nValor -= GetLocalInt( OBJECT_SELF, "RDOmodo" ) == 4 ? 0 : IA_costoRanura( nRanura );
            nValor = IA_rebaja( nValor, nSpell, o ) * nAzar / 100;
            if( nValor > nValorMejor ) {
                nValorMejor = nValor;
                nMejor = nSpell;
                gMeta = bPot ? METAMAGIC_EMPOWER : 0;
                gMetaClase = nClasePot;
                gMetaRanura = gNivel + 2;
            }
        }
    }
    gHechizo = nMejor;
    return nValorMejor;
}

int IA_atacar( object o, int nPiso, int nEscudo ) {
    IA_mejor( o, nPiso, nEscudo );
    int nMejor = gHechizo;
    if( nMejor < 0 )
        return FALSE;
    ClearAllActions();
    IA_datos( nMejor );
    IA_probado( nMejor, o );
    IA_lanzar( nMejor, o );
    return TRUE;
}

// lo que rinde en un turno pegar con lo que tiene en la mano, en puntos de golpe (se compara contra los conjuros)
int IA_valorArma( object o ) {
    object w = GetItemInSlot( INVENTORY_SLOT_RIGHTHAND );
    int bDist = GetIsObjectValid( w ) && GetWeaponRanged( w );
    int nMod = RDO_modAtaque( OBJECT_SELF );
    int nDano = IA_golpe( OBJECT_SELF ); // sin arma en la mano: garras, mordisco
    if( GetIsObjectValid( w ) ) {
        int nBase = GetBaseItemType( w );
        nDano = StringToInt( Get2DAString( "baseitems", "NumDice", nBase ) ) *
                ( StringToInt( Get2DAString( "baseitems", "DieToRoll", nBase ) ) + 1 ) / 2 +
                ( bDist ? 0 : GetAbilityModifier( ABILITY_STRENGTH ) );
        if( nDano < 1 )
            nDano = 1;
    }
    int nValor = IA_ataques( OBJECT_SELF ) * IA_entra( GetBaseAttackBonus( OBJECT_SELF ) + nMod, GetAC( o ) ) * nDano / 20;
    if( !bDist && GetDistanceToObject( o ) > 3.0 && GetLocalInt( OBJECT_SELF, "RDOarma" ) != 2 )
        nValor /= 2; // ademas tiene que llegar
    int nVida = GetCurrentHitPoints( o );
    return nValor > nVida ? nVida : nValor;
}

// Sin un solo conjuro de ataque de los que traia, cada turno le gasta moral (rdo_moral, el mismo contador que las
// bajas); cuando se agota tira contra miedo y si falla se va. TRUE si huyo.
int IA_sinConjuros( object o ) {
    string s = GetLocalString( OBJECT_SELF, "RDOiaConj" );
    int p = FindSubString( s, "," );
    if( p <= 0 || GetLocalInt( OBJECT_SELF, "RDOmarcial" ) ) // nunca tuvo, o lo suyo es el arma
        return FALSE;
    while( p > 0 ) {
        if( GetHasSpell( StringToInt( GetStringLeft( s, p ) ) ) > 0 )
            return FALSE;
        s = GetStringRight( s, GetStringLength( s ) - p - 1 );
        p = FindSubString( s, "," );
    }
    SetLocalObject( OBJECT_SELF, "RDOmoralEnemigo", o );
    ExecuteScript( "rdo_moral", OBJECT_SELF );
    return GetLocalInt( OBJECT_SELF, "RDOhuyo" );
}

// escapar tambien se evalua: con uno encima que en un turno le saca un tercio de la vida o mas, y sin nada que lo
// termine ahora, a veces se aparta (a lo sumo 2 veces seguidas; inmovilizado no puede)
int IA_apartarse( object o, int nMejor ) {
    object a = IA_amenaza();
    int nHuidas = GetLocalInt( OBJECT_SELF, "RDOhuidas" );
    if( GetIsObjectValid( a ) && nHuidas < 2 && !IA_trabado() && nMejor < GetCurrentHitPoints( o ) ) {
        int nRecibo = IA_ataques( a ) * IA_golpe( a ) *
            IA_entra( GetBaseAttackBonus( a ) + RDO_modAtaque( a ), GetAC( OBJECT_SELF ) ) / 20;
        if( nRecibo * 3 >= GetCurrentHitPoints( OBJECT_SELF ) && Random( 2 ) ) {
            SetLocalInt( OBJECT_SELF, "RDOhuidas", nHuidas + 1 );
            ClearAllActions();
            ActionMoveAwayFromObject( a, TRUE, 10.0 );
            return TRUE;
        }
    }
    DeleteLocalInt( OBJECT_SELF, "RDOhuidas" );
    return FALSE;
}

// hay un invisible cerca que no veo: purga
int IA_purga() {
    if( GetHasSpell( SPELL_INVISIBILITY_PURGE ) <= 0 || GetHasSpellEffect( SPELL_INVISIBILITY_PURGE ) )
        return FALSE;
    int n;
    for( n = 1; n <= 3; n++ ) {
        object o = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, n );
        if( !GetIsObjectValid( o ) || GetDistanceToObject( o ) > 10.0 )
            break;
        if( !GetObjectSeen( o ) && GetHasSpellEffect( SPELL_INVISIBILITY, o ) + GetHasSpellEffect( SPELL_IMPROVED_INVISIBILITY, o ) ) {
            ClearAllActions();
            ActionCastSpellAtObject( SPELL_INVISIBILITY_PURGE, OBJECT_SELF );
            return TRUE;
        }
    }
    return FALSE;
}

// (12/2026) Lanza el apoyo elegido (gApoyo), convirtiendo un preparado si no lo tiene.
void IA_lanzarApoyo() {
    if( bZona )
        ActionCastSpellAtLocation( gApoyo, gZona );
    else if( GetHasSpell( gApoyo ) <= 0 && IA_espontaneo( gApoyo, TRUE ) )
        ActionCastSpellAtObject( gApoyo, oApoyo, METAMAGIC_NONE, TRUE );
    else
        ActionCastSpellAtObject( gApoyo, oApoyo );
}
