/* Casa de subastas: ventanas NUI. Se incluye desde sub_inc.
   sub_lista (mercado), sub_ver (detalle), sub_inv (elegir objeto), sub_pub (publicar). */

const string SUB_V_LISTA = "sub_lista";
const string SUB_V_VER = "sub_ver";
const string SUB_V_INV = "sub_inv";
const string SUB_V_PUB = "sub_pub";
const int SUB_FILAS = 40;

json SUB_celda(json jWidget, float fAncho, int bElastica = FALSE);
json SUB_celda(json jWidget, float fAncho, int bElastica = FALSE)
{
    return NuiListTemplateCell(jWidget, fAncho, bElastica);
}

json SUB_boton(string sTexto, string sId, float fAncho);
json SUB_boton(string sTexto, string sId, float fAncho)
{
    return NuiHeight(NuiWidth(NuiId(NuiButton(JsonString(sTexto)), sId), fAncho), 32.0);
}

json SUB_texto(string sTexto, float fAlto = 24.0);
json SUB_texto(string sTexto, float fAlto = 24.0)
{
    return NuiHeight(NuiLabel(JsonString(sTexto), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), fAlto);
}

json SUB_fila2(json a, json b);
json SUB_fila2(json a, json b)
{
    json j = JsonArray();
    j = JsonArrayInsert(j, a);
    j = JsonArrayInsert(j, b);
    return NuiRow(j);
}

int SUB_abrirVentana(object oPJ, string sId, string sTitulo, json jCol, float fAncho, float fAlto);
int SUB_abrirVentana(object oPJ, string sId, string sTitulo, json jCol, float fAncho, float fAlto)
{
    int nViejo = NuiFindWindow(oPJ, sId);
    if (nViejo) NuiDestroy(oPJ, nViejo);
    // (12/2026) lo que no trae ancho ocupa todo el de la ventana; sin esto queda en una columna angosta
    int i;
    for (i = 0; i < JsonGetLength(jCol); i++)
    {
        json jElem = JsonArrayGet(jCol, i);
        if (JsonGetString(JsonObjectGet(jElem, "type")) != "row" && JsonGetType(JsonObjectGet(jElem, "width")) == JSON_TYPE_NULL)
            jCol = JsonArraySet(jCol, i, NuiWidth(jElem, fAncho - 30.0));
    }
    json jVentana = NuiWindow(NuiCol(jCol), JsonString(sTitulo), NuiRect(-1.0, -1.0, fAncho, fAlto),
        JsonBool(FALSE), JsonNull(), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));
    return NuiCreate(oPJ, jVentana, sId);
}

void SUB_cerrar(object oPJ, string sId);
void SUB_cerrar(object oPJ, string sId)
{
    int n = NuiFindWindow(oPJ, sId);
    if (n) NuiDestroy(oPJ, n);
}

string SUB_plazo(int nSegundos);
string SUB_plazo(int nSegundos)
{
    if (nSegundos >= 86400) return IntToString(nSegundos / 86400) + " d " + IntToString(nSegundos % 86400 / 3600) + " h";
    if (nSegundos >= 3600) return IntToString(nSegundos / 3600) + " h " + IntToString(nSegundos % 3600 / 60) + " min";
    return IntToString(nSegundos / 60 + 1) + " min";
}

json SUB_entrada(json jLista, string sTexto, int nValor);
json SUB_entrada(json jLista, string sTexto, int nValor)
{
    return JsonArrayInsert(jLista, NuiComboEntry(sTexto, nValor));
}

