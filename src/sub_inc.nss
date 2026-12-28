/******************************* Casa de subastas ******************************
(12/2026) Mercado compartido: un tablon junto a cada vendedor de trampas (sub_load)
y todo en ventanas NUI (los eventos los despacha qst_nui).
- Publicar: compra directa o subasta, por 1, 3 o 7 dias (la compra directa, tambien 30). El objeto sale del
  inventario y queda guardado en la base de campaña "rdo_subasta".
- El mercado es uno solo. Lo que corresponde a cada uno queda en "entregas":
  lo del VENDEDOR (oro de la venta, objeto vencido o retirado) se retira solo en
  la ciudad donde publico; lo del comprador, en cualquier tablon.
- Impuesto sobre la venta: SUB_COMISION %, el de la ciudad donde se publico, y
  se descuenta al cobrar (SUB_fijarComision, para quien gobierne la ciudad).
- Balanza de intercambio, como un trueque: el comprador sube el valor IPS del
  objeto y baja lo que paga; el vendedor baja el valor y sube lo que cobra.
- El dueño se identifica por cuenta + nombre (sobrevive a rehacer el PJ).
*******************************************************************************/
#include "nw_inc_nui"
#include "cib_frente"
#include "ips_inc"

const string SUB_DB = "rdo_subasta";
const int SUB_COMISION = 5;                 // porcentaje por defecto
const int SUB_MAX_PUBLICADOS = 10;          // por jugador (cuenta), entre todos sus personajes
const int SUB_PRECIO_MAXIMO = 10000000;
const int SUB_PUJA_MINIMA = 5;              // porcentaje sobre la puja anterior
const int SUB_DIRECTA = 0;
const int SUB_SUBASTA = 1;

sqlquery SUB_q(string sSql);
sqlquery SUB_q(string sSql)
{
    return SqlPrepareQueryCampaign(SUB_DB, sSql);
}

void SUB_tablas();
void SUB_tablas()
{
    SqlStep(SUB_q("CREATE TABLE IF NOT EXISTS sub(id INTEGER PRIMARY KEY AUTOINCREMENT, vend TEXT, vnom TEXT, cuenta TEXT, ciudad TEXT, " +
        "tipo INTEGER, precio INTEGER, puja INTEGER DEFAULT 0, pujador TEXT DEFAULT '', pnom TEXT DEFAULT '', vence INTEGER, " +
        "nombre TEXT, cat INTEGER, ptipos TEXT, detalle TEXT, buscar TEXT, valor INTEGER, obj BLOB);"));
    SqlStep(SUB_q("CREATE TABLE IF NOT EXISTS sub_ent(id INTEGER PRIMARY KEY AUTOINCREMENT, pj TEXT, oro INTEGER DEFAULT 0, " +
        "nombre TEXT DEFAULT '', trueque INTEGER DEFAULT 0, motivo TEXT, " +
        "ciudad TEXT DEFAULT '', venta INTEGER DEFAULT 0, obj BLOB);"));
}

int SUB_ahora();
int SUB_ahora()
{
    sqlquery q = SUB_q("SELECT CAST(strftime('%s','now') AS INTEGER);");
    SqlStep(q);
    return SqlGetInt(q, 0);
}

string SUB_clave(object oPJ);
string SUB_clave(object oPJ)
{
    return GetPCPublicCDKey(oPJ) + "|" + GetName(oPJ, TRUE);
}

object SUB_buscarPJ(string sClave);
object SUB_buscarPJ(string sClave)
{
    object o = GetFirstPC();
    while (GetIsObjectValid(o))
    {
        if (SUB_clave(o) == sClave) return o;
        o = GetNextPC();
    }
    return OBJECT_INVALID;
}

// Comision de la ciudad (se guarda valor+1 para distinguir "0 %" de "sin fijar").
int SUB_comision(string sCiudad);
int SUB_comision(string sCiudad)
{
    int n = GetCampaignInt(SUB_DB, "com_" + sCiudad);
    return n > 0 ? n - 1 : SUB_COMISION;
}

