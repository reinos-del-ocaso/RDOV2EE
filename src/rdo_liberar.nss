// (12/2026) OnSpellCastAt de los siervos dominados de Karak Kadrim: los conjuros que protegen o
// despejan la mente los liberan. Vuelven a su faccion (los enanos, a la de Kadrim) contra los contempladores.
#include "karak_fac_inc"
#include "spc_cre_ondeath"

string KK_frase( int n ) {
    switch( n ) {
        case 0: return "¿Qué... qué hago aquí?";
        case 1: return "¿Dónde está mi hacha? ¿Esta es mi hacha?";
        case 2: return "Por las barbas de mis ancestros, ¿qué ha pasado?";
        case 3: return "Ese ojo... ese ojo no me dejaba pensar.";
        case 4: return "¿Cuánto tiempo ha pasado? ¿Días? ¿Años?";
        case 5: return "Yo estaba de guardia... y luego nada.";
        case 6: return "¿Quiénes sois vosotros? ¿Y quién soy yo para pelear así?";
        case 7: return "Mi cabeza... es como si me hubieran vaciado una forja dentro.";
        case 8: return "¿Esto es Karak Kadrim? ¿Qué le han hecho?";
        case 9: return "No eran mis órdenes. ¡No eran mis órdenes!";
        case 10: return "¿Dónde están los demás? ¿Dónde está mi clan?";
        case 11: return "Recuerdo una voz que no era la mía.";
        case 12: return "¿Os he atacado? Por Moradin, decidme que no.";
        case 13: return "Huele a sangre y a monstruo. ¿Qué es todo esto?";
        case 14: return "Soñaba... y en el sueño obedecía.";
        case 15: return "¿La ciudad ha caído? No puede ser.";
        case 16: return "Alguien me va a pagar esto con intereses.";
        case 17: return "Dadme un momento... y una cerveza.";
    }
    return "¿Qué ha pasado?";
}

void KK_pelear() {
    if( GetIsDead( OBJECT_SELF ) || GetIsInCombat() )
        return;
    object enemigo = GetNearestCreature( CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, OBJECT_SELF, 1,
                                         CREATURE_TYPE_IS_ALIVE, TRUE );
    if( GetIsObjectValid( enemigo ) && GetDistanceBetween( OBJECT_SELF, enemigo ) <= 15.0 ) {
        ClearAllActions( TRUE );
        ActionAttack( enemigo );
    }
}

// hay cerca de 'pj' una salida hacia otro mapa de la zona? (las tiendas, de CR bajo, no cuentan)
int KK_haySalida( object pj ) {
    int i = 1;
    object salida = GetNearestObject( OBJECT_TYPE_DOOR | OBJECT_TYPE_TRIGGER, pj, i );
    while( GetIsObjectValid( salida ) && GetDistanceBetween( pj, salida ) <= 12.0 ) {
        object destino = GetTransitionTarget( salida );
        if( GetIsObjectValid( destino ) && GetArea( destino ) != GetArea( pj ) && GetLocalInt( GetArea( destino ), "Cr" ) >= 6 )
            return TRUE;
        salida = GetNearestObject( OBJECT_TYPE_DOOR | OBJECT_TYPE_TRIGGER, pj, ++i );
    }
    return FALSE;
}

// al irse da la XP (y la misma fama) y hace la tirada de botin como si lo hubieran vencido; la bolsa queda solo si sale algo
void KK_marcarBotin( object item ) {
    if( GetIsObjectValid( item ) && GetDroppableFlag( item ) ) {
        SetLocalInt( item, "RDObotin", TRUE );
        SetDroppableFlag( item, FALSE );
    }
}

