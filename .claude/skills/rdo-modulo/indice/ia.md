# IA: diseño pendiente

- Pendiente (dictado 29/12, sin programar): no publicar hasta tener el sistema entero y comparar cantidad de verificaciones vieja/nueva.
  - Areas persistentes: el hechizo avisa al lanzarse (centro y radio) a los cercanos, sin chequeo continuo. Dentro: primero salir. Fuera: rodear, cruzar o tratar como bloqueo segun inteligencia; moverse por puntos y atacar solo a cierta distancia.
  - La zona queda anotada en el area; quien llega despues la lee solo al ir a moverse (nadie escanea).
  - Casters: esa logica solo para casters. Buffs al aparecer segun contexto (bless/aid rinden en grupo, no solo).
  - Zonas: el mismo script que las anota las limpia (vencimiento) y tambien al disiparse (si el objeto AoE ya no existe, se borra la anotacion).
  - Reaccion posible ante una zona: disiparla, si tiene dispel.
  - Todo super eficiente.

## Conjuros en los blueprints (.utc) por tipo, con cuantas criaturas los tienen (uso propuesto, sin aprobar)
La forma sale de `TargetShape`/`HostileSetting` de spells.2da (hak rdo_2da_prc8); revisar casos raros a mano.

### apoyo a uno (94) - curar o proteger segun necesidad; no buffear con alguien pegandole
Light 357, Resistance 337, Mage_Armor 242, Cure_Minor_Wounds 218, Cure_Light_Wounds 215, Invisibility 154, Summon_Creature_I 133, Cure_Moderate_Wounds 133, Stoneskin 127, Haste 124, Cure_Serious_Wounds 117, Aid 107, Bulls_Strength 105, Summon_Creature_II 99, Improved_Invisibility 96, Clarity 89, Summon_Creature_III 89, Cats_Grace 86, Eagle_Splendor 83, Heal 78, Identify 71, Virtue 69, Summon_Creature_V 65, Cure_Critical_Wounds 63, Shield_of_Faith 57, Magic_Weapon 55, Freedom_of_Movement 51, Barkskin 47, Endure_Elements 46, Animate_Dead 46, Summon_Creature_VI 40, Spell_Resistance 39, Mordenkainens_Sword 38, Greater_Magic_Weapon 37, Greater_Restoration 36, Endurance 33, True_Seeing 33, Regenerate 33, Bigbys_Interposing_Hand 30, Summon_Creature_IV 28, Keen_Edge 27, Improved_Mage_Armor 27, Death_Ward 27, Bless_Weapon 20, Create_Undead 20, Displacement 20, Lesser_Restoration 18, Magic_Vestment 17, Protection_from_Evil 17, Etherealness 17, Owls_Wisdom 15, Greater_Planar_Binding 13, Sanctuary 13, Resist_Elements 12, Restoration 12, Mantle_of_Eg_Might 12, Foxs_Cunning 12, Neutralize_Poison 12, Remove_Curse 11, Summon_Creature_VII 11, Energy_Immunity 10, Magic_Fang 10, Greater_Magic_Fang 10, Summon_Mephit 10, Lesser_Mind_Blank 9, Gate 9, Serpents_Sigh 8, Panacea 8, Spiderskin 7, Ice_Burst 7, Continual_Flame 7, Owls_Insight 6, Summon_Creature_IX 5, Create_Greater_Undead 4, SPELL_FLY 4, PROTECTION_FROM_ALIGNMENT 4, Greater_Heroism 3, Summon_Creature_VIII 3, ShadowBlend 3, Stone_to_flesh 2, Protection_from_Good 2, Heroism 2, Race_Darkness 2, Psionic_Inertial_Barrier 2, Elemental_Swarm 1, Resurrection 1, Raise_Dead 1, Planar_Ally 1, Greater_Vigor(Monstrous_Regeneration) 1, Create_Magic_Tattoo 1, PHS_MAZE 1, Greater_Bulls_Strength 1, Planar_Binding 1, Duegar_Invis 1