void SUB_fijarComision(string sCiudad, int nPorcentaje);
void SUB_fijarComision(string sCiudad, int nPorcentaje)
{
    if (nPorcentaje < 0) nPorcentaje = 0;
    if (nPorcentaje > 50) nPorcentaje = 50;
    SetCampaignInt(SUB_DB, "com_" + sCiudad, nPorcentaje + 1);
}

int SUB_neto(int nPrecio, string sCiudad);
int SUB_neto(int nPrecio, string sCiudad)
{
    int n = SUB_comision(sCiudad);
    return nPrecio - (nPrecio / 100 * n + (nPrecio % 100) * n / 100);
}

/////////////////////////////// objetos ///////////////////////////////////////

// 1 armas, 2 armaduras y escudos, 3 joyas, 4 ropa y accesorios, 5 consumibles, 6 municion, 7 otros
int SUB_categoria(object oItem);
int SUB_categoria(object oItem)
{
    int n = GetBaseItemType(oItem);
    if (n == BASE_ITEM_ARROW || n == BASE_ITEM_BOLT || n == BASE_ITEM_BULLET) return 6;
    if (n == BASE_ITEM_ARMOR || n == BASE_ITEM_HELMET || n == BASE_ITEM_SMALLSHIELD || n == BASE_ITEM_LARGESHIELD || n == BASE_ITEM_TOWERSHIELD) return 2;
    if (n == BASE_ITEM_RING || n == BASE_ITEM_AMULET) return 3;
    if (n == BASE_ITEM_BOOTS || n == BASE_ITEM_CLOAK || n == BASE_ITEM_BELT || n == BASE_ITEM_GLOVES || n == BASE_ITEM_BRACER) return 4;
    if (n == BASE_ITEM_POTIONS || n == BASE_ITEM_SCROLL || n == BASE_ITEM_SPELLSCROLL || n == BASE_ITEM_ENCHANTED_SCROLL ||
        n == BASE_ITEM_ENCHANTED_POTION || n == BASE_ITEM_ENCHANTED_WAND || n == BASE_ITEM_MAGICWAND || n == BASE_ITEM_MAGICSTAFF || n == BASE_ITEM_MAGICROD ||
        n == BASE_ITEM_HEALERSKIT || n == BASE_ITEM_TRAPKIT || n == BASE_ITEM_THIEVESTOOLS) return 5;
    if (Get2DAString("baseitems", "WeaponType", n) != "") return 1;
    return 7;
}

string SUB_nombreCategoria(int n);
string SUB_nombreCategoria(int n)
{
    switch (n)
    {
        case 1: return "Armas";
        case 2: return "Armaduras y escudos";
        case 3: return "Anillos y amuletos";
        case 4: return "Ropa y accesorios";
        case 5: return "Consumibles";
        case 6: return "Munición";
        case 7: return "Otros";
    }
    return "Todas las categorías";
}

string SUB_nombrePropiedad(int nTipo);
string SUB_nombrePropiedad(int nTipo)
{
    return GetStringByStrRef(StringToInt(Get2DAString("itempropdef", "Name", nTipo)));
}

string SUB_textoPropiedad(itemproperty ip);
string SUB_textoPropiedad(itemproperty ip)
{
    int nTipo = GetItemPropertyType(ip);
    string s = SUB_nombrePropiedad(nTipo);
    string sTabla = Get2DAString("itempropdef", "SubTypeResRef", nTipo);
    int nSub = GetItemPropertySubType(ip);
    if (sTabla != "" && nSub >= 0)
        s += " " + GetStringByStrRef(StringToInt(Get2DAString(sTabla, "Name", nSub)));
    int nCosto = GetItemPropertyCostTable(ip);
    int nValor = GetItemPropertyCostTableValue(ip);
    if (nCosto > 0 && nValor >= 0)
    {
        sTabla = Get2DAString("iprp_costtable", "Name", nCosto);
        s += " " + GetStringByStrRef(StringToInt(Get2DAString(sTabla, "Name", nValor)));
    }
    return s;
}

