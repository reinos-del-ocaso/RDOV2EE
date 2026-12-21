# Habilidades (skills) del modulo y sus renombres

Fuente: `rdo_const_skill.nss` (ids propios), `dmfi_execute.nss` (nombres en espanol de la tirada de DM/jugador), `skills_inc.nss`, `skills_sinergy.nss`, `reglasdelacasa.nss`.
**`skills.2da` y el `.tlk` NO estan en el repo**: los nombres en espanol salen de `dmfi_execute` (casos 51-95). Los de Saber (43-52) y Descifrar son una deduccion: confirmalos con el tlk.
Entrenada = `iTrain` en `dmfi_execute`: sin rangos no se puede tirar.

## Renombres de las habilidades base de NWN (id nativo -> nombre del modulo)
| constante | nombre en el modulo | nota |
|---|---|---|
| `SKILL_DISCIPLINE` | **Sujetar** | **DESHABILITADA**: no se pueden subir rangos. Se da sola: `10 + BAB + mod Fuerza` (`Skills_ajustarDisciplina`) |
| `SKILL_ANIMAL_EMPATHY` | (reemplazada por Trato con Animales) | **DESHABILITADA** |
| `SKILL_PICK_POCKET` | (reemplazada por Juego de Manos) | **DESHABILITADA** |
| `SKILL_PARRY` | Esgrima | |
| `SKILL_PERSUADE` | Diplomacia | |
| `SKILL_LORE` | Saber | |
| `SKILL_TUMBLE` | Piruetas | |
| `SKILL_TAUNT` | Provocar | |
| `SKILL_BLUFF` | Enganar | |
| `SKILL_APPRAISE` | Tasacion | |
| `SKILL_SPELLCRAFT` | Conocimiento de Conjuros | |
| `SKILL_SPOT` | Avistar | |
| `SKILL_SEARCH` | Buscar | |
| `SKILL_LISTEN` | Escuchar | |
| `SKILL_HIDE` | Esconderse | |
| `SKILL_MOVE_SILENTLY` | Moverse Sigilosamente | |
| `SKILL_OPEN_LOCK` | Abrir Cerraduras | |
| `SKILL_DISABLE_TRAP` | Inutilizar Mecanismo | entrenada |
| `SKILL_CRAFT_TRAP` | Fabricar Trampa | |
| `SKILL_CRAFT_WEAPON` | Fabricar Arma | |
| `SKILL_CRAFT_ARMOR` | Fabricar Armadura | |
| `SKILL_USE_MAGIC_DEVICE` | Usar Dispositivo Magico | requiere entrenamiento; regla del clerigo (`RdlC_controlarUMDClerigo`) |
| `SKILL_PERFORM` | Interpretar | |
| `SKILL_INTIMIDATE` | Intimidar | |
| `SKILL_HEAL` | Sanar | |
| `SKILL_CONCENTRATION` | Concentracion | |

## Habilidades propias del modulo (`rdo_const_skill.nss`)
| id | constante | nombre | nota |
|---|---|---|---|
| 27 | `SKILL_JUMP` | Saltar | |
| 28 | `SKILL_BALANCE` | Equilibrio | |
| 29 | `SKILL_CLIMB` | Trepar | |
| 30 | `SKILL_DESCIPHER` | Descifrar (por confirmar) | sin tirada en `dmfi_execute` |
| 31 | `SKILL_DISGUISE` | **Disfrazarse** | entrenada; la usan el kit de disfraz, los guardias, QST y el sistema de nombres |
| 32 | `SKILL_ESCAPE_ARTIST` | Escapismo | |
| 33 | `SKILL_GATHER_INF` | Reunir Informacion | |
| 34 | `SKILL_HANDLE_ANIMAL` | Trato con Animales | reemplaza a Animal Empathy |
| 35 | `SKILL_PROFESSION` | Oficio | |
| 36 | `RDO_SKILL_RIDE` | Cabalgar | el `SKILL_RIDE` original esta comentado |
| 37 | `SKILL_SENSE_MOTIVE` | Averiguar Intenciones | |
| 38 | `SKILL_LANGUAGE` | Hablar un Idioma | tirada comentada en `dmfi_execute` |
| 39 | `SKILL_SURVIVAL` | Supervivencia | |
| 40 | `SKILL_SWIM` | Nadar | |
| 41 | `SKILL_USE_ROPE` | Uso de Cuerdas | |
| 42 | `SKILL_SLEIGHT_OF_HAND` | **Juego de Manos** | entrenada; reemplaza a Pick Pocket |
| 43-52 | `SKILL_LORE_ARCANA`, `_ARCHITECTURE`, `_DUNGEONEERING`, `_GEOGRAPHY`, `_HISTORY`, `_LOCAL`, `_NATURE`, `_NOBILITY`, `_RELIGION`, `_PLANES` | Saber (arcano, arquitectura, mazmorras, geografia, historia, local, naturaleza, nobleza, religion, planos) | `_LOCAL` es el saber que usan guardias y NPC de mision para reconocer al PJ |