// Rellena la lista del mercado segun los filtros guardados en el PJ.
void SUB_refrescar(object oPJ, int nTok);
void SUB_refrescar(object oPJ, int nTok)
{
    string sTexto = GetStringLowerCase(GetLocalString(oPJ, "SUBf_txt"));
    int nCat = GetLocalInt(oPJ, "SUBf_cat");
    int nTipo = GetLocalInt(oPJ, "SUBf_tipo") - 1;       // 0 = todos
    int nProp = GetLocalInt(oPJ, "SUBf_prop");           // tipo de propiedad + 1
    int nOrden = GetLocalInt(oPJ, "SUBf_orden");
    int bMias = GetLocalInt(oPJ, "SUBf_mias");

    string sSql = "SELECT id, nombre, tipo, precio, puja, vence, ciudad FROM sub WHERE 1";
    if (bMias) sSql += " AND vend = @v";
    if (sTexto != "") sSql += " AND instr(buscar, @x) > 0";
    if (nCat > 0) sSql += " AND cat = @cat";
    if (nTipo >= 0) sSql += " AND tipo = @t";
    if (nProp > 0) sSql += " AND instr(ptipos, @pt) > 0";
    if (nOrden == 1) sSql += " ORDER BY CASE WHEN puja > 0 THEN puja ELSE precio END";
    else if (nOrden == 2) sSql += " ORDER BY CASE WHEN puja > 0 THEN puja ELSE precio END DESC";
    else sSql += " ORDER BY vence";
    sSql += " LIMIT " + IntToString(SUB_FILAS) + ";";

    sqlquery q = SUB_q(sSql);
    if (bMias) SqlBindString(q, "@v", SUB_clave(oPJ));
    if (sTexto != "") SqlBindString(q, "@x", sTexto);
    if (nCat > 0) SqlBindInt(q, "@cat", nCat);
    if (nTipo >= 0) SqlBindInt(q, "@t", nTipo);
    if (nProp > 0) SqlBindString(q, "@pt", "|" + IntToString(nProp - 1) + "|");

    int nAhora = SUB_ahora();
    int n = 0;
    json jNom = JsonArray();
    json jPre = JsonArray();
    json jQue = JsonArray();
    json jPlazo = JsonArray();
    json jIds = JsonArray();
    while (SqlStep(q))
    {
        int nSub = SqlGetInt(q, 2);
        int nPuja = SqlGetInt(q, 4);
        jIds = JsonArrayInsert(jIds, JsonInt(SqlGetInt(q, 0)));
        jNom = JsonArrayInsert(jNom, JsonString(SqlGetString(q, 1)));
        jQue = JsonArrayInsert(jQue, JsonString(nSub == SUB_DIRECTA ? "Compra" : (nPuja > 0 ? "Puja" : "Puja inicial")));
        jPre = JsonArrayInsert(jPre, JsonString(IntToString(nPuja > 0 ? nPuja : SqlGetInt(q, 3))));
        jPlazo = JsonArrayInsert(jPlazo, JsonString(SUB_plazo(SqlGetInt(q, 5) - nAhora)));
        n++;
    }
    SetLocalJson(oPJ, "SUBids", jIds);
    NuiSetBind(oPJ, nTok, "n", JsonInt(n));
    NuiSetBind(oPJ, nTok, "nom", jNom);
    NuiSetBind(oPJ, nTok, "que", jQue);
    NuiSetBind(oPJ, nTok, "pre", jPre);
    NuiSetBind(oPJ, nTok, "pla", jPlazo);
}

