#include "inventario_inc"
#include "inc_item_props"
#include "ips_basic_inc"

const string InvRed_AREA_PERMITE_CRAFT              = "puede";
const string ESTADO_INVENTARIO_REDUCIDO             = "InvRed_estado";
const int INVENTARIO_REDUCIDO_ACTIVADO              = 1;

const int InvRed_MAXIMO_ARMADURAS              = 2;
const int InvRed_MAXIMO_ARMAS_2MANOS           = 2;
const int InvRed_MAXIMO_ARMAS_PEQUENIAS        = 4;
const int InvRed_MAXIMO_ARMAS_PRINCIPALES      = 3;
const int InvRed_MAXIMO_ARROJADIZAS            = 200;
const int InvRed_MAXIMO_ARCOS                  = 2;
const int InvRed_MAXIMO_BALLESTAS              = 2;
const int InvRed_MAXIMO_BOTAS                  = 4;
const int InvRed_MAXIMO_CINTURONES             = 4;
const int InvRed_MAXIMO_CAPAS                  = 3;
const int InvRed_MAXIMO_CASCOS                 = 2;
const int InvRed_MAXIMO_DAGAS                  = 6;
const int InvRed_MAXIMO_ESCUDOS                = 2;
const int InvRed_MAXIMO_ESPADAS                = 4;
const int InvRed_MAXIMO_ESPADAS_CORTAS         = 4;
const int InvRed_MAXIMO_FLECHAS                = 300;
const int InvRed_MAXIMO_GUANTES                = 4;
const int InvRed_MAXIMO_PIEDRAS                = 300;
const int InvRed_MAXIMO_POCIONES               = 10;
const int InvRed_MAXIMO_ROPA                   = 6;
const int InvRed_MAXIMO_VARITAS                = 10;
const int InvRed_MAXIMO_VIROTES                = 300;

// (12/2026) Antes habia contadores que se sumaban y restaban en cada evento, con reglas distintas en cada uno, y
// terminaban contando objetos dos veces. Ahora se cuenta de cero, con una sola regla, cada vez que hace falta.
const string InvRed_TIRADO = "InvRed_tirado"; // objeto que ya se mando tirar: no se cuenta

// Grupo del limite al que pertenece el objeto (0 = sin limite).
int InvRed_grupo( object oItem );
int InvRed_grupo( object oItem )
{
    switch (GetBaseItemType(oItem))
    {
        case BASE_ITEM_ARMOR: return GetBaseAC(oItem) == 0 ? 2 : 1;
        case BASE_ITEM_DIREMACE: return 3;
        case BASE_ITEM_DOUBLEAXE: return 3;
        case BASE_ITEM_GREATAXE: return 3;
        case BASE_ITEM_GREATSWORD: return 3;
        case BASE_ITEM_HALBERD: return 3;
        case BASE_ITEM_HEAVYFLAIL: return 3;
        case BASE_ITEM_MAGICSTAFF: return 3;
        case BASE_ITEM_QUARTERSTAFF: return 3;
        case BASE_ITEM_SCYTHE: return 3;
        case BASE_ITEM_TWOBLADEDSWORD: return 3;
        case BASE_ITEM_CLUB: return 4;
        case BASE_ITEM_HANDAXE: return 4;
        case BASE_ITEM_LIGHTHAMMER: return 4;
        case BASE_ITEM_LIGHTMACE: return 4;
        case BASE_ITEM_SICKLE: return 4;
        case BASE_ITEM_BATTLEAXE: return 5;
        case BASE_ITEM_DWARVENWARAXE: return 5;
        case BASE_ITEM_LIGHTFLAIL: return 5;
        case BASE_ITEM_MORNINGSTAR: return 5;
        case BASE_ITEM_SHORTSPEAR: return 5;
        case BASE_ITEM_WARHAMMER: return 5;
        case BASE_ITEM_DART: return 6;
        case BASE_ITEM_SHURIKEN: return 6;
        case BASE_ITEM_THROWINGAXE: return 6;
        case BASE_ITEM_LONGBOW: return 7;
        case BASE_ITEM_SHORTBOW: return 7;
        case BASE_ITEM_HEAVYCROSSBOW: return 8;
        case BASE_ITEM_LIGHTCROSSBOW: return 8;
        case BASE_ITEM_BOOTS: return 9;
        case BASE_ITEM_BELT: return 10;
        case BASE_ITEM_CLOAK: return 11;
        case BASE_ITEM_HELMET: return 12;
        case BASE_ITEM_DAGGER: return 13;
        case BASE_ITEM_KUKRI: return 13;
        case BASE_ITEM_LARGESHIELD: return 14;
        case BASE_ITEM_SMALLSHIELD: return 14;
        case BASE_ITEM_TOWERSHIELD: return 14;
        case BASE_ITEM_BASTARDSWORD: return 15;
        case BASE_ITEM_KATANA: return 15;
        case BASE_ITEM_LONGSWORD: return 15;
        case BASE_ITEM_RAPIER: return 15;
        case BASE_ITEM_SCIMITAR: return 15;
        case BASE_ITEM_SHORTSWORD: return 16;
        case BASE_ITEM_ARROW: return 17;
        case BASE_ITEM_BRACER: return 18;
        case BASE_ITEM_GLOVES: return 18;
        case BASE_ITEM_BULLET: return 19;
        case BASE_ITEM_POTIONS: return 20;
        case BASE_ITEM_MAGICROD: return 21;
        case BASE_ITEM_MAGICWAND: return 21;
        case BASE_ITEM_BOLT: return 22;
    }
    return 0;
}

