// Casa de subastas: al cargar el modulo crea las tablas y un tablon junto a cada vendedor de trampas.
#include "sub_inc"
#include "rdo_traba_inc"

// fDist: distancia al este del vendedor; fGiro: se suma a la orientacion del vendedor.
// fX/fY: punto fijo del area (si se dan, mandan sobre fDist y el vendedor solo indica el area; fGiro es la orientacion).
void SUB_crearTablon(string sTagVendedor, string sCiudad, float fDist = 2.5, float fGiro = 0.0, float fX = 0.0, float fY = 0.0);
void SUB_crearTablon(string sTagVendedor, string sCiudad, float fDist, float fGiro, float fX, float fY)
{
    object oVendedor = GetObjectByTag(sTagVendedor);
    if (!GetIsObjectValid(oVendedor))
    {
        WriteTimestampedLogEntry("SUBASTA: no esta el vendedor " + sTagVendedor);
        return;
    }
    object oArea = GetArea(oVendedor);
    vector v = GetPosition(oVendedor);
    v.x += fDist;
    float fMira = GetFacing(oVendedor) + fGiro;
    if (fMira >= 360.0) fMira -= 360.0;
    if (fMira < 0.0) fMira += 360.0;
    if (fX > 0.0)
    {
        v.x = fX;
        v.y = fY;
        fMira = fGiro;
    }
    // una sonda deja el punto en suelo caminable
    object oSonda = CreateObject(OBJECT_TYPE_CREATURE, "rata001", Location(oArea, v, GetFacing(oVendedor)), FALSE, "SUB_sonda");
    if (GetIsObjectValid(oSonda))
    {
        // (12/2026) la rata es de una faccion hostil: si llegara a sobrevivir, que no ataque
        ChangeToStandardFaction(oSonda, STANDARD_FACTION_COMMONER);
        v = GetPosition(oSonda);
        DestroyObject(oSonda);
    }
    object oTablon = CreateObject(OBJECT_TYPE_PLACEABLE, "zep_noticebrd001", Location(oArea, v, fMira), FALSE, "SUB_tablon");
    if (!GetIsObjectValid(oTablon))
    {
        WriteTimestampedLogEntry("SUBASTA: no se pudo crear el tablon de " + sCiudad);
        return;
    }
    SetName(oTablon, "Tablón de subastas");
    SetDescription(oTablon, "Casa de subastas: publica, compra y puja. El mercado es el mismo en todas las ciudades.");
    SetLocalString(oTablon, "SUBciudad", sCiudad);
    SetPlotFlag(oTablon, TRUE);
    SetUseableFlag(oTablon, TRUE);
    SetEventScript(oTablon, EVENT_SCRIPT_PLACEABLE_ON_USED, "sub_usar");
    RDO_noTrabar(oTablon);
}

void main()
{
    SUB_tablas();
    DelayCommand(8.0, SUB_crearTablon("Comerciantetrambro", "brosna", 1.4, -90.0));  // paralelo a los puestos, hacia la calle
    DelayCommand(8.0, SUB_crearTablon("Comerciantetram", "benzor", 0.0, 180.0, 121.4, 89.4));  // frente al este, hacia la plaza
    DelayCommand(8.0, SUB_crearTablon("Trommeltrampas", "trommel"));
    DelayCommand(8.0, SUB_crearTablon("Comerciantetramtoba", "tobaro", 0.0, 270.0, 85.8, 66.4));  // junto al puesto, hacia la calle
    DelayCommand(8.0, SUB_crearTablon("OrnalTrampas", "ornal"));
    DelayCommand(8.0, SUB_crearTablon("BriaVariadoSeller", "bria"));
}
