//::///////////////////////////////////////////////
//:: PRC Spellbook NUI View
//:: prc_nui_sb_view
//:://////////////////////////////////////////////
/*
    This is the NUI view for the PRC Spellbook
*/
//:://////////////////////////////////////////////
//:: Created By: Rakiov
//:: Created On: 24.05.2005
//:://////////////////////////////////////////////

//#include "nw_inc_nui_insp"
#include "prc_nui_sb_inc"
#include "rdo_libro_inc"
#include "prc_nui_consts"

//
// CreateSpellBookClassButtons
// Gets the list of classes that have Spells, "Spells" and /Spells/ the player has
// that are allowed to use the NUI Spellbook.
//
// Returns:
//   json NuiRow the list of class buttons allowed to use the NUI Spellbook
//
json CreateSpellBookClassButtons();

//
// CreateSpellbookSpellButtons
// Creates the NUI buttons for the spells a player knows in the specified class
// and circle provided.
//
// Arguments:
//   nClass int the class currently being checked for spells
//   circle int the circle level of the spells we want to check for
//
// Returns:
//   json:Array<NuiRow> the list of NuiRows of spells we have memorized
//
json CreateSpellbookSpellButtons(int nClass, int circle);

//
// CreateSpellbookSpellButtons
// Creates the buttons for what circles the class is allowed to cast in
// ranging from Cantrips to 9th circle or equivalent for classes that don't have
// a concept of spell circles, like ToB and Psionics
//
// Arguments:
//   nClass int the class id this is being constructed for.
//
// Returns:
//   json NuiRow the level at which the caster can or does know as buttons
//
json CreateSpellbookCircleButtons(int nClass);

json CreateSpellButton(int nClass, string sFile, int spellbookId);
json CreateGroupedSpellButtons(int nClass);
json CreateResizeButton(int bActivo);

//
// CreateMetaMagicFeatButtons
// Takes a class and creates the appropriate meta feat buttons it can use or
// possibly use.
//
// Arguments:
//   nClass:int the ClassID we are checking
//
// Returns:
//   json:Array<NuiRow> the list of meta feats the class can use. Can return an
//     empty JsonArray if no meta feats are allowed for the class.
//
json CreateMetaMagicFeatButtons(int nClass);

//
// CreateMetaFeatButtonRow
// a helper function for CreateMetaMagicFeatButtons that takes a list of featIds
// and creates buttons for them.
//
// Arguments:
//   featList:json:Array<int> the list of featIDs to render
//
// Returns:
//   json:Array<NuiButtons> the row of buttons rendered for the FeatIDs.
//
json CreateMetaFeatButtonRow(json spellList);