// Lo unico que va a la casa de subastas: objetos del IPS, gemas de la forja, pociones, pergaminos, varitas y bastones magicos.
int SUB_esDelMercado(object oItem);
int SUB_esDelMercado(object oItem)
{
    int n = GetBaseItemType(oItem);
    if (n == BASE_ITEM_POTIONS || n == BASE_ITEM_ENCHANTED_POTION || n == BASE_ITEM_SCROLL ||
        n == BASE_ITEM_SPELLSCROLL || n == BASE_ITEM_ENCHANTED_SCROLL) return TRUE;
    if (n == BASE_ITEM_MAGICWAND || n == BASE_ITEM_ENCHANTED_WAND || n == BASE_ITEM_MAGICSTAFF)
        return GetStringLeft(GetResRef(oItem), 4) != "dmfi"; // las varitas de herramientas no
    return IPS_Item_getIsAdept(oItem) || GetLocalInt(oItem, "FORJAvalor") > 0;
}

// Motivo por el que no se puede publicar ("" si se puede).
string SUB_motivo(object oPJ, object oItem);
string SUB_motivo(object oPJ, object oItem)
{
    if (!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPJ) return "Ya no tienes ese objeto.";
    if (GetResRef(oItem) == CIB_Oro_item_RR) return "El oro no se publica.";
    // (12/2026) solo objetos del IPS y gemas. Los del IPS llevan la marca de robado a proposito (para que no los compren las tiendas
    // comunes), asi que esa marca no se mira; los que todavia no son del PJ se descartan mas abajo por su estado.
    if (!SUB_esDelMercado(oItem)) return "Solo se publican objetos del IPS, gemas, pociones, pergaminos, varitas y bastones.";
    if (GetPlotFlag(oItem) || GetItemCursedFlag(oItem)) return "Ese objeto no se puede vender.";
    if (GetLocalInt(oItem, "GRMen")) return "Ese objeto es del gremio.";
    // sin marca (objetos del equipo inicial o creados antes de terminar de entrar) se consideran propios
    int nEstado = GetLocalInt(oItem, CIB_estado_VN);
    if (nEstado != CIB_estado_LIBRE && (nEstado != CIB_estado_POSEIDO || GetLocalString(oItem, CIB_nombrePropietario_VN) != GetName(oPJ, TRUE)))
        return "Todavía no es tuyo.";
    if (GetHasInventory(oItem) && GetIsObjectValid(GetFirstItemInInventory(oItem))) return "Vacía el contenedor antes.";
    if (!GetIdentified(oItem)) return "Primero hay que identificarlo.";
    if (!IPS_Item_getIsKnown(oItem)) return "Primero examínalo para saber lo que vendes.";
    if (CIB_getItemGenuineGoldValue(oItem) <= 0) return "Ese objeto no tiene valor de mercado.";
    return "";
}

/////////////////////////////// balanza ///////////////////////////////////////

// TRUE si el balance del PJ admite subir nSube (lo que recibe menos lo que da).
int SUB_admite(string sNombre, int nSube);
int SUB_admite(string sNombre, int nSube)
{
    if (nSube <= 0) return TRUE;
    return CIB_examinarPosibilidadAdquirir(CIB_getBalance(sNombre), nSube);
}

// (12/2026) lo que ya tiene comprometido en pujas que va ganando (sin contar la publicacion nId):
// sin esto, varias pujas baratas pasarian el tope una por una.
int SUB_comprometido(string sNombre, int nId);
int SUB_comprometido(string sNombre, int nId)
{
    sqlquery q = SUB_q("SELECT COALESCE(SUM(MAX(valor - puja, 0)), 0) FROM sub WHERE pnom = @n AND puja > 0 AND id != @i;");
    SqlBindString(q, "@n", sNombre);
    SqlBindInt(q, "@i", nId);
    return SqlStep(q) ? SqlGetInt(q, 0) : 0;
}