### a uno (121) - contra el enemigo solo o el mas peligroso
Daze 267, Flare 221, Ray_of_Frost 212, Magic_Missile 175, Hold_Person 138, Acid_Splash 137, Electric_Jolt 133, Melfs_Acid_Arrow 121, Inflict_Minor_Wounds 96, Combust 94, Aura_Fear_Dragon 83, Negative_Energy_Ray 72, Slay_Living 63, Inflict_Light_Wounds 56, Hold_Monster 49, Greater_Spell_Breach 49, Inflict_Critical_Wounds 49, Inflict_Moderate_Wounds 48, Charm_Person 48, Harm 48, Greater_Shadow_Conjuration 43, Inflict_Serious_Wounds 43, Poison 43, Dominate_Animal 41, Searing_Light 39, Energy_Drain 37, Dominate_Person 36, Destruction 35, Cause_Fear 34, Burning_Bolt 34, Snillocs_Snowball 31, Contagion 31, Fire_Orb 30, Doom 30, Flame_Lash 29, Magic_Missile 28, Ghoul_Touch 26, Hold_Animal 26, Ray_of_Enfeeblement 25, Bestow_Curse 25, Lesser_Fire_Orb 24, Vampiric_Touch 24, Charm_Person_or_Animal 24, Dominate_Monster 23, Phantasmal_Killer 21, Summon_Tanarri 21, Finger_of_Death 20, Power_Word_Stun 20, Flame_Arrow 20, Flensing 20, Drown 19, Charm_Monster 19, Acid_Orb 18, Pestilence 18, Agnazzars_Scorcher 17, Control_Undead 14, Horizikauls_Boom 13, Curse_of_Petty_Failing 13, Enervation 13, Beltyns_Burning_Blood 12, Flesh_to_stone 11, Blast_of_Flame 11, Blindness_and_Deafness 11, Aura_Fear 11, PHS_FREEZING_SPHERE 10, Slashing_Darkness 10, Quillfire 10, Lesser_Acid_Orb 10, Bolt_Acid 10, Aura_HorrificAppearance 10, Lesser_Spell_Breach 9, Greenfire 9, Race_Entangle 9, Cold_Orb 8, Bigbys_Grasping_Hand 8, Summon_Slaad 8, Bigbys_Clenched_Fist 7, Tyrant_Fog_Mist 7, Bolt_Web 7, Bigbys_Crushing_Hand 6, Aura_Stun 6, Aura_Unnatural 6, Summon_Baatezu 6, Lower_Spell_Resistance 5, Power_Word_Kill 5, PHS_DISINTEGRATE 5, Troglodyte_Stench 5, Aura_Menace 5, Acid_Storm 4, Dimensional_Anchor 4, Electric_Orb 4, Bigbys_Forceful_Hand 3, Curse_of_Impending_Blades 3, Greater_Wall_of_Dispel_Magic 3, Shades 3, Soulscour 3, PHS_POWER_WORD_BLIND 3, Bolt_Slow 3, Infestation_of_Maggots 3, Bolt_Ability_Drain_Wisdom 3, Sphere_of_Ultimate_Destruction 2, Nybors_Gentle_Reminder 2, Lesser_Cold_Orb 2, Forceblast 2, Feeblemind 2, PHS_DIMENSION_DOOR 2, Bolt_Lightning 2, MONSTER_MindBlast 2, MONSTER_CharmMonster 2, Ice_Dagger 1, Chill_Touch 1, Word_of_Chaos 1, Inferno 1, Shadow_Conjuration 1, Sonic_Orb 1, Dimensional_Lock 1, Bolt_Stun 1, Bolt_Knockdown 1, Beholder_Special_Spell_AI 1, EyeballRay0 1, DarkBolt 1