void main()
{
    // (12/2026) "solo el cuerpo": reacomoda o refresca la ventana abierta sin volver a crearla (nunca la abre)
    int bSoloCuerpo = GetLocalInt(OBJECT_SELF, "RDOLibroCuerpo");
    DeleteLocalInt(OBJECT_SELF, "RDOLibroCuerpo");

    // look for existing window and destroy
    int nPreviousToken = NuiFindWindow(OBJECT_SELF, PRC_SPELLBOOK_NUI_WINDOW_ID);
    if (bSoloCuerpo && nPreviousToken == 0)
        return;
    if(nPreviousToken != 0 && !bSoloCuerpo)
    {
        NuiDestroy(OBJECT_SELF, nPreviousToken);
    }

    // (12/2026) sin clases con libro propio no se abre una ventana vacia
    if (JsonGetLength(RDO_libroClases(OBJECT_SELF)) == 0)
    {
        SendMessageToPC(OBJECT_SELF, "No tenés conjuros para mostrar en el libro.");
        return;
    }

    RDO_libroCargar(OBJECT_SELF); // (12/2026) posicion, tamaño y "agrupar" guardados

    json jRoot = JsonArray();
    json jRow = CreateSpellBookClassButtons();

    // (12/2026) a la derecha de las clases, la casilla para ver todos los niveles juntos
    jRow = JsonObjectSet(jRow, "children", JsonArrayInsert(JsonObjectGet(jRow, "children"),
        NuiHeight(NuiWidth(NuiId(NuiCheck(JsonString("Expandir niveles"), NuiBind("rdo_agr")), "rdo_agr"), 160.0f), 32.0f)));
    jRoot = JsonArrayInsert(jRoot, jRow);
    int bAgrupar = GetLocalInt(OBJECT_SELF, RDO_LIBRO_AGRUPAR);
    json jLista = JsonArray();

    int selectedClassId = GetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CLASSID_VAR);

    // GetLocalInt returns 0 if not set, which is Barb class which conveniently doesn't have spells :)
    // if there was no selected class then there is nothing to render
    if (RDO_libroEsMotor(OBJECT_SELF, selectedClassId))
    {
        json jPartes = RDO_libroFilas(OBJECT_SELF, selectedClassId, jRoot); // (12/2026) clases con libro del juego
        jRoot = JsonArrayGet(jPartes, 0);
        jLista = JsonArrayGet(jPartes, 1);
    }
    else if (selectedClassId != CLASS_TYPE_BARBARIAN)
    {
        // create the metamagic/metapsionic/metamystery/sudden buttons if applicable
        // suddens are on their own row so its possible we can have 2 NuiRows in the list
        jRow = CreateMetaMagicFeatButtons(selectedClassId);
        int k;
        for(k = 0; k < JsonGetLength(jRow); k++)
        {
            jRoot = JsonArrayInsert(jRoot, JsonArrayGet(jRow, k));
        }

        if (bAgrupar && selectedClassId != CLASS_TYPE_BINDER)
        {
            jLista = CreateGroupedSpellButtons(selectedClassId);
        }
        else
        {
            // create the spell/feat circle buttons for the class (most use 0-9, but
            // ToB uses something similar that ranges from 1-9 and Invokers essentially
            // go 1-4 as examples
            jRow = CreateSpellbookCircleButtons(selectedClassId);
            jRoot = JsonArrayInsert(jRoot, jRow);

            // Get the currently selected circle's spell buttons
            int currentCircle = GetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR);
            jLista = CreateSpellbookSpellButtons(selectedClassId, currentCircle);
        }
    }

    // (12/2026) todo se acomoda al tamaño de la ventana; abajo a la derecha, el boton para cambiarlo
    json jGeo = GetLocalJson(OBJECT_SELF, PRC_SPELLBOOK_NUI_GEOMETRY_VAR);
    float fAncho = jGeo == JsonNull() ? 489.0f : JsonGetFloat(JsonObjectGet(jGeo, "w"));
    float fAlto = jGeo == JsonNull() ? 420.0f : JsonGetFloat(JsonObjectGet(jGeo, "h"));
    fAncho = fAncho < 180.0f ? 180.0f : fAncho;
    fAlto = fAlto < 160.0f ? 160.0f : fAlto;
    SetLocalInt(OBJECT_SELF, "RDOLibroW", FloatToInt(fAncho));
    SetLocalInt(OBJECT_SELF, "RDOLibroH", FloatToInt(fAlto));

    int i;
    for (i = 0; i < JsonGetLength(jLista); i++)
        jRoot = JsonArrayInsert(jRoot, JsonArrayGet(jLista, i));
    jRoot = RDO_libroAjustar(jRoot, fAncho, fAlto);
    int bTamano = GetLocalInt(OBJECT_SELF, RDO_LIBRO_TAMANO);
    json jAbajo = JsonArrayInsert(JsonArray(), NuiSpacer());
    jAbajo = JsonArrayInsert(jAbajo, CreateResizeButton(bTamano));
    jRoot = JsonArrayInsert(jRoot, NuiHeight(NuiRow(jAbajo), 28.0));

    jRoot = NuiCol(jRoot);
    if (bSoloCuerpo)
    {
        NuiSetGroupLayout(OBJECT_SELF, nPreviousToken, "rdo_cuerpo", jRoot);
        return;
    }
    // el cuerpo va en un grupo para poder cambiarlo con la ventana abierta (barra solo si ni achicando entra)
    jRoot = NuiCol(JsonArrayInsert(JsonArray(), NuiId(NuiGroup(jRoot, FALSE, NUI_SCROLLBARS_AUTO), "rdo_cuerpo")));

    string title = "Libro de conjuros";

    if (selectedClassId != CLASS_TYPE_BARBARIAN)
        title = title + ": " + GetStringByStrRef(StringToInt(Get2DACache("classes", "Name", selectedClassId)));

    // This is the main window with jRoot as the main pane.  It includes titles and parameters (more on those later)
    json nui = NuiWindow(jRoot, JsonString(title), NuiBind("geometry"), NuiBind("resizable"), NuiBind("collapsed"), NuiBind("closable"), NuiBind("transparent"), NuiBind("border"),JSON_NULL,JSON_NULL, NuiBind("edgeConstraint"));

    // finally create it and it'll return us a non-zero token.
    int nToken = NuiCreate(OBJECT_SELF, nui, PRC_SPELLBOOK_NUI_WINDOW_ID);

    // get the geometry of the window in case we opened this before and have a
    // preference for location
    json geometry = GetLocalJson(OBJECT_SELF, PRC_SPELLBOOK_NUI_GEOMETRY_VAR);
    
    // Default to put this near the middle and let the person adjust its location
    if (geometry == JsonNull())
    {
        geometry = NuiRect(-1.0f,-1.0f, 489.0f, 420.0f);
    }
    else
    {
        float x = JsonGetFloat(JsonObjectGet(geometry, "x"));
        float y = JsonGetFloat(JsonObjectGet(geometry, "y"));
        float w = JsonGetFloat(JsonObjectGet(geometry, "w"));
        float h = JsonGetFloat(JsonObjectGet(geometry, "h"));
        geometry = NuiRect(x, y, w < 180.0f ? 180.0f : w, h < 160.0f ? 160.0f : h);
    }

    float QUICKBAR_HEIGHT_ESTIMATE = 40.0f;
	float CHAT_BAR_ESTIMATE = 20.0f;
    float MIN_BOTTOM_PADDING = 10.0f;
	
	int uiScale = GetPlayerDeviceProperty(OBJECT_SELF, PLAYER_DEVICE_PROPERTY_GUI_SCALE); 
    float scale = IntToFloat(uiScale) / 100.0f; 

    float bottomSize = QUICKBAR_HEIGHT_ESTIMATE * scale + CHAT_BAR_ESTIMATE * scale + MIN_BOTTOM_PADDING;
	float screenW = IntToFloat(GetPlayerDeviceProperty(OBJECT_SELF, PLAYER_DEVICE_PROPERTY_GUI_WIDTH));
    float screenH = IntToFloat(GetPlayerDeviceProperty(OBJECT_SELF, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT));
	
    json edgeConstraint = NuiRect(0.0f,0.0f, 0.0f, bottomSize);
	
	//json edgeConstraint = NuiRect(0.0f, 0.0f, 0.0f, 0.0f);
    // Set the binds to their default values
    NuiSetBind(OBJECT_SELF, nToken, "geometry", geometry);
    NuiSetBind(OBJECT_SELF, nToken, "collapsed", JsonBool(FALSE));
    NuiSetBind(OBJECT_SELF, nToken, "resizable", JsonBool(bTamano));
    NuiSetBind(OBJECT_SELF, nToken, "closable", JsonBool(TRUE));
    NuiSetBind(OBJECT_SELF, nToken, "transparent", JsonBool(!bTamano));
    NuiSetBind(OBJECT_SELF, nToken, "border", JsonBool(bTamano));
    NuiSetBind(OBJECT_SELF, nToken, "rdo_agr", JsonBool(bAgrupar));
    NuiSetBindWatch(OBJECT_SELF, nToken, "rdo_agr", TRUE);		
	NuiSetBind(OBJECT_SELF, nToken, "edgeConstraint", edgeConstraint);		      
	
    NuiSetBindWatch(OBJECT_SELF, nToken, "geometry", TRUE);
}