void SUB_balanza(string sNombre, int nRecibe, int nDa);
void SUB_balanza(string sNombre, int nRecibe, int nDa)
{
    CIB_registrarAdquisicion(CIB_getBalance(sNombre), nRecibe);
    CIB_registrarPerdida(CIB_getBalance(sNombre), nDa);
    if (nRecibe <= 0 && nDa <= 0) return;
    // (12/2026) avisa como queda, si el PJ esta conectado
    object oPC = GetFirstPC();
    while (GetIsObjectValid(oPC) && GetName(oPC, TRUE) != sNombre)
        oPC = GetNextPC();
    if (!GetIsObjectValid(oPC)) return;
    struct CIB_Balance b = CIB_getBalance(sNombre);
    SendMessageToPC(oPC, "Tu balanza de intercambio quedó en " + IntToString(CIB_getBalancePorcentual(b.recibido - b.dado, b)) + "%.");
}

/////////////////////////////// entregas //////////////////////////////////////

string SUB_nombreCiudad(string sCiudad);
string SUB_nombreCiudad(string sCiudad)
{
    if (sCiudad == "brosna") return "Brosna";
    if (sCiudad == "benzor") return "Benzor";
    if (sCiudad == "trommel") return "Trommel";
    if (sCiudad == "tobaro") return "Tobaro";
    if (sCiudad == "ornal") return "Ornal";
    if (sCiudad == "bria") return "Bria";
    return "cualquier ciudad";
}

// sCiudad "" = se retira en cualquier tablon. bVenta: oro de una venta (paga impuesto al cobrar).
void SUB_entregarOro(string sClave, int nOro, string sMotivo, string sCiudad = "", int bVenta = FALSE);
void SUB_entregarOro(string sClave, int nOro, string sMotivo, string sCiudad = "", int bVenta = FALSE)
{
    if (nOro <= 0) return;
    sqlquery q = SUB_q("INSERT INTO sub_ent(pj, oro, motivo, ciudad, venta) VALUES(@p, @o, @m, @c, @v);");
    SqlBindString(q, "@p", sClave);
    SqlBindInt(q, "@o", nOro);
    SqlBindString(q, "@m", sMotivo);
    SqlBindString(q, "@c", sCiudad);
    SqlBindInt(q, "@v", bVenta);
    SqlStep(q);
}

void SUB_entregarObjeto(string sClave, int nId, int bTrueque, string sMotivo, string sCiudad = "");
void SUB_entregarObjeto(string sClave, int nId, int bTrueque, string sMotivo, string sCiudad = "")
{
    sqlquery q = SUB_q("INSERT INTO sub_ent(pj, nombre, trueque, motivo, ciudad, obj) SELECT @p, nombre, @t, @m, @c, obj FROM sub WHERE id = @i;");
    SqlBindString(q, "@p", sClave);
    SqlBindInt(q, "@t", bTrueque);
    SqlBindString(q, "@m", sMotivo);
    SqlBindString(q, "@c", sCiudad);
    SqlBindInt(q, "@i", nId);
    SqlStep(q);
}

void SUB_borrar(int nId);
void SUB_borrar(int nId)
{
    sqlquery q = SUB_q("DELETE FROM sub WHERE id = @i;");
    SqlBindInt(q, "@i", nId);
    SqlStep(q);
}

void SUB_avisar(string sClave, string sTexto, string sCiudad = "");
void SUB_avisar(string sClave, string sTexto, string sCiudad = "")
{
    object oPJ = SUB_buscarPJ(sClave);
    if (GetIsObjectValid(oPJ))
        SendMessageToPC(oPJ, "Casa de subastas: " + sTexto + " Retíralo en un tablón de subastas de " + SUB_nombreCiudad(sCiudad) + ".");
}