### area apoyo (46) - vale si alcanza a varios aliados; dispel: contra zonas o buffs que estorban
Bless 172, Darkness 131, Dispel_Magic 120, Prayer 84, Divine_Protection 67, Mass_Bulls_Strength 58, Greater_Dispelling 53, Bane 52, Mass_Haste 47, Mass_Ultravision 47, Legions_Shield_of_Faith 45, Lesser_Dispel 45, Knock 43, Healing_Circle 40, Remove_Disease 39, Mass_Endurance 34, Ultravision 33, Aura_versus_Alignment 33, Remove_Blindness_and_Deafness 32, Mass_Heal 29, Mass_Cure_Serious_Wounds 29, Recitation 26, BalagarnsIronHorn 24, Legions_Conviction 22, Mind_Blank 21, Greater_Fireburst 20, Invisibility_Sphere 18, War_Cry 16, Protection_from_Spells 15, Magic_Circle_against_Alignment 13, GWildShape_DriderDarkness 11, Undeaths_Eternal_Foe 8, Remove_Fear 6, Remove_Paralysis 6, Mass_Cure_Moderate_Wounds 6, Magic_Circle_against_Chaos 6, AuraOfGlory 4, Fireburst 3, Silence 3, Mordenkainens_Disjunction 3, Mass_Cure_Critical_Wounds 2, Mass_Camoflage 2, Evil_Blight 2, Natures_Balance 1, Magic_Circle_against_Evil 1, Beholder_Anti_Magic_Cone 1

### propio (46) - antes del combate o si no lo estan golpeando
Ghostly_Visage 158, Divine_Favor 128, Shield 91, Elemental_Shield 85, Lesser_Spell_Mantle 81, Divine_Power 65, Death_Armor 59, PHS_DANCING_LIGHTS 56, Spell_Mantle 42, Blood_Frenzy 42, See_Invisibility 38, Polymorph_Self 37, Shadow_Shield 36, Energy_Buffer 31, INSPIRATIONAL_BOOST 26, Entropic_Shield 19, Ethereal_Visage 18, Examine_Recipe 18, Rage_3 18, Ferocity_1 18, Greater_Spell_Mantle 17, Globe_of_Invulnerability 16, Time_Stop 14, Clairaudience_and_Clairvoyance 14, Mestils_Acid_Sheath 12, MirrorImage 10, One_With_The_Land 10, Legend_Lore 8, Intensity_2 8, Camoflage 4, Teleport_RadialMaster 4, Race_Clair 4, Epic_Blinding_speed 4, Expeditious_Retreat 3, Minor_Globe_of_Invulnerability 3, GreaterTeleport_RadialMaster 3, Blur 2, TeleportationCircle_RadialMaster 2, Tensers_Transformation 2, Righteous_Might 1, Lesser_Body_Adjustment 1, Vampire_Invisibility 1, Lich_Fear_Aura 1, True_Strike 1, Wilder_WildSurge_6-10_RadialMaster 1, Race_Blur 1