void SUB_abrirLista(object oPJ);
void SUB_abrirLista(object oPJ)
{
    SUB_cerrarVencidas();
    string sCiudad = GetLocalString(oPJ, "SUBciudad");

    json jCats = JsonArray();
    int i;
    for (i = 0; i <= 7; i++) jCats = SUB_entrada(jCats, SUB_nombreCategoria(i), i);
    json jTipos = SUB_entrada(SUB_entrada(SUB_entrada(JsonArray(), "Compra y subasta", 0), "Compra directa", 1), "Subasta", 2);
    json jOrden = SUB_entrada(SUB_entrada(SUB_entrada(JsonArray(), "Vence antes", 0), "Más baratos", 1), "Más caros", 2);

    // propiedades presentes en lo publicado
    json jProps = SUB_entrada(JsonArray(), "Cualquier propiedad", 0);
    sqlquery q = SUB_q("SELECT ptipos FROM sub;");
    string sVistas = "|";
    while (SqlStep(q))
    {
        string s = SqlGetString(q, 0);
        int nDesde = 1;
        int nHasta = FindSubString(s, "|", nDesde);
        while (nHasta > 0)
        {
            string sP = GetSubString(s, nDesde, nHasta - nDesde);
            if (FindSubString(sVistas, "|" + sP + "|") < 0)
            {
                sVistas += sP + "|";
                jProps = SUB_entrada(jProps, SUB_nombrePropiedad(StringToInt(sP)), StringToInt(sP) + 1);
            }
            nDesde = nHasta + 1;
            nHasta = FindSubString(s, "|", nDesde);
        }
    }

    json jCol = JsonArray();
    json jFila = JsonArray();
    jFila = JsonArrayInsert(jFila, NuiHeight(NuiWidth(NuiTextEdit(JsonString("Nombre o propiedad"), NuiBind("txt"), 40, FALSE), 250.0), 32.0));
    jFila = JsonArrayInsert(jFila, NuiHeight(NuiWidth(NuiCombo(jCats, NuiBind("cat")), 200.0), 32.0));
    jFila = JsonArrayInsert(jFila, SUB_boton("Buscar", "s_buscar", 100.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jFila));
    jFila = JsonArray();
    jFila = JsonArrayInsert(jFila, NuiHeight(NuiWidth(NuiCombo(jProps, NuiBind("prop")), 250.0), 32.0));
    jFila = JsonArrayInsert(jFila, NuiHeight(NuiWidth(NuiCombo(jTipos, NuiBind("tipo")), 180.0), 32.0));
    jFila = JsonArrayInsert(jFila, NuiHeight(NuiWidth(NuiCombo(jOrden, NuiBind("orden")), 140.0), 32.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jFila));

    json jT = JsonArray();
    jT = JsonArrayInsert(jT, SUB_celda(NuiLabel(NuiBind("nom"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), 180.0, TRUE));
    jT = JsonArrayInsert(jT, SUB_celda(NuiLabel(NuiBind("que"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), 90.0));
    jT = JsonArrayInsert(jT, SUB_celda(NuiLabel(NuiBind("pre"), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE)), 70.0));
    jT = JsonArrayInsert(jT, SUB_celda(NuiLabel(NuiBind("pla"), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)), 70.0));
    jT = JsonArrayInsert(jT, SUB_celda(NuiId(NuiButton(JsonString("Ver")), "s_ver"), 60.0));
    jCol = JsonArrayInsert(jCol, NuiList(jT, NuiBind("n"), 30.0, TRUE, NUI_SCROLLBARS_Y));

    int nEnt = SUB_contarEntregas(oPJ, sCiudad);
    jFila = JsonArray();
    jFila = JsonArrayInsert(jFila, SUB_boton("Publicar objeto", "s_inv", 160.0));
    jFila = JsonArrayInsert(jFila, SUB_boton(GetLocalInt(oPJ, "SUBf_mias") ? "Ver todo" : "Mis publicaciones", "s_mias", 180.0));
    jFila = JsonArrayInsert(jFila, NuiEnabled(SUB_boton("Retirar aquí (" + IntToString(nEnt) + ")", "s_retirar", 170.0), JsonBool(nEnt > 0)));
    jCol = JsonArrayInsert(jCol, NuiRow(jFila));
    string sOtras = SUB_otrasCiudades(oPJ, sCiudad);
    jCol = JsonArrayInsert(jCol, SUB_texto(sOtras == "" ? "Impuesto de esta ciudad al publicar aquí: " + IntToString(SUB_comision(sCiudad)) + " %." :
        "Tienes cosas por retirar en: " + sOtras + "."));

    int nTok = SUB_abrirVentana(oPJ, SUB_V_LISTA, "Subastas - " + SUB_nombreCiudad(sCiudad), jCol, 640.0, 560.0);
    NuiSetBind(oPJ, nTok, "txt", JsonString(GetLocalString(oPJ, "SUBf_txt")));
    NuiSetBind(oPJ, nTok, "cat", JsonInt(GetLocalInt(oPJ, "SUBf_cat")));
    NuiSetBind(oPJ, nTok, "tipo", JsonInt(GetLocalInt(oPJ, "SUBf_tipo")));
    NuiSetBind(oPJ, nTok, "prop", JsonInt(GetLocalInt(oPJ, "SUBf_prop")));
    NuiSetBind(oPJ, nTok, "orden", JsonInt(GetLocalInt(oPJ, "SUBf_orden")));
    SUB_refrescar(oPJ, nTok);
}