int InvRed_maximo( int nGrupo );
int InvRed_maximo( int nGrupo )
{
    switch (nGrupo)
    {
        case 1: return InvRed_MAXIMO_ARMADURAS;
        case 2: return InvRed_MAXIMO_ROPA;
        case 3: return InvRed_MAXIMO_ARMAS_2MANOS;
        case 4: return InvRed_MAXIMO_ARMAS_PEQUENIAS;
        case 5: return InvRed_MAXIMO_ARMAS_PRINCIPALES;
        case 6: return InvRed_MAXIMO_ARROJADIZAS;
        case 7: return InvRed_MAXIMO_ARCOS;
        case 8: return InvRed_MAXIMO_BALLESTAS;
        case 9: return InvRed_MAXIMO_BOTAS;
        case 10: return InvRed_MAXIMO_CINTURONES;
        case 11: return InvRed_MAXIMO_CAPAS;
        case 12: return InvRed_MAXIMO_CASCOS;
        case 13: return InvRed_MAXIMO_DAGAS;
        case 14: return InvRed_MAXIMO_ESCUDOS;
        case 15: return InvRed_MAXIMO_ESPADAS;
        case 16: return InvRed_MAXIMO_ESPADAS_CORTAS;
        case 17: return InvRed_MAXIMO_FLECHAS;
        case 18: return InvRed_MAXIMO_GUANTES;
        case 19: return InvRed_MAXIMO_PIEDRAS;
        case 20: return InvRed_MAXIMO_POCIONES;
        case 21: return InvRed_MAXIMO_VARITAS;
        case 22: return InvRed_MAXIMO_VIROTES;
    }
    return 0;
}

string InvRed_nombre( int nGrupo );
string InvRed_nombre( int nGrupo )
{
    switch (nGrupo)
    {
        case 1: return "armaduras";
        case 2: return "ropas";
        case 3: return "armas grandes";
        case 4: return "armas pequeñas";
        case 5: return "armas principales";
        case 6: return "armas arrojadizas";
        case 7: return "arcos";
        case 8: return "ballestas";
        case 9: return "botas";
        case 10: return "cinturones";
        case 11: return "capas";
        case 12: return "cascos";
        case 13: return "dagas";
        case 14: return "escudos";
        case 15: return "espadas";
        case 16: return "espadas cortas";
        case 17: return "flechas";
        case 18: return "guantes";
        case 19: return "piedras";
        case 20: return "pociones";
        case 21: return "varitas";
        case 22: return "virotes";
    }
    return "";
}