### area dano/control (110) - solo con 2 o mas enemigos juntos y sin aliados dentro; contra uno solo, mejor un conjuro a uno
Entangle 156, Fireball 143, Grease 103, Sleep 98, Fear 94, Flame_Strike 78, Ice_Storm 69, Chain_Lightning 68, Evards_Black_Tentacles 68, Invisibility_Purge 63, Hammer_of_the_Gods 62, Color_Spray 58, Cloudkill 52, Web 48, Gust_of_Wind 44, Horrid_Wilting 43, Dragon_Breath_Acid 43, Prismatic_Spray 42, Blade_Barrier 42, Ball_Lightning 41, Sound_Burst 40, Confusion 38, Circle_of_Doom 38, Call_Lightning 37, Dismissal 36, Dragon_Breath_Fire 36, Fire_Storm 35, Negative_Energy_Burst 34, Burning_Hands 32, Lightning_Bolt 28, Incendiary_Cloud 27, Earthquake 27, Battletide 26, Dragon_Breath_Cold 25, Meteor_Swarm 24, Dragon_Breath_Lightning 24, Dragon_Breath_Gas 24, Cone_of_Cold 23, Giant_hurl_rock 23, Great_Thunderclap 22, Banishment 22, Flashburst 19, Pulse_Whirlwind 19, Cone_Fire 18, Scintillating_Sphere 16, Slow 16, Storm_of_Vengeance 16, Circle_of_Death 16, Cloud_of_Bewilderment 15, Dictum 15, Mass_Charm 14, Sunbeam 14, Holy_Word 13, Wail_of_the_Banshee 13, Delayed_Blast_Fireball 13, Cone_Acid 13, Weird 12, Blasphemy 12, Dragon_Breath_Paralyze 12, Dragon_Breath_Weaken 12, Dragon_Breath_Sleep 12, Gedlees_Electric_Loop 11, Implosion 10, Howl_Fear 10, Wall_of_Fire 9, Pulse_Ability_Drain_Charisma 8, Mass_Blindness_and_Deafness 7, Acid_Fog 7, Bombardment 7, Spike_Growth 7, Stinking_Cloud 7, Manticore_Spikes 7, Mass_Hold_Person 6, Sunburst 6, Pulse_Spores 6, Mass_Contagion 5, Mind_Fog 5, Krenshar_Scare 5, Stonehold 4, Harpysong 4, Howl_Stun 4, Cone_Lightning 4, Mephit_Salt_Breath 4, Hail_of_Stone 3, Creeping_Doom 3, Snillocs_Snowball_Swarm 3, Hell_Hound_Firebreath 3, Gaze_Stunned 3, Dragon_Breath_Negative 3, Gaze_Fear 3, Mass_Drown 2, Shadow_Spray 2, Glitterdust 2, Word_of_Faith 2, Gaze_Petrify 2, Mephit_Steam_Breath 2, Bebelith_Web 2, Mindflayer_Mindblast_10 2, Psionic_Mass_Concussion 2, Gaze_Confusion 2, Pulse_Ability_Drain_Wisdom 2, Legions_Curse_of_Impending_Blades 1, Cone_Cold 1, Dragon_Breath_Slow 1, Gaze_Daze 1, Golem_Breath_Gas 1, Breath_Petrify 1, Gaze_Paralysis 1, Howl_Paralysis 1, Howl_Sonic 1

## Coordinacion y eleccion de blanco (dictado 29/12)
- No reaccionan todos ni siempre (p. ej. disipar): uno se anota la reaccion y ademas hay azar.
- Blanco por pesos, no por regla fija: distancia (peso grande), mas herido / menos vida, menos armadura, quien me ataca, azar.
- Trabado con alguien que le pega: no moverse (provoca ataque de oportunidad). Si otro pasa al lado, se aprovecha el golpe.
- Propuesto: comparar solo los 5 mas cercanos, al caer el blanco o una vez por ronda si no esta trabado.

## Carga previa (dictado 29/12)
- En el OnModuleLoad: clasificar cada conjuro una sola vez (tipo de uso) y dejarlo en el modulo, repartido con DelayCommand (evita TMI).
- La lista por criatura no se puede leer al cargar (no hay criatura todavia): se arma al aparecer la primera de cada resref y se guarda en el modulo; las demas la consultan.

## Moverse, arqueros y cambio de arma (dictado 29/12)
- Irse estando trabado es una opcion que pesa el riesgo: probabilidad de que el ataque de oportunidad pegue (su ataque contra mi CA).
- Arquero sin disparo a bocajarro con un enemigo encima o acercandose: a veces cambia a melee, a veces corre; no siempre, el melee tiene que poder alcanzarlo en algun momento (propuesto: tope de huidas seguidas).
- Melee con arco que lleva rondas sin alcanzar a nadie, o enmarañado: puede pasar a distancia.
- Se evalua cada tanto, no todo el tiempo (propuesto: contar rondas sin pegar y decidir a la tercera).
- Cambiar a melee es opcion solo si tiene arma melee; sin ella sigue disparando. Correr SIEMPRE es opcion (con o sin melee): al cerrarle la distancia elige alejarse o disparar, sin elegir escapar cada vez.