// Cierra una venta: objeto para el comprador y oro para el vendedor, que lo cobra (menos impuesto) en la ciudad donde publico.
void SUB_vender(int nId, string sCompra, string sCompraNom, int nPrecio);
void SUB_vender(int nId, string sCompra, string sCompraNom, int nPrecio)
{
    sqlquery q = SUB_q("SELECT vend, vnom, ciudad, valor, nombre FROM sub WHERE id = @i;");
    SqlBindInt(q, "@i", nId);
    if (!SqlStep(q)) return;
    string sVend = SqlGetString(q, 0);
    string sVendNom = SqlGetString(q, 1);
    string sCiudad = SqlGetString(q, 2);
    int nValor = SqlGetInt(q, 3);
    string sNombre = SqlGetString(q, 4);

    SUB_balanza(sCompraNom, nValor, nPrecio);
    SUB_balanza(sVendNom, 0, nValor); // lo que cobra sube su balanza al retirarlo
    SUB_entregarObjeto(sCompra, nId, TRUE, "Compraste " + sNombre);
    SUB_entregarOro(sVend, nPrecio, "Vendiste " + sNombre, sCiudad, TRUE);
    SUB_borrar(nId);
    SUB_avisar(sCompra, "compraste " + sNombre + ".");
    SUB_avisar(sVend, "vendiste " + sNombre + " por " + IntToString(nPrecio) + ".", sCiudad);
    WriteTimestampedLogEntry("SUBASTA venta " + IntToString(nId) + " " + sNombre + " de " + sVend + " a " + sCompra +
        " precio=" + IntToString(nPrecio) + " valor=" + IntToString(nValor));
}

// Resuelve las publicaciones cuyo plazo termino.
void SUB_cerrarVencidas();
void SUB_cerrarVencidas()
{
    int nAhora = SUB_ahora();
    int i;
    for (i = 0; i < 100; i++)
    {
        sqlquery q = SUB_q("SELECT id, vend, puja, pujador, pnom, nombre, ciudad FROM sub WHERE vence <= @t LIMIT 1;");
        SqlBindInt(q, "@t", nAhora);
        if (!SqlStep(q)) return;
        int nId = SqlGetInt(q, 0);
        string sVend = SqlGetString(q, 1);
        int nPuja = SqlGetInt(q, 2);
        string sPujador = SqlGetString(q, 3);
        string sPujadorNom = SqlGetString(q, 4);
        string sNombre = SqlGetString(q, 5);
        if (nPuja > 0)
            SUB_vender(nId, sPujador, sPujadorNom, nPuja); // el oro ya lo dejo al pujar
        else
        {
            string sCiudad = SqlGetString(q, 6);
            SUB_entregarObjeto(sVend, nId, FALSE, "Sin vender: " + sNombre, sCiudad);
            SUB_borrar(nId);
            SUB_avisar(sVend, "venció " + sNombre + " sin venderse.", sCiudad);
        }
    }
}

// Cuantas entregas puede retirar en sCiudad.
int SUB_contarEntregas(object oPJ, string sCiudad);
int SUB_contarEntregas(object oPJ, string sCiudad)
{
    sqlquery q = SUB_q("SELECT COUNT(*) FROM sub_ent WHERE pj = @p AND (ciudad = '' OR ciudad = @c);");
    SqlBindString(q, "@p", SUB_clave(oPJ));
    SqlBindString(q, "@c", sCiudad);
    return SqlStep(q) ? SqlGetInt(q, 0) : 0;
}

// Ciudades en las que le queda algo por retirar, fuera de sCiudad ("" si ninguna).
string SUB_otrasCiudades(object oPJ, string sCiudad);
string SUB_otrasCiudades(object oPJ, string sCiudad)
{
    sqlquery q = SUB_q("SELECT DISTINCT ciudad FROM sub_ent WHERE pj = @p AND ciudad != '' AND ciudad != @c ORDER BY ciudad;");
    SqlBindString(q, "@p", SUB_clave(oPJ));
    SqlBindString(q, "@c", sCiudad);
    string s = "";
    while (SqlStep(q))
        s += (s == "" ? "" : ", ") + SUB_nombreCiudad(SqlGetString(q, 0));
    return s;
}