// Cuanto suma el objeto: municiones y arrojadizas por unidades (solo las magicas), pociones por unidades, el resto 1.
int InvRed_cantidad( object oItem );
int InvRed_cantidad( object oItem )
{
    if (Item_getIsAmmo(oItem))
    {
        if (!Item_tieneItemAlgunaPropiedadPermanente(oItem)) return 0;
        if (GetLocalInt(oItem, "MUNinf")) return 0; // (12/2026) municion infinita del motor
        if (FindSubString(GetName(oItem), IPS_PACKET_NAME_PREFIX) >= 0) return IPS_Item_getAmmoPacketStackSize(oItem);
        return GetItemStackSize(oItem);
    }
    if (GetBaseItemType(oItem) == BASE_ITEM_POTIONS) return GetItemStackSize(oItem);
    return 1;
}

// Total del grupo entre la mochila (con sus contenedores) y lo equipado: cada objeto una sola vez.
int InvRed_contar( object oPC, int nGrupo );
int InvRed_contar( object oPC, int nGrupo )
{
    int nTotal = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while (GetIsObjectValid(oItem))
    {
        if (!GetLocalInt(oItem, InvRed_TIRADO) && InvRed_grupo(oItem) == nGrupo)
            nTotal += InvRed_cantidad(oItem);
        oItem = GetNextItemInInventory(oPC);
    }
    int i;
    for (i = 0; i <= INVENTORY_SLOT_BOLTS; i++)
    {
        oItem = GetItemInSlot(i, oPC);
        if (GetIsObjectValid(oItem) && !GetLocalInt(oItem, InvRed_TIRADO) && InvRed_grupo(oItem) == nGrupo)
            nTotal += InvRed_cantidad(oItem);
    }
    return nTotal;
}

// Si el grupo del objeto se paso del maximo lo tira. Avisa cuanto lleva.
void InvRed_controlar( object oPC, object oItem );
void InvRed_controlar( object oPC, object oItem )
{
    if (GetLocalInt(oPC, ESTADO_INVENTARIO_REDUCIDO) != INVENTARIO_REDUCIDO_ACTIVADO || GetLocalInt(GetArea(oPC), InvRed_AREA_PERMITE_CRAFT))
        return;
    int nGrupo = InvRed_grupo(oItem);
    if (!nGrupo || !InvRed_cantidad(oItem))
        return;
    int nCantidad = InvRed_contar(oPC, nGrupo);
    int nMaximo = InvRed_maximo(nGrupo);
    if (nCantidad > nMaximo)
    {
        nCantidad -= InvRed_cantidad(oItem);
        SetLocalInt(oItem, InvRed_TIRADO, TRUE);
        Item_tirar( oItem, oPC );
        DelayCommand(6.0, DeleteLocalInt(oItem, InvRed_TIRADO)); // por si no se pudo tirar
    }
    SendMessageToPC(oPC, "Llevas " + IntToString(nCantidad) + " de " + IntToString(nMaximo) + " " + InvRed_nombre(nGrupo) + ".");
}

void InventarioReducido_onEnter( object oPC );
void InventarioReducido_onEnter( object oPC )
{
    SetLocalInt(oPC, ESTADO_INVENTARIO_REDUCIDO, INVENTARIO_REDUCIDO_ACTIVADO);
}

void InventarioReducido_onAcquire( object oPC, object oItem );
void InventarioReducido_onAcquire( object oPC, object oItem )
{
    DeleteLocalInt(oItem, InvRed_TIRADO);
    InvRed_controlar(oPC, oItem);
}

void InventarioReducido_onUnacquire( object oPC, object oItem );
void InventarioReducido_onUnacquire( object oPC, object oItem )
{
    DeleteLocalInt(oItem, InvRed_TIRADO); // ya no hay contadores que restar
}

void InventarioReducido_onEquip( object oPC, object oItem );
void InventarioReducido_onEquip( object oPC, object oItem )
{
    InvRed_controlar(oPC, oItem);
}