// (12/2026) muestra como queda la balanza con ese precio y apaga el boton si pasaria del 100%.
// Usa las mismas cuentas que SUB_comprar, que sigue siendo quien decide.
void SUB_previaCompra(object oPJ, int nTok);
void SUB_previaCompra(object oPJ, int nTok)
{
    sqlquery q = SUB_q("SELECT tipo, precio, puja, ciudad, valor, vnom FROM sub WHERE id = @i;");
    SqlBindInt(q, "@i", GetLocalInt(oPJ, "SUBver"));
    if (!SqlStep(q)) return;
    int nTipo = SqlGetInt(q, 0);
    int nPrecio = SqlGetInt(q, 1);
    int nPuja = SqlGetInt(q, 2);
    int nValor = SqlGetInt(q, 4);
    int nMinima = nPuja > 0 ? nPuja + 1 + nPuja * SUB_PUJA_MINIMA / 100 : nPrecio;
    int nOferta = nTipo == SUB_DIRECTA ? nPrecio : StringToInt(JsonGetString(NuiGetBind(oPJ, nTok, "oferta")));

    struct CIB_Balance b = CIB_getBalance(GetName(oPJ, TRUE));
    int nAhora = CIB_getBalancePorcentual(b.recibido - b.dado, b);
    string sTexto;
    int bPuede = FALSE;
    if (nOferta < nMinima || nOferta > SUB_PRECIO_MAXIMO)
        sTexto = "Tu balanza: " + IntToString(nAhora) + "%. Puja mínima: " + IntToString(nMinima) + ".";
    else
    {
        int nSube = nValor - nOferta;
        int nOtras = SUB_comprometido(GetName(oPJ, TRUE), GetLocalInt(oPJ, "SUBver"));
        int nQueda = CIB_getBalancePorcentual(b.recibido + nSube + nOtras - b.dado, b);
        bPuede = nSube <= 0 || SUB_admite(GetName(oPJ, TRUE), nSube + nOtras);
        if (!bPuede && nQueda <= 100) nQueda = 101; // el porcentaje se redondea hacia abajo
        sTexto = "Tu balanza: " + IntToString(nAhora) + "% -> " + IntToString(nQueda) + "%" +
            (nTipo == SUB_DIRECTA ? "" : " si ganas") + (nOtras > 0 ? " con tus otras pujas" : "") + (bPuede ? "." : " (pasa del 100%).");
        if (bPuede && !SUB_admite(SqlGetString(q, 5), SUB_neto(nOferta, SqlGetString(q, 3)) - nValor))
        {
            bPuede = FALSE;
            sTexto = "La balanza de quien vende no admite cobrar tanto.";
        }
    }
    NuiSetBind(oPJ, nTok, "bal", JsonString(sTexto));
    NuiSetBind(oPJ, nTok, "puede", JsonBool(bPuede));
}

