/*************** Control de intercambio de bienes - registro  ******************
Package: Control de intercambio de bienes - Registro
Autor: Inquisidor
Descripcion: funciones para el mantenimiento persistente del balance de
intercambio de bienes.
*******************************************************************************/


////////////////////////// INTERFACE //////////////////////////////////////////

struct CIB_Balance {
    string identificadorPj;
    int recibido;
    int dado;
    int adquirido; // (12/2026) oro (y valor de botin) adquirido de por vida fuera de un trueque. Define el tope.
};

// (12/2026) El tope ya no depende del nivel: es el oro adquirido de por vida fuera de un trueque (balance.adquirido), con un piso de CIB_TOPE_PISO.
int CIB_getDesbalanceMaximo( struct CIB_Balance balance );

// (12/2026) Suma 'monto' al total adquirido de por vida fuera de un trueque (botin, cofres, bolsas libres, misiones, ventas a comerciantes).
// 'nombrePj' es el nombre real (GetName(pj,TRUE)). Solo crece; nunca se reinicia.
void CIB_registrarAdquiridoFueraDeTrueque( string nombrePj, int monto );

struct CIB_Balance CIB_getBalance( string nombrePj );

int CIB_examinarPosibilidadAdquirir( struct CIB_Balance balance, int montoPretendido );

int CIB_registrarAdquisicion( struct CIB_Balance balance, int montoAdquirido );

int CIB_registrarPerdida( struct CIB_Balance balance, int montoPerdido );

int CIB_getBalancePorcentual( int balanceAbsoluto, struct CIB_Balance balance );




//////////////////////// VARIABLES NAMES ///////////////////////////////////////

//// nombres de tablas persistentes (de campania) /////
const string CIB_balanza_CN = "CIBdb";

//// sufijos diferenciadores de los campos de un registro persistente (de campania)  ////
const string CIB_balanzaDado_FN = "_bd";   // total de items que el PJ ha dado a otros PJs, traducido a oro
const string CIB_balanzaRecibido_FN = "_br";  // total de items que el PJ ha recibido de otros PJs, traducido a oro
const string CIB_balanzaAdquirido_FN = "_ga"; // (12/2026) total de oro/botin/ventas a comerciantes adquirido de por vida fuera de un trueque, traducido a oro

// (12/2026) piso del tope: el oro inicial del juego.
const int CIB_TOPE_PISO = 3000;




/////////////////////// IMPLEMENTATION /////////////////////////////////////////

int CIB_getDesbalanceMaximo( struct CIB_Balance balance );
int CIB_getDesbalanceMaximo( struct CIB_Balance balance ) {
    // (12/2026) antes: 100*nivel*nivel. Ahora el tope es lo adquirido fuera de trueques (con piso).
    return balance.adquirido > CIB_TOPE_PISO ? balance.adquirido : CIB_TOPE_PISO;
}


void CIB_registrarAdquiridoFueraDeTrueque( string nombrePj, int monto ) {
    if( monto <= 0 )
        return;
    string clave = GetStringLeft( nombrePj, 25 ) + CIB_balanzaAdquirido_FN;
    int total = GetCampaignInt( CIB_balanza_CN, clave );
    if( total > 20000000 - monto ) // tope de 20M para que 100*balance no desborde el int
        total = 20000000;
    else
        total += monto;
    SetCampaignInt( CIB_balanza_CN, clave, total );
}


struct CIB_Balance CIB_getBalance( string nombrePj ) {
    struct CIB_Balance balance;
    balance.identificadorPj = GetStringLeft( nombrePj, 25 );
    balance.recibido = GetCampaignInt( CIB_balanza_CN, balance.identificadorPj + CIB_balanzaRecibido_FN);
    balance.dado = GetCampaignInt( CIB_balanza_CN, balance.identificadorPj + CIB_balanzaDado_FN);
    balance.adquirido = GetCampaignInt( CIB_balanza_CN, balance.identificadorPj + CIB_balanzaAdquirido_FN);
    return balance;
}


int CIB_examinarPosibilidadAdquirir( struct CIB_Balance balance, int montoPretendido ) {
    return balance.recibido + montoPretendido - balance.dado <= CIB_getDesbalanceMaximo( balance );
}


int CIB_registrarAdquisicion( struct CIB_Balance balance, int montoAdquirido ) {
    int recibido = balance.recibido + montoAdquirido;
    SetCampaignInt( CIB_balanza_CN, balance.identificadorPj + CIB_balanzaRecibido_FN, recibido );
    return recibido - balance.dado;
}


int CIB_registrarPerdida( struct CIB_Balance balance, int montoPerdido ) {
    int perdido = balance.dado + montoPerdido;
    SetCampaignInt( CIB_balanza_CN, balance.identificadorPj + CIB_balanzaDado_FN, perdido );
    return balance.recibido - perdido;
}


int CIB_getBalancePorcentual( int balanceAbsoluto, struct CIB_Balance balance ) {
    return (100*balanceAbsoluto)/CIB_getDesbalanceMaximo( balance );
}