void SUB_retirarEntregas(object oPJ, string sCiudad);
void SUB_retirarEntregas(object oPJ, string sCiudad)
{
    int i;
    for (i = 0; i < 20; i++)
    {
        sqlquery q = SUB_q("SELECT id, oro, trueque, motivo, obj IS NOT NULL, obj, venta, ciudad FROM sub_ent WHERE pj = @p AND (ciudad = '' OR ciudad = @c) ORDER BY id LIMIT 1;");
        SqlBindString(q, "@p", SUB_clave(oPJ));
        SqlBindString(q, "@c", sCiudad);
        if (!SqlStep(q)) break;
        int nId = SqlGetInt(q, 0);
        int nOro = SqlGetInt(q, 1);
        int bTrueque = SqlGetInt(q, 2);
        string sMotivo = SqlGetString(q, 3);
        if (SqlGetInt(q, 4))
        {
            object oItem = SqlGetObject(q, 5, GetLocation(oPJ), oPJ, TRUE);
            if (!GetIsObjectValid(oItem))
            {
                SendMessageToPC(oPJ, "No se pudo entregar: " + sMotivo + ". Avisa a un DM.");
                break;
            }
            // marcas del control de intercambio: ya es suyo (la balanza se ajusto al vender)
            SetLocalInt(oItem, CIB_estado_VN, CIB_estado_POSEIDO);
            SetLocalString(oItem, CIB_nombrePropietario_VN, GetName(oPJ, TRUE));
            SetLocalObject(oItem, CIB_refPropietario_VN, oPJ);
            if (bTrueque) SetLocalInt(oItem, CIB_deTrueque_VN, TRUE);
        }
        if (SqlGetInt(q, 6))
        {
            // oro de una venta: se descuenta el impuesto de la ciudad y recien aca sube la balanza
            int nNeto = SUB_neto(nOro, SqlGetString(q, 7));
            sMotivo += " (impuesto " + IntToString(nOro - nNeto) + ")";
            nOro = nNeto;
            SUB_balanza(GetName(oPJ, TRUE), nOro, 0);
        }
        if (nOro > 0)
        {
            GiveGoldToCreature(oPJ, nOro);
            CIB_Oro_ajustarTrueque(oPJ, nOro);
        }
        q = SUB_q("DELETE FROM sub_ent WHERE id = @i;");
        SqlBindInt(q, "@i", nId);
        SqlStep(q);
        SendMessageToPC(oPJ, sMotivo + (nOro > 0 ? ": " + IntToString(nOro) + " monedas." : "."));
    }
    DelayCommand(1.0, ExportSingleCharacter(oPJ));
}

/////////////////////////////// operaciones ///////////////////////////////////

