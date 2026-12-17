// OnDeath de los trolls (12/2026): con la regeneracion activa el troll es inmortal (queda tirado y se levanta,
// ver troll_inc), asi que este evento solo llega con la regeneracion pausada por acido o fuego: es una muerte
// de verdad y se usa el OnDeath normal del modulo (XP, botin, misiones, spawn).
void main() {
    ExecuteScript( "x2_def_ondeath", OBJECT_SELF );
}