## Perfiles (dictado 29/12)
- Un script de combate por perfil (segun armas, HP, habilidades, inteligencia), asignado al aparecer: cada criatura solo chequea lo suyo.
- Gancho ya existente en la IA de Jasperre: SetCustomAIFileName("x") (max 16 letras) hace que DetermineCombatRound ejecute ese script EN LUGAR de j_ai_detercombat. Sirve para reemplazar la decision vieja perfil por perfil.
- Perfiles propuestos (sin aprobar): sin mente, animal, cuerpo a cuerpo, arquero, caster, mixto.

## Gritos y zonas (dictado 29/12)
- A veces, al atacar: grito de guerra las que hablan, rugido los animales (con azar y sin repetir seguido; colgado del fin de ronda ya existente).
- Pared de fuego: evitarla, no quedarse encima y casi nunca cruzarla; siempre alguno lo intenta, pero los menos. Regla general: que tenga sentido en la realidad.

## Botin del que escapa (29/12, sin probar en juego)
- `rdo_moral` marca con `RDObotin` lo que la criatura iba a soltar; `spc_cre_ondeath` lo pasa, junto con el oro y el tesoro generado, a una "Bolsa abandonada" (`plc_lootbag3`) donde huyo. El tesoro de area con cofre sigue yendo al cofre. Vacia se borra; si no, dura 180 s y la reserva se libera a los 100 s.
- Temporizadores en la bolsa (AssignCommand): la criatura desaparece enseguida y sus DelayCommand se pierden.
- Los componentes de `craft_drop_items` no salen para el que escapa.

## Lanzador: decidir segun el blanco y el arma (29/12, sin probar en juego)
- Curar/infligir cambian de signo: a no muertos se los dana curando y se los sana infligiendo (y Rayo de energia negativa); a constructos no se les tira. Rayo negativo, Matar y Dedo de la muerte no van contra no muertos ni constructos.
- Cada turno compara pegar con el arma en la mano (`IA_valorArma`), el mejor conjuro y apartarse (`IA_apartarse`).
- Sin conjuros de ataque que antes tenia: cada turno gasta 1 de moral (`rdo_moral` llamado en vivo); cada 3, tira y si falla huye. Quien nunca tuvo, pelea con su arma.

## Zonas: decidir una vez (29/12, sin probar en juego)
- Ante un area hostil en el camino (o con el blanco dentro), `IA_anteZona` pesa tres opciones en los proximos 3 turnos y sostiene la elegida mientras la zona exista: atacar de lejos, cruzar (`IA_costoCruzar`: dano segun tipo y vida que queda, turnos perdidos si no salva; con Int<=8 pesa la mitad) o rodear (turnos por el desvio). Si nada conviene y no se puede rodear, espera dos turnos y entra. Evita el entrar/salir en bucle. Las cifras son estimadas, a ajustar probando.