// Publica oItem. Devuelve "" o el motivo por el que no se pudo.
string SUB_publicar(object oPJ, object oItem, int nTipo, int nPrecio, int nDias, string sCiudad);
string SUB_publicar(object oPJ, object oItem, int nTipo, int nPrecio, int nDias, string sCiudad)
{
    string s = SUB_motivo(oPJ, oItem);
    if (s != "") return s;
    if (nPrecio < 1 || nPrecio > SUB_PRECIO_MAXIMO) return "El precio debe estar entre 1 y " + IntToString(SUB_PRECIO_MAXIMO) + ".";
    if (nDias != 1 && nDias != 3 && nDias != 7 && !(nDias == 30 && nTipo == SUB_DIRECTA))
        return "Las subastas duran 1, 3 o 7 días; solo la compra directa puede quedar 30.";
    sqlquery q = SUB_q("SELECT COUNT(*) FROM sub WHERE cuenta = @v;");
    SqlBindString(q, "@v", GetPCPublicCDKey(oPJ));
    if (SqlStep(q) && SqlGetInt(q, 0) >= SUB_MAX_PUBLICADOS) return "Ya tienes " + IntToString(SUB_MAX_PUBLICADOS) + " objetos publicados.";
    int nValor = CIB_getItemGenuineGoldValue(oItem);
    if (!SUB_admite(GetName(oPJ, TRUE), SUB_neto(nPrecio, sCiudad) - nValor))
        return "Tu balanza de intercambio no admite cobrar tanto por este objeto.";

    string sNombre = GetName(oItem);
    int nCant = GetItemStackSize(oItem);
    if (nCant > 1) sNombre += " (x" + IntToString(nCant) + ")";
    string sProps = "";
    string sTipos = "|";
    itemproperty ip = GetFirstItemProperty(oItem);
    while (GetIsItemPropertyValid(ip))
    {
        // (12/2026) de las dotes solo se ocultan las dos que el IPS usa como marca interna (sin estrenar / sin identificar)
        int nDote = GetItemPropertyType(ip) == ITEM_PROPERTY_BONUS_FEAT ? GetItemPropertySubType(ip) : -1;
        if (GetItemPropertyDurationType(ip) == DURATION_TYPE_PERMANENT && nDote != IPS_FEAT_IS_VIRGIN && nDote != IPS_FEAT_IS_KNOWN)
        {
            sProps += "\n- " + SUB_textoPropiedad(ip);
            sTipos += IntToString(GetItemPropertyType(ip)) + "|";
        }
        ip = GetNextItemProperty(oItem);
    }
    string sDetalle = (sProps == "" ? "Sin propiedades." : "Propiedades:" + sProps) + "\n\n" + GetDescription(oItem);

    q = SUB_q("INSERT INTO sub(vend, vnom, cuenta, ciudad, tipo, precio, vence, nombre, cat, ptipos, detalle, buscar, valor, obj) " +
        "VALUES(@v, @n, @c, @ci, @t, @p, @f, @nom, @cat, @pt, @d, lower(@b), @val, @o);");
    SqlBindString(q, "@v", SUB_clave(oPJ));
    SqlBindString(q, "@n", GetName(oPJ, TRUE));
    SqlBindString(q, "@c", GetPCPublicCDKey(oPJ));
    SqlBindString(q, "@ci", sCiudad);
    SqlBindInt(q, "@t", nTipo);
    SqlBindInt(q, "@p", nPrecio);
    SqlBindInt(q, "@f", SUB_ahora() + nDias * 86400);
    SqlBindString(q, "@nom", sNombre);
    SqlBindInt(q, "@cat", SUB_categoria(oItem));
    SqlBindString(q, "@pt", sTipos);
    SqlBindString(q, "@d", sDetalle);
    SqlBindString(q, "@b", sNombre + " " + sProps);
    SqlBindInt(q, "@val", nValor);
    SqlBindObject(q, "@o", oItem, TRUE);
    SqlStep(q);
    if (SqlGetError(q) != "")
    {
        WriteTimestampedLogEntry("SUBASTA error al publicar: " + SqlGetError(q));
        return "No se pudo publicar. Avisa a un DM.";
    }
    DeleteLocalInt(oPJ, CIB_enTienda_VN); // que la salida del objeto no cuente como venta a un comerciante
    DestroyObject(oItem);
    DelayCommand(1.0, ExportSingleCharacter(oPJ));
    return "";
}

// Cobra oro al PJ. El candado evita gastar dos veces mientras GetGold no se actualiza.
int SUB_cobrar(object oPJ, int nOro);
int SUB_cobrar(object oPJ, int nOro)
{
    if (GetLocalInt(oPJ, "SUBpagando") || GetGold(oPJ) < nOro) return FALSE;
    SetLocalInt(oPJ, "SUBpagando", TRUE);
    DelayCommand(1.0, DeleteLocalInt(oPJ, "SUBpagando"));
    AssignCommand(oPJ, TakeGoldFromCreature(nOro, oPJ, TRUE));
    CIB_Oro_ajustarTrueque(oPJ, -nOro);
    return TRUE;
}

