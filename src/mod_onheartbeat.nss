//////////////////////////////////////////////////////////////////////////////
// Evento OnHeartBeat
//

void main()
{
    ExecuteScript("kpb_onheartbeat", OBJECT_SELF);
    ExecuteScript("rdo_presencia", OBJECT_SELF); // (12/2026) jugadores conectados, para el actualizador
    ExecuteScript("rdo_autotest", OBJECT_SELF); // (12/2026) si el server deja de aplicar efectos, reinicia
}