- Al buscar a quien no ve (`IA_buscar`), `IA_zonaBuscando` tambien pesa las areas: sale de la que lo agarra; si el lugar esta adentro entra solo si compensa, tira un area desde afuera o se queda en el borde; si esta en el camino, rodea.
- Marcas sobre el blanco: siempre con `RDO_marcar` (`rdo_marcas_inc`): las borra el blanco y `mod_onenter` limpia las guardadas.
- Areas que salen del lanzador (`IAp` al cargar, `IA_medios`): conos, alientos, aullidos y miradas no se descuentan por agarrarlo; el pulso solo si el blanco esta a 5 m.
- Area esferica que se apunta (`IAr` = radio) y agarraria al lanzador: la tira pasando al blanco (`IA_lanzar`, conjuros y aptitudes), si esta a 1,5 m o mas. Pulsos y areas de alcance personal salen del cuerpo y no se apuntan; rayos y cadena no lo agarran.
- Bono de ataque siempre con `rdo_atq_inc` (`RDO_modAtaque` / `modCuerpo` / `modTiro`): Fuerza, Destreza con Sutileza y arma que la admita; tiro y arrojadizas con Destreza (Zen, Brutal Throw). No usar `ABILITY_STRENGTH` suelto para golpear.
- Estados (`IAe` tipo, `IAq` turnos en `rdo_ia_carga`; `IA_valorEstado` en `rdo_ia_inc`): valen en daño = lo que le niegan al blanco + lo que suman los que lo tienen al lado por bajarle la CA + lo que se gana si se estaba yendo y queda frenado; por la chance de que entre. Las aptitudes de estado (rayos, miradas, aullidos) no cuentan como daño. Cifras estimadas.
- El perfil acepta una aptitud con daño por nivel, neutralizacion o daño fijo (`IAf`); la roca de gigante y el aliento de golem tambien.
- Quien esta alrededor de alguien: usar `IA_mirar(o)` (una pasada de 6 m, contadores `gMios3..6`, `gSuyos5`, `gSano3`), no `GetNearestCreature` suelto. Para buscar blanco no hay radio.
- `rdo_armas`: cuenta como arma solo lo que tiene `WeaponType` 1..4 y `NumDice` en baseitems (la columna trae "0" en lo que no es arma, y "0" no es vacio).
- Perfil: entran todas las clases de pelea (incluidas bestia magica, constructo, elemental, ajeno, fata, aberracion, paladin, explorador, que no usan sus pocos conjuros). Fuera: dragones (no tocar), aptitudes no contempladas, mezcla con poca magia. En las tablas de `rs_ade`: ~1000 de 1256 con IA nueva.
- Paladines/exploradores con conjuros y criaturas de pelea con aptitudes de apoyo van a `rdo_ia_caster` con `RDOmarcial` (sin moral por quedarse sin conjuros). Potenciadores largos en `rdo_ia_buff`; venenos, enfermedad y drenajes en `IA_curas`; purga de invisibilidad, imponer manos, castigar bien/mal. Enmarañar racial, miedo y oscuridad como ataques. Sin usar: Polymorph Self.
- Potenciadores: `rdo_ia_buff` corre para toda criatura no dragon (desde `rdo_ia_perfil`): solo los de larga duracion (turnos u horas), lista `RDO_BUFFS` (`rdo_ia_buffs_inc`) + auras; los de asaltos (`RDO_CORTOS`) van uno por pelea en `IA_preparar` (decision del usuario; duraciones sin verificar contra los scripts). `IA_preparar`: con ultravision/vision verdadera tira Oscuridad sobre si; lanza invocaciones de aptitud. ~1166 de 1256 criaturas de las tablas con IA nueva.
- Decidido: las zonas lanzadas por criaturas NO se anotan (reaccionan a lo que hacen los jugadores); revisar solo si se ve en juego.

## Moral: huir es raro (29/12, sin probar en juego)
- Ver huir pesa segun quien: lider 5 (tope 3), igual o mas fuerte 2, dos mas debiles 1. Al fallar la tirada solo se va si esta bajo 30% de vida (o 1 de cada 10).
- Sin nada util que hacer mientras la lastiman (esperando ante una zona, o buscando a quien no ve) gasta 1 de moral por turno (`IA_sinSalida`); cada 3 tira, sin exigir estar herida de muerte.

## Auras (decision 29/12)
- Las auras de criaturas no cuentan para posicionarse (se mueven y no se perciben hasta que afectan). `rdo_ia_zona` solo anota la zona creada por ese lanzador y saltea las `VFX_MOB_*`.