void SUB_abrirDetalle(object oPJ, int nId);
void SUB_abrirDetalle(object oPJ, int nId)
{
    sqlquery q = SUB_q("SELECT nombre, detalle, tipo, precio, puja, vence, ciudad, valor, vend, cuenta, pujador FROM sub WHERE id = @i;");
    SqlBindInt(q, "@i", nId);
    if (!SqlStep(q))
    {
        SendMessageToPC(oPJ, "Esa publicación ya no está.");
        return;
    }
    int nTipo = SqlGetInt(q, 2);
    int nPrecio = SqlGetInt(q, 3);
    int nPuja = SqlGetInt(q, 4);
    int nMinima = nPuja > 0 ? nPuja + 1 + nPuja * SUB_PUJA_MINIMA / 100 : nPrecio;
    SetLocalInt(oPJ, "SUBver", nId);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiText(JsonString(SqlGetString(q, 1))), 220.0));
    jCol = JsonArrayInsert(jCol, SUB_texto("Valor de mercado: " + IntToString(SqlGetInt(q, 7))));
    jCol = JsonArrayInsert(jCol, SUB_texto(nTipo == SUB_DIRECTA ? "Precio: " + IntToString(nPrecio) :
        (nPuja > 0 ? "Puja actual: " + IntToString(nPuja) : "Puja inicial: " + IntToString(nPrecio))));
    jCol = JsonArrayInsert(jCol, SUB_texto("Termina en " + SUB_plazo(SqlGetInt(q, 5) - SUB_ahora()) +
        ". Publicado en " + SUB_nombreCiudad(SqlGetString(q, 6)) + "."));
    int bMia = SqlGetString(q, 8) == SUB_clave(oPJ);
    if (!bMia)
        jCol = JsonArrayInsert(jCol, NuiHeight(NuiLabel(NuiBind("bal"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), 24.0));
    if (bMia)
        jCol = JsonArrayInsert(jCol, NuiEnabled(SUB_boton("Retirar publicación", "s_quitar", 200.0), JsonBool(nPuja == 0)));
    else if (nTipo == SUB_DIRECTA)
        jCol = JsonArrayInsert(jCol, NuiEnabled(SUB_boton("Comprar por " + IntToString(nPrecio), "s_comprar", 220.0), NuiBind("puede")));
    else
    {
        if (SqlGetString(q, 10) == SUB_clave(oPJ))
            jCol = JsonArrayInsert(jCol, SUB_texto("Vas ganando."));
        jCol = JsonArrayInsert(jCol, SUB_fila2(NuiHeight(NuiWidth(NuiTextEdit(JsonString("Tu puja"), NuiBind("oferta"), 9, FALSE), 140.0), 32.0),
            NuiEnabled(SUB_boton("Pujar", "s_comprar", 100.0), NuiBind("puede"))));
    }
    int nTok = SUB_abrirVentana(oPJ, SUB_V_VER, SqlGetString(q, 0), jCol, 440.0, 500.0);
    NuiSetBind(oPJ, nTok, "oferta", JsonString(IntToString(nMinima)));
    if (!bMia)
    {
        SUB_previaCompra(oPJ, nTok);
        NuiSetBindWatch(oPJ, nTok, "oferta", TRUE);
    }
}

void SUB_abrirInventario(object oPJ);
void SUB_abrirInventario(object oPJ)
{
    json jNom = JsonArray();
    json jOk = JsonArray();
    json jNo = JsonArray();       // los que no se pueden vender van al final, con el motivo
    int n = 0;
    int nNo = 0;
    object oItem = GetFirstItemInInventory(oPJ);
    while (GetIsObjectValid(oItem) && n + nNo < 150)
    {
        if (!SUB_esDelMercado(oItem)) // lo que no es del IPS ni gema no se lista
        {
            oItem = GetNextItemInInventory(oPJ);
            continue;
        }
        int nCant = GetItemStackSize(oItem);
        string sNombre = GetName(oItem) + (nCant > 1 ? " (x" + IntToString(nCant) + ")" : "");
        string sMotivo = SUB_motivo(oPJ, oItem);
        if (sMotivo == "")
        {
            jNom = JsonArrayInsert(jNom, JsonString(sNombre));
            jOk = JsonArrayInsert(jOk, JsonBool(TRUE));
            SetLocalObject(oPJ, "SUBinv" + IntToString(n), oItem);
            n++;
        }
        else
        {
            jNo = JsonArrayInsert(jNo, JsonString(sNombre + " - " + sMotivo));
            nNo++;
        }
        oItem = GetNextItemInInventory(oPJ);
    }
    int i;
    for (i = 0; i < nNo; i++)
    {
        jNom = JsonArrayInsert(jNom, JsonArrayGet(jNo, i));
        jOk = JsonArrayInsert(jOk, JsonBool(FALSE));
    }
    json jT = JsonArray();
    jT = JsonArrayInsert(jT, SUB_celda(NuiTooltip(NuiLabel(NuiBind("nom"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), NuiBind("nom")), 360.0, TRUE));
    jT = JsonArrayInsert(jT, SUB_celda(NuiEnabled(NuiId(NuiButton(JsonString("Elegir")), "s_elegir"), NuiBind("ok")), 80.0));
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, SUB_texto("Objetos del IPS y gemas de tu mochila (sin lo equipado), se pueden publicar: " + IntToString(n) + " de " + IntToString(n + nNo) + "."));
    jCol = JsonArrayInsert(jCol, NuiList(jT, NuiBind("n"), 30.0, TRUE, NUI_SCROLLBARS_Y));
    int nTok = SUB_abrirVentana(oPJ, SUB_V_INV, "¿Qué quieres publicar?", jCol, 560.0, 460.0);
    NuiSetBind(oPJ, nTok, "n", JsonInt(n + nNo));
    NuiSetBind(oPJ, nTok, "nom", jNom);
    NuiSetBind(oPJ, nTok, "ok", jOk);
    WriteTimestampedLogEntry("SUBASTA inventario de " + GetName(oPJ, TRUE) + ": " + IntToString(n) + " vendibles, " + IntToString(nNo) + " no");
}

