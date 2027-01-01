// rdo_tocar - Actuación en una taberna (12/2026). OBJECT_SELF = el PJ que usó el instrumento (mod_onactivate).
// Una vez cada 24 horas reales por taberna y personaje. La actuación dura 2 minutos con público (mercenarios
// del nivel del bardo, hasta 14) que escucha sin opinar. Al terminar, d20 + Interpretar, oculta:
// menos de 10 abucheos; por cada punto por encima de 10, 1d100 de oro de propinas; además, fama igual al oro que pase de 500, hasta llegar a fama de nivel 5.
// Si el bardo se mueve, pelea, lanza conjuros, descansa o se va, lo abuchean, se van y no cobra (ni se gasta la espera).
// Si alguien usa un instrumento mientras otro actúa, puede proponerle un dueto o un duelo (rdo_tocar_inc).
// En modo de prueba (/prueba) no hay espera y se muestra la tirada.
#include "rdo_tocar_inc"

void main() {
    object pc = OBJECT_SELF;
    string sNo = TOC_impedimento( pc );
    if( sNo != "" ) {
        FloatingTextStringOnCreature( sNo, pc, FALSE );
        return;
    }
    object lider = TOC_actuando( pc );
    if( GetIsObjectValid( lider ) ) {
        object o = GetFirstPC();
        while( GetIsObjectValid( o ) ) {
            if( GetLocalObject( o, "TOClider" ) == lider && GetLocalInt( o, "TOChasta" ) > QST_ahora() ) {
                FloatingTextStringOnCreature( "Ya hay dos tocando; espera a que terminen.", pc, FALSE );
                return;
            }
            o = GetNextPC();
        }
        TOC_ventanaOfrece( pc, lider );
        return;
    }
    FloatingTextStringOnCreature( "Empiezas a tocar.", pc, FALSE );
    TOC_empezar( pc, OBJECT_INVALID, TOC_SOLO, 0 );
}