json CreateSpellBookClassButtons()
{
    json jRow = JsonArray();
    // Get all the Classes that can use the NUI Spellbook
    json classList = RDO_libroClases(OBJECT_SELF);

    // if we have selected a class already due to re-rendering, we need to disable
    // the button for it.
    int selectedClassId = GetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CLASSID_VAR);

    int i;
    for (i = 0; i < JsonGetLength(classList); i++)
    {
        int classId = JsonGetInt(JsonArrayGet(classList, i));

        // if the selected class doen't exist, automatically use the first class allowed
        if (selectedClassId == 0)
        {
            selectedClassId = classId;
            SetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CLASSID_VAR, selectedClassId);
        }
        float width = 32.0f;
        float height = 32.0f;
        // Get the class icon from the classes.2da
        json jClassButton = NuiId(NuiButtonImage(JsonString(Get2DACache("classes", "Icon", classId))), PRC_SPELLBOOK_NUI_CLASS_BUTTON_BASEID + IntToString(classId));
        if (classId != selectedClassId)
            jClassButton = GreyOutButton(jClassButton, width, height);
        jClassButton = NuiWidth(jClassButton, width);
        jClassButton = NuiHeight(jClassButton, height);
        // Get the class name from the classes.2da and set it to the tooltip
        jClassButton = NuiTooltip(jClassButton, JsonString(GetStringByStrRef(StringToInt(Get2DACache("classes", "Name", classId)))));

        jRow = JsonArrayInsert(jRow, jClassButton);
    }

    jRow = NuiRow(jRow);

    return jRow;
}

