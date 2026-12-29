// (12/2026) Nauseado (Cloud of Bewilderment): puede moverse, pero no atacar ni lanzar. No es un efecto mental, asi que
// este intervalo del EffectRunScript corta el ataque o el conjuro tambien a los inmunes al atontamiento. OBJECT_SELF = victima.
void main() {
    int nAccion = GetCurrentAction();
    if( nAccion == ACTION_ATTACKOBJECT || nAccion == ACTION_CASTSPELL || nAccion == ACTION_ITEMCASTSPELL )
        ClearAllActions( TRUE );
}