// Compra directa o puja. Devuelve el mensaje para el jugador.
string SUB_comprar(object oPJ, int nId, int nOferta);
string SUB_comprar(object oPJ, int nId, int nOferta)
{
    SUB_cerrarVencidas();
    sqlquery q = SUB_q("SELECT cuenta, tipo, precio, puja, pujador, pnom, vnom, ciudad, valor, nombre FROM sub WHERE id = @i;");
    SqlBindInt(q, "@i", nId);
    if (!SqlStep(q)) return "Esa publicación ya no está.";
    if (SqlGetString(q, 0) == GetPCPublicCDKey(oPJ)) return "No puedes comprar lo que publicó tu propia cuenta.";
    int nTipo = SqlGetInt(q, 1);
    int nPrecio = SqlGetInt(q, 2);
    int nPuja = SqlGetInt(q, 3);
    string sAnterior = SqlGetString(q, 4);
    string sVendNom = SqlGetString(q, 6);
    string sCiudad = SqlGetString(q, 7);
    int nValor = SqlGetInt(q, 8);
    string sNombre = SqlGetString(q, 9);

    if (nTipo == SUB_DIRECTA)
        nOferta = nPrecio;
    else
    {
        int nMinima = nPuja > 0 ? nPuja + 1 + nPuja * SUB_PUJA_MINIMA / 100 : nPrecio;
        if (nOferta < nMinima) return "La puja mínima es " + IntToString(nMinima) + ".";
        if (nOferta > SUB_PRECIO_MAXIMO) return "Es demasiado.";
    }
    int nSube = nValor - nOferta;
    if (nSube > 0 && !SUB_admite(GetName(oPJ, TRUE), nSube + SUB_comprometido(GetName(oPJ, TRUE), nId)))
        return "Tu balanza de intercambio está muy elevada para recibir este objeto a ese precio.";
    if (!SUB_admite(sVendNom, SUB_neto(nOferta, sCiudad) - nValor))
        return "La balanza de quien vende no admite cobrar tanto.";
    if (!SUB_cobrar(oPJ, nOferta)) return "No tienes " + IntToString(nOferta) + " monedas.";

    if (nTipo == SUB_DIRECTA)
    {
        SUB_vender(nId, SUB_clave(oPJ), GetName(oPJ, TRUE), nOferta);
        return "Comprado. Usa Retirar para recibirlo.";
    }
    if (nPuja > 0)
    {
        SUB_entregarOro(sAnterior, nPuja, "Te superaron en la puja por " + sNombre);
        SUB_avisar(sAnterior, "te superaron en la puja por " + sNombre + ".");
    }
    q = SUB_q("UPDATE sub SET puja = @o, pujador = @p, pnom = @n WHERE id = @i;");
    SqlBindInt(q, "@o", nOferta);
    SqlBindString(q, "@p", SUB_clave(oPJ));
    SqlBindString(q, "@n", GetName(oPJ, TRUE));
    SqlBindInt(q, "@i", nId);
    SqlStep(q);
    return "Puja hecha: " + IntToString(nOferta) + ". Si te superan, recuperas el oro en un tablón.";
}

// El vendedor retira su publicacion (una subasta con pujas no se puede).
string SUB_retirar(object oPJ, int nId, string sCiudad);
string SUB_retirar(object oPJ, int nId, string sCiudad)
{
    sqlquery q = SUB_q("SELECT puja, nombre, ciudad FROM sub WHERE id = @i AND vend = @v;");
    SqlBindInt(q, "@i", nId);
    SqlBindString(q, "@v", SUB_clave(oPJ));
    if (!SqlStep(q)) return "Esa publicación ya no está.";
    if (SqlGetInt(q, 0) > 0) return "Ya tiene pujas: no se puede retirar.";
    string sDonde = SqlGetString(q, 2);
    SUB_entregarObjeto(SUB_clave(oPJ), nId, FALSE, "Retiraste " + SqlGetString(q, 1), sDonde);
    SUB_borrar(nId);
    if (sDonde == sCiudad)
    {
        SUB_retirarEntregas(oPJ, sCiudad);
        return "Publicación retirada.";
    }
    return "Publicación retirada. El objeto te espera en " + SUB_nombreCiudad(sDonde) + ".";
}

#include "sub_nui_inc"