## Reglas que tocan las habilidades
- **Deshabilitadas** (`RdlC_chequearSkillsDeshabilitadas`, `reglasdelacasa.nss`): Sujetar, Animal Empathy y Pick Pocket. Si tienen rangos, `ResetLevel` y se pide relogueo.
- **Sujetar automatica**: `Skills_ajustarDisciplina` pone una propiedad `SkillBonus` en la piel (carmour) del PJ; se llama en `mod_onenter`, `mod_onrest` y `reglasdelacasa`.
- **Sinergias** (`skills_sinergy.nss`, +2 con 5 o mas rangos en el origen): Enganar -> Diplomacia, Disfrazarse, Juego de Manos, Intimidar; Descifrar -> UMD; Trato con Animales -> Cabalgar; Saltar -> Piruetas; Saber arcano -> Conocimiento de Conjuros; Saber local -> Reunir Informacion; Saber nobleza y Averiguar Intenciones -> Diplomacia; Conocimiento de Conjuros -> si mismo; Supervivencia -> Saber naturaleza; Piruetas -> Equilibrio y Saltar; UMD -> si mismo. Por area: Saber naturaleza/geografia (aire libre) y mazmorras (subterraneo) -> Supervivencia; Saber arquitectura (no natural) -> Buscar.
- Conocimiento Bardico suma +2 con Saber historia 5+ (`skills_inc.nss`).
- Tiradas de DM/jugador: `dmfi_execute.nss`, casos 41-49 (atributos y salvaciones) y 51-95 (habilidades).
- **Oficio** (`SKILL_PROFESSION`, `oficio_inc.nss`, 12/2026): ingresos por el tiempo transcurrido entre conexiones. Al conectarse (`mod_onenter`, 8 s despues de entrar) el PJ cobra, por cada semana de juego completa (`HoursToSeconds(168)` = 8,4 h reales con 3 min por hora de juego) desde su ultimo cobro, la base `RDO_OFICIO_ORO_RANGO` (25) x rangos base, multiplicada por una tirada de suerte semanal: (d20+19)/20 (de 1,0 a 1,95) y un 20 natural paga el doble; promedio 1,48. La base es el minimo: rango 1 = 500, 5 = 2.500, 10 = 5.000, 20 = 10.000 por semana real, y con suerte hasta el doble. El cobro se limita a `RDO_OFICIO_TOPE` (10.000): lo que sobra se pierde y el mensaje lo avisa ("conectate mas seguido para no perder el extra"). Quien se conecta a diario cobra varias veces y puede superar los 10.000 en la semana real. Sin Sabiduria. Maximo `RDO_OFICIO_SEMANAS_MAX` (2000) semanas por cobro. El tiempo se mide **entre conexiones** (no desde la salida: el tiempo conectado tambien cuenta). La base de campana `rdo_oficio` (tabla `ofi_ultima`, por UUID) guarda hasta donde esta pagado el PJ; al cobrar solo avanza lo pagado (semanas completas), asi la fraccion sobrante queda para el proximo cobro y quien entra y sale seguido no pierde nada. Sin registro, sin rangos o tras mas de 2000 semanas, se reinicia desde ahora. `mod_onleave` no interviene.
- Velocidad del tiempo: `Mod_MinPerHour` = 3 en `module.ifo` (1 dia de juego = 72 min reales; 7 dias reales = 140 dias de juego; meses de 28 dias, anio de 336).
