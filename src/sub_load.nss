// Casa de subastas: al cargar el modulo crea las tablas y un tablon junto a cada vendedor de trampas.
#include "sub_inc"

void SUB_crearTablon(string sTagVendedor, string sCiudad);
void SUB_crearTablon(string sTagVendedor, string sCiudad)
{
    object oVendedor = GetObjectByTag(sTagVendedor);
    if (!GetIsObjectValid(oVendedor))
    {
        WriteTimestampedLogEntry("SUBASTA: no esta el vendedor " + sTagVendedor);
        return;
    }
    object oArea = GetArea(oVendedor);
    vector v = GetPosition(oVendedor);
    v.x += 2.5;
    // una sonda deja el punto en suelo caminable
    object oSonda = CreateObject(OBJECT_TYPE_CREATURE, "rata001", Location(oArea, v, GetFacing(oVendedor)), FALSE, "SUB_sonda");
    if (GetIsObjectValid(oSonda))
    {
        v = GetPosition(oSonda);
        DestroyObject(oSonda);
    }
    object oTablon = CreateObject(OBJECT_TYPE_PLACEABLE, "zep_noticebrd001", Location(oArea, v, GetFacing(oVendedor)), FALSE, "SUB_tablon");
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
}

void main()
{
    SUB_tablas();
    DelayCommand(8.0, SUB_crearTablon("Comerciantetrambro", "brosna"));
    DelayCommand(8.0, SUB_crearTablon("Comerciantetram", "benzor"));
    DelayCommand(8.0, SUB_crearTablon("Trommeltrampas", "trommel"));
    DelayCommand(8.0, SUB_crearTablon("Comerciantetramtoba", "tobaro"));
    DelayCommand(8.0, SUB_crearTablon("OrnalTrampas", "ornal"));
    DelayCommand(8.0, SUB_crearTablon("BriaVariadoSeller", "bria"));
}