## Programado en borrador (29/12, sin probar en juego ni publicar)
- `rdo_ia_perfil` (fin de nw_c2_default9) asigna `rdo_ia_melee` / `rdo_ia_rango` / `rdo_ia_caster` (+ `rdo_ia_buff`) via `AI_CUSTOM_AI_SCRIPT`; comun en `rdo_ia_inc`. Dragones, aptitudes especiales y clases raras siguen con la IA vieja.
- Instrucciones compiladas (estaticas): j_ai_detercombat 52349 (2684 llamadas al motor); melee 580/65, rango 593/67, caster 1299/90.
- Falta: zonas y disipar, tabla de conjuros en OnModuleLoad, coordinacion entre criaturas, resto de dotes (ataque poderoso, furia...).
- Valor por conjuro en `rdo_ia_caster` (tabla en `rdo_ia_carga`, corre en mod_onmoduleload; `IA_datos` solo lee): dano por nivel/fijo, cuanto neutraliza, salvacion, area, mental. Valores estimados por Claude, a revisar. Apoyo (bless, prayer, haste, aid, divine favor): dano extra en los turnos que quedan, comparado con el mejor ataque; nunca con uno en la cara.
- Aptitudes (`IA_aptitud` en `rdo_ia_inc`, datos por nombre en spells.2da al cargar): ataques y auras; nunca pegado, max. 1 cada 3 rondas, 60% si rinde mas que golpear y 12% si no. Criaturas con otras aptitudes (furia, invocar, encantar) siguen con la IA vieja.
- Rescatado de la IA vieja: buscar al que no se ve (`IA_buscar`), curar/sacar paralisis, ceguera y miedo por peso (`IA_curas`, sirve aun amenazado), pedir ayuda (grito CALL_TO_ARMS de Jasperre), invocar temprano. Pendiente: expulsar no muertos, disipar, zonas.
- Invocar: vale segun la criatura (2 DG por nivel de conjuro) contra los DG propios; menos de 1/4 = 0.
- Invisibles: `nw_c2_default6`/`b` anotan de donde vino el ataque; a menos de 5 m se pega sin ver (si sabe que esta) y avisa; los avisados guardan `RDOinv`, arqueros incluidos; el que lo ve avisa en su idioma (`rdo_ia_aviso`: ProcessOrc/Goblin, gnoll 19) y los suyos anotan el lugar.
- Medido en simulador (29/12, melee vs 4 PJ, funciones del motor simuladas): decision vieja ~9000 instrucciones y ~630 llamadas; `rdo_ia_melee` ~700 y ~75.
- Voces en `rdo_ia_voz` (guerra, aviso, huida; 6 frases cada una). Orcos/trasgos/gnolls: rugido o su idioma, nunca en claro; sin idioma: solo rugido de guerra, sin aviso ni grito de huida.
- Zonas: `rdo_ia_zona` (desde `rdo_spellhook`) anota centro y radio en el area; `IA_zona` sale, rodea o dispara (10% cruza igual; solo no muertos/constructos de Int<=5 y cienos las ignoran; todo lo vivo las evita). Dotes: mascara `RDOdotes` al aparecer, `IA_dote`. No se chequean inmunidades (decision: seria metajuego).
- Zonas por tipo (fuego, acido, veneno, mente, paso): el inmune (piel/efecto >=75%, veneno, mente, libertad de movimiento, paso forestal) la ignora. Se aproximan como circulos (la pared de fuego es alargada).
- Paredes (TargetShape rectangle) como rectangulo atravesado a lanzador-punto; inmunidad por conjuro (itemprop 53 / iprp_spellcost, o efecto); incorporeos y plantas de Int<=5 ignoran.
- Inmunidades precalculadas al aparecer (rdo_ia_perfil: RDOinm, RDOinmC); en combate solo se leen. La aptitud Web ya entra en el perfil.
- Ficha al aparecer: RDOdotes, RDOiaConj (conjuros de ataque), RDOiaApt (aptitudes), RDOinm/RDOinmC (a los 3 s, con buffs), RDOres<tipo>. Resistencia >=15 a fuego/acido = ignora esa zona.
- Aprende mirando (IA_probado/IA_aprender): conjuro de control que no quedo puesto vale la mitad contra ese blanco.
- IA_tactica: modos (poderoso/pericia) y ataques especiales por dano esperado; un especial, despues 1d4 rondas de espera, y 60%. IA_grupo devuelve medios blancos netos (aliados restan).
- Coordinacion: un conjuro de control ya lanzado sobre el blanco (RDOya<spell>, 9 s) o con zona activa encima no se repite; los de dano si.
- IA_blanco pesa dano/vida restante y CA; incluye el caido mas cercano (remate, -25). IA_sirve: estado no se repite, mixto vale solo dano. Provocar y sigilo segun habilidades al aparecer. Objetos (varitas/pergaminos) NO se usan: decidido.
- Espera de especiales y aptitudes: 1d4 rondas (pedido de Fernando).
- Disipar (IA_disipar, lanzadores): por conjuros a favor del blanco o por los mios atrapados en una zona. Provocar pesa por aliados encima del blanco, lo marca (RDOprov) y ellos lo prefieren. Los conjuros no tienen espera.
- Picaros (131072): prefieren al que mira a otro; IA_desenganche se sale y vuelve solo si un aliado aguanta al que lo marca; solo, nunca escapa. Sin aviso hablado para la telarana (decidido).
- Sigilo al aparecer: a quien no tiene HiPS se le presta 1 s (EffectBonusFeat). Con HiPS propio, IA_esconderse (262144) puede apartarse y volver a ocultarse.
- Manto/globo (IA_escudo): lo absorbido vale 0; quitarlo (Breach antes que disipar) vale el mejor ataque bloqueado. Disipar buffs sueltos pesa poco (1+2*nivel, -9).

