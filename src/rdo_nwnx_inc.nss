/************************ NWNX en Reinos del Ocaso (DESACTIVADO) **********************
Autor: Claude para Reinos del Ocaso (12/2026).
NWNX esta DESACTIVADO: nwnxee/unified crashea al arrancar bajo qemu-user (servidor ARM) y, sin el plugin, las llamadas
NWNXCall ensucian el log. Por eso aqui todo el codigo que llama a NWNX esta comentado (marcas "// NWNX:") y las funciones
devuelven FALSE / no hacen nada: quien las usa (rs_vida_inc: Constitucion en la piel; qst_inc: puntos de golpe temporales)
sigue con su metodo de respaldo.

PARA REACTIVARLO (cuando haya un nwserver ARM nativo con el arreglo del char con signo, o un servidor x86-64 real):
  1. terraform/servidor-nwn/compose.yml: image nwnxee/unified:build<version de nwserver> y NWNX_CREATURE_SKIP: "n".
  2. En este archivo: descomentar los #include y los bloques "// NWNX:" y borrar los "return FALSE;" / cuerpos vacios.
  Los includes nwnx_core.nss y nwnx_creature.nss siguen en src/ (commit 4674a24f de nwnxee/unified).
*********************************************************************************/

// NWNX: #include "nwnx_core"
// NWNX: #include "nwnx_creature"

// TRUE si NWNX y su plugin Creature estan cargados. Se pregunta una vez y se guarda en el modulo.
int RDO_nwnxCreature();
int RDO_nwnxCreature() {
    return FALSE;
    // NWNX: object oMod = GetModule();
    // NWNX: int n = GetLocalInt( oMod, "RDOnwnxCre" );
    // NWNX: if( n == 0 ) {
    // NWNX:     n = NWNX_Core_PluginExists( "NWNX_Creature" ) ? 1 : 2;
    // NWNX:     SetLocalInt( oMod, "RDOnwnxCre", n );
    // NWNX:     WriteTimestampedLogEntry( n == 1 ? "RDO: NWNX Creature disponible." : "RDO: NWNX Creature NO disponible; se usan los metodos de respaldo." );
    // NWNX: }
    // NWNX: return n == 1;
}

// Cambia la vida maxima en nDelta (positivo o negativo) moviendo la vida de los niveles; cada nivel conserva al menos 1.
// Los aumentos van al nivel 1; las reducciones se reparten de abajo hacia arriba.
void RDO_vidaCambiar( object oCriatura, int nDelta );
void RDO_vidaCambiar( object oCriatura, int nDelta ) {
    return;
    // NWNX: if( nDelta > 0 ) {
    // NWNX:     NWNX_Creature_SetMaxHitPointsByLevel( oCriatura, 1, NWNX_Creature_GetMaxHitPointsByLevel( oCriatura, 1 ) + nDelta );
    // NWNX:     return;
    // NWNX: }
    // NWNX: int nPorQuitar = -nDelta;
    // NWNX: int nHD = GetHitDice( oCriatura );
    // NWNX: int i;
    // NWNX: for( i = 1; i <= nHD && nPorQuitar > 0; i++ ) {
    // NWNX:     int nActual = NWNX_Creature_GetMaxHitPointsByLevel( oCriatura, i );
    // NWNX:     int nQuitar = nActual - 1;
    // NWNX:     if( nQuitar > nPorQuitar )
    // NWNX:         nQuitar = nPorQuitar;
    // NWNX:     if( nQuitar > 0 ) {
    // NWNX:         NWNX_Creature_SetMaxHitPointsByLevel( oCriatura, i, nActual - nQuitar );
    // NWNX:         nPorQuitar -= nQuitar;
    // NWNX:     }
    // NWNX: }
}