json CreateSpellbookCircleButtons(int nClass)
{
    json jRow = JsonArray();
    int i;
    // Get the current selected circle and the class caster level.
    int currentCircle = GetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR);
    int casterLevel = GetCasterLevelByClass(nClass, OBJECT_SELF);

    // Get what the lowest level of a circle is for the class (some start at 1,
    // some start higher, some start at cantrips)
    int minSpellLevel = GetMinSpellLevel(nClass);

    if (minSpellLevel >= 0)
    {

        // Get what the max circle the class can reach at is
        int totalMaxSpellLevel = GetMaxSpellLevel(nClass);

        // if the current circle is less than the minimum level (possibly due to
        // switching classes) then set it to that.
        if (currentCircle < minSpellLevel)
        {
            currentCircle = minSpellLevel;
            SetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR, currentCircle);
        }

        // conversily if it is higher than the max the class has (possibly due to
        // switching classes) then set it to that.
        if (currentCircle > totalMaxSpellLevel)
        {
            currentCircle = totalMaxSpellLevel;
            SetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR, currentCircle);
        }

        for (i = minSpellLevel; i <= totalMaxSpellLevel; i++)
        {
            json enabled;
            json jButton = NuiId(NuiButtonImage(JsonString(GetSpellLevelIcon(i))), PRC_SPELLBOOK_NUI_CIRCLE_BUTTON_BASEID + IntToString(i));
            float width = 42.0f;
            float height = 42.0f;
            jButton = NuiWidth(jButton, width);
            jButton = NuiHeight(jButton, height);
            jButton = NuiTooltip(jButton, JsonString(GetSpellLevelToolTip(i)));

            // if the current circle is selected or if the person can't cast at
            // that circle yet then disable the button.

            if (i != currentCircle)
                jButton = GreyOutButton(jButton, width, height);


            jRow = JsonArrayInsert(jRow, jButton);
        }
    }

    jRow = NuiRow(jRow);

    return jRow;
}

json CreateSpellButton(int nClass, string sFile, int spellbookId)
{
    int featId;
    int spellId;
    // Binders don't have a spellbook, so spellbookId is actually SpellID
    if (nClass == CLASS_TYPE_BINDER)
    {
        spellId = spellbookId;
        featId = StringToInt(Get2DACache("spells", "FeatID", spellId));
    }
    else
    {
        spellId = StringToInt(Get2DACache(sFile, "SpellID", spellbookId));
        featId = StringToInt(Get2DACache(sFile, "FeatID", spellbookId));
    }

    json jSpellButton = NuiId(NuiButtonImage(GetSpellIcon(spellId, featId, nClass)), PRC_SPELLBOOK_NUI_SPELL_BUTTON_BASEID + IntToString(spellbookId));
    jSpellButton = NuiWidth(jSpellButton, 38.0f);
    jSpellButton = NuiHeight(jSpellButton, 38.0f);

    // the RealSpellID has the accurate descriptions for the spells/abilities
    int realSpellId = StringToInt(Get2DACache(sFile, "RealSpellID", spellbookId));
    return NuiTooltip(jSpellButton, JsonString(GetSpellName(spellId, realSpellId, featId, nClass)));
}