// (12/2026) las subastas duran 1, 3 o 7 dias; 30 solo se ofrece en compra directa
json SUB_opcionesDias(int nTipo);
json SUB_opcionesDias(int nTipo)
{
    json j = SUB_entrada(SUB_entrada(SUB_entrada(JsonArray(), "1 día", 1), "3 días", 3), "7 días", 7);
    if (nTipo == SUB_DIRECTA)
        j = SUB_entrada(j, "30 días", 30);
    return j;
}

void SUB_abrirPublicar(object oPJ, object oItem);
void SUB_abrirPublicar(object oPJ, object oItem)
{
    string sMotivo = SUB_motivo(oPJ, oItem);
    if (sMotivo != "")
    {
        SendMessageToPC(oPJ, sMotivo);
        return;
    }
    SetLocalObject(oPJ, "SUBitem", oItem);
    int nValor = CIB_getItemGenuineGoldValue(oItem);
    string sCiudad = GetLocalString(oPJ, "SUBciudad");

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiWidth(SUB_texto("Valor de mercado sugerido: " + IntToString(nValor)), 380.0));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiWidth(NuiCombo(SUB_entrada(SUB_entrada(JsonArray(), "Compra directa", 0), "Subasta", 1), NuiBind("tipo")), 220.0), 32.0));
    jCol = JsonArrayInsert(jCol, NuiWidth(SUB_texto("Precio (o puja inicial en subasta):"), 380.0));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiWidth(NuiTextEdit(JsonString("Precio"), NuiBind("precio"), 9, FALSE), 220.0), 32.0));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiWidth(NuiCombo(NuiBind("opdias"), NuiBind("dias")), 220.0), 32.0));
    jCol = JsonArrayInsert(jCol, NuiWidth(SUB_texto("Cobras en " + SUB_nombreCiudad(sCiudad) + ", menos " + IntToString(SUB_comision(sCiudad)) + " % de impuesto."), 380.0));
    jCol = JsonArrayInsert(jCol, SUB_boton("Publicar", "s_publicar", 160.0));
    int nTok = SUB_abrirVentana(oPJ, SUB_V_PUB, GetName(oItem), jCol, 420.0, 360.0);
    NuiSetBind(oPJ, nTok, "tipo", JsonInt(SUB_DIRECTA));
    NuiSetBind(oPJ, nTok, "precio", JsonString(IntToString(nValor)));
    NuiSetBind(oPJ, nTok, "opdias", SUB_opcionesDias(SUB_DIRECTA));
    NuiSetBind(oPJ, nTok, "dias", JsonInt(3));
    NuiSetBindWatch(oPJ, nTok, "tipo", TRUE);
}

int SUB_cerca(object oPJ);
int SUB_cerca(object oPJ)
{
    object oTablon = GetLocalObject(oPJ, "SUBtablon");
    return GetIsObjectValid(oTablon) && GetArea(oTablon) == GetArea(oPJ) && GetDistanceBetween(oPJ, oTablon) < 10.0;
}