void KK_dejarBotin( object pj ) {
    int nivel = GetLocalInt( OBJECT_SELF, "RDOnivelBotin" );
    if( nivel <= 0 || !GetIsObjectValid( pj ) )
        return;
    object item = GetFirstItemInInventory();
    while( GetIsObjectValid( item ) ) {
        KK_marcarBotin( item );
        item = GetNextItemInInventory();
    }
    int i;
    for( i = 0; i < NUM_INVENTORY_SLOTS; i++ )
        KK_marcarBotin( GetItemInSlot( i ) );

    // cuenta como vencido: la misma XP y premio que en spc_cre_ondeath, con todo el danio a nombre del grupo
    object lider = GetFactionLeader( pj );
    struct SPC_ResultadoParty party = SPC_calcularParty( lider, nivel, GetArea( OBJECT_SELF ) );
    float premio = 0.0;
    if( party.cantMiembros > 0 && party.poder > 0.0 && !GetLocalInt( OBJECT_SELF, "SPCsinPremio" ) ) {
        float nominal = IntToFloat( SPC_LUGARES_PARTY ) / party.poder
            * GetLocalFloat( OBJECT_SELF, RS_factorPremioEncuentro_VN )
            * SPC_factorSobrenivel( party.nivelParty - IntToFloat( nivel ), nivel );
        if( nominal > 0.0 ) {
            // la XP que recibe cada uno se anota antes, para darle la misma cantidad de fama
            object miembro = GetFirstFactionMember( lider, TRUE );
            while( GetIsObjectValid( miembro ) ) {
                SetLocalInt( miembro, "RDOlibXp", GetLocalInt( miembro, SPC_xpTransitoriaPorMil_VN ) );
                miembro = GetNextFactionMember( lider, TRUE );
            }
            premio = SisPremioCombate_darExperienciaAMiembros( lider, OBJECT_SELF, nivel, nominal,
                GetLocalFloat( OBJECT_SELF, RS_fraccionAporteEncuentro_LN ), GetMaxHitPoints(), party.nivelParty, TRUE );
            miembro = GetFirstFactionMember( lider, TRUE );
            while( GetIsObjectValid( miembro ) ) {
                int nXp = ( GetLocalInt( miembro, SPC_xpTransitoriaPorMil_VN ) - GetLocalInt( miembro, "RDOlibXp" ) ) / 1000;
                DeleteLocalInt( miembro, "RDOlibXp" );
                if( nXp > 0 ) {
                    SetLocalInt( miembro, "RDOlibFama", nXp );
                    ExecuteScript( "rdo_lib_fama", miembro );
                }
                miembro = GetNextFactionMember( lider, TRUE );
            }
        }
    }

    object bolsa = SPC_crearBolsaEscape();
    if( premio > 0.0 ) {
        SetLocalObject( GetModule(), "RTGdestino", bolsa );
        RTG_determineLoot( OBJECT_SELF, Random_generateItemCr( nivel ), premio, pj, 100.0, IntToFloat( nivel ) );
        DeleteLocalObject( GetModule(), "RTGdestino" );
        RDO_soltarPergamino( OBJECT_SELF, 100.0, bolsa );
    }
    if( !GetIsObjectValid( GetFirstItemInInventory( bolsa ) ) )
        DestroyObject( bolsa );
    else {
        AssignCommand( bolsa, DelayCommand( 100.0, SPC_liberarBolsa( bolsa ) ) );
        AssignCommand( bolsa, DestroyObject( bolsa, SPC_BOLSA_DURACION ) );
    }
}

void KK_despedirse( object pj ) {
    KK_dejarBotin( pj );
    switch( Random( 5 ) ) {
        case 0: SpeakString( "Gracias por todo. Desde aquí sigo por mi cuenta." ); break;
        case 1: SpeakString( "Os debo la vida. Que Moradin os guarde." ); break;
        case 2: SpeakString( "Aquí me separo. Tengo que buscar a los míos. ¡Gracias!" ); break;
        case 3: SpeakString( "Mi clan sabrá lo que habéis hecho por mí. Gracias." ); break;
        case 4: SpeakString( "Hasta aquí llego. Os debo una cerveza, y de las buenas." ); break;
    }
    RemoveHenchman( pj, OBJECT_SELF );
    ClearAllActions( TRUE );
    ActionMoveAwayFromObject( pj, FALSE, 10.0 );
    SetPlotFlag( OBJECT_SELF, TRUE );
    SetIsDestroyable( TRUE, FALSE, FALSE );
    DestroyObject( OBJECT_SELF, 6.0 );
}