// (12/2026) todos los niveles uno abajo del otro. El 2da se recorre una sola vez (limite de instrucciones).
json CreateGroupedSpellButtons(int nClass)
{
    string sFile = GetClassSpellbookFile(nClass);
    json jPorNivel = JsonObject();
    int total = Get2DARowCount(sFile);
    int i;
    for (i = 0; i < total; i++)
    {
        int spellId = StringToInt(Get2DACache(sFile, "SpellID", i));
        string sLevel = Get2DACache("spells", "Innate", spellId);
        if (sLevel == "" || !ShouldAddSpell(nClass, spellId, OBJECT_SELF) || !IsSpellKnown(OBJECT_SELF, nClass, spellId))
            continue;
        json jNivel = JsonObjectGet(jPorNivel, sLevel);
        if (jNivel == JsonNull())
            jNivel = JsonArray();
        jPorNivel = JsonObjectSet(jPorNivel, sLevel, JsonArrayInsert(jNivel, JsonInt(i)));
    }

    json jRows = JsonArray();
    int rowLimit = RDO_libroPorFila(OBJECT_SELF);
    int level;
    for (level = 0; level <= 9; level++)
    {
        json jNivel = JsonObjectGet(jPorNivel, IntToString(level));
        if (jNivel == JsonNull())
            continue;
        jRows = JsonArrayInsert(jRows, RDO_libroTitulo(GetSpellLevelToolTip(level)));
        json tempRow = JsonArray();
        for (i = 0; i < JsonGetLength(jNivel); i++)
        {
            tempRow = JsonArrayInsert(tempRow, CreateSpellButton(nClass, sFile, JsonGetInt(JsonArrayGet(jNivel, i))));
            if (JsonGetLength(tempRow) >= rowLimit)
            {
                jRows = JsonArrayInsert(jRows, NuiRow(tempRow));
                tempRow = JsonArray();
            }
        }
        if (JsonGetLength(tempRow) > 0)
            jRows = JsonArrayInsert(jRows, NuiRow(tempRow));
    }
    return jRows;
}

// (12/2026) icono de flecha diagonal: activa o desactiva el cambio de tamaño
json CreateResizeButton(int bActivo)
{
    // flecha hacia abajo y a la derecha, sin marco ni fondo: dibujada sobre un rotulo vacio (tambien recibe el click)
    json jColor = bActivo ? NuiColor(255, 210, 80) : NuiColor(230, 230, 230, 150);
    json jTrazos = JsonArray();
    jTrazos = JsonArrayInsert(jTrazos, NuiDrawListPolyLine(JsonBool(TRUE), jColor, JsonBool(FALSE), JsonFloat(2.0f),
        JsonParse("[4.0,4.0,19.0,19.0]")));
    jTrazos = JsonArrayInsert(jTrazos, NuiDrawListPolyLine(JsonBool(TRUE), jColor, JsonBool(FALSE), JsonFloat(2.0f),
        JsonParse("[19.0,8.0,19.0,19.0,8.0,19.0]")));
    json jButton = NuiId(NuiLabel(JsonString(""), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)), "rdo_tam");
    jButton = NuiDrawList(jButton, JsonBool(FALSE), jTrazos);
    jButton = NuiWidth(NuiHeight(jButton, 24.0f), 24.0f);
    return NuiTooltip(jButton, JsonString(bActivo ? "Fijar el tamaño" :
        "Cambiar el tamaño: arrastrá la esquina de abajo a la derecha y volvé a tocar acá"));
}

json CreateSpellbookSpellButtons(int nClass, int circle)
{
    json jRows = JsonArray();

    // we only want to get spells at the currently selected circle.
    int currentCircle = GetLocalInt(OBJECT_SELF, PRC_SPELLBOOK_SELECTED_CIRCLE_VAR);
    json spellListAtCircle = GetSpellListForCircle(OBJECT_SELF, nClass, currentCircle);
    string sFile = GetClassSpellbookFile(nClass);

    // how many buttons a row can have before we have to make a new row.
    int rowLimit = RDO_libroPorFila(OBJECT_SELF); // (12/2026) segun el ancho de la ventana

    json tempRow = JsonArray();
    int i;
    for (i = 0; i < JsonGetLength(spellListAtCircle); i++)
    {
        json jSpellButton = CreateSpellButton(nClass, sFile, JsonGetInt(JsonArrayGet(spellListAtCircle, i)));

        // if the row limit has been reached, make a new row
        tempRow = JsonArrayInsert(tempRow, jSpellButton);
        if (JsonGetLength(tempRow) >= rowLimit)
        {
            tempRow = NuiRow(tempRow);
            jRows = JsonArrayInsert(jRows, tempRow);
            tempRow = JsonArray();
        }
    }

    // if the row was cut short (a remainder) then we finish the row and add it
    // to the list
    if (JsonGetLength(tempRow) > 0)
    {
        tempRow = NuiRow(tempRow);
        jRows = JsonArrayInsert(jRows, tempRow);
    }

    return jRows;
}