## Perfil hibrido (29/12, pedido del usuario; sin probar en juego)
- `rdo_ia_hibrido`: todos los paladines/exploradores, pelea con apoyo, mezclas con poca magia y clases no contempladas. Comparte `rdo_ia_magia_inc` con `rdo_ia_caster` y suma furtivo/sigilo/dotes; no se aparta ni pierde moral sin conjuros. Reemplaza lo dicho arriba sobre `rdo_ia_caster` con `RDOmarcial`.
- Datos nuevos en `rdo_ia_carga`: barrera, muro de fuego, circulo de muerte, ceguera en masa, mirada petrificante, asesino fantasmal, plaga maligna, telarana de bebilith. Sin usar (se ignoran): oscuridad de draña, esfera de invisibilidad, rayo ocular, wild surge. Con IA vieja solo dragones, beholders y plot.
- (30/12) A 3 m o menos `IA_aptitud` solo considera lo que sale de la criatura (`IAp`: conos, alientos, pulsos, aullidos, miradas) y las de toque (`IAk`); proyectiles y roca siguen a distancia.

## Mercenarios (30/12, pedido del usuario; sin probar en juego)
- `rdo_ia_hench` reemplaza a `DetermineCombatRound` en `HenchmenCombatRound` solo para `merc` con amo; las ordenes (quedarse, seguir, curar al amo, defender) se resuelven antes, como siempre.
- Perfil al primer combate (`RDOhPerfil`: lanzador, hibrido, pelea). No se potencian solos (sin `IA_preparar`).
- Conversacion: `NewHenchChallenge` 2 con cuidado / 0 conservador / -1 moderado / -4 todo (umbral 250/150/120/100 % del arma, espera 4/2/0/0 rondas); `HenchRange` arco; `DoNotCastMelee`; `RDOcontra` contrarrestar. Areas sin aliados salvo "a todo su poder".
- La ficha vive en `rdo_ia_ficha_inc` (comun con `rdo_ia_perfil`).
- `IA_defensivo` (en `IA_ocupado`, todos los perfiles y mercenarios): lanzar a la defensiva con enemigo a 3,5 m si Concentracion sale >= 50%.
- TOO MANY INSTRUCTIONS (30/12): `ExecuteScript` gasta del cupo del que llama. `rdo_armas`, `rdo_ia_perfil` y `rdo_ia_hench` se lanzan con `DelayCommand`; no sumar trabajo sincrono a default9 ni a la ronda del henchman.