// el enano liberado acompaña a quien lo libero, como una invocacion, hasta que llega a una salida
void KK_acompanar( object pj, int nPaso ) {
    if( GetIsDead( OBJECT_SELF ) )
        return;
    if( !GetIsObjectValid( pj ) || GetArea( pj ) != GetArea( OBJECT_SELF ) || ( nPaso >= 5 && KK_haySalida( pj ) ) ) {
        KK_despedirse( pj );
        return;
    }
    // los golems no atacan a los enanos, aunque vayan con un extranjero
    int i = 1;
    object golem = GetNearestCreature( CREATURE_TYPE_RACIAL_TYPE, RACIAL_TYPE_CONSTRUCT, OBJECT_SELF, i );
    while( GetIsObjectValid( golem ) && GetDistanceBetween( OBJECT_SELF, golem ) <= 30.0 ) {
        SetIsTemporaryFriend( OBJECT_SELF, golem, TRUE, 12.0 );
        golem = GetNearestCreature( CREATURE_TYPE_RACIAL_TYPE, RACIAL_TYPE_CONSTRUCT, OBJECT_SELF, ++i );
    }
    if( !GetIsInCombat() ) {
        KK_pelear();
        if( GetCurrentAction() != ACTION_ATTACKOBJECT && GetDistanceBetween( OBJECT_SELF, pj ) > 4.0 ) {
            ClearAllActions();
            ActionForceFollowObject( pj, 2.0 );
        }
    }
    DelayCommand( 3.0, KK_acompanar( pj, nPaso + 1 ) );
}

void main() {
    int nConjuro = GetLastSpell();
    object oLanzador = GetLastSpellCaster();
    ExecuteScript( GetLocalString( OBJECT_SELF, "RDOspellAt" ), OBJECT_SELF );

    if( !GetLocalInt( OBJECT_SELF, "RDOdominado" ) || GetIsDead( OBJECT_SELF ) )
        return;
    // claridad mental, mente en blanco menor, mente en blanco, proteccion contra el mal, romper encantamiento
    if( nConjuro != 21 && nConjuro != 95 && nConjuro != 117 && nConjuro != 138 && nConjuro != 1806 )
        return;

    DeleteLocalInt( OBJECT_SELF, "RDOdominado" );
    SetName( OBJECT_SELF, GetLocalString( OBJECT_SELF, "RDOnombreLibre" ) );
    int bEnano = GetRacialType( OBJECT_SELF ) == RACIAL_TYPE_DWARF;
    // su faccion original es la de su blueprint
    KK_faccion( OBJECT_SELF, bEnano ? "rdo_fac_kad" : GetResRef( OBJECT_SELF ) );

    object pj = GetFirstPC();
    while( GetIsObjectValid( pj ) ) {
        if( GetArea( pj ) == GetArea( OBJECT_SELF ) )
            ClearPersonalReputation( pj, OBJECT_SELF );
        pj = GetNextPC();
    }
    ClearPersonalReputation( oLanzador, OBJECT_SELF );
    ClearAllActions( TRUE );
    if( bEnano ) {
        object pj = GetIsObjectValid( GetMaster( oLanzador ) ) ? GetMaster( oLanzador ) : oLanzador;
        SetLocalInt( OBJECT_SELF, "RDOnivelBotin", GetLocalInt( OBJECT_SELF, RS_nivelPremio_LN ) );
        SetLocalInt( OBJECT_SELF, RS_nivelPremio_LN, 0 ); // no vuelve a dar experiencia si lo matan (la da al despedirse)
        if( GetIsPC( pj ) ) {
            AddHenchman( pj, OBJECT_SELF ); // no es mercenario de taberna: no cuenta en el reparto
            DelayCommand( 2.0, KK_acompanar( pj, 0 ) );
        }
        SpeakString( KK_frase( Random( 18 ) ) );
    }
    DelayCommand( 2.0, KK_pelear() );
}