void SUB_onNui();
void SUB_onNui()
{
    object oPJ = NuiGetEventPlayer();
    int nTok = NuiGetEventWindow();
    string sVentana = NuiGetWindowId(oPJ, nTok);
    if (GetStringLeft(sVentana, 4) != "sub_" || GetIsDM(oPJ))
        return;
    if (sVentana == SUB_V_PUB && NuiGetEventType() == "watch" && NuiGetEventElement() == "tipo")
    {
        int nTipo = JsonGetInt(NuiGetBind(oPJ, nTok, "tipo"));
        NuiSetBind(oPJ, nTok, "opdias", SUB_opcionesDias(nTipo));
        if (nTipo != SUB_DIRECTA && JsonGetInt(NuiGetBind(oPJ, nTok, "dias")) == 30)
            NuiSetBind(oPJ, nTok, "dias", JsonInt(7));
        return;
    }
    if (sVentana == SUB_V_VER && NuiGetEventType() == "watch" && NuiGetEventElement() == "oferta")
    {
        SUB_previaCompra(oPJ, nTok);
        return;
    }
    if (NuiGetEventType() != "click")
        return;
    string sElem = NuiGetEventElement();
    int nFila = NuiGetEventArrayIndex();
    string sCiudad = GetLocalString(oPJ, "SUBciudad");
    if (!SUB_cerca(oPJ))
    {
        SendMessageToPC(oPJ, "Tienes que estar junto al tablón de subastas.");
        NuiDestroy(oPJ, nTok);
        return;
    }

    if (sElem == "s_buscar" || sElem == "s_mias")
    {
        SetLocalString(oPJ, "SUBf_txt", JsonGetString(NuiGetBind(oPJ, nTok, "txt")));
        SetLocalInt(oPJ, "SUBf_cat", JsonGetInt(NuiGetBind(oPJ, nTok, "cat")));
        SetLocalInt(oPJ, "SUBf_tipo", JsonGetInt(NuiGetBind(oPJ, nTok, "tipo")));
        SetLocalInt(oPJ, "SUBf_prop", JsonGetInt(NuiGetBind(oPJ, nTok, "prop")));
        SetLocalInt(oPJ, "SUBf_orden", JsonGetInt(NuiGetBind(oPJ, nTok, "orden")));
        if (sElem == "s_mias")
        {
            SetLocalInt(oPJ, "SUBf_mias", !GetLocalInt(oPJ, "SUBf_mias"));
            SUB_abrirLista(oPJ);
        }
        else
            SUB_refrescar(oPJ, nTok);
    }
    else if (sElem == "s_ver")
        SUB_abrirDetalle(oPJ, JsonGetInt(JsonArrayGet(GetLocalJson(oPJ, "SUBids"), nFila)));
    else if (sElem == "s_inv")
        SUB_abrirInventario(oPJ);
    else if (sElem == "s_retirar")
    {
        SUB_retirarEntregas(oPJ, sCiudad);
        SUB_abrirLista(oPJ);
    }
    else if (sElem == "s_elegir")
    {
        NuiDestroy(oPJ, nTok);
        SUB_abrirPublicar(oPJ, GetLocalObject(oPJ, "SUBinv" + IntToString(nFila)));
    }
    else if (sElem == "s_publicar")
    {
        string s = SUB_publicar(oPJ, GetLocalObject(oPJ, "SUBitem"), JsonGetInt(NuiGetBind(oPJ, nTok, "tipo")),
            StringToInt(JsonGetString(NuiGetBind(oPJ, nTok, "precio"))), JsonGetInt(NuiGetBind(oPJ, nTok, "dias")), sCiudad);
        SendMessageToPC(oPJ, s == "" ? "Publicado." : s);
        if (s == "")
        {
            NuiDestroy(oPJ, nTok);
            DelayCommand(0.5, SUB_abrirLista(oPJ));
        }
    }
    else if (sElem == "s_comprar")
    {
        string s = SUB_comprar(oPJ, GetLocalInt(oPJ, "SUBver"), StringToInt(JsonGetString(NuiGetBind(oPJ, nTok, "oferta"))));
        SendMessageToPC(oPJ, s);
        NuiDestroy(oPJ, nTok);
        DelayCommand(1.5, SUB_abrirLista(oPJ));
    }
    else if (sElem == "s_quitar")
    {
        SendMessageToPC(oPJ, SUB_retirar(oPJ, GetLocalInt(oPJ, "SUBver"), sCiudad));
        NuiDestroy(oPJ, nTok);
        DelayCommand(0.5, SUB_abrirLista(oPJ));
    }
}