json CreateMetaMagicFeatButtons(int nClass)
{
    json jRows = JsonArray();
    json currentRow = JsonArray();

    // if an invoker, add the invoker shapes and essences as its own row of buttons
    if (nClass == CLASS_TYPE_WARLOCK
        || nClass == CLASS_TYPE_DRAGONFIRE_ADEPT
        || nClass == CLASS_TYPE_DRAGON_SHAMAN)
    {
        currentRow = CreateMetaFeatButtonRow(GetInvokerShapeSpellList(nClass));

        if (JsonGetLength(currentRow) > 0)
        {
            currentRow = NuiRow(currentRow);
            jRows = JsonArrayInsert(jRows, currentRow);
        }

        currentRow = CreateMetaFeatButtonRow(GetInvokerEssenceSpellList(nClass));

        if (JsonGetLength(currentRow) > 0)
        {
            currentRow = NuiRow(currentRow);
            jRows = JsonArrayInsert(jRows, currentRow);
        }
    }

    // if a ToB class, add its stances as its own row of buttons
    if (nClass == CLASS_TYPE_WARBLADE
        || nClass == CLASS_TYPE_CRUSADER
        || nClass == CLASS_TYPE_SWORDSAGE)
    {
        currentRow = CreateMetaFeatButtonRow(GetToBStanceSpellList(nClass));

        if (JsonGetLength(currentRow) > 0)
        {
            currentRow = NuiRow(currentRow);
            jRows = JsonArrayInsert(jRows, currentRow);
        }
    }

    currentRow = JsonArray();

    // check to see if the class can use any particular meta feats
    if (CanClassUseMetamagicFeats(nClass))
        currentRow = CreateMetaFeatButtonRow(GetMetaMagicFeatList());
    else if (CanClassUseMetaPsionicFeats(nClass))
        currentRow = CreateMetaFeatButtonRow(GetMetaPsionicFeatList());
    else if (CanClassUseMetaMysteryFeats(nClass))
        currentRow = CreateMetaFeatButtonRow(GetMetaMysteryFeatList());

    if (JsonGetLength(currentRow) > 0)
    {
        currentRow = NuiRow(currentRow);
        jRows = JsonArrayInsert(jRows, currentRow);
    }

    // and check to see if the class can use sudden meta feats
    currentRow = JsonArray();
    if (CanClassUseSuddenMetamagicFeats(nClass))
        currentRow = CreateMetaFeatButtonRow(GetSuddenMetaMagicFeatList());

    if (JsonGetLength(currentRow) > 0)
    {
        currentRow = NuiRow(currentRow);
        jRows = JsonArrayInsert(jRows, currentRow);
    }

    return jRows;
}

json CreateMetaFeatButtonRow(json spellList)
{
    json jRow = JsonArray();

    int i;
    for (i = 0; i < JsonGetLength(spellList); i++)
    {
        int spellId = JsonGetInt(JsonArrayGet(spellList, i));
        int featId;
        int masterSpell = StringToInt(Get2DACache("spells", "Master", spellId));
        if (masterSpell)
            featId = StringToInt(Get2DACache("spells", "FeatID", masterSpell));
        else
            featId = StringToInt(Get2DACache("spells", "FeatID", spellId));

        int selectedFeatId = featId;
        if (featId == FEAT_EXTEND_SPELL_ABILITY)
            selectedFeatId = FEAT_EXTEND_SPELL;
        if (featId == FEAT_EMPOWER_SPELL_ABILITY)
            selectedFeatId = FEAT_EMPOWER_SPELL;
        if (featId == FEAT_MAXIMIZE_SPELL_ABILITY)
            selectedFeatId = FEAT_MAXIMIZE_SPELL;
        if (featId == FEAT_QUICKEN_SPELL_ABILITY)
            selectedFeatId = FEAT_QUICKEN_SPELL;
        if (featId == FEAT_STILL_SPELL_ABILITY)
            selectedFeatId = FEAT_STILL_SPELL;

        if (GetHasFeat(selectedFeatId, OBJECT_SELF, TRUE))
        {
            string featName = GetStringByStrRef(StringToInt(Get2DACache("spells", "Name", spellId)));

            json jMetaButton = NuiId(NuiButtonImage(GetSpellIcon(spellId, featId)), PRC_SPELLBOOK_NUI_META_BUTTON_BASEID + IntToString(spellId));
            jMetaButton = NuiWidth(jMetaButton, 32.0f);
            jMetaButton = NuiHeight(jMetaButton, 32.0f);
            jMetaButton = NuiTooltip(jMetaButton, JsonString(featName));

            jRow = JsonArrayInsert(jRow, jMetaButton);
        }
    }

    return jRow;
}

