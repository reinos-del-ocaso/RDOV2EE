# Traducciones de dotes de PRC8 (fila de feat.2da: nombre, descripcion)
_G='Tipo de dote: General\n'
def _d(req,ben): return _G+('Requisitos: %s\n'%req if req else '')+'\nBeneficio: '+ben
_ES={
2457:('Fuerza de personalidad',_d('Carisma 13.','usás tu modificador de Carisma en lugar del de Sabiduría en las salvaciones de Voluntad.')),
2458:('Reflejos perspicaces',_d('','usás tu modificador de Inteligencia en lugar del de Destreza en las salvaciones de Reflejos.')),
2460:('Curación aumentada',_d('Sanar 4.','tus conjuros de Curar heridas sanan 2 puntos más por nivel del conjuro.')),
2510:('Aumentar invocación',_d('Soltura con la escuela de Conjuración.','las criaturas que invocás ganan +4 de mejora a Fuerza y Constitución mientras dura el conjuro.')),
2646:('Nigromancia temible',_d('Soltura con la escuela de Nigromancia.','el enemigo afectado por un conjuro de nigromancia tuyo queda estremecido durante un asalto, aunque supere la salvación. Es un efecto de miedo que afecta la mente y no se acumula con otros.')),
2668:('Adivinación perspicaz',_d('Soltura con la escuela de Adivinación.','al lanzar un conjuro de adivinación ganás un bono igual a su nivel + 1 en la primera salvación que hagas en las siguientes 24 horas.')),
2689:('Lanzamiento brutal',_d('','podés sumar tu modificador de Fuerza, en vez del de Destreza, al ataque con armas arrojadizas.')),
2698:('Evocación penetrante',_d('Soltura con la escuela de Evocación.','en tus conjuros de evocación con daño de energía, 10 puntos pueden ser daño sin tipo, que ignora resistencias e inmunidades a la energía.')),
2802:('Patada voladora',_d('Fuerza 13, Saltar 4, Impacto sin arma mejorado, Ataque poderoso.','al cargar sin armas hacés 1d12 de daño extra.')),
2804:('Presa mejorada',_d('Destreza 13, Impacto sin arma mejorado.','iniciar una presa no provoca ataques de oportunidad y ganás +4 en los chequeos de presa.')),
2805:('Arrollar mejorado',_d('Fuerza 13, Ataque poderoso.','el objetivo no puede elegir esquivarte y ganás +4 para derribarlo al arrollar.')),
2806:('Embestida mejorada',_d('Fuerza 13, Ataque poderoso.','embestir no provoca ataque de oportunidad del defensor y ganás +4 para empujarlo.')),
2824:('Encantamiento inquietante',_d('Soltura con la escuela de Encantamiento.','el enemigo que deba salvar contra un conjuro de encantamiento tuyo sufre -2 al ataque y a la CA durante un asalto, supere o no la salvación. Afecta la mente.')),
3055:('Expulsión mejorada',_d('Poder expulsar o reprender criaturas.','expulsás o reprendés como si tuvieras un nivel más en la clase que te da la aptitud.')),
3249:('Lanzamiento poderoso',_d('Ataque poderoso, Lanzamiento brutal, Fuerza 13.','podés usar Ataque poderoso con armas arrojadizas.')),
3250:('Golpe de escudo mejorado',_d('','al golpear con el escudo conservás su bono a la CA.')),
3251:('Especialización en escudo (ligero)',_d('Competencia con escudos.','el escudo ligero te da +1 más a la CA.')),
3252:('Especialización en escudo (pesado)',_d('Competencia con escudos.','el escudo pesado te da +1 más a la CA. No sirve con escudos torre.')),
3253:('Guarda de escudo',_d('Competencia con escudos, Especialización en escudo.','sumás el bono del escudo a la CA de toque y para resistir embestidas, desarmes, presas, arrollamientos y derribos.')),
3254:('Combate ágil con escudo',_d('Especialización en escudo, Golpe de escudo mejorado.','al golpear con el escudo sufrís solo -2 en cada ataque, en lugar de los penalizadores de combatir con dos armas.')),
3260:('Escudo de parada',_d('Competencia con escudos.','sumás el bono del escudo, con su mejora, a la CA de toque.')),
3267:('Determinación firme',_d('Aguante.','podés usar tu modificador de Constitución en lugar del de Sabiduría en las salvaciones de Voluntad.')),
3297:('Duro de matar',_d('Aguante, o Cruzado 10, o Guardián de batalla de Tempus 7.','cuando tus puntos de golpe llegan a 0 o menos te estabilizás solo y quedás en 1, con menos ataque y sin poder lanzar conjuros.')),
3306:('Disparo múltiple',_d('Destreza 17, ataque base +6, Disparo a bocajarro, Disparo rápido.','disparás varias flechas a la vez a un objetivo a 9 metros: 2 flechas con -4, y una más por cada 5 puntos de ataque base por encima de +6, con -2 acumulativo (máximo 4).')),
3350:('Disparo múltiple mejorado',_d('Destreza 21, ataque base +19, Disparo múltiple.','podés disparar 5 flechas con -10, o 6 con -12.')),
3351:('Puntería precisa',_d('Destreza 13, Disparo a bocajarro.','apuntá un asalto para ganar +2 al ataque en el siguiente, hasta +6 en tres asaltos; hacés un solo ataque.')),
3352:('Disparo mortal',_d('Ataque base +19, Disparo perfecto.','al atacar con Puntería precisa, el rango de crítico del arma aumenta en 2.')),
}
for _f,(_n,_t) in _ES.items(): _par(_f,_n,_t)
# familia Golpe marcial vil (una por arma)
_ARMAS={'Club':'garrote','Dagger':'daga','Mace':'maza','Morningstar':'lucero del alba','Quarterstaff':'bastón','Spear':'lanza','Short Sword':'espada corta','Rapier':'estoque','Scimitar':'cimitarra','Longsword':'espada larga','Greatsword':'mandoble','Handaxe':'hacha de mano','Battleaxe':'hacha de batalla','Greataxe':'gran hacha','Halberd':'alabarda','Light Hammer':'martillo ligero','Light Flail':'mangual ligero','Warhammer':'martillo de guerra','Heavy Flail':'mangual pesado','Scythe':'guadaña','Katana':'katana','Bastard Sword':'espada bastarda','Dire Mace':'maza doble','Double Axe':'hacha doble','Two-Bladed Sword':'espada de dos hojas','Kama':'kama','Kukri':'kukri','Heavy Crossbow':'ballesta pesada','Light Crossbow':'ballesta ligera','Sling':'honda','Longbow':'arco largo','Shortbow':'arco corto','Shuriken':'shuriken','Dart':'dardo','Dwarven Waraxe':'hacha de guerra enana','Sickle':'hoz','Whip':'látigo','Trident':'tridente'}
_vil=0
for _f,_r in list(FT.rows.items()):
    try: _nom=newtlk[int(_r['feat'])-B0][3].decode('cp1252')
    except Exception: continue
    if _nom.startswith('Vile Martial Strike (') and _nom.endswith(')'):
        _a=_ARMAS.get(_nom[21:-1])
        if _a:
            _par(_f,'Golpe marcial vil (%s)'%_a,'Tipo de dote: vil\nRequisitos: Soltura con el arma, Carisma 15.\n\nBeneficio: tu %s hace +1 de daño. Quien empuña un arma vil está corrompido por un poder maligno.'%_a); _vil+=1
print('dotes traducidas',len(_ES)+_vil)

# (12/2026) Face-Changer: un solo uso que alterna el disfraz (rdo_caras)
_par(24760,'Cambiacaras','Tipo de dote: de reserva\nRequisitos: poder lanzar conjuros de nivel 3.\n\nBeneficio: mientras tengas disponible un conjuro de glamour de nivel 3 o más podés cambiar de rostro, como con el kit de disfraz, con un bono a Disfrazarse igual a la mitad de tu nivel de lanzador más el nivel del mejor conjuro de glamour disponible. Usala otra vez para quitártelo. Además ganás +1 al nivel de lanzador con conjuros de glamour.')
_r=ST.rows[19391]; _r['impactscript']='rdo_caras'
for _k in ('subradspell1','subradspell2','subradspell3','subradspell4','subradspell5'): _r[_k]=E
_par(26020,'Concentración de combate','Tipo de dote: forma de combate; dote adicional de guerrero\nRequisitos: Sabiduría 13.\n\nBeneficio: con tu primer ataque acertado de un combate (cuerpo a cuerpo, a distancia o desarmado con guantes) entrás en concentración durante 10 asaltos, más 1 por cada otra dote de forma de combate. Mientras dura ganás +2 a las salvaciones de Voluntad (+4 con tres o más dotes de forma de combate).')
_par(26021,'Percepción de combate','Tipo de dote: forma de combate; dote adicional de guerrero\nRequisitos: Lucha a ciegas, Concentración de combate, Sabiduría 13, ataque base +12.\n\nBeneficio: mientras mantenés la concentración de combate conocés los puntos de golpe de las criaturas adyacentes. Con tres o más dotes de forma de combate ganás además visión ciega a 1,5 metros.')
_par(26003,'Golpe Ki santificado','Tipo de dote: exaltada\nRequisitos: Impacto sin arma mejorado, Golpe Ki, Carisma 15, alineamiento bueno.\n\nBeneficio: desarmado hacés 1 punto de daño extra a criaturas malignas y 1d4 a los ajenos.')
_par(26004,'Golpe Ki sagrado','Tipo de dote: exaltada\nRequisitos: Impacto sin arma mejorado, Golpe Ki, Golpe Ki santificado, Carisma 15, alineamiento bueno.\n\nBeneficio: desarmado hacés 2d6 de daño sagrado extra a criaturas malignas. No se suma al de Golpe Ki santificado.')

# (12/2026) segunda tanda
def _a(req,ben,tipo='General',mal=None):
    t='Tipo de dote: %s\n'%tipo+('Requisitos: %s\n'%req if req else '')+'\nBeneficio: '+ben
    if mal: t+='\n\nPodés elegirla igual sin ser de alineamiento %s, pero no te dará ningún beneficio.'%mal
    return t
_ES2={
2441:('Carne de Lolth',_a('Drow o semidrow.','si matás cuerpo a cuerpo a una criatura viva con Inteligencia 3 o más, ganás +1 de moral al ataque, daño y salvaciones durante 1 asalto por nivel de personaje.')),
2456:('Protección de conjuros',_a('','tus conjuros resisten mejor la disipación: quien intente disiparlos tiene -2.')),
2567:('Ethran',_a('Mujer, Carisma 11, lanzar conjuros.','+2 a Trato con animales y a las habilidades de Carisma.','de clase')),
2615:('Saber oculto',_a('Aptitud de conocimiento de bardo.','+4 de perspicacia en las pruebas de conocimiento de bardo.')),
2616:('Siervo de un demonio',_a('Alineamiento maligno.','una vez al día invocás a tu patrón demoníaco para ganar +20 al ataque durante 9 segundos.','vil','maligno')),
2690:('Furia adicional',_a('Furia.','podés enfurecerte dos veces más al día.')),
2897:('Transmutación endurecedora',_a('Soltura con la escuela de Transmutación.','al lanzar un conjuro de transmutación ganás reducción de daño 5/+1 durante 1 asalto.')),
2917:('Lanzamiento natural',_a('Sabiduría 13, Forma salvaje.','podés lanzar conjuros en formas que normalmente no lo permiten.')),
2961:('Magia tenaz',_a('Urdimbre sombría.','quien use la Urdimbre tiene CD 15 + tu nivel de lanzador para disipar tus conjuros (no vale para Evocación ni Transmutación).','metamágica')),
2962:('Magia perniciosa',_a('Urdimbre sombría.','+4 para superar la resistencia a conjuros de quien use la Urdimbre (no vale para Evocación ni Transmutación).','metamágica')),
2963:('Magia insidiosa',_a('Urdimbre sombría.','tus conjuros de invisibilidad duran el doble.','metamágica')),
3099:('Daño persistente',_a('Ataque furtivo +8d6, Golpe entorpecedor, épico.','cuando hacés daño con un ataque furtivo, el objetivo vuelve a recibir ese daño en tu siguiente turno.','épica')),
3126:('Expulsión potenciada',_a('Expulsar muertos vivientes.','tu daño de expulsión se multiplica por 1,5.')),
3162:('Toque de hielo dorado',_a('Constitución 13, alineamiento bueno.','el ser maligno al que golpeás con guantes o armas naturales sufre el veneno Hielo dorado (CD 14, 2d6/1d6 de Destreza). No funciona empuñando un arma.','exaltada','bueno')),
3167:('Mano sanadora',_a('Carisma 13, Imposición de manos, alineamiento bueno.','al calcular cuánto curás, tu Carisma cuenta como 2 puntos más alto.','exaltada','bueno')),
3168:('Expulsión exaltada',_a('Expulsar muertos vivientes, alineamiento bueno o neutral.','los muertos vivientes que expulsás sufren además 3d6 de daño.','exaltada','bueno o neutral')),
3174:('Maestría con arcos',_a('Soltura y Especialización con un arco, o Arquero 8.','+1 al ataque con todos los arcos.')),
3175:('Maestría con ballestas',_a('Soltura y Especialización con una ballesta.','+1 al ataque con todas las ballestas.')),
3176:('Maestría con shurikens',_a('Soltura y Especialización con shuriken.','+1 al ataque con shurikens.')),
3228:('Golpe marcial sagrado',_a('Puño de Raziel 10 o Castigar al mal, alineamiento bueno, épico.','cualquier arma que uses cuenta como sagrada (+2d6 de daño sagrado). No se suma a Golpe marcial santificado.','épica','bueno')),
3256:('Carga con escudo',_a('Golpe de escudo mejorado, ataque base +3.','si golpeás con el escudo al cargar, además del daño intentás derribar sin provocar ataque de oportunidad y sin contraderribo.')),
3259:('Compañero de escudo mejorado',_a('Ataque base +1.','como Compañero de escudo, pero el bono es +2, o +3 con escudo torre.')),
3353:('Disparo perfecto',_a('Ataque base +6, Disparo a bocajarro, Puntería precisa, Soltura con un arma a distancia.','al atacar con Puntería precisa renunciás a los ataques adicionales y sumás 1d4 de daño por cada uno.')),
3354:('Disparo perfecto 2',_a('Ataque base +6, Disparo a bocajarro, Puntería precisa, Soltura con un arma a distancia.','el daño extra de Disparo perfecto pasa de 1d4 a 1d6 por ataque.')),
3355:('Siervo de los cielos',_a('Alineamiento bueno.','una vez al día ganás +1 de suerte al ataque, daño y salvaciones durante 9 segundos.','exaltada','bueno')),
3388:('Voto sagrado',_a('Alineamiento bueno. Necesario para los demás votos.','+2 de perfección a Persuasión.','exaltada','bueno')),
3389:('Voto de obediencia',_a('Alineamiento legal bueno, Voto sagrado.','+4 de perfección a las salvaciones de Voluntad.','exaltada','legal bueno')),
3395:('Amado por los liches',_a('Marca del mal, alineamiento maligno.','+1 a las salvaciones contra efectos mentales, veneno y enfermedad.','vil','maligno')),
3446:('Maestría sobre muertos vivientes',_a('Carisma 21, Expulsar muertos vivientes, épico.','podés controlar hasta diez veces tu nivel en DG de muertos vivientes.','épica')),
3451:('Golpe impío',_a('Castigar al bien, alineamiento maligno, épico.','cualquier arma que uses cuenta como impía (+2d6 de daño impío).','épica','maligno')),
3456:('Furia prolongada',_a('Furia o Frenesí.','cada uso de tu furia dura 5 asaltos más.')),
3485:('Negociador',_a('','+2 a Persuasión y a Averiguar intenciones.')),
3507:('Carga poderosa mayor',_a('Carga poderosa, ataque base +4.','como Carga poderosa, pero contás como una categoría de tamaño mayor.')),
3510:('Carga temeraria',_a('Ataque base +1.','al cargar ganás +2 extra al ataque y sufrís -2 a la CA.')),
3520:('Licántropo verdadero',_a('Solo a nivel 1.','naciste licántropo: podés desarrollar esa herencia sin haber sido contagiado.')),
3573:('Embate con dos armas',_a('Combate con dos armas, Destreza 15, ataque base +6.','al cargar con un arma en cada mano atacás con las dos, pero perdés el bono de ataque de la carga.')),
3988:('Amigo de los dragones',_a('Carisma 11. No se puede tener junto con Siervo de dragones.','+4 a Persuasión frente a dragones y +4 a las salvaciones contra el miedo de dragones buenos.')),
4012:('Discípulo de la oscuridad',_a('','una vez al día invocás a tu patrón diabólico para ganar +20 al ataque durante 9 segundos.')),
4014:('Artesano de cadáveres',_a('','los muertos vivientes que alzás o creás con nigromancia ganan +4 a Fuerza y 2 PG por Dado de Golpe.')),
4015:('Reforzar resistencia',_a('Artesano de cadáveres.','tus muertos vivientes ganan +4 de resistencia a la expulsión.')),
4016:('Frío letal',_a('Artesano de cadáveres.','tus muertos vivientes hacen 1d6 de daño por frío extra con sus armas naturales.')),
4017:('Represalia destructora',_a('Artesano de cadáveres.','al ser destruidos, tus muertos vivientes estallan en energía negativa: 1d6 más 1d6 cada 2 Dados de Golpe en 3 metros (Reflejos CD 15 mitad). Los muertos vivientes se curan con ese daño.')),
}
for _f,(_n,_t) in _ES2.items(): _par(_f,_n,_t)
print('dotes traducidas tanda 2',len(_ES2))
_par(1998,'Tasar valor mágico','Tipo de dote: general\nRequisitos: Tasar 5, Saber (Arcanos) 5, Conocimiento de conjuros 5.\n\nBeneficio: identificás con Tasar las propiedades de un objeto mágico (dificultad 10 + nivel del objeto). Un intento por objeto hasta que ganes rangos de Tasar.')
_par(3440,'Canto de dragón','Tipo de dote: general\nRequisitos: Carisma 13, Saber (Arcanos) 4, Interpretar 6.\n\nBeneficio: tu canto resuena con el poder de un dragón: +2 a las pruebas de Interpretar con canto y +2 a la dificultad de tus canciones.')
for _f,_r in list(FT.rows.items()):
    try: _nom=newtlk[int(_r['feat'])-B0][3].decode('cp1252')
    except Exception: continue
    if _nom=='Snap Kick': _par(_f,'Patada fulminante','Tipo de dote: general\n\nBeneficio: modo que se activa y desactiva. Al atacar cuerpo a cuerpo, armado o sin armas con guantes, sumás una patada por asalto con tu mejor bono de ataque, con -2 a todos tus ataques.')

# ---- tanda 3 (se aplica a todas las filas que comparten la descripcion original) ----
def _txt3(r):
    try: return newtlk[int(r['description'])-B0][3].decode('cp1252')
    except Exception: return None
def _nom3(r):
    try: return newtlk[int(r['feat'])-B0][3].decode('cp1252')
    except Exception: return ''
_U='Uso: automático.'
_S='Uso: se activa.'
def _r(t,req,ben,mal=None,extra=''):
    return _a(req,ben+extra,t,mal)
_ESC={'Abjuration':'Abjuración','Conjuration':'Conjuración','Divination':'Adivinación','Enchantment':'Encantamiento','Evocation':'Evocación','Illusion':'Ilusión','Necromancy':'Nigromancia','Transmutation':'Transmutación'}
_RV='Capacidad de lanzar conjuros de nivel %d'
_res=lambda n,ben,sec: _a(_RV%n,'mientras tengas disponible un conjuro %s de nivel %d o más, %s\n\nAdemás, +1 de competencia al nivel de lanzador con conjuros %s.'%(sec,n,ben,sec),'Reserva')
_ES3={
1842:('Asalto de fuego dracónico',_a('Fuerza 13, Carisma 11, subtipo Sangre de dragón, Ataque poderoso.','si esta dote está activada, el daño extra de Ataque poderoso es del elemento de tu ascendencia dracónica (fuego si no corresponde a ninguno de los cinco elementos).\n\nSi no tenés sangre de dragón (por raza, Devoto de dragón, Discípulo del dragón, Toque de dragón o Herencia dracónica) y la elegís, perderás el nivel o no podrás subir.','Dracónica')),
2891:('Zona de animación',_a('Expulsar muertos vivientes, Carisma 25, Maestría sobre muertos vivientes.','podés usar un intento de reprender o comandar para animar cadáveres. Animás tantos DG como comandaría tu resultado, sin superar el máximo que podés comandar. Quedan bajo tu control, dentro de tu límite normal.','Épica')),
3164:('Resplandor sagrado',_a('Carisma 15, Nimbo de luz, alineamiento bueno.','como acción gratuita intensificás tu luz: los muertos vivientes a 3 metros reciben 1d4 de daño por asalto mientras estén dentro.','Exaltada','bueno')),
3258:('Compañero de escudo',_a('Ataque base +1.','usando un escudo que sabés manejar, los aliados adyacentes ganan +1 de escudo a la CA (+2 con escudo torre). Lo pierden si se alejan o si quedás apresado, aturdido, paralizado o sin poder actuar. No se suma a otros bonos de escudo.')),
4018:('Carne endurecida',_a('Artesano de cadáveres.','los muertos vivientes que alzás o creás con nigromancia ganan +2 a la CA.')),
4019:('Huesos ágiles',_a('Artesano de cadáveres.','los muertos vivientes que alzás o creás con nigromancia ganan Iniciativa mejorada y +3 metros de velocidad.')),
4073:('Lanzamiento de conjuros épicos',_a('Saber (Arcanos) 24, Conocimiento de conjuros 24, lanzar conjuros arcanos o divinos de nivel 9.','podés desarrollar y lanzar conjuros épicos, tantos por día como tus rangos de saber divididos por 10.','Épica')),
4145:('Curación rápida I',_a('Constitución 25.','ganás Regeneración +3.')),
4146:('Curación rápida II',_a('Constitución 25, Curación rápida I.','ganás Regeneración +6.')),
4147:('Curación rápida III',_a('Constitución 25, Curación rápida II.','ganás Regeneración +9.')),
4151:('Sangre de dragón',_a('Solo a nivel 1.','te habilita a tomar la clase Discípulo del dragón aunque no seas hechicero ni bardo. Tenés que cumplir los demás requisitos.')),
4182:('Magia de tormenta',_a('','cuando llueve o nieva en el área ganás +1 al nivel de lanzador.')),
4247:('Llamar a los helados',_a('Aumentar convocación, Soltura con Conjuración.','las criaturas que convocás ganan el subtipo frío y sus ataques naturales suman 1d6 de daño por frío.')),
4249:('Fe en la escarcha',_a('Expulsar o reprender, dominio de Frío o Invierno.','las criaturas que expulsás o reprendés reciben además daño por frío igual a tu modificador de Carisma.')),
4297:('Golpe vengador',_a('Alineamiento bueno.','como acción rápida sumás tu bono de Carisma al ataque y al daño del próximo ataque cuerpo a cuerpo contra un ajeno maligno. Usos por día: tu bono de Carisma (mínimo 1).')),
4299:('Asalto veloz',_a('Ataque base +1.','en el primer asalto de combate tus ataques hacen 1d6 de daño extra.')),
4312:('Furia intimidante',_a('Furia.','al entrar en furia, el enemigo más cercano debe salvar Voluntad (CD 10 + la mitad de tu nivel + modificador de Carisma) o quedar estremecido (-2 a ataques, salvaciones y pruebas) mientras dure.')),
4313:('Permanecer consciente',_a('Frenético 2.','con 0 puntos de golpe o menos podés seguir haciendo una acción parcial cada asalto hasta llegar a -10.','De clase')),
4315:('Combate con dos armas mayor',_a('Combate con dos armas mejorado, Ambidextrismo, ataque base +15.','hacés un ataque adicional con la segunda mano, con -2 a todos los ataques. El Tempestad la gana gratis a nivel 5, solo con armadura ligera.')),
4317:('Defensa con dos armas',_a('Destreza 15, Combate con dos armas.','+1 de esquiva a la CA mientras empuñás dos armas. El Tempestad la gana a nivel 2 y el bono sube a +2 en el 4 y +3 en el 7.')),
4366:('Liderazgo épico',_a('Carisma 25, Liderazgo con puntuación 25.','atraés un seguidor de nivel (Liderazgo/2)+5. En lo demás funciona como Liderazgo.','Épica')),
4367:('Comandante legendario',_a('Carisma 25, Liderazgo épico, Persuasión 30.','podés tener dos seguidores en lugar de uno.','Épica')),
4386:('Golpe sin armas superior',_a('Golpe sin armas mejorado, ataque base +3.','si sos monje, tu daño sin armas es el de un monje cuatro niveles mayor. Si no, con tamaño mediano hacés 1d4 en el nivel 3, 1d6 del 4 al 7, 1d8 del 8 al 11, 1d10 del 12 al 15 y 2d6 desde el 16.')),
4399:('Montañés',_a('','+2 a Trepar y Avistar.')),
4406:('Deformidad (obeso)',_a('Siervo de Orcus 4 o Deformidad voluntaria, alineamiento maligno.','+2 a Constitución, -2 a Destreza, +2 a Intimidar y a las salvaciones contra veneno.','Vil','maligno')),
4407:('Deformidad (demacrado)',_a('Siervo de Orcus 4 o Deformidad voluntaria, alineamiento maligno.','+2 a Destreza, -2 a Constitución y +2 a Intimidar, Esconderse y Moverse sigilosamente.','Vil','maligno')),
4408:('Deformidad voluntaria',_a('Alineamiento maligno.','+2 a Intimidar.','Vil','maligno')),
4608:('Sangre del señor de la guerra',_a('Orco o semiorco.','+2 a Persuasión e Intimidar contra orcos, y tus aliados ganan +1 de moral al ataque y a Voluntad.\n\nSi la elegís a nivel 1 sin cumplir los requisitos no podrás subir de nivel.')),
4974:('Aliento de tempestad',_a('Fuerza 13, Ataque poderoso, arma de aliento con recarga.','al activarla, tu aliento empuja como un viento fuerte: las criaturas dos o más categorías de tamaño menores salvan Fortaleza o caen derribadas (CD según tu tamaño, 15 si es Grande). Suma un asalto a la recarga.','Metaaliento')),
5177:('Abrazo de la tierra',_a('Golpe sin armas mejorado, Presa mejorada, Fuerza 15.','al inmovilizar en una presa hacés 1d12 extra por asalto. Tenés que quedarte quieto: los demás enemigos tienen +4 para atacarte. No afecta a inmunes a críticos.')),
5181:('Magia de deriva',_a('Saber (Arcanos) 4.','los conjuros de tierra que lanzás ganan +1 al nivel de lanzador.')),
5187:('Repetir a distancia',_a('Disparo a bocajarro, Soltura con rayos, Conocimiento de conjuros 4.','si fallás un ataque a distancia con un conjuro o aptitud sortílega a menos de 9 metros, podés repetirlo como acción rápida con -5. Tres veces por día.')),
5188:('Disparo rápido mejorado',_a('Disparo múltiple.','al usar Disparo rápido no sufrís el -2 al ataque.')),
5190:('Bastón veloz',_a('Pericia, Esquiva, Soltura con bastón.','usando Pericia con un bastón ganás +2 extra a la armadura.')),
5191:('Robar y golpear',_a('Desarme mejorado, Combate con dos armas, Soltura con kukri y con estoque.','si desarmás con el estoque, hacés un ataque gratis con el kukri (en la mano izquierda) con tu mejor bono. Una vez por asalto.')),
5194:('Luna creciente',_a('Desarme mejorado, Combate con dos armas mejorado, Soltura con daga y con una espada.','si en el mismo asalto golpeás a alguien con la espada y la daga (mano izquierda), podés intentar desarmarlo gratis.')),
5264:('Luz de Aurifar',_a('Expulsar o reprender, dominio de Fuego o del Sol.','los muertos vivientes que expulsás reciben además 2d6 de daño por fuego.')),
5266:('Resistencia al calor',_a('Salvación de Fortaleza base +2.','+2 a las salvaciones contra efectos de fuego.')),
5267:('Voluntad antinatural',_a('Voluntad de hierro, Carisma 12.','sumás tu modificador de Carisma a las salvaciones de Voluntad contra el miedo.')),
5273:('Muro de escudos',_a('Competencia con escudos.','si vos y un aliado adyacente usan escudo, tu bono de escudo a la CA sube en 2.')),
5280:('Voto indecible',_a('','+2 a Intimidar.')),
5283:('Intercesión divina',_a('Expulsar muertos vivientes, dominio de Viaje o Engaño.','gastando tres intentos de expulsión te teletransportás hasta 9 metros dentro de tu línea de visión, sin llevar a nadie.')),
5285:('Escuela de Vae',_a('Pericia, Derribo mejorado, Soltura con látigo, ataque base +7.','una vez por asalto, al dañar con el látigo a un enemigo desprevenido o flanqueado, podés intentar derribarlo; si fallás no puede contraderribarte.')),
5287:('Alabarda giratoria',_a('Combate con dos armas, Soltura con alabarda.','en un ataque completo con la alabarda ganás +1 de esquiva a la CA y un ataque extra a -5 que hace 1d6 + la mitad de tu Fuerza contundente.')),
5288:('Espada arriba, hacha abajo',_a('Derribo mejorado, Combate con dos armas, Soltura con hacha y con espada.','si en el mismo asalto golpeás a alguien con la espada y el hacha, podés intentar derribarlo gratis.')),
5291:('Arma y antorcha',_a('','con un arma a una mano y una antorcha encendida en la otra, como acción de asalto completo atacás con el arma; si impacta, pasás la antorcha por sus ojos: 1d6 de fuego y deslumbrado 1d4 asaltos.')),
5292:('Ingeniero de trampas',_a('Saber (Arcanos) 4.','si desactivás una trampa con esta dote, ganás +2 a Buscar y Desarmar trampas durante una hora, y +4 a Reflejos para evitar trampas.')),
5311:('Francotirador con ballesta',_a('Soltura con una ballesta, ataque base +1.','con esa ballesta sumás al daño la mitad de tu bono de Destreza. Con Escaramuza, su alcance máximo sube a 18 metros.')),
5312:('Maestro de varitas',_a('Fabricar varita, Conocimiento de conjuros 15.','al activar una varita podés gastar un espacio de conjuro del nivel del conjuro en lugar de una carga. Si era la última carga, la varita igual se destruye.')),
5313:('Portador temerario de varitas',_a('Fabricar varita, Usar objeto mágico 1.','gastando una carga más, la varita actúa con +2 al nivel de lanzador.')),
5314:('Maestría con varitas',_a('Fabricar varita, nivel de lanzador 9.','tus varitas tienen +2 a la CD y +2 al nivel de lanzador.')),
5316:('Golpe de varita',_a('Usar objeto mágico 4.','como acción estándar hacés un ataque de toque cuerpo a cuerpo con una varita: gastás una carga, hacés 1d6 de daño (sin extras) y la activás. Los conjuros de toque o rayo impactan automáticamente.')),
5318:('Resistencia al frío',_a('Salvación de Fortaleza base +2.','+2 a las salvaciones contra efectos de frío.')),
5319:('Persuasivo',_a('','+2 a Engañar e Intimidar.')),
5392:('Piel bestial',_a('Sangre aberrante.','tu armadura natural mejora en 1 por cada dos dotes aberrantes que tengas.','Aberrante')),
5393:('Engendro de las profundidades',_a('Sangre aberrante y otra dote aberrante.','te brotan dos tentáculos: dos ataques naturales secundarios de 1d4 (tamaño mediano), y +2 racial a las presas.','Aberrante')),
5395:('Visión inhumana',_a('Sangre aberrante.','bono racial a Avistar igual a tu cantidad de dotes aberrantes, y visión en la oscuridad.','Aberrante')),
5396:('Gaznate carroñero',_a('Sangre aberrante.','+4 racial a Fortaleza contra venenos y enfermedades.','Aberrante')),
23555:('Alma manchada por la tumba',_a('Alineamiento no bueno.','la energía negativa te cura y la positiva te daña, como a un muerto viviente. No da otras ventajas ni penalizadores de ese tipo.')),
24024:('Resolución del escorpión',_a('','+4 a las salvaciones contra conjuros y aptitudes que afectan la mente.')),
24026:('Sanguijuela vital profana',_a('Reprender muertos vivientes.','como acción estándar gastás dos usos de reprender: todos los seres vivos a 9 metros reciben 1d6 de daño y te curás el total drenado, sin superar tu máximo. No daña constructos ni muertos vivientes.','Divina')),
24027:('Vitalidad sagrada',_a('Expulsar muertos vivientes.','como acción estándar gastás un intento de expulsión para ser inmune durante 1 minuto al daño y drenaje de características y al drenaje de energía.','Divina')),
24028:('Venganza sagrada',_a('Expulsar muertos vivientes.','como acción gratuita gastás un intento de expulsión: +2d6 de daño cuerpo a cuerpo contra muertos vivientes hasta el fin del asalto.','Divina')),
24042:('Magia lunar de Cormanthor',_a('Conjuros de nivel 3, Saber (Arcanos) 4.','de noche tus conjuros ganan +2 al nivel de lanzador. No funciona de día, bajo tierra ni con tormenta.')),
24043:('Pacto de Jergal',_a('Gran fortaleza, Saber (Arcanos) 4.','+2 a las salvaciones contra energía negativa.')),
24049:('Furia temeraria',_a('Furia, Constitución 13.','al entrar en furia sufrís -2 extra a la CA y ganás +2 extra a Fuerza y Constitución. Se suman a la furia mayor y poderosa.')),
24055:('Atleta ágil',_a('Saltar 1.','usás Destreza en lugar de Fuerza para saltar.')),
24056:('Furia compartida',_a('Furia, compañero animal.','compartís tu furia con tu compañero animal si está a menos de 1,5 metros.')),
24739:('Estallido ígneo',_res(2,'como acción estándar creás una explosión de 1,5 metros de radio a 9 metros: 1d6 de fuego por nivel de tu mayor conjuro de fuego disponible (Reflejos mitad).','de fuego')),
24740:('Rayo de tormenta',_res(3,'como acción estándar lanzás una línea eléctrica de 6 metros: 1d6 por nivel de tu mayor conjuro de electricidad disponible (Reflejos mitad).','de electricidad')),
24741:('Ráfaga invernal',_res(2,'podés crear un cono de frío de 4,5 metros: 1d4 por nivel de tu mayor conjuro de frío disponible (Reflejos mitad).','de frío')),
24743:('Toque nauseabundo',_res(3,'los seres vivos que alcances con un toque cuerpo a cuerpo quedan indispuestos tantos asaltos como el nivel de tu mayor conjuro de nigromancia disponible (con Fortaleza, 1 asalto).','de nigromancia')),
24745:('Salto dimensional',_res(4,'como acción estándar te teletransportás 1,5 metros por nivel de tu mayor conjuro de teletransporte disponible, a un lugar que veas, con tu carga pero sin otras criaturas (salvo el familiar).','de teletransporte')),
24750:('Ojos de luz solar',_res(2,'como acción rápida ves con normalidad en cualquier iluminación, incluso oscuridad mágica, hasta 3 metros por nivel de tu mayor conjuro de luz disponible, durante 1 asalto.','de luz')),
25995:('Enjambre de flechas',_a('Destreza 23, Disparo a bocajarro, Disparo rápido, Soltura con el arco usado.','como acción de asalto completo disparás una flecha con tu mejor bono a cada enemigo a 9 metros. Un guerrero puede elegirla como dote adicional.','Épica')),
25997:('Investigador',_a('','+2 a Averiguar intenciones y Buscar.')),
26005:('Puño de los cielos',_a('Golpe sin armas mejorado, Sabiduría 15, Golpe ki sagrado, alineamiento bueno.','tu Puño aturdidor tiene +2 a la CD contra malignos; si aturde, el asalto siguiente queda además tambaleante.','Exaltada','bueno')),
26007:('Voto de castidad',_a('Voto sagrado.','+4 de perfección a Voluntad contra hechizos de embelesar y fantasmagorías.','Exaltada','bueno')),
26008:('Don de la fe',_a('Sabiduría 13.','+2 a las salvaciones contra miedo, desesperación y efectos mentales parecidos (no contra hechizar ni compulsiones).','Exaltada','bueno')),
26016:('Gran grito ki',_a('Grito ki, Carisma 13, ataque base +9.','con tu grito ki los enemigos quedan presas del pánico 2d6 asaltos si fallan Voluntad (CD 10 + la mitad de tu nivel + Carisma): -2 a ataques, salvaciones y pruebas, pueden soltar lo que sostienen y huyen.')),
26017:('Grito ki',_a('Ataque base +1, Carisma 13.','como acción estándar, los enemigos a 9 metros con menos DG que vos pueden quedar estremecidos 1d6 asaltos (Voluntad CD 10 + la mitad de tu nivel + Carisma). Una vez por día.')),
26019:('Golpe desequilibrante',_a('Golpe sin armas mejorado, Puño aturdidor o ataque aturdidor, Sabiduría 15.','contra un humanoide, tu ataque sin armas hace daño normal y, si falla Reflejos (CD 10 + la mitad de tu nivel + Sabiduría), queda desequilibrado 1 asalto: pierde la Destreza a la CA y quien lo ataca gana +2.')),
26022:('Defensa de combate',_a('Concentración de combate, Esquiva, Destreza 13, Sabiduría 13, ataque base +6.','mientras mantenés la concentración de combate ganás +1 de esquiva a la CA (+2 con tres o más dotes de forma de combate). Un guerrero puede elegirla como dote adicional.','Forma de combate')),
26023:('Estabilidad de combate',_a('Concentración de combate, Sabiduría 13, ataque base +3.','+4 para resistir embestidas, desarmes, presas, arrollamientos y derribos (+8 con tres o más dotes de forma de combate). Un guerrero puede elegirla como dote adicional.','Forma de combate')),
26025:('Vigor de combate',_a('Concentración de combate, Sabiduría 13, ataque base +9.','mientras mantenés la concentración de combate tenés curación rápida 2 (4 con tres o más dotes de forma de combate). Un guerrero puede elegirla como dote adicional.','Forma de combate')),
27136:('Tiro con arco montado',_a('Montar 4.','con arco o ballesta a caballo sufrís solo -2 al ataque en lugar de -4.')),
}
_orig={f:_txt3(FT.rows[f]) for f in list(_ES3)+[3128,4218,5387] if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items():
    _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n3=0
for _f,(_n,_t) in _ES3.items():
    for _g in (_porTexto.get(_orig.get(_f),[]) if _orig.get(_f) else []): _par(_g,_n,_t); _n3+=1
# familias: el nombre lleva la escuela o el rasgo
for _f in (3128,4218):
    for _g in (_porTexto.get(_orig.get(_f),[]) if _orig.get(_f) else []):
        _nm=_nom3(FT.rows[_g]); _e=next((v for k,v in _ESC.items() if k in _nm),None)
        if not _e: continue
        if _f==3128: _par(_g,'Penetración de conjuros enfocada (%s)'%_e,_a('Soltura épica y Soltura con la escuela, Penetración de conjuros, conjuros de nivel 9.','+4 para superar la resistencia a conjuros con la escuela de %s. Se suma a los demás bonos.'%_e,'Épica'))
        else: _par(_g,'Soltura con tatuajes: %s'%_e,_a('Lanzador arcano de nivel 1.','+1 a la CD y a la penetración de conjuros con %s. Además fija tu escuela de especialización como Mago Rojo.'%_e))
        _n3+=1
_RASGO={'Bulging':('ojos saltones','+2 a Avistar'),'Flexible':('miembros flexibles','+2 a las presas'),'Segmented':('ojos segmentados','+3 a Buscar'),'Sticky':('dedos pegajosos','+3 a Trepar'),'Tail':('cola','+4 a Equilibrio')}
for _g in (_porTexto.get(_orig.get(5387),[]) if _orig.get(5387) else []):
    _nm=_nom3(FT.rows[_g]); _e=next((v for k,v in _RASGO.items() if k in _nm),None)
    if _e: _par(_g,'Sangre aberrante (%s)'%_e[0],_a('Humanoide.','tenés %s: %s.'%_e,'Aberrante')); _n3+=1
print('dotes traducidas tanda 3',_n3)

# ---- tanda 4 ----
_SIMB={3390:('mano','guantes'),3391:('cabeza','casco'),3392:('pecho','armadura'),3393:('brazo','arma'),3394:('cuello','capa')}
_ES4={
3257:('Golpe brutal con escudo',_a('Carga con escudo, Golpe de escudo mejorado, ataque base +6.','como acción de asalto completo atacás con el escudo; además del daño, el objetivo debe salvar Fortaleza (CD 10 + la mitad de tu nivel + Fuerza) o queda atontado 1 asalto. Cuerpo a cuerpo hace un golpe de escudo y a distancia carga (con los beneficios de Carga con escudo). No atonta a constructos, cienos, plantas, muertos vivientes, incorpóreos ni inmunes a críticos.')),
4975:('Exhalación enmarañante',_a('Subtipo Sangre de dragón, arma de aliento.','al activarla, tu aliento hace la mitad de daño y enmaraña 1d4 asaltos a los afectados. Si el aliento es de energía, sufren 1d6 de ese tipo por asalto mientras dure.\n\nSi no tenés sangre de dragón (por raza, Devoto de dragón, Discípulo del dragón, Toque de dragón o Herencia dracónica) y la elegís, perderás el nivel o no podrás subir.','Canalización de aliento')),
24744:('Toque sanador',_res(2,'como acción estándar curás al tocar 3 puntos por nivel de tu mayor conjuro de conjuración (curación) disponible. Solo sirve con quien tenga la mitad de sus puntos de golpe o menos, y cura hasta esa mitad. No afecta a quien no puede curarse con conjuros de curar.','de conjuración (curación)')),
24751:('Toque de distracción',_res(3,'como acción estándar nublás la mente de una criatura a 9 metros: -2 en su próxima tirada de ataque o salvación de Reflejos. Dura tantos asaltos como el nivel de tu mayor conjuro de encantamiento disponible y no se acumula. Es un efecto de compulsión que afecta la mente.','de encantamiento')),
24752:('Sudario umbrío',_a(_RV%3,'mientras tengas disponible un conjuro de oscuridad de nivel 3 o más, como acción estándar nublás la visión de un enemigo a 9 metros: si falla Voluntad, sus ataques fallan un 5% por nivel de ese conjuro hasta tu próxima acción. No afecta a quien no depende de la vista, y Lucha a ciegas funciona como siempre.\n\nAdemás, ganás visión en la oscuridad hasta 3 metros (o +3 metros si ya la tenés).','Reserva')),
26024:('Golpe de combate',_a('Concentración de combate, Sabiduría 13, otras dos dotes de forma de combate, ataque base +15.','como acción rápida podés terminar la concentración de combate para sumar al ataque y al daño, hasta el fin de tu turno, tu cantidad de dotes de forma de combate. Perdés enseguida los beneficios que dependen de mantener la concentración. Un guerrero puede elegirla como dote adicional.','Forma de combate')),
}
_n4=0
for _f,(_n,_t) in _ES4.items():
    if _f in FT.rows: _par(_f,_n,_t); _n4+=1
for _f,(_p,_o) in _SIMB.items():
    if _f in FT.rows:
        _par(_f,'Marca maligna: %s'%_p,_a('Alineamiento maligno. Necesaria para Amado por los liches.','en tu %s llevás un símbolo que te señala como siervo del mal. Si está a la vista (sin nada equipado en la ranura de %s) ganás +2 a Intimidar y Persuasión.'%(_p,_o),'Vil','maligno')); _n4+=1
print('dotes traducidas tanda 4',_n4)

# ---- tanda 5: dotes de clase y raciales cortas (se aplica a las filas con la misma descripcion) ----
def _c(t,req,ben,sel=False):
    return 'Tipo de dote: %s\n'%t+('Requisitos: %s\n'%req if req else '')+'\nBeneficio: '+ben+'\n\n'+('Uso: se activa.' if sel else 'Uso: automático.')
_CL='De clase'; _RA='Racial'; _LE='Legado'; _AD='Aura dracónica'
_ES5={
2960:('Urdimbre sombría',_c('General','Adorar a Shar (los clérigos necesitan dos de los dominios Oscuridad, Mal y Fuego).','+1 a la CD y a superar la resistencia a conjuros con Encantamiento, Ilusión, Nigromancia y conjuros de oscuridad. Con Evocación y Transmutación (salvo oscuridad) tu nivel de lanzador baja en 1. No podés lanzar conjuros de luz.\n\nUn clérigo sin esos dominios tendrá que rehacer sus dotes, o no podrá subir si es de nivel 1.')),
3163:('Estigmas',_c('Exaltada','Nimbo de luz, alineamiento bueno.','como acción gratuita sufrís daño temporal de Constitución (2, 4, 6 u 8). Por cada 2 puntos, tocando a un aliado le curás 1 punto de daño de Constitución por nivel que tenga y sus enfermedades; podés tocar a un aliado por cada punto sufrido. Las heridas sangran durante 1 hora y hasta entonces la Constitución no se recupera.\n\nPodés elegirla sin ser bueno, pero no te dará ningún beneficio.',True)),
3165:('Nimbo de luz',_c('Exaltada','Alineamiento bueno.','te envuelve una luz que te señala como campeón del bien: +2 de circunstancia a Persuasión y Averiguar intenciones con criaturas buenas. Ilumina 1,5 metros con luz brillante y 3 metros en penumbra; podés apagarla y encenderla como acción gratuita.\n\nPodés elegirla sin ser bueno, pero no te dará ningún beneficio.')),
4261:('Caballeros del Círculo Medio','Caballero del Círculo Medio.'),
2914:('Volver a la forma verdadera','Usalo para volver a tu forma verdadera.'),
2915:(None,'Las casillas de cambio rápido te permiten transformarte al instante en formas elegidas de antemano.'),
4148:('Aumento de armadura dracónica','Tus escamas siguen engrosándose en niveles épicos y te dan más CA.'),
4149:('Resistencia a conjuros dracónica','Tu sangre dracónica te da resistencia a conjuros 20 + nivel de Discípulo del dragón.'),
2371:('Engendro de la escarcha','Curtido por los inviernos de Rashemen, el bersérker de las runas gana resistencia al frío 5.'),
4130:('Inmunidad dracónica','Ganás una inmunidad según tu tipo de Discípulo del dragón. No todos la reciben.'),
27137:('Canción de libertad','Esta canción quita los encantamientos a tu público como Romper encantamiento.'),
1891:('Aura dracónica adicional: sentidos',_c(_AD,'','vos y tus aliados sumáis a Avistar y Escuchar el nivel del aura.',True)),
1892:('Aura dracónica adicional: aguante',_c(_AD,'','vos y tus aliados sumáis a Fortaleza el nivel del aura.',True)),
1884:('Aura dracónica adicional: perspicacia',_c(_AD,'','vos y tus aliados sumáis el nivel del aura a Saber y a Conocimiento de conjuros.',True)),
1894:('Aura dracónica adicional: dureza',_c(_AD,'','vos y tus aliados ganáis reducción de daño igual al nivel del aura.',True)),
1840:('Aura dracónica adicional: poder mágico',_c(_AD,'','vos y tus aliados sumáis el nivel del aura para superar la resistencia a conjuros.',True)),
1885:('Aura dracónica adicional: presencia',_c(_AD,'','vos y tus aliados sumáis el nivel del aura a Persuasión, Engañar e Intimidar.',True)),
1890:('Aura dracónica adicional: determinación',_c(_AD,'','vos y tus aliados sumáis el nivel del aura a Concentración y a las salvaciones contra miedo.',True)),
2343:('Aura de miedo','Los enemigos cercanos al Devastador sufren -2 a todas las salvaciones durante 3 asaltos, más 1 por nivel de Devastador.'),
4612:('Reunir horda I',_c(_CL,'Señor de la guerra orco 1.','invocás 2 orcos que luchan a tu lado.',True)),
4613:('Reunir horda II',_c(_CL,'Señor de la guerra orco 3.','invocás 4 orcos que luchan a tu lado.',True)),
24040:('Soltura con conjuros (frío)',_c('General','','+1 a la CD de tus conjuros de frío.')),
24041:('Soltura mayor con conjuros (frío)',_c('General','Soltura con conjuros (frío).','+2 a la CD de tus conjuros de frío.')),
8800:('Invertir esencia',_c('Encarnum','Encarnum.','permite al moldeador de almas repartir esencia.',True)),
5214:('Lámpara viva',_c(_RA,'Asherati.','podés brillar como una fuente de luz intensa.',True)),
2461:('Detectar el mal',_c(_CL,'Verdugo de Domiel 1.','como el conjuro Detectar el mal, a voluntad.',True)),
3137:('Curación rápida 1',_c(_CL,'Soldado de la luz 7, Señor verde 5 o Maestro del bosque 10.','regenerás 1 punto de golpe por asalto.')),
3138:('Curación rápida 2',_c(_CL,'Soldado de la luz 10.','regenerás 2 puntos de golpe por asalto.')),
3314:('Curación rápida 3',_c(_CL,'Soldado de la luz 20.','regenerás 3 puntos de golpe por asalto.')),
3141:('Compañero energón',_c(_CL,'Soldado de la luz 4.','podés invocar un ajeno bueno.',True)),
1862:('Cadencia del paso lejano',_c(_CL,'Acólito del ego 2.','podés usar Puerta dimensional como el conjuro.',True)),
4679:('Alterar el propio aspecto',_c(_RA,'Fey\'ri.','podés tomar la forma de un elfo a voluntad.',True)),
2518:('Resistencia a las llamas',_c(_CL,'Acólito de la piel 2.','resistencia al fuego 20.')),
2522:('Resistencia al frío',_c(_CL,'Acólito de la piel 6.','resistencia al frío 20.')),
2530:('Resistencia al ácido',_c(_CL,'Acólito de la piel 14.','resistencia al ácido 20.')),
2531:('Resistencia a la electricidad',_c(_CL,'Acólito de la piel 18.','resistencia a la electricidad 20.')),
2517:('Vestir al infernal',_c(_CL,'Acólito de la piel 1.','+1 de armadura natural, +2 a Destreza y visión en la oscuridad.')),
2521:('Adaptación de la piel',_c(_CL,'Acólito de la piel 5.','+2 de armadura natural y +2 a Constitución.')),
2525:('Invocar infernal',_c(_CL,'Acólito de la piel 9.','invocás un vrock una vez por día.',True)),
4513:('Cambiar de forma (canino)',_c(_RA,'Arconte canino.','podés tomar la forma de un perro normal.',True)),
5384:('Salto',_c(_RA,'Hybsil.','como el conjuro Salto, una vez por día (nivel de lanzador 1).',True)),
5382:('Imagen múltiple',_c(_RA,'Hybsil.','como el conjuro Imagen múltiple, una vez por día (nivel de lanzador 1).',True)),
5383:('Luces danzantes',_c(_RA,'Hybsil.','como el conjuro Luces danzantes, una vez por día (nivel de lanzador 1).',True)),
5028:('El caminante invisible','Se obtiene al lanzar el conjuro épico Caminante invisible: podés volverte invisible o visible a voluntad.'),
2360:('Ritos del caminante de sombras','Contactás con los Señores de las sombras y sacrificás 10000 monedas de oro para poder tomar la clase de prestigio Señor de las sombras.'),
2932:('Daño sin armas',_c(_CL,'Puño sagrado 1.','tus niveles de Puño sagrado se suman a los de monje para el daño sin armas.')),
5419:('Lanzar rocas',_c(_RA,'Turlemoi.','podés lanzar rocas como ataque a distancia.',True)),
3575:('Terminar proyección',_c(_CL,'Baelnorn 3.','terminás la proyección cuando quieras.',True)),
3243:('Inmunidad a la electricidad',_c(_CL,'Señor de la tormenta 9.','sos inmune a la electricidad.')),
3240:('Resistencia a la electricidad 10',_c(_CL,'Señor de la tormenta 1.','resistencia a la electricidad 10.')),
3241:('Resistencia a la electricidad 15',_c(_CL,'Señor de la tormenta 4.','resistencia a la electricidad 15.')),
3242:('Resistencia a la electricidad 20',_c(_CL,'Señor de la tormenta 7.','resistencia a la electricidad 20.')),
3247:('Conflagración elemental',_c(_CL,'Señor de la tormenta 10.','una vez por día invocás un elemental enorme.',True)),
22798:('Buscadragones',_c(_LE,'Ritual de legado menor.','a voluntad lanzás Detectar dragones (nivel de lanzador 5).',True)),
22802:('Maximizar súbito',_c(_LE,'Ritual de legado intermedio.','3 veces por día maximizás el próximo conjuro que lances.',True)),
22817:('Luz del día',_c(_LE,'Ritual de legado intermedio.','desde el nivel 12 lanzás Luz del día a voluntad (nivel de lanzador 10).',True)),
22867:('Detectar magia',_c(_LE,'Ritual de legado menor.','desde el nivel 5 detectás magia a voluntad (nivel de lanzador 5).',True)),
22838:('Avivar las llamas',_c(_LE,'Ritual de legado intermedio.','desde el nivel 15 usás a voluntad la maniobra de avivar las llamas.',True)),
22876:(None,_c(_LE,'Ritual de legado mayor.','desde el nivel 19 te teletransportás una vez por día (nivel de lanzador 20).',True)),
22743:('Parlamento de peces',_c(_LE,'Ritual de legado menor.','desde el nivel 5 lanzás Hechizar animal a voluntad (nivel de lanzador 5).',True)),
22775:('Percibir infernales',_c(_LE,'Ritual de legado menor.','desde el nivel 6 podés detectar el mal (nivel de lanzador 5).',True)),
2344:('Corte cruel','Al impactar hacés además 1d4 de daño temporal de Constitución.'),
2345:('Semblante del terror','Una vez por día, con un ataque de toque, provocás un efecto como Asesino fantasmal (CD 14 + niveles de Devastador).'),
2406:('Oído de Milil',_c(_CL,'Maestro arpista 6.','+4 a Escuchar.')),
2408:('Orel de Deneir',_c(_CL,'Maestro arpista 8.','+4 a Conocimiento de conjuros.')),
2403:('Fabricar objeto de maestro arpista',_c(_CL,'Maestro arpista 2.','una vez por día podés preparar una poción mágica.',True)),
5173:('Luchador legendario',_c('Épica','Golpe sin armas mejorado, Fuerza 21, Destreza 21.','+10 a todas las pruebas de presa.')),
4563:('Cambio rápido',_c(_RA,'Cambiante.','hacés el cambio de forma menor como acción de movimiento.',True)),
4809:('Salto mental',_c('Psiónica','Fuerza 13, Saltar 5.','gastás tu concentración psiónica para saltar con +10.',True)),
2643:('Defensor del Zulkir',_c(_CL,'Caballero de Thay 2.','+2 al ataque y al daño contra cualquier monstruo que te ataque.')),
4409:('Invocar muerto viviente menor',_c(_CL,'Siervo de Orcus 5.','una vez por día invocás un mohrg.',True)),
4412:('Invocar muerto viviente mayor',_c(_CL,'Siervo de Orcus 9.','una vez por día invocás una momia mayor.',True)),
1859:('Cadencia de la fortaleza viviente',_c(_CL,'Acólito del ego 10.','sos inmune a los críticos durante un asalto por nivel de clase.',True)),
2833:('Ampliar súbito',_c('Metamágica','','una vez por día aplicás Ampliar conjuro al próximo conjuro que lances.',True)),
2831:('Prolongar súbito',_c('Metamágica','','una vez por día aplicás Prolongar conjuro al próximo conjuro que lances.',True)),
24730:('Aura de desesperación','Desde el nivel 3, el guardia negro irradia un aura maligna: los enemigos a 3 metros sufren -2 a todas las salvaciones.'),
1826:('Sangre helada',_c(_CL,'Furioso de la escarcha 1.','sos inmune a las armas hirientes y a desangrarte.')),
3327:('Inmunidad elemental',_c(_CL,'Invocador vinculado 9.','ganás inmunidad a la energía elegida.')),
4641:('Respirar bajo el agua',_c(_RA,'Según la raza.','podés dar a una criatura la capacidad de respirar agua durante 24 horas.',True)),
4521:('Resistencia elan',_c(_RA,'Elan.','gastás 1 punto de poder para ganar +4 a todas las salvaciones durante un asalto.',True)),
4432:('Toque electrizante','Un mechanatrix puede usar Toque electrizante una vez por día como un hechicero de nivel 1 o de su nivel de personaje, lo que sea mayor.'),
2333:('Saber de artefactos',_c('General','Discípulo de Dispater 1.','+2 a Desarmar trampas.')),
4273:('Zona de profanación mayor',_c(_CL,'Nigromante verdadero 5.','tu aura crece a 3 metros por nivel.')),
4092:('Retener la carga: ataque de toque',_c('Especial','Lanzador de conjuros.','implementa los ataques de toque de los conjuros cuando retenés la carga.',True)),
5195:('Maniobras de combate',_c('General','Se otorga a todos al crear el personaje.','permite usar las maniobras de Presa y Desarme.',True)),
}
_t5={f:_txt3(FT.rows[f]) for f in list(_ES5)+[7904,7908,7901,2933,1886,1828,2532,2527] if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n5=0
def _grupo(f): return _porTexto.get(_t5.get(f),[]) if _t5.get(f) else []
for _f,(_n,_t) in _ES5.items():
    for _g in _grupo(_f): _par(_g,_n or _nom3(FT.rows[_g]),_t); _n5+=1
for _f,_cat in ((7904,'exótica'),(7908,'simple'),(7901,'marcial')):
    for _g in _grupo(_f): _par(_g,_nom3(FT.rows[_g]),_c('Competencia','','sos competente con el arma %s indicada en el nombre.'%_cat)); _n5+=1
for _g in _grupo(2933): _par(_g,_nom3(FT.rows[_g]).replace('Sacred AC','CA sagrada'),_c(_CL,'Puño sagrado 1.','+1 a la CA cada 5 niveles.')); _n5+=1
for _f,_ben in ((1886,'vos y tus aliados ganáis resistencia a la energía del aura igual a 5 veces su nivel.'),(1828,'vos y tus aliados sumáis el nivel del aura a la CD de las aptitudes de esa energía.')):
    for _g in _grupo(_f): _par(_g,_nom3(FT.rows[_g]).replace('Bonus Draconic Aura','Aura dracónica adicional'),_c(_AD,'',_ben,True)); _n5+=1
for _f,_nm,_ben in ((2532,'Poder mental','+2 a Inteligencia en los niveles 16 y 26.'),(2527,'Poder físico','+2 a Constitución en los niveles 11, 21 y 30.')):
    for _g in _grupo(_f): _par(_g,_nm+' '+_nom3(FT.rows[_g]).split()[-1],_c('Épica de clase','Acólito de la piel épico.',_ben)); _n5+=1
print('dotes traducidas tanda 5',_n5)

# ---- tanda 6: legado y dotes de clase ----
def _L(n,lv,uso,que,cl,rit,extra=''):
    return (n,_c(_LE,'Ritual de legado %s.'%{1:'menor',2:'intermedio',3:'mayor'}[rit],'desde el nivel %d, %s podés usar %s como el conjuro%s.%s'%(lv,uso,que,' (nivel de lanzador %d)'%cl if cl else '',extra),True))
_V='a voluntad,';_1='una vez por día';_2='dos veces por día';_3='tres veces por día'
def _K(n,clase,ben,sel=False,t=_CL): return (n,_c(t,clase,ben,sel))
def _p6(f,n,t):
    r=FT.rows[f]
    if int(r['description'])<B0: return 0      # texto del juego base: ya esta en espanol
    _par(f,n if int(r['feat'])>=B0 else None,t); return 1
_ES6={
22819:_L('Romper encantamiento',16,_1,'Romper encantamiento',11,3),
22809:_L('Localizar objeto',1,_3,'Localizar objeto',0,1),
22840:_L('Detectar el mal',10,_V,'Detectar el mal',10,1),
22879:_L('Corcel fantasmal',16,_1,'Corcel fantasmal',10,2),
22880:_L('Contorno borroso',18,_3,'Contorno borroso',15,3),
22789:_L('Gracia sanadora de los Poderes Verdes',18,'cuatro veces por día','Curar heridas críticas',10,3),
22795:_L('Detectar seres vivos',9,_3,'Detectar seres vivos',5,1),
22767:_L('Shillelagh',5,_1,'Shillelagh',5,1),
22788:_L('Luz del día',9,_1,'Luz del día',5,1),
22836:_L('Sacudir la tierra',19,_1,'Terremoto',17,3),
22765:_L('Ráfaga de viento',6,_1,'Ráfaga de viento',5,1),
22777:_L('Toque de vida',7,_3,'Curar heridas leves',5,1),
22724:_L('Visión verdadera',18,_1,'Visión verdadera',13,3),
22873:_L('Percibir demonios',5,_V,'Detectar el mal (ajenos malignos)',5,1),
22739:_L('Virtud negada',6,_1,'Protección contra el bien',5,1),
22751:_L('Sostener la moral',5,_1,'Bendecir',5,1),
22834:_L('Colmillos de piedra',16,_2,'Estalagmita súbita',13,2),
22770:_L('Perspicacia del búho',13,_1,'Perspicacia del búho',10,2),
22835:_L('Alzar la tierra',17,_2,'Huesos de la tierra',15,3),
22723:_L('Fisgón taimado',8,_1,'Empatía',5,1),
22710:_L('Ojos de sombra',6,_1,'Visión en la oscuridad',5,1),
22774:_L('Visión en la oscuridad',6,_1,'Visión en la oscuridad',5,1),
22745:_L('Vástago del mar',14,_1,'Convocar aliado natural IV',10,2),
22729:_L('Demostración de fuerza',5,_1,'Imagen múltiple',5,1),
22734:_L('Piel pétrea',20,_1,'Piel pétrea',15,3),
22772:_L('Furia salvaje',17,_3,'Furia',15,3),
22744:_L('Ocultación del kraken',6,_3,'Oscuridad',3,1),
22711:_L('Zancada larga',8,_3,'Zancada larga',5,1),
22722:_L('Rayo del destino helado',19,_2,'Rayo polar',20,3),
22761:_L('Campo antimagia',16,_1,'Campo antimagia',11,2),
22786:_L('Desviar virotes',5,_1,'Protección contra flechas',5,1),
22720:_L('Picadura de serpiente',5,_3,'Proyectil mágico',5,1),
22763:_L('Inmunidad a conjuros mayor',20,_1,'Manto de conjuros mayor',20,3),
22714:_L('Negar las Simas de la Red Demoníaca',16,_2,'Protección contra el mal',10,2),
22762:_L('Contramagia',18,_1,'Disipar magia mayor',15,3),
22828:_L('Agrandar persona',10,_V,'Agrandar persona sobre vos',5,1),
22780:_L('Integridad corporal',18,_1,'Sanar, solo sobre vos,',15,3),
22811:_L('Luces danzantes',5,_V,'Luces danzantes, Luz o Destello',5,1),
22866:_L('Leer magia',5,_V,'Leer magia',5,1),
22869:_L('Luz del día',7,_1,'Luz del día (la emite Durindana)',5,1),
22748:_L('Tótem sanador',19,_2,'Curar heridas críticas (solo sobre vos)',15,3),
22759:_L('Buscamagos',5,_V,'Detectar magia',5,1,' Por ahora no hace nada.'),
22851:_L('Toque electrizante',6,_1,'Toque electrizante (activarlo es acción rápida)',5,1),
22843:_K('Resistencia','Ritual de legado mayor.','desde el nivel 20, una vez por día ignorás el daño durante un asalto.',True,_LE),
22845:_K('Hoja de la pesadilla de zafiro','Ritual de legado menor.','desde el nivel 5 usás esa maniobra cinco veces por día.',True,_LE),
22839:_K('Llama del sierpe','Ritual de legado mayor.','desde el nivel 19 usás la maniobra de la llama del sierpe tres veces por día.',True,_LE),
22837:_K('Hoja ardiente','Ritual de legado intermedio.','desde el nivel 12 usás la maniobra de la hoja ardiente hasta tres veces por día.',True,_LE),
22846:_K('Aplomo psíquico','Ritual de legado menor.','desde el nivel 8, tres veces por día sumás Concentración a Equilibrio durante un asalto.',True,_LE),
22725:_K('Presciencia del arco','Ritual de legado mayor.','desde el nivel 20, una vez por día sumás +15 de perspicacia a una tirada de ataque.',True,_LE),
22718:_K('Vigor perdurable','Ritual de legado menor.','desde el nivel 5, una vez por día eliminás los penalizadores a una característica.',True,_LE),
22864:_K('Recoger piedras','Ritual de legado intermedio.','desde el nivel 15 lanzás rocas que hacen 2d6 + Fuerza contundente.',True,_LE),
22859:_K('Incorpóreo','Ritual de legado mayor.','desde el nivel 20, tres veces por día, como acción rápida, sos incorpóreo hasta tu próximo turno.',True,_LE),
4274:_K('Consumir energía','Nigromante verdadero 10.','lanzás Consumir energía una vez por día.',True),
27138:_K('Conjuros con armadura ligera','Bardo 1 y Cantor de la espada 1.','la armadura ligera no te da fallo de conjuro arcano.'),
2816:_K('Maestro de la energía','Hierofante 1.','+4 a las pruebas y al daño de expulsión.'),
1893:_K('Aura dracónica adicional: celeridad','','vos y tus aliados sumáis el nivel del aura a Saltar y ganáis 5% de velocidad por nivel del aura.',True,_AD),
2410:_K('Saber arpista','Maestro arpista 1.','sumás tu nivel de clase a Saber.'),
3322:_K('Resistencia elemental 5','Invocador vinculado 1.','resistencia 5 a la energía elegida.'),
3323:_K('Resistencia elemental 10','Invocador vinculado 3.','resistencia 10 a la energía elegida.'),
3324:_K('Resistencia elemental 15','Invocador vinculado 5.','resistencia 15 a la energía elegida.'),
3325:_K('Resistencia elemental 20','Invocador vinculado 7.','resistencia 20 a la energía elegida.'),
4611:_K('Liberar horda','Señor de la guerra orco.','despedís a la horda invocada; podés volver a llamarla más tarde.',True),
2523:_K('Mirada del abismo','Acólito de la piel 7.','16d6 de daño por fuego a un objetivo. Una vez por día.',True),
3315:_K('Maximizar expulsión','Soldado de la luz 16.','tu daño de expulsión se multiplica por 2.',False,'General'),
4634:_K('Toque de la suerte','Según la raza.','+2 a las salvaciones para vos o un aliado a 9 metros durante un asalto.',True,_RA),
2830:_K('Potenciar súbito','Una dote metamágica.','una vez por día aplicás Potenciar conjuro al próximo conjuro que lances.',True,'Metamágica'),
2832:_K('Maximizar súbito','Una dote metamágica.','una vez por día aplicás Maximizar conjuro al próximo conjuro que lances.',True,'Metamágica'),
2959:_K('Doble de sombra','Adepto de las sombras 10.','lanzás Proyectar imagen una vez por día; dura un asalto.',True),
4405:_K('Toque de miedo','Siervo de Orcus 2.','tres veces por día lanzás Causar miedo.',True),
1854:_K('Cadencia de la piel de hierro','Acólito del ego 2.','reducción de daño igual al doble de tus cadencias mórficas.',True),
1856:_K('Cadencia del conjuro tragado','Acólito del ego 2.','resistencia a conjuros 15 + el doble de tus cadencias mórficas.',True),
1853:_K('Cadencia del toro poderoso','Acólito del ego 2.','durante 1 minuto ganás en Fuerza un bono igual a tus cadencias mórficas.',True),
1855:_K('Cadencia del corazón de oso','Acólito del ego 2.','durante 1 minuto ganás en Constitución un bono igual a tus cadencias mórficas.',True),
1857:_K('Cadencia de la herida perdida','Acólito del ego 2.','curación rápida igual a tus cadencias mórficas, 1 asalto por nivel de clase.',True),
4819:_K('Soltura con rayos','Ataque base +1.','+1 al ataque con conjuros de rayo.',False,'General'),
26011:_K('Soltura con ataques de toque','Ataque base +1.','+1 al ataque con conjuros de toque.',False,'General'),
4820:_K('Soltura épica con rayos','Nivel 21, Soltura con rayos.','+2 al ataque con conjuros de rayo.',False,'Épica'),
26012:_K('Soltura épica con ataques de toque','Nivel 21, Soltura con ataques de toque.','+2 al ataque con conjuros de toque.',False,'Épica'),
3340:_K('Tipo elemental','Invocador vinculado 10.','tu tipo pasa a Elemental y tu subraza a la de tu elemento.'),
3338:_K('Forma elemental','Invocador vinculado 10.','una vez por día tomás la forma de un elemental (máximo 10 horas).',True),
4434:_K('Martillo infernal','Maeluth.','una vez por día volvés impía un arma cuerpo a cuerpo durante 1 minuto.',True,_RA),
5272:_K('Soltura con conjuros corruptos','No ser bueno.','+1 a la CD de tus conjuros con componente corrupto.',False,'General'),
3111:_K('Aliento de dragón pleno','Semidragón, 6 DG, arma de aliento.','tu aliento deja de tener usos diarios: podés usarlo cada 1d4 asaltos.',False,'General'),
3490:_K('Fabricar cetro épico','Saber (Arcanos) 32, Conocimiento de conjuros 32.','podés fabricar cetros que superan los límites normales.',False,'Épica'),
3491:_K('Fabricar bastón épico','Saber (Arcanos) 35, Conocimiento de conjuros 35.','podés fabricar bastones que superan los límites normales.',False,'Épica'),
3488:_K('Fabricar objeto maravilloso épico','Saber (Arcanos) 26, Conocimiento de conjuros 26.','podés fabricar objetos maravillosos que superan los límites normales.',False,'Épica'),
3489:_K('Fabricar armas y armaduras mágicas épicas','Saber (Arcanos) 28, Conocimiento de conjuros 28.','podés fabricar armas y armaduras mágicas que superan los límites normales.',False,'Épica'),
3528:_K('Forjar anillo épico','Forjar anillo, Saber (Arcanos) 35, Conocimiento de conjuros 35.','podés forjar anillos que superan los límites normales.',False,'Épica'),
2000:_K('Ver casillas de dominio','Algún dominio adicional.','te dice qué dominio adicional está en cada casilla, para las dotes radiales de dominio.',True,'Dominio'),
1827:_K('Absorber frío','Furioso de la escarcha 3.','en furia, los conjuros de frío te curan en lugar de ser anulados por tu inmunidad.'),
5192:_K('Desarme a distancia','Disparo a bocajarro, Destreza 15, ataque base +5.','podés intentar desarmar a un objetivo a menos de 9 metros.',True,'General'),
3299:_K('Encantar arma +1','Guardia de Tempus 2.','das al arma de Tempus una aptitud +1 durante un minuto por nivel.',True),
3300:_K('Encantar arma +2','Guardia de Tempus 6.','das al arma de Tempus una aptitud +2 durante un minuto por nivel.',True),
3301:_K('Encantar arma +3','Guardia de Tempus 10.','das al arma de Tempus una aptitud +3 durante un minuto por nivel.',True),
3304:_K('Contorno de sombra','Señor de las sombras 2.','20% de ocultación en la oscuridad, bajo tierra o en un conjuro de oscuridad.'),
24731:_K('Aura de desesperación mejorada','Carisma 25, aura de desesperación.','tu aura da -4 de moral a todas las salvaciones.',False,'Épica'),
2340:_K('Piel de hierro','Discípulo de Dispater 7.','una vez por día, un efecto igual al conjuro Piel pétrea.',True,'General'),
3887:_K('Piel dracónica','Hechicero 1, Herencia dracónica.','+1 a la CA.',False,'Dracónica'),
2808:_K('Carga acrobática','Duelista 6.','cargás con libertad de movimiento contra enemigos a 3 metros o más.',True),
2812:_K('Parada elaborada','Duelista 7.','al luchar a la defensiva sumás tu nivel de clase a la CA.',True),
2803:_K('Garbo','Duelista 4.','+2 a Reflejos. No funciona con armadura.'),
2898:_K('Maniobras de combate','Se otorga a todos al crear el personaje.','permite usar Embestida, Carga, Embestida a la carga, Arrollar y Derribo.',True,'General'),
3127:_K('Disciplina del sol','Expulsar muertos vivientes, alineamiento bueno.','gastando dos intentos de expulsión, destruís a los muertos vivientes en lugar de expulsarlos.',True,'Divina'),
3191:_K('Cantoconjuro menor','Cantor de la espada 2.','con espada larga o estoque y la otra mano libre, +5 a Concentración.'),
4827:_K('Meditación psiónica','Sabiduría 13, Concentración 7.','recuperás la concentración psiónica con una acción de movimiento en lugar de asalto completo.',True,'Psiónica'),
4818:_K('Concentración psiónica','Ser una criatura psiónica.','con una prueba de Concentración CD 20 quedás psiónicamente concentrado.',True,'Psiónica'),
5323:_K('Señor de las sabandijas','Conocimiento de conjuros 24, Plaga tenaz, Convocar plaga.','como acción estándar lanzás Enjambre reptante o Dominar monstruo sobre sabandijas.',True,'Épica'),
4410:_K('Palidez de muerte','Siervo de Orcus 6.','una vez por día creás un aura de miedo que dura 1 minuto por nivel de clase.',True),
5435:_K('Bendición de batalla','Paladín.','mientras está activa podés apresurar un conjuro de paladín por asalto, pero no lanzar conjuros de otras clases.',True,'General'),
22637:_K('Aura de miedo','Liche 2.','tus enemigos deben salvar Voluntad (CD 10 + la mitad de tu nivel + Carisma) o quedar presas del miedo.',True),
3033:_K('Anatomía indiscernible','Maestro de los cienos 6.','sos inmune a críticos y ataques furtivos.'),
4025:_K('Atravesar las montañas','Místico henshin 9.','te volvés etéreo como con Forma etérea, 2 asaltos por nivel y día.',True),
4433:_K('Cambiar de forma (wispling)','Wispling.','una vez por día usás Alterar el propio aspecto como un hechicero de nivel 2; podés tomar la forma de cualquier humanoide a una categoría de tamaño de distancia.',True,_RA),
2402:_K('Sonrisa de Tymora','Maestro arpista 9.','dos veces por día, vos o un objetivo ganáis +2 a todas las salvaciones durante 5 turnos.',True),
2645:_K('Última resistencia','Caballero de Thay 4.','2d10 puntos de golpe temporales a los aliados a 9 metros durante tantos asaltos como tu nivel de clase + Carisma.',True),
4309:_K('Cancelar frenesí','Frenético 1.','si superás Voluntad CD 20, terminás el frenesí.',True),
2940:_K('Armadura interior','Puño sagrado 10.','+4 a la CA y a todas las salvaciones y resistencia a conjuros 25, tantos asaltos como tu modificador de Sabiduría.',True),
3023:_K('Toque viscoso menor (hongo fosforescente)','Maestro de los cienos 1.','la zona tocada brilla con una luz violeta, como el conjuro Luz, hasta que se limpie el hongo.',True),
}
for _i,(_f,_n) in enumerate(((4284,1),(4285,2),(4286,3),(4287,4),(4288,5))):
    _o,_x=(('300','30'),('800','80'),('3000','300'),('6750','675'),('12000','1200'))[_i]
    _ES6[_f]=_K('Emplumado +%d'%_n,'Arquero sin par %d.'%(2*_n),'creás un montón de 99 flechas +%d por %s de oro y %s de experiencia.'%(_n,_o,_x),True)
_fam6={2500:('Mejorar salvación: Reflejos',_c(_CL,'Mata magos 1.','+1 a Reflejos cada vez que se toma.')),
 2505:('Mejorar salvación: Fortaleza',_c(_CL,'Mata magos 1.','+1 a Fortaleza cada vez que se toma.')),
 2948:('Velocidad sagrada',_c(_CL,'Puño sagrado 3.','tu velocidad aumenta un 10% en el nivel 1, 20% en el 6 y 30% en el 8.')),
 3171:('Arma de Tempus',_c(_CL,'Soltura con el arma elegida.','el arma elegida por el Guardia de Tempus es el foco de todas sus aptitudes especiales.')),
 2553:('Resistencia',_c(_CL,'Sabio elemental 1.','resistencia al elemento elegido: 5 en el nivel 1, 10 en el 4 y 15 en el 7.')),
 7710:('Explosión sobrenatural épica',_c('Épica','Explosión sobrenatural 9d6.','tu explosión sobrenatural hace 1d6 más. Se puede tomar varias veces y se acumula.'))}
_t6={f:_txt3(FT.rows[f]) for f in list(_ES6)+list(_fam6) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n6=0
def _grupo6(f): return _porTexto.get(_t6.get(f),[]) if _t6.get(f) else []
for _f,(_n,_t) in _ES6.items():
    for _g in _grupo6(_f): _n6+=_p6(_g,_n,_t)
import re as _re6
for _f,(_n,_t) in _fam6.items():
    for _g in _grupo6(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+|\d+%|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n6+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 6',_n6)

# ---- tanda 7: legados y dotes de clase ----
def _LK(n,rit,ben): return (n,_c(_LE,'Ritual de legado %s.'%{1:'menor',2:'intermedio',3:'mayor'}[rit],ben,True))
_CAR=lambda cd,base: ' CD %d, o %d + tu modificador de Carisma si es mayor.'%(cd,base)
_ES7={
22712:_L('Alivio de la debilidad',12,_2,'Restablecimiento menor (solo sobre vos)',5,2),
22746:_L('Mandar a las criaturas del mar',19,_3,'Convocar aliado natural IX',20,3),
22833:_L('Ablandar la tierra',10,_2,'Ablandar tierra y piedra (funciona como Grasa)',7,1),
22732:_L('Luz abrasadora',13,_1,'Luz abrasadora, maximizada,',10,2),
22815:_L('Detener muertos vivientes',9,_2,'Detener muertos vivientes',10,1,_CAR(14,14)),
22752:_L('Venganza ígnea',7,_1,'Bola de fuego (la lanza el Virote del Lanzallamas)',7,1),
22756:_L('Fuerza interior',13,'como acción rápida, una vez por día,','Curar heridas graves sobre vos',10,2),
22733:_L('Acelerar',16,'cinco veces por día, como acción rápida,','Acelerar (dura 1 asalto)',10,2),
22784:_L('Forma gloriosa del General Tigre',15,_1,'Polimorfar, para convertirte en tigre terrible,',10,2),
22892:_L('Invocar una estrella',20,'una vez cada dos días','Convocar elemental de fuego anciano',17,3),
22791:_L('Luz del día',9,_1,'Luz del día (nivel de lanzador igual a tus DG; a nivel 16, a voluntad)',0,1),
22814:_L('Detectar muertos vivientes',6,_V,'Detectar muertos vivientes',5,1,' Además tus armas son azote de muertos vivientes.'),
22771:_L('Bastón cambiante',16,_1,'Bastón cambiante sobre Hermano Árbol (dura 1 hora)',0,2),
22790:_L('Proscripción de los Poderes Verdes',20,_1,'Destierro',15,3,_CAR(20,17)),
22731:_L('No temer al mal',10,_1,'Círculo mágico contra el mal (centrado en vos)',5,1),
22832:_L('Poderío terrestre',8,_1,'Agrandar persona (solo sobre vos)',7,1),
22888:_L('Titilar',16,_3,'Intermitencia',11,2),
22773:_L('Sombras y luz de luna',20,_2,'Invisibilidad mayor (solo sobre vos)',15,3),
22738:_L('Polvo del desierto',19,_1,'Desintegrar',15,3,_CAR(19,16)),
22735:_L('Tajo ígneo',6,_3,'Manos ardientes',5,1,_CAR(11,11)),
22769:_L('Enmarañar',8,_3,'Enmarañar',5,1,_CAR(11,11)),
22882:_L('Fuego del corazón',6,_V,'Fuego feérico (luz estelar azul)',5,1),
22713:_L('Amigo de las sombras',13,_1,'Teletransporte (necesitás al menos un lugar marcado)',11,2),
22779:_L('Drenaje de vida',16,_2,'Enervación',13,2,_CAR(16,14)),
22781:_L('Punto final',20,_1,'Dedo de la muerte',17,3,_CAR(20,17)),
22782:_L('Hechizar animal',5,_V,'Hechizar animal',5,1,_CAR(11,11)),
22804:_L('Causar miedo',5,'cinco veces por día','Causar miedo',5,1,_CAR(11,11)),
22736:_L('Viento aullante',12,_3,'Ráfaga de viento',5,2,_CAR(13,12)),
22887:_L('Motas brillantes',13,_1,'Polvo de brillo',5,2,_CAR(13,12)),
22778:_L('Ala veloz de la muerte',11,'dos veces por día, como acción rápida,','Doblar a muerto',10,2,_CAR(13,12)),
22799:_LK('Castigo de dragón',1,'una vez por día castigás a un dragón: +1d6 de daño por cada categoría de tamaño por encima de Mediano.'),
22766:_LK('Muro de viento',2,'desde el nivel 15, tres veces por día, ganás 80% de ocultación contra ataques a distancia (nivel de lanzador 10).'),
22768:_LK('Empatía verde',1,'desde el nivel 6 podés intentar hechizar plantas con 1d20 + nivel de personaje + Carisma.'),
22755:_LK('Guía del alma',1,'desde el nivel 5, una vez por día, como acción estándar, +2 de suerte al ataque y daño durante 3 minutos.'),
22753:_LK('Perspicacia del acechador',3,'desde el nivel 18, una vez por día, +10 a Esconderse, Escuchar, Moverse sigilosamente y Avistar durante 1 hora.'),
22726:_LK('Concentración del arco',3,'desde el nivel 19, tres veces por día podés gastar la concentración psiónica del Arco sencillo como si fuera la tuya.'),
22754:_LK('Cazador etéreo',3,'desde el nivel 20 podés volverte etéreo hasta 10 asaltos por día (acción estándar).'),
22808:_LK('Percibir gigantes',1,'desde el nivel 6 detectás gigantes a menos de 18 metros.'),
22810:_LK('Percibir trasgos',1,'desde el nivel 8 detectás trasgoides a menos de 18 metros.'),
22715:_LK('Buscador de drows',1,'desde el nivel 5, con el Arco del Arquero Negro, detectás drows a menos de 18 metros si te concentrás (acción estándar).'),
22750:_LK('Marcar objetivo',1,'desde el nivel 5, con un ataque de toque a distancia sin daño, el objetivo queda señalado como con Fuego feérico.'),
22747:_LK('Zancada veloz',1,'desde el nivel 10, tres veces por día, como acción rápida, +9 metros de velocidad durante 1 asalto.'),
22827:_LK('Minotauro a la carga',1,'desde el nivel 5 usás la maniobra del minotauro a la carga cinco veces por día.'),
22855:_LK('Lanzamiento cometa',2,'desde el nivel 11 usás esa maniobra a voluntad; si ya la conocés, +2 a los ataques de toque al iniciarla.'),
2931:_K('Forma alternativa','Capacidad de cambiar de forma.','sabés cambiar de forma. Sentís que podés explorarlo más: quizá deberías mirar la clase Cambiaformas.'),
24439:_K('Modo de golpe brutal','Puño de Hextor 1.','cambia el bono de Golpe brutal entre ataque y daño.',True),
5425:_K('Chorro','Muckdweller.','lanzás un chorro de agua a los ojos de un objetivo a menos de 7,5 metros: salva Reflejos (según Destreza) o queda ciego 1 asalto.',True,_RA),
3036:_K('Ola de cieno','Maestro de los cienos 8.','una ola de cieno hace 2d6 de ácido por asalto y 1d6 de daño temporal de Constitución al impactar.',True),
4272:_K('Zona de profanación','Nigromante verdadero 2.','un aura aumenta los puntos de golpe, ataque y daño de los muertos vivientes dentro de ella.',True),
4526:_K('Arranque','Según la raza.','tres veces por día aumentás tu velocidad 3 asaltos: 33% (niveles 1-4), 66% (5-8) o 100% (9 o más).',True,_RA),
4525:_K('Arrebato','Según la raza.','una vez por día, -2 a Inteligencia y Sabiduría y +2 a Fuerza durante 4 asaltos.',True,_RA),
2642:_K('Favor del Zulkir','Caballero de Thay 1.','+2 a Reflejos e Intimidar. Fallás automáticamente las salvaciones mentales contra un Mago Rojo.'),
4415:_K('Desconvocar','Nigromante verdadero 4 o Hathran 1.','despedís a una criatura que controles, convocada por una aptitud de clase.',True),
2407:_K('Aura de Lliira','Maestro arpista 7.','una vez por día creás un aura: los aliados ganan +4 a las salvaciones contra efectos mentales.'),
24423:_K('Acceso a especialización con armas','Guerrero 4 o Warblade 6.','podés tomar Especialización con un arma si cumplís los demás requisitos.'),
3643:_K('Investir armadura','Competencia con la armadura puesta.','gastás tu concentración psiónica para sumar +3 al bono de armadura durante un asalto.',True,'Psiónica'),
3888:_K('Saber dracónico','Hechicero 1, Herencia dracónica.','sumás a Saber tu cantidad de dotes dracónicas.',False,'Dracónica'),
3890:_K('Vigor dracónico','Hechicero 1, Herencia dracónica.','al lanzar un conjuro arcano te curás tantos puntos como su nivel.',False,'Dracónica'),
3892:_K('Persuasión dracónica','Hechicero 1, Herencia dracónica.','tras lanzar un conjuro arcano, durante un asalto sumás 1,5 veces su nivel a Engañar, Intimidar o Interpretar.',False,'Dracónica'),
22639:_K('Alterar el propio aspecto','Liche 5.','tomás la apariencia que tenías en vida: a los vivos no suele gustarles hablar con cadáveres.',True),
3193:_K('Canción de furia','Cantor de la espada 10.','con espada larga o estoque y la otra mano libre, ganás un ataque extra con -2 a los ataques.'),
3190:_K('Estilo de la canción de la hoja','Cantor de la espada 1.','con espada larga o estoque y la otra mano libre, sumás a la CA tu nivel de clase (máximo tu Inteligencia).'),
1858:_K('Cadencia del tonto afortunado','Acólito del ego 2.','bono de suerte a las salvaciones igual a tus cadencias mórficas, 1 asalto por nivel de clase.',True),
3034:_K('Penalizador de Carisma','Maestro de los cienos 2.','-1 a Carisma cada 2 niveles a partir del 2: no sos agradable de ver.'),
2339:_K('Tajos de hierro mayor','Discípulo de Dispater 6.','una vez por día, +6 divino al daño durante tantos asaltos como tu modificador de Constitución.',True,'General'),
2699:_K('Ki','Vengador rojo 1.','comprendés y controlás mejor el ki, la energía que fluye por todo ser vivo.'),
4320:_K('Combate con dos armas perfecto','Destreza 25, Combate con dos armas mayor.','hacés tantos ataques con la mano secundaria como con la principal.',False,'Épica'),
4417:_K('Bono de esquiva','Discípulo Shou 1.','reemplaza a Esquiva: +1 a la CA en el nivel 1, +2 en los niveles 2 y 3, y +3 en el 4 y 5.'),
2579:_K('Golpe certero','Caballero del Círculo Medio 3.','lanzás Impacto verdadero una vez por día, más un uso cada 3 niveles.',True),
4968:_K('Aliento ampliado','Constitución 13, arma de aliento con recarga.','al activarlo, tu aliento tiene 50% más de alcance y tarda un asalto más en recargar.',True,'Metaaliento'),
2817:_K('Poder de conjuro +2','Hierofante 1.','aumenta la CD y las pruebas contra resistencia a conjuros de tus conjuros de Hierofante. Se puede tomar varias veces.'),
4817:_K('Danza de la capa','Esconderse 10, Interpretar 2.','como acción de asalto completo ocultás tu posición: tenés ocultación total hasta tu próxima acción.',True,'General'),
5472:_K('Forma salvaje: planta','Druida 12.','podés usar Forma salvaje para convertirte en una criatura planta, con los mismos límites de tamaño que los animales.',True),
3532:_K('Defensa aparente','Duelista arcano 2.','sumás tu bono de Carisma a la CA además del de Destreza.'),
3245:_K('Arma atronadora','Señor de la tormenta 5.','tus lanzas son atronadoras (+1d10 sónico en críticos). Se suma a Arma electrizante.'),
3246:_K('Arma electrizante','Señor de la tormenta 8.','tus lanzas son electrizantes (+1d10 eléctrico en críticos). Se suma a las otras aptitudes de arma.'),
4369:_K('Aumentar niveles de fuego mágico gastados','Solo a nivel 1.','fija cuántos niveles de fuego mágico se gastan en el próximo uso.',True,'General'),
3118:_K('Purificación divina','Carisma 13, Expulsar muertos vivientes, Expulsión adicional.','gastando un intento de expulsión, tus aliados a 18 metros ganan +2 a Fortaleza tantos asaltos como tu Carisma.',True,'General'),
3116:_K('Vigor divino','Carisma 13, Expulsar muertos vivientes, Expulsión adicional.','gastando un intento de expulsión ganás 10% de velocidad y +2 a Constitución tantos turnos como tu Carisma.',True,'General'),
3145:_K('Puño de hierro','Ataque base +2, Golpe sin armas mejorado.','+1d4 al daño sin armas durante 2 asaltos; 3 + Sabiduría usos por día.',True,'General'),
5271:_K('Soltura mayor con conjuros corruptos','No ser bueno, Soltura con conjuros corruptos.','+2 a la CD de tus conjuros con componente corrupto (reemplaza a la soltura menor).',False,'General'),
4515:_K('Círculo mágico de arconte canino','Según la raza.','te rodea un círculo mágico: las criaturas buenas dentro ganan +2 a la CA, inmunidad a conjuros mentales y +2 a las salvaciones contra el mal.',True,_RA),
3229:_K('Círculo mágico','Puño de Raziel 1.','tenés un círculo mágico contra el mal constante: +2 a la CA, inmunidad a conjuros mentales y +2 a las salvaciones contra el mal a las criaturas buenas dentro.'),
2572:_K('Orden mayor de hathran','Hathran 10.','una vez por día intentás dominar a un grupo y lo inmovilizás tantos asaltos como tu nivel de lanzador arcano.',True),
3537:_K('Imagen múltiple','Duelista arcano 9.','activás Imagen múltiple como un lanzador de tu nivel de duelista arcano; dura 1 minuto por nivel.',True),
3536:_K('Contorno borroso','Duelista arcano 5.','activás Contorno borroso como el conjuro, una vez por día por nivel de duelista arcano.',True),
4001:_K('Adepto del fuego','Discípulo de Mefistófeles 1.','+1 al nivel de lanzador con conjuros de fuego.'),
4685:_K('Belleza cegadora','Según la raza.','las criaturas a 9 metros que fallen Fortaleza (CD 13 + Carisma) quedan ciegas. Activarlo o suprimirlo es acción gratuita.',True,_RA),
4684:_K('Mirada aturdidora','Según la raza.','como acción estándar, quien falle Fortaleza (CD 13 + Carisma) queda aturdido 2d4 asaltos.',True,_RA),
5090:('Conjuro épico: Ruina mayor','Transmutación. Alcance largo, una criatura, instantáneo. Fortaleza mitad; se aplica resistencia a conjuros. Hacés 35d6 puntos de daño.'),
5142:('Conjuro épico: Ruina','Transmutación. Alcance largo, una criatura, instantáneo. Fortaleza mitad; se aplica resistencia a conjuros. Hacés 20d6 puntos de daño.'),
5164:('Conjuro épico: Discípulo impío','Nigromancia. Alcance corto. Creás un discípulo impío muerto viviente que obedece tus órdenes hasta ser destruido.'),
4021:_K('Happo Zanshin','Místico henshin 3.','percibís el peligro de forma sobrenatural: no pueden flanquearte y sos inmune a los ataques furtivos.'),
4610:_K('Furia final','Señor de la guerra orco 5.','vos y tus aliados a 3 metros entran en furia para un último ataque.',True),
2312:_K('Plaga de insectos','Discípulo de Baalzebul 6.','una vez por día, moscas mordedoras hacen 1d3 de daño y dan -10 a todas las habilidades.',True),
4350:_K('Magia de círculo','','participás en magia de círculo: sacrificás un conjuro para potenciar al líder del círculo (activá la dote, elegí al líder y lanzá el conjuro).',True),
4351:_K('Líder de círculo (Rashemen)','Hathran 4.','iniciás magia de círculo hathran: de dos a cuatro participantes sacrifican conjuros para potenciarte hasta el próximo descanso.',True),
4352:_K('Líder de círculo (Thay)','Mago Rojo 5.','iniciás magia de círculo de Thay: de dos a cuatro participantes sacrifican conjuros para potenciarte hasta el próximo descanso.',True),
4353:_K('Gran líder de círculo (Thay)','Mago Rojo 10.','como Líder de círculo, pero con dos a nueve participantes.',True),
4824:_K('Disparo psiónico','Disparo a bocajarro.','gastás tu concentración psiónica: tu ataque a distancia hace 2d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
4822:_K('Arma psiónica','Fuerza 13.','gastás tu concentración psiónica: tu ataque cuerpo a cuerpo hace 2d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
2401:_K('Secreto arpista','Maestro arpista 1.','aprendés saber secreto de los Arpistas en forma de dote adicional: enemigo predilecto, metamágica o de bardo.'),
5371:_K('Combate con dos armas grandes','Combate con dos armas, Fuerza 13.','con un arma a una mano en la mano secundaria, los penalizadores son como si fuera ligera.',False,'General'),
5209:_K('Aspecto del cazador','Killoren.','+2 racial a Esconderse, Escuchar, Moverse sigilosamente, Avistar e iniciativa hasta el próximo descanso. Solo un aspecto a la vez.',True,_RA),
3303:_K('Saber de Tempus','Guardia de Tempus 1.','sumás tu nivel + Inteligencia a Saber para identificar objetos.'),
5180:_K('Púas skarn','Skarn.','empuñás o guardás una púa (espada corta de 1d6) en una mano libre. Con un alma ligada al chakra de los brazos, supera reducción de daño hasta X/+3.',True,_RA),
2927:_K('Fabricar cetro','Lanzador de nivel 9.','podés fabricar cetros mágicos: usá la dote sobre una receta. No hagas tareas exigentes mientras fabricás o se arruina el objeto.',True,'General'),
2928:_K('Fabricar bastón','Lanzador de nivel 12.','podés fabricar bastones mágicos: usá la dote sobre una receta. No hagas tareas exigentes mientras fabricás o se arruina el objeto.',True,'General'),
2929:_K('Forjar anillo','Lanzador de nivel 12.','podés forjar anillos mágicos: usá la dote sobre una receta. No hagas tareas exigentes mientras fabricás o se arruina el objeto.',True,'General'),
2919:('Examinar receta y fabricar objeto','Usalo sobre un objeto para obtener su receta (si la tiene) y sobre una receta para leer sus requisitos. Si lo usás otra vez sobre la receta antes de 6 segundos, fabricás el objeto sin más confirmación.'),
5324:_K('Escuela de Despana','Ataque poderoso, Soltura con maza ligera, ataque base +5.','si impactás, tus criaturas convocadas ganan +2 de moral al ataque y daño contra ese enemigo hasta tu próximo turno.',True,'General'),
5328:_K('Golpe de tierra','Guerrero mineral.','una vez por día, contra un enemigo sobre piedra o tierra, sumás Constitución al ataque y 1 de daño por DG racial.',True,_RA),
}
_fam7={7700:('Invocación adicional épica',_c('Épica','Usar invocaciones oscuras, Conocimiento de conjuros 24.','aprendés una invocación más. Se puede tomar varias veces.')),
 2526:('Simbiosis',_c(_CL,'Acólito de la piel 10.','reducción de daño 20/+1 en el nivel 10, con +1 cada cinco niveles.')),
 2952:('Defensa de las sombras',_c(_CL,'Adepto de las sombras 2.','+1 a las salvaciones contra Encantamiento, Ilusión y Nigromancia, +1 cada 3 niveles.')),
 2941:('Llama sagrada',_c(_CL,'Puño sagrado 4.','daño adicional igual a tu nivel de clase + Sabiduría (mitad fuego, mitad divino) durante 1 minuto.',True)),
 2750:('Ki libre',_c(_CL,'Vengador rojo 10.','las aptitudes de ki que usan Sabiduría pueden sumar el doble del bono.',True)),
 2710:('Salvación ki',_c(_CL,'Vengador rojo 2.','sumás tu Sabiduría a las salvaciones durante 2 asaltos; un uso por día cada 4 niveles.',True)),
 3492:('Poder de conjuro sombrío',_c(_CL,'Adepto de las sombras 3.','+1 a la CD de Encantamiento, Ilusión, Nigromancia y oscuridad, +1 cada 3 niveles.')),
 3263:('Soltura con conjuros de alineamiento',_c(_RA,'El alineamiento indicado.','+1 a la CD de tus conjuros con el descriptor de ese alineamiento.')),
 4184:('Hoja electrizante',_c(_CL,'Hoja brillante 1.','+1d6 eléctrico a tu arma durante tu nivel de clase + Carisma asaltos; dos usos por día, tres desde el nivel 3.',True)),
 4653:('Contorno borroso','Innato. El objetivo se ve borroso y gana ocultación (20% de fallo). Ver lo invisible no lo anula; Visión verdadera sí.'),
 3479:('Estilos de combate',_c('Especial','Nivel 1.','podés cambiar tu estilo de combate cada tanto (90 segundos), salvo con un fenotipo especial.',True))}
_t7={f:_txt3(FT.rows[f]) for f in list(_ES7)+list(_fam7) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n7=0
def _grupo7(f): return _porTexto.get(_t7.get(f),[]) if _t7.get(f) else []
for _f,(_n,_t) in _ES7.items():
    for _g in _grupo7(_f): _n7+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam7.items():
    for _g in _grupo7(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n7+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 7',_n7)

# ---- tanda 8 ----
def _DOM(n,dom,poder,conj): return (n,_c('De dominio','Acceso al dominio de %s.'%dom,'%sconjuros adicionales: %s.'%(('poder concedido: %s. '%poder) if poder else '',conj)))
_dodge=lambda k,lv:('Esquiva del espadachín %d'%k,_c(_CL,'Espadachín %d.'%lv,'+%d de esquiva a la CA contra tu objetivo o último atacante, con armadura ligera o ropa y sin sobrecarga.'%k))
_ES8={
4039:_DOM('Portal','Portal','','Transposición benigna (2), Puerta dimensional (4), Destierro (5), Portal (8)'),
4056:_DOM('Castigo','Castigo','','Armadura mortal (2), Escudo elemental (4), Destrucción (7), Tormenta de venganza (8)'),
4063:_DOM('Océano','Océano','','Bola de nieve de Snilloc (1), Enjambre de bolas de nieve (2), Ahogar (5), Ahogar en masa (8)'),
4047:_DOM('Runa','Runa','Inscribir rollo de pergamino','Glifo custodio (3), Muro de disipación mayor (7), Bastón negro (8)'),
4045:_DOM('Elfo','Elfo','Disparo a bocajarro','Impacto verdadero (1), Gracia felina (2), Gracia felina en masa (6), Explosión solar (8)'),
4040:_DOM('Enano','Enano','Gran fortaleza','Glifo custodio (2), Piel pétrea (5), Protección contra conjuros (8)'),
4053:_DOM('Ilusión','Ilusión','+1 al nivel de lanzador con Ilusión','Contorno borroso (2), Imagen múltiple (3), Asesino fantasmal (4), Escudo de sombra (8)'),
4048:_DOM('Destino','Destino','Esquiva asombrosa','Lanzar maldición (2), Maldición de las hojas inminentes (3), Premonición (8)'),
4058:_DOM('Gnomo','Gnomo','+1 al nivel de lanzador con Ilusión','Rociada de color (1), Contorno borroso (2), Imagen múltiple (3), Rociada prismática (7), Extrañeza (9)'),
2250:('Dominio de prestigio del Portador de la plaga','Deidad: Talona. Poder concedido: reprender o comandar criaturas nacidas de la plaga y animales malignos, 3 + Carisma veces por día. Conjuros de dominio: Contagio (3), Cono de frío (5), Dedo de la muerte (6), Marchitamiento horrendo (8), Consumir energía (9).'),
22796:_LK('Doblar a muerto',1,'desde el nivel 10, una vez por día lanzás Doblar a muerto; tres veces desde el 13 y sin límite desde el 17 (nivel de lanzador igual a tus DG).'),
22821:_LK('Encabezar el ataque',1,'desde el nivel 5 usás esa maniobra cinco veces por día.'),
22850:_LK('Viento de acero',1,'desde el nivel 5 usás la maniobra Viento de acero cinco veces por día; si ya la conocés, +1 al ataque al iniciarla.'),
22728:_LK('Sobrevivir a cualquier extremo',2,'desde el nivel 11, a voluntad y como acción inmediata, resistencia 30 a una energía durante 1 minuto.'),
22730:_LK('Furia del jabalí',3,'desde el nivel 20, una vez por día, como acción rápida y durante 10 asaltos: +6 a Fuerza y Constitución, +3 a Voluntad y -2 a la CA.'),
22742:_LK('Aullido ruinoso',3,'desde el nivel 20, una vez por día, la criatura que golpees debe salvar o morir (CD 23, o 19 + Carisma si es mayor).'),
22874:_LK('Obstruir convocaciones',1,'desde el nivel 10, como acción rápida, desterrás las criaturas de hasta 10 DG convocadas por un ajeno maligno, señalando al convocador; desde el 17, de cualquier ajeno maligno.'),
22860:_LK('Carga',1,'desde el nivel 5, una vez por día, hacés un ataque adicional con Colmillo de tigre al final de una carga.'),
22871:_LK('Terreno consagrado',3,'desde el nivel 18, una vez por día, clavás a Durindana en el suelo y creás un conjuro Consagrar con Luz del día.'),
22856:_LK('Defensa desconcertante',2,'desde el nivel 14, tres veces por día, superás automáticamente Averiguar intenciones al usar Defensa desconcertante contra rivales más grandes.'),
22886:_LK('Estrellas fugaces',2,'desde el nivel 11, dos veces por día, Lucero vespertino dispara cinco dardos de fuerza como Proyectil mágico (nivel de lanzador 10).'),
22737:_L('Avivar las llamas',15,_1,'Bola de fuego (no te daña)',10,2,_CAR(14,13)),
22793:_L('Proscripción de los Poderes Verdes',19,_1,'Destierro, pero sobre muertos vivientes',0,3,_CAR(20,17)),
22719:_LK('Ralentizar',1,'desde el nivel 8, una vez por día, ralentizás como con el conjuro a quien dañes con Steadfast (CD 14, o 13 + Carisma si es mayor).'),
22806:_LK('Potenciar súbito',2,'desde el nivel 16, tres veces por día, aplicás Potenciar conjuro sin subir el nivel ni prepararlo antes.'),
22706:('Aura protectora','Como acción gratuita, el santo se rodea de un halo de 6 metros que actúa como un Círculo mágico contra el mal de doble potencia y un Globo menor de invulnerabilidad (nivel de lanzador igual a sus DG).'),
2767:_K('Aura sagrada (contra demonios)','Caballero del Cáliz 10.','creás a voluntad un Aura sagrada que solo afecta a ajenos.',True),
2892:_K('Estilos de combate variados','Nivel 1.','podés cambiar tu estilo de combate cada tanto (90 segundos), salvo con un fenotipo especial.',True,'Especial'),
5211:_K('Aspecto del anciano','Killoren.','sumás tus DG a Saber y +2 a las salvaciones contra encantamiento durante todo el día. Solo un aspecto a la vez.',True,_RA),
3035:_K('Uno con el cieno','Maestro de los cienos 10.','tu tipo pasa a Cieno, ganás Lucha a ciegas y sos inmune al veneno, la parálisis y los efectos mentales.',True),
3237:_K('Voz de sirena','Custodio del corazón 6.','ganás Soltura mayor con Encantamiento y Penetración de conjuros, solo para conjuros con componente verbal.'),
8896:_K('Infusión psicárnica','Constitución 13, Concentración 4.','gastás tu concentración psiónica: durante un asalto, el próximo alma ligada en el que inviertas esencia se llena hasta su capacidad máxima.',True,'General'),
25998:_K('Encantar la flecha','Fata.','podés usar Carisma en lugar de Destreza al atacar con arco o ballesta. Un guerrero puede elegirla como dote adicional.',False,'General'),
4165:('Cola dracónica','A nivel 17, el discípulo del dragón de tamaño Grande o mayor desarrolla una cola que da un ataque natural, además de las armas. Daño: Grande 1d6, Enorme 1d8, Gargantuesco 2d6, Colosal 3d6.'),
4164:('Golpes de ala dracónicos','A nivel 12, el discípulo del dragón de tamaño Mediano o mayor gana 2 ataques con las alas, además de las armas. Daño: Mediano 1d3, Grande 1d4, Enorme 1d6, Gargantuesco 1d8, Colosal 2d6.'),
4162:('Garras dracónicas','A nivel 2, el discípulo del dragón gana 2 garras como armas naturales; no se usan empuñando armas. Daño: Pequeño 1d3, Mediano 1d4, Grande 1d6, Enorme 1d8, Gargantuesco 2d6, Colosal 3d6.'),
5417:_K('Recuperar maniobras reth dekala','Reth dekala.','recuperás tus maniobras descansando y meditando 5 minutos; usás cada una una vez por encuentro, sin prepararlas.',True,_RA),
4271:_K('Nigromante','Nigromante verdadero 1.','sumás todos tus niveles de lanzador para los conjuros de nigromancia.'),
4411:_K('Toque mortal','Siervo de Orcus 8.','la criatura viva que toques debe salvar Fortaleza (CD 10 + nivel de Siervo + Carisma) o morir.',True),
4003:_K('Ráfaga de fuego infernal','Discípulo de Mefistófeles 3.','a voluntad lanzás fuego infernal: 4d6 de fuego con un ataque de toque a distancia de hasta 9 metros.',True),
1867:_K('Estallido de energía positiva','Purificador sagrado 5.','gastando dos intentos de expulsión, los muertos vivientes a 9 metros reciben 10d6 (Reflejos CD 15 + Carisma, mitad).',True),
3146:_K('Estallido de energía positiva','Soldado de la luz 8.','gastando dos intentos de expulsión, los muertos vivientes a 30 metros reciben 1d6 por nivel de Soldado de la luz (Reflejos CD 10 + nivel, mitad).',True),
3316:_K('Estallido supremo de energía positiva','Soldado de la luz 24.','gastando un intento de expulsión, los muertos vivientes a 30 metros reciben 1d6 por nivel de Soldado de la luz (Reflejos CD 10 + nivel, mitad).',True),
1865:_K('Expulsión mayor','Purificador sagrado 1.','una vez por día, tu expulsión destruye a los muertos vivientes en lugar de expulsarlos.',True),
3548:_K('Escudo divino épico','Escudo divino, Expulsar muertos vivientes, Carisma 21, Fuerza 21, Ataque poderoso.','gastando un intento de expulsión sumás el doble de tu Carisma a la CA durante el doble de asaltos.',True,'Épica'),
3120:_K('Poder divino épico','Poder divino, Expulsar muertos vivientes, Carisma 21, Fuerza 21, Ataque poderoso.','gastando un intento de expulsión sumás el doble de tu Carisma al daño con armas durante el doble de asaltos.',True,'Épica'),
3117:_K('Resistencia divina','Expulsar muertos vivientes, Expulsión adicional, Purificación divina.','gastando un intento de expulsión, tus aliados a 18 metros ganan resistencia 5 a fuego, frío y electricidad durante un turno.',True,'General'),
3119:_K('Resistencia divina épica','Expulsar muertos vivientes, Purificación y Resistencia divinas.','gastando un intento de expulsión, tus aliados a 18 metros ganan resistencia 30 a fuego, frío y electricidad tantos asaltos como tu Carisma.',True,'Épica'),
4970:_K('Aliento maximizado','Constitución 17, arma de aliento con recarga.','al activarlo, los dados de tu aliento salen al máximo y tarda tres asaltos más en recargar.',True,'Metaaliento'),
4972:_K('Moldear aliento','Constitución 13, arma de aliento con recarga.','cambia tu aliento de línea a cono del doble de tamaño, o de cono a línea a la mitad. Tarda un asalto más en recargar.',True,'Metaaliento'),
1906:_dodge(1,5),1907:_dodge(2,10),1908:_dodge(3,15),1909:_dodge(4,20),1910:_dodge(5,25),1911:_dodge(6,30),1912:_dodge(7,35),1913:_dodge(8,40),
5084:('Conjuro épico: Pies ligeros','Transmutación. Toque, 20 horas. El objetivo se mueve al doble de su velocidad normal.'),
5044:('Conjuro épico: Audiencia de piedra','Transmutación. Alcance medio, explosión de 6 metros de radio. Las criaturas en la zona deben salvar Fortaleza o quedar petrificadas. Se aplica resistencia a conjuros.'),
5152:('Conjuro épico: Disipación soberbia','Abjuración. Como Disipar magia mayor, pero el bono máximo a la prueba es +40 y sufrís 10d6 de daño de retroceso.'),
4852:_K('Impacto profundo','Fuerza 13, Arma psiónica, ataque base +5.','gastás tu concentración psiónica para resolver un ataque cuerpo a cuerpo como ataque de toque.',True,'Psiónica'),
4853:_K('Disparo certero psiónico','Destreza 13, Disparo psiónico, ataque base +5.','gastás tu concentración psiónica para resolver un ataque a distancia como ataque de toque.',True,'Psiónica'),
4830:_K('Golpe ineludible','Fuerza 13, Puño psiónico, ataque base +5.','gastás tu concentración psiónica para resolver un golpe sin armas o natural como ataque de toque.',True,'Psiónica'),
4825:_K('Disparo psiónico mayor','Disparo psiónico, ataque base +5.','gastás tu concentración psiónica: tu ataque a distancia hace 4d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
4823:_K('Arma psiónica mayor','Fuerza 13, Arma psiónica, ataque base +5.','gastás tu concentración psiónica: tu ataque cuerpo a cuerpo hace 4d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
4800:_K('Puño psiónico','Fuerza 13.','gastás tu concentración psiónica: tu golpe sin armas o natural hace 2d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
5327:_K('Acometida de las sombras','Señor de las sombras de Telflamm 4 o Merodeador de las sombras crinti 5.','al completar un teletransporte podés hacer un ataque completo contra un enemigo al alcance.',True),
2405:_K('Verdad de Mielikki','Maestro arpista 3.','una vez por día, sobre un animal: si es hostil pierde sus bonos, si fue convocado desaparece y si no, pierde las sobrecargas.',True),
1841:_K('Uno-dos','Furioso de la escarcha 2.','sin armas hacés un ataque extra con tu mejor bono, pero todos los ataques del asalto tienen -2.',True),
2597:_K('Ignorar componentes materiales','Prescindir de componentes, Conocimiento de conjuros 25, conjuros de nivel 9.','lanzás conjuros sin componentes materiales (los focos siguen haciendo falta).',False,'Épica'),
3895:_K('Poder dracónico','Hechicero 1, Herencia dracónica.','+1 al nivel de lanzador y +1 a la CD de los conjuros del elemento de tu herencia.',False,'Dracónica'),
5315:_K('Portador de dos varitas','Fabricar varita, Combate con dos armas.','con una varita en cada mano podés disparar la segunda al mismo objetivo; gasta 2 cargas en lugar de 1.',True,'General'),
2920:_K('Fabricar constructo','Fabricar armas y armaduras mágicas, Fabricar objeto maravilloso.','podés fabricar constructos usando la dote sobre una receta, sin hacer tareas exigentes mientras tanto.',True,'General'),
2925:_K('Fabricar objeto maravilloso','Lanzador de nivel 3.','podés fabricar objetos maravillosos usando la dote sobre una receta, sin hacer tareas exigentes mientras tanto.',True,'General'),
2926:_K('Fabricar armas y armaduras mágicas','Lanzador de nivel 5.','podés fabricar armas y armaduras mágicas usando la dote sobre una receta, sin hacer tareas exigentes mientras tanto.',True,'General'),
2958:_K('Caminar por las sombras','Adepto de las sombras 8 o Sombra nocturna 10.','una vez por día usás Esfera de invisibilidad y Santuario; dura 1 hora por nivel de lanzador o de clase.',True),
2956:_K('Escudo de sombras','Adepto de las sombras 4.','como el conjuro Escudo: +4 a la CA, inmunidad a proyectiles mágicos y 20% de ocultación, tantos asaltos como tu nivel de lanzador. Una vez por día.',True),
4024:_K('Hitsu-Do','Místico henshin 6.','tus manos y armas se envuelven en fuego (+1d6), 2 asaltos por nivel de místico y día.',True),
4022:_K('Enigma de la interacción','Místico henshin 4.','Hechizar monstruo tres veces por día, y +4 a Engañar, Persuasión, Provocar e Intimidar.',True),
4186:_K('Hoja sagrada','Hoja brillante 5.','tu arma gana +1d6 eléctrico y +2d6 divino contra el mal durante tu nivel de clase + Carisma asaltos; cuatro usos por día, cinco desde el nivel 7.',True),
3422:_K('Aura de miedo','Sacerdote de guerra 6.','una vez por día, aura de miedo de 6 metros durante 1 asalto por nivel (Voluntad CD 10 + nivel + Carisma).',True),
3429:_K('Aura de miedo','Sacerdote de guerra 9.','dos veces por día, aura de miedo de 6 metros durante 1 asalto por nivel (Voluntad CD 10 + nivel + Carisma).',True),
4548:_K('Aura amenazadora','Según la raza.','quien falle Voluntad queda estremecido (CD 10 + 2 + la mitad de tus DG de ajeno + Carisma).',True,_RA),
5284:_K('Escuela de Inlindl','Pericia, Sutileza con armas, competencia con escudos, Inteligencia 13.','sacrificás tu bono de escudo a la CA para sumar la mitad al ataque con armas ligeras.',True,'General'),
2404:_K('Azote de licántropos','Maestro arpista 5.','+5 a la CA contra cambiaformas; una vez por día podés dar ese bono a un aliado.',True),
4311:_K('Ataque poderoso supremo','Frenético 10.','+2 al daño cuerpo a cuerpo al usar Ataque poderoso; no se suma al daño propio de esa dote.'),
}
_fam8={4474:('Invocación adicional',_c('General','Una invocación menor de brujo.','aprendés una invocación más, de un nivel menor que el máximo que podés aprender. Se puede tomar varias veces.')),
 2720:('Habilidad ki',_c(_CL,'Vengador rojo 3.','sumás tu Sabiduría a todas las habilidades durante 2 asaltos; un uso por día cada 4 niveles.',True)),
 2740:('Grito letal',_c(_CL,'Vengador rojo 5.','ataque sónico en cono: 3d6 + Sabiduría (Fortaleza CD 15 + Sabiduría, mitad).',True)),
 2669:('Golpe brutal',_c(_CL,'Puño de Hextor 1.','+1 al ataque o al daño, +1 más cada vez que se toma.')),
 2556:('Concentración elemental',_c(_CL,'Sabio elemental 2.','+1 a la CD del elemento elegido en el nivel 2, +2 en el 5 y +3 en el 8; sigue subiendo cada 3 niveles épicos.')),
 2559:('Penetración elemental',_c(_CL,'Sabio elemental 3.','+1 a la penetración de conjuros del elemento elegido en el nivel 3, +2 en el 6 y +3 en el 9; sigue subiendo cada 3 niveles épicos.')),
 2628:('Defensa de especialista',_c(_CL,'Mago Rojo 1.','+1 a las salvaciones contra tu escuela elegida, +1 más en los niveles 3, 7, 9 y cada nivel épico impar.')),
 2801:('Golpe preciso',_c(_CL,'Duelista 5.','+1d6 de daño cada 5 niveles con un arma ligera perforante en la mano principal y la otra libre, contra enemigos vulnerables a críticos.')),
 2589:('Sentido de combate',_c(_CL,'Caballero del Círculo Medio 1.','elegís un enemigo y ganás +2 al ataque y a la CA contra su tipo racial durante tu nivel + 3 asaltos; +2 más cada 5 niveles.',True)),
 2677:('Impulso de fuerza',_c(_CL,'Puño de Hextor 2.','+4 a Fuerza durante 4 + tu nivel asaltos, una vez por día; más usos al subir.',True))}
_t8={f:_txt3(FT.rows[f]) for f in list(_ES8)+list(_fam8) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n8=0
def _grupo8(f): return _porTexto.get(_t8.get(f),[]) if _t8.get(f) else []
for _f,(_n,_t) in _ES8.items():
    for _g in _grupo8(_f): _n8+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam8.items():
    for _g in _grupo8(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n8+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 8',_n8)

# ---- tanda 9 ----
_EP=lambda n,txt: ('Conjuro épico: '+n,txt)
_ES9={
4050:_DOM('Tiempo','Tiempo','Iniciativa mejorada','Retirada expeditiva (1), Acelerar (4), Acelerar en masa (7), Premonición (9)'),
4038:_DOM('Tormenta','Tormenta','resistencia a la electricidad 5/-','Llamar al relámpago (3), Ráfaga de viento (4), Tormenta de hielo (6), Tormenta de venganza (8)'),
4043:_DOM('Tiranía','Tiranía','+2 a la CD de tus conjuros mentales','Lanzar maldición (2), Miedo (3), Mano agarradora de Bigby (7), Dominar monstruo (9)'),
4061:_DOM('Muerte en vida','Muerte en vida','Expulsión adicional','Animar a los muertos (2), Controlar muertos vivientes (5), Crear muerto viviente mayor (7), Dedo de la muerte (8)'),
4046:_DOM('Conjuros','Conjuros','+2 a Concentración y Conocimiento de conjuros','Romper conjuro menor (4), Manto de conjuros (5), Protección contra conjuros (7), Romper conjuro mayor (9)'),
4037:_DOM('Metal','Metal','Competencia marcial y Soltura con el martillo que elijas','Arma mágica mayor (2), Filo afilado (3), Barrera de cuchillas (5), Cuerpo de hierro (8)'),
4060:_DOM('Renovación','Renovación','una vez por día, acción gratuita, recuperás 1d8 + Carisma puntos de golpe','Restablecimiento menor (1), Restablecimiento (3), Revivir a los muertos (4), Resurrección (6)'),
2006:_DOM('Mal','Mal','+1 al nivel de lanzador con conjuros malignos','Rayo de energía negativa (1), Explosión de energía negativa (3), Enervación (4), Dedo de la muerte (7), Consumir energía (8)'),
3458:('Poderes del dominio de Oscuridad','Los clérigos con este dominio ganan conjuros adicionales: Ceguera o sordera (2), Luz negra (3), Armadura de oscuridad (4), Virote oscuro (5), Palabra de poder: aturdir (8).'),
3295:_K('Poderes del ejército','Acceso al dominio de Ejército.','inspirás a los aliados a 9 metros: +2 a salvaciones, ataques, pruebas, habilidades y daño durante tu Carisma asaltos.',False,'De dominio'),
2894:('Artesano legendario',_c('General','Una dote de creación de objetos.','reducís un 25% el coste de experiencia al crear objetos mágicos. Se puede tomar varias veces.')),
2872:('Artesano excepcional',_c('General','Una dote de creación de objetos.','reducís un 25% el tiempo de fabricación. Se puede tomar varias veces.')),
2875:('Artesano extraordinario',_c('General','Una dote de creación de objetos.','reducís un 25% el coste en oro de los materiales. Se puede tomar varias veces.')),
2884:('Salto','Característica: Fuerza. Todas las clases, sin entrenamiento. Permite saltar fosos o vallas bajas. Los medianos tienen +2 racial. Con 5 rangos en Piruetas ganás +2 a Saltar, y viceversa.'),
22785:_L('Rugido ensordecedor',19,_1,'Grito mayor',15,3,_CAR(22,18)),
22783:_LK('Convocar león',1,'desde el nivel 8, una vez por día, convocás un león como con Convocar aliado natural III; desde el 12, un tigre terrible (nivel de lanzador 10).'),
22883:_L('Luces cautivadoras',7,_3,'Patrón hipnótico',5,1,_CAR(11,11)),
22884:_L('Rociada de color',8,_3,'Rociada de color (la lanza Lucero vespertino)',5,1,_CAR(11,11)),
22885:_L('Destello cegador',10,_3,'Ceguera (destello de Lucero vespertino)',5,1,_CAR(13,12)),
22890:_LK('Disipación estelar',3,'desde el nivel 18, una vez por día, Disipar magia mayor (nivel de lanzador 15), con +5 de noche y cielo despejado.'),
22844:_LK('Fortaleza inmortal',2,'desde el nivel 16 podés adoptar la postura de fortaleza inmortal; si ya la tenés, te da puntos de golpe temporales por asalto iguales a tu nivel de cruzado.'),
22727:_LK('Alcance alado',1,'desde el nivel 6, tres veces por día, prolongás conjuros arcanos de hasta nivel 3; desde el 12, de hasta nivel 6.'),
22861:_LK('Fiebre de batalla',1,'desde el nivel 10, tres veces por día, como acción rápida, te curás 1d8; desde el 16, cinco veces y 2d8.'),
22749:_LK('Transformación salvaje',3,'desde el nivel 20, una vez por día, durante 10 asaltos sos inmune al veneno, la muerte y el miedo, e ignorás el daño que te dejaría en -1 o menos.'),
22760:_LK('Rompeconjuros',1,'desde el nivel 8, una vez por día, al acertar con el Martillo de brujas usás Disipar magia sobre el rival o el objeto (nivel de lanzador 10); dos veces desde el 11.'),
4023:_K('Visión ciega','Místico henshin 6.','percibís tu entorno sin usar la vista: la invisibilidad y la oscuridad no te afectan (lo etéreo sí se te escapa).'),
4560:_K('Cambio de forma menor: dinámico','Según la raza.','cambiás tu físico (30 cm de altura, peso o sexo) sin ganar miembros; elige una apariencia al azar.',True,_RA),
4562:_K('Cambiar de forma','Según la raza.','tomás la forma de cualquier humanoide Pequeño, Mediano o Grande hasta que cambies o vuelvas a la tuya.',True,_RA),
4522:_K('Resiliencia elan','Elan y una clase psiónica.','por cada punto de poder gastado ganás 2 puntos de golpe temporales durante un asalto.',True,_RA),
5375:_K('Aliento nauseabundo','Marrulurk.','una vez por día, cono de 3 metros: las criaturas deben salvar Fortaleza (CD 10 + la mitad de tus DG + Constitución) o quedan con náuseas 1 asalto.',True,_RA),
5409:_K('Ráfaga de fuego vil','Reth dekala.','ataque de toque a distancia: 1d8 (mitad ácido, mitad fuego); el ser vivo debe salvar Fortaleza o queda indispuesto 1 asalto.',True,_RA),
5427:('Telaraña','En forma de araña o híbrida, el aranea lanza una telaraña hasta seis veces por día, como una red, hasta 15 metros y contra criaturas de hasta tamaño Grande, que quedan inmovilizadas.'),
5213:_K('Deslumbrar','Asherati.','una vez por día, como acción gratuita, brillás tanto que deslumbrás 1 minuto a las criaturas a 9 metros que fallen Fortaleza.',True,_RA),
3893:_K('Garra dracónica','Hechicero 1, Herencia dracónica.','ganás ataques de garra (1d6 si sos Mediano) y podés dar un zarpazo como acción rápida al lanzar conjuros.',False,'Dracónica'),
3891:_K('Armadura dracónica','Hechicero 1, Herencia dracónica.','al lanzar un conjuro arcano ganás reducción de daño igual a su nivel contra +1.',False,'Dracónica'),
4325:_K('Ataque mortal','Cazador de enemigos 10.','contra un enemigo odiado sin Destreza a la CA: debe salvar Fortaleza (CD 10 + nivel + Inteligencia) o muere.'),
5184:_K('Golpe de mayal doble','Soltura con maza doble, Ataque poderoso.','si golpeás con los dos extremos en un asalto, el objetivo debe salvar Fortaleza o queda atontado 1 asalto.',False,'General'),
1914:_K('Afortunado','Espadachín 11.','una vez por día repetís una salvación, ataque o prueba fallida. Todavía no funciona: es un marcador.'),
1824:_K('Furia de escarcha','Furioso de la escarcha 1.','en furia ganás +4 de armadura natural y tus golpes sin armas hacen 1d6 + 1d4 de frío.'),
1825:_K('Furia de escarcha mejorada','Furioso de la escarcha 4.','en furia ganás +6 de armadura natural y tus golpes sin armas hacen 1d8 + 1d6 de frío.'),
25637:_K('Facilidad con las plantas','Señor verde 4.','reprendés o comandás plantas como si fueras tres niveles mayor.'),
25638:_K('Forma salvaje de ent','Señor verde 6.','una vez por día tomás la forma de un ent con Forma salvaje; podés lanzar conjuros en ella.',True),
3506:_K('Carga poderosa','Ataque base +1, tamaño Mediano o mayor.','si impactás al cargar, daño extra: 1d8 (Mediano), 2d6 (Grande), 3d6 (Enorme), 4d6 (Gargantuesco), 6d6 (Colosal).',False,'General'),
2766:_K('Aura consagrada','Caballero del Cáliz 8.','ajenos malignos y muertos vivientes a 6 metros sufren -1 a ataques, salvaciones y CA.',True),
2930:_K('Ataque mortal verdadero','Asesino 1.','tras estudiar al objetivo 3 asaltos tenés otros 3 para matarlo (CD 10 + nivel de Asesino + Inteligencia). Usarla rompe tu sigilo.'),
4821:_K('Puño psiónico mayor','Fuerza 13, Puño psiónico, ataque base +5.','gastás tu concentración psiónica: tu golpe sin armas o natural hace 4d6 extra. Si fallás, igual la perdés.',True,'Psiónica'),
1863:_K('Voz resonante','Acólito del ego 3.','la CD de Habla verdadera sube 5, pero si tenés éxito tus cadencias mórficas actúan como si tuvieras tres niveles más.',True),
3410:_K('Rayo: de la carne a la piedra','Adepto ocular 8.','rayo de toque a distancia: el objetivo debe salvar Fortaleza (CD 10 + la mitad del nivel + Carisma) o queda petrificado.',True),
4404:_K('Hedor a carroña','Siervo de Orcus 1.','los seres vivos a 3 metros deben salvar Fortaleza o sufren -2 a ataques, daño, salvaciones y habilidades 1 asalto por nivel.',True),
3533:_K('Ataque diestro','Duelista arcano 3.','restás daño de tu arma elegida y lo sumás al ataque (el arma hace al menos 1 de daño).',True),
3530:_K('Arma elegida','Duelista arcano 1.','imbuís un arma cuerpo a cuerpo como tu arma elegida para parecer más hábil con ella.',True),
22638:_K('Toque de liche','Liche 1.','toque que daña a los vivos y puede paralizarlos (Fortaleza CD 10 + la mitad de tu nivel + Carisma). Daño de 1d6+5 (nivel 1) a 10d6+20 (nivel 8).',True),
5410:_K('Espíritu marcial reth dekala','Reth dekala.','postura: cada golpe que acertás da vigor y curación a vos o a tus aliados.',True,_RA),
2957:_K('Escudo de sombras mayor','Adepto de las sombras 8.','+4 a la CA, inmunidad a proyectiles mágicos, 20% de ocultación y resistencia a conjuros 12 + nivel; 1 asalto por nivel de lanzador, una vez por día.',True),
4095:_K('Retener la carga: activar','Lanzador de conjuros.','activala y lanzá sobre vos un conjuro con cargas; después descargalo con las dotes de ataque de toque o a distancia.',True,'Especial'),
24031:_K('Deformidad (parásito)','Deformidad voluntaria.','como acción inmediata anulás un veneno o enfermedad; en tu siguiente turno quedás inmovilizado.',True,'Vil'),
24029:_K('Deformidad (ojos)','Deformidad voluntaria.','podés Ver lo invisible 1 minuto por día, a cambio de un penalizador a la vista.',True,'Vil'),
5269:_K('Melodía inquietante','Música de bardo, Interpretar 9.','los enemigos a 9 metros deben salvar Voluntad (CD 10 + la mitad de tu nivel de bardo + Carisma) o quedan estremecidos tantos asaltos como tus rangos de Interpretar.',True,'General'),
1860:_K('Cadencia de la mente temible','Acólito del ego 2.','asustás a tus enemigos como con Miedo (CD 10 + nivel + Carisma + cadencias), 1 asalto por nivel.',True),
4969:_K('Aliento intensificado','Constitución 13, arma de aliento con recarga.','subís la CD de tu aliento hasta tu modificador de Constitución; cada punto suma un asalto de recarga.',True,'Metaaliento'),
4020:_K('Enigma de la percepción','Místico henshin 1.','una vez por día, +4 de perspicacia a Escuchar, Buscar y Avistar durante 1 minuto por nivel.',True),
4026:_K('Enigma de la invulnerabilidad','Místico henshin 10.','reducción de daño 20/+1.'),
5078:_EP('Salvaguarda épica','Abjuración, personal. Reducción de daño 50/+20 hasta 50 puntos por nivel de lanzador, 1 asalto por nivel.'),
5092:_EP('Resistencia a conjuros mayor','Transmutación, toque, 20 horas. Resistencia a conjuros 35.'),
5076:_EP('Reflejo de conjuros épico','Abjuración, toque, 1 asalto por nivel. Protege contra los conjuros hostiles de nivel 1 a 9 dirigidos al objetivo.'),
5130:_EP('Pestilencia','Nigromancia. Una oleada de 12 metros de radio contagia enfermedad a los seres vivos (Fortaleza niega; se aplica resistencia a conjuros).'),
5120:_EP('Clavado en el cielo','Teletransporte. Alcance medio, un humanoide: queda suspendido en el cielo sufriendo 2d6 por asalto (Voluntad niega).'),
5160:_EP('Vitalidad trascendente','Transmutación, toque, permanente. El objetivo gana inmunidad al veneno y otras flaquezas físicas.'),
5118:_EP('Polvo de momia','Nigromancia maligna, alcance corto. Surge del polvo un guerrero momia que obedece tus órdenes.'),
}
_fam9={2763:('Valor celestial',_c(_CL,'Caballero del Cáliz 2.','inmune al miedo; desde el nivel 5 también a conjuros mentales; desde el 8 podés extenderlo a aliados a 6 metros.')),
 2730:('Curación ki',_c(_CL,'Vengador rojo 4.','imponiendo las manos curás tu nivel × tu Sabiduría; un uso por día cada 4 niveles.',True)),
 2700:('Grito aturdidor',_c(_CL,'Vengador rojo 1.','ataque sónico en cono: aturde 2 asaltos (Fortaleza CD 15 + Sabiduría niega); un uso por día cada 4 niveles.',True)),
 4306:('Inspirar frenesí',_c(_CL,'Frenético 6.','en frenesí, tus aliados a 3 metros deben salvar Voluntad (CD 10 + nivel + Carisma) o entran en frenesí.',True))}
_t9={f:_txt3(FT.rows[f]) for f in list(_ES9)+list(_fam9)+[4326] if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n9=0
def _grupo9(f): return _porTexto.get(_t9.get(f),[]) if _t9.get(f) else []
for _f,(_n,_t) in _ES9.items():
    for _g in _grupo9(_f): _n9+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam9.items():
    for _g in _grupo9(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n9+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
for _g in _grupo9(4326):
    _n9+=_p6(_g,_nom3(FT.rows[_g]).replace('Hated Enemy','Enemigo odiado'),_c(_CL,'Cazador de enemigos 1.','elegís uno de tus enemigos predilectos como enemigo odiado; la elección es irreversible.'))
print('dotes traducidas tanda 9',_n9)

# ---- tanda 10 ----
_RY=lambda n,niv,ef: _K('Rayo: '+n,'Adepto ocular '+str(niv)+'.','rayo de toque a distancia (CD 10 + la mitad del nivel de adepto + Carisma). '+ef,True)
_NM=lambda n,niv,q: _K('Convocar muertos vivientes '+n,'Señor de los sudarios '+str(niv)+'.','convocás '+q+' un número de veces por día igual a 3 + Carisma (1 asalto por nivel). Fuera de combate pueden volverse contra vos si superan tu expulsión.',True)
_ES10={
19536:('Lanzamiento de jerofante (chamán espiritual)','Los niveles de jerofante no dan conjuros nuevos, pero suman para el nivel de lanzador.'),
2815:_K('Curación por fe','Jerofante 1.','tus conjuros divinos que curan a un aliado de alineamiento parecido actúan como maximizados.'),
2814:_K('Fulminar al infiel','Jerofante 1.','tus conjuros divinos que dañan a un enemigo de alineamiento opuesto actúan como maximizados.'),
3415:('Maniobras de combate personales','Maniobras: terminar presa; luchar a la defensiva (+2 de esquiva a la CA y -4 a los ataques; con 5 rangos en Piruetas, +1 más).'),
25635:_K('Sustento solar','Señor verde 2.','si pasás al menos 4 horas al aire libre no necesitás comer ese día (sí beber).'),
2571:_K('Acompañante','Hathran 1.','ganás un acompañante como con Liderazgo: una raherni con Ethran o un rachemi con al menos un nivel de bárbaro.',True,'De clase'),
4310:_K('Ataque poderoso mejorado (frenético)','Frenético 5.','con Ataque poderoso ganás +1,5 de daño (redondeado abajo) por cada -2 al ataque. No se suma al beneficio normal.'),
2336:_K('Poder del hierro','Discípulo de Dispater 4.','con armas de hierro o acero: +1 a ataque y daño (+2 en el nivel 8) y rango de amenaza doblado. No se suma a Filo afilado, sí a Crítico mejorado.',False,'General'),
4832:_K('Ataque hiriente','Ataque base +8.','gastás tu concentración psiónica: el golpe causa además 1 punto de daño de Constitución.',True,'Psiónica'),
5414:_K('Golpe desarmador reth dekala','Reth dekala.','un ataque cuerpo a cuerpo que, si impacta, intenta desarmar al objetivo.',True,_RA),
5424:_K('Mente maestra arcana','Arkamoi con +3 o más de Fuerza por magia.','una vez por asalto, como acción inmediata, das a un aliado +2 a su ataque.',True,_RA),
3894:_K('Presencia dracónica','Hechicero 1, Herencia dracónica.','al lanzar un conjuro arcano, los rivales cercanos deben salvar Voluntad (CD 10 + nivel del conjuro + Carisma) o quedan estremecidos tantos asaltos como el nivel. Los dragones son inmunes.',False,'Dracónica'),
3896:_K('Resistencia dracónica','Hechicero 1, Herencia dracónica.','resistencia al elemento de tu herencia igual a 2,5 por cada dote dracónica, redondeada hacia arriba de a 5.',False,'Dracónica'),
5210:_K('Aspecto del destructor','Killoren.','castigo que suma Carisma al ataque y tu nivel al daño contra aberraciones, constructos, humanoides, cienos, ajenos y muertos vivientes, tantas veces como tu Carisma. Solo un aspecto a la vez.',True,_RA),
4539:_K('Tormenta de cuchillas','Bladeling.','una vez por día, cono de 4,5 metros: 2d6 cortante (Reflejos CD 10 + Constitución, mitad). Tu armadura natural baja 2 durante 24 horas.',True,_RA),
5372:_K('Ráfaga de hielo','Gente de la escarcha.','cono de 6 metros: 2d6 de frío (Reflejos CD 10 + la mitad de tus DG + Constitución, mitad). Recarga 1d4 asaltos.',True,_RA),
4561:_K('Cambio de forma menor: general','Según la raza.','cambiás tu físico (30 cm de altura, peso o sexo) sin ganar miembros; desde acá aprendés y usás formas de PNJ y volvés a la tuya.',True,_RA),
4633:_K('Paso arbóreo','Según la raza.','una vez por día (una más en el nivel 5 y cada 5 niveles) entrás en un árbol y salís por otro a 18 metros, solo en entornos naturales al aire libre.',True,_RA),
4854:_K('Guerrero de la hoja del alma','Kalashtar, Cuchillo del alma 6.','manifestás la hoja mental como acción rápida y tu nivel para mejorarla cuenta 2 más. Si no sos kalashtar tendrás que reelegir dotes.',True,_RA),
4855:_K('Fuerza espiritual','Kalashtar capaz de manifestar una hoja mental.','gastás tu concentración psiónica y la hoja suma tu Carisma al daño durante un asalto.',True,_RA),
22764:_LK('Piedra aturdidora',1,'desde el nivel 5, tres veces por día, la piedra de tu honda aturde 1 asalto (Fortaleza CD 11, o 11 + Carisma, niega).'),
22740:_LK('Beso de la muerte',1,'desde el nivel 9, dos veces por día, usás Toque de difuntos (CD 13, o 12 + Carisma; nivel de lanzador 5). Si funciona, la CD de las habilidades de Astillamentes sube 2 mientras dure.'),
22872:_LK('Beneficencia deslumbrante de Pelor',3,'desde el nivel 19, como acción rápida, brillás como una antorcha con una luz dorada que te da ocultación.'),
22716:_LK('Disparo electrizante',2,'desde el nivel 14, cinco veces por día, tu flecha del Arco del Arquero Negro hace 5d6 de electricidad extra.'),
22757:_LK('Exorcismo',2,'desde el nivel 14, una vez por día, devolvés a una criatura a su plano como con Despedida (CD 16, o 14 + Carisma, ajustada por tu nivel y sus DG).'),
22891:_LK('Relatos en el cielo',3,'desde el nivel 19, una vez por día y viendo las estrellas, usás Conocimiento de leyendas.'),
24243:_K('Familiar (reglas de mesa)','Convocar familiar.','indicás a tu familiar que se esconda encima tuyo, donde no puede sufrir daño. Desde el nivel 13 podés escrutarlo una vez por día.',True,'General'),
3248:_K('Castigar el mal','Puño de Raziel 1.','ataque especial contra criaturas malignas: sumás Carisma al ataque y tu nivel de clase al daño. Una vez por día.',True),
3139:_K('Castigar muertos vivientes','Soldado de la luz 2.','ataque especial: sumás Sabiduría al ataque y tu nivel de clase al daño. 3 + Carisma veces por día.',True),
3166:_K('Ataque intuitivo','Ataque base +1, alineamiento bueno.','con armas sencillas o naturales usás Sabiduría en lugar de Fuerza para atacar. Si no sos bueno no te sirve.',False,'Exaltada'),
3418:_K('Reagrupar','Sacerdote de guerra 1.','como acción estándar, los aliados asustados a 18 metros repiten la salvación de Voluntad con un bonificador de moral.',True),
1864:_K('Alterar el nombre verdadero','Acólito del ego 7.','cambiás tu nombre verdadero: los demás sufren -4 en Habla verdadera al usarlo (más en el nivel 9).'),
1861:_K('Cadencia del dragón del trueno','Acólito del ego 2.','aliento en cono de 6 metros: 2d6 sónico por cadencia mórfica que conozcas (Reflejos, mitad).',True),
1836:_K('Desgarrar','Furioso de la escarcha 5.','si golpeás dos veces sin armas al mismo enemigo en un asalto: 2d8 extra + 1,5 × Fuerza y 1d6 de frío (2d6 si sos Pequeño).'),
2906:_K('Forma salvaje épica','Cambiaformas 11 y personaje 21.','elegís una criatura y adoptás su forma, con un objeto que da sus poderes. Usos por día: 1, 3, 5 o 7 según el nivel (11, 14, 17, 20).',True,'Épica'),
24438:_K('Aprender forma','Cambiaformas.','elegís una criatura para aprender su forma y poder adoptarla después. Cada nivel habilita nuevos tipos de criatura.',True),
7720:_K('Resiliencia diabólica épica','Resiliencia diabólica con curación rápida 5.','al usarla ganás curación rápida 25 durante 5 minutos. Se puede tomar varias veces (un uso más cada vez).',False,'Épica'),
4009:_K('Tormenta de fuego infernal','Discípulo de Mefistófeles 8.','dos veces por día, como el conjuro Tormenta de fuego infernal (nivel de lanzador 15), con más alcance, radio y daño diabólico.',True),
4006:_K('Fuego infernal','Discípulo de Mefistófeles 6.','tres veces por día, una explosión de azufre y fuego (nivel de lanzador 15).',True),
4469:_K('Escultor sobrenatural','Una forma de descarga de cada rango, Conocimiento de conjuros 24.','lanzás dos descargas sobrenaturales con el doble de área; la cadena salta a 18 metros, el cono llega a 36 y ganás +2 al ataque.',False,'Épica'),
2519:_K('Mirada diabólica','Acólito de la piel 3.','Voluntad CD 20 o -2 a ataques, daño y salvaciones 10 minutos; además aturde a las criaturas con pocos puntos de golpe.',True),
4419:_K('Ráfaga marcial','Discípulo shou 3.','Ráfaga de golpes con cualquier arma ligera (+1 ataque, -2); desde el nivel 5, con todas las armas marciales.',True),
4323:_K('Reducción de daño contra el enemigo odiado','Cazador de enemigos 2.','ignorás 3 puntos de daño de cada ataque suyo; sube 2 cada dos niveles hasta 11.'),
2370:_K('Reducción de daño','Frenético rúnico 4.','restás 1 al daño de armas y ataques naturales (2 en el nivel 7 y 3 en el 10).'),
27141:_K('Golpe elegante','Campeón de Corellon 2.','sumás tu Destreza al daño (además de la Fuerza) con espada larga, estoque y otras armas élficas.'),
8891:_K('Toque de alma divino','Constitución 13, expulsar muertos vivientes.','gastás una expulsión, como acción gratuita, para ganar 1 punto de esencia y +1 a tu capacidad de esencia durante un asalto.',True,'Divina'),
5289:_K('Filo del martillo','Embestida mejorada, Combate con dos armas, Solturas, Fuerza 15.','si golpeás con la espada y el martillo en el mismo asalto, el objetivo debe salvar Fortaleza o sufre un efecto adicional.',False,'General'),
5290:_K('Yunque del trueno','Ataque poderoso, Combate con dos armas, Solturas, Fuerza 13.','si golpeás con el hacha y el martillo en el mismo asalto, el objetivo debe salvar Fortaleza o sufre un efecto adicional.',False,'General'),
4973:_K('Aliento expansivo','Constitución 15, Dar forma al aliento.','tu aliento se expande como nube alrededor de tu cabeza (3 metros si sos Pequeño, 4,5 si sos Mediano). Aumenta la recarga.',True,'Metaaliento'),
2596:_K('Prescindir de materiales','Ninguno.','lanzás sin el componente material si cuesta 1 moneda de oro o menos.',False,'General'),
5374:('Toque de fatiga','Nigromancia de nivel 0. Toque: fatiga al objetivo 1 asalto por nivel (Fortaleza niega; se aplica resistencia a conjuros).'),
2013:_DOM('Protección','Protección','una vez por día, acción gratuita, un bonificador a las salvaciones igual a tu nivel durante 1 asalto','Escudo (1), Vestidura mágica (2), Custodia contra la muerte (3) y otros'),
4054:_DOM('Odio','Odio','una vez por día elegís una raza: +2 a ataques, salvaciones y CA contra ella durante 1 minuto','Lanzar maldición (2), Frenesí de sangre (3) y otros'),
4041:_DOM('Orco','Orco','una vez por día, castigo que suma tu nivel de clérigo al daño (+4 al ataque contra elfos o enanos)','Plegaria (2), Poder divino (3) y otros'),
4062:_DOM('Araña','Araña','reprender o comandar arañas 3 + Carisma veces por día (todavía no implementado)','Telaraña (2), Piel de araña y otros'),
2049:_K('Lanzar conjuros de dominio','Algún dominio adicional.','lanzás los conjuros de tus dominios adicionales: elegí ranura y nivel y marcá el objetivo. Necesitás un conjuro de ese nivel memorizado.',True,'De dominio'),
5032:_EP('Toda esperanza perdida','Encantamiento mental, 12 metros alrededor, 20 asaltos. Desesperación abrumadora (Voluntad niega).'),
5066:_EP('Filos embotados','Abjuración, toque, nivel de lanzador + 10 asaltos. El objetivo ignora la mitad del daño cortante.'),
5166:_EP('Sin impedimentos','Abjuración, toque, nivel de lanzador + 10 asaltos. El objetivo ignora la mitad del daño contundente.'),
5104:_EP('Impenetrabilidad','Abjuración, toque, nivel de lanzador + 10 asaltos. El objetivo ignora la mitad del daño perforante.'),
5072:_EP('Armadura de mago épica','Conjuración de fuerza, toque, 1 hora por nivel. Un campo de fuerza da +20 a la CA.'),
5070:_EP('Esclavizar','Encantamiento, alcance corto, permanente. Convertís a una criatura viva en tu siervo con un vínculo telepático (Voluntad niega).'),
5080:_EP('Libertad eterna','Abjuración, toque, permanente. Inmunidad a parálisis, enredar, inmovilizar y efectos similares.'),
5094:_EP('Detener el tiempo mayor','Transmutación, personal, 2d4 asaltos. El tiempo se detiene para todos menos para vos.'),
5096:_EP('Enviar al infierno','Teletransporte. Vos y tus aliados viajan al instante al abismo.'),
5122:_EP('Deshacer la noche','Evocación de luz, toque, 12 metros de radio, permanente. Un resplandor que anula las sombras y disipa la oscuridad.'),
5126:_EP('Caminos revelados','Adivinación. El entorno se te revela: mapa de la zona y bonificadores para avistar y encontrar secretos.'),
5148:_EP('Manto de tormentas','Abjuración, 1 asalto por nivel. Barreras sobre vos y tus aliados cercanos que absorben los conjuros entrantes.'),
3407:_RY('miedo',5,'Voluntad o el objetivo huye asustado.'),
3404:_RY('dormir',2,'Voluntad o el objetivo cae dormido.'),
3405:_RY('infligir heridas moderadas',3,'Voluntad: 2d8+10 de daño, mitad si salva.'),
3406:_RY('lentitud',4,'Voluntad o el objetivo queda ralentizado.'),
3408:_RY('hechizar monstruo',6,'Voluntad o el objetivo se vuelve amistoso por unos asaltos.'),
3412:_RY('dedo de la muerte',10,'Fortaleza o muere; si salva, sufre 3d6 + nivel de daño.'),
3501:_NM('I',3,'un muerto viviente'),
3502:_NM('II',5,'dos muertos vivientes'),
3503:_NM('III',7,'cuatro muertos vivientes'),
3504:_NM('IV',9,'ocho muertos vivientes'),
5411:_K('Matorral de hojas reth dekala','Cruzado 3, una maniobra de Espíritu devoto.','postura: castigás con un ataque a quien se mueva descuidado a tu alrededor.',True,_RA),
}
_fam10={
25619:('Lanzamiento de señor verde (archivista)','Cada nivel de señor verde da conjuros como un nivel más de una clase divina que ya tenías, sin otros beneficios.'),
19505:('Lanzamiento de hoja brillante de Heironeous (sohei)','Los niveles pares dan conjuros como un nivel más de una clase de conjuros divinos que ya tenías, sin otros beneficios.'),
4210:('Escuela prohibida',_c(_CL,'Mago rojo 1.','dejás de poder lanzar conjuros de esta escuela. Una debe ser la opuesta a tu escuela de especialista.',True)),
}
_t10={f:_txt3(FT.rows[f]) for f in list(_ES10)+list(_fam10) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n10=0
def _grupo10(f): return _porTexto.get(_t10.get(f),[]) if _t10.get(f) else []
for _f,(_n,_t) in _ES10.items():
    for _g in _grupo10(_f): _n10+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam10.items():
    for _g in _grupo10(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n10+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 10',_n10)

# ---- tanda 11 ----
_ES11={
4657:_K('Cambio de forma rakshasa','Según la raza.','tomás la forma de un humanoide hasta un tamaño mayor o menor; ganás sus armas naturales y tamaño, pero conservás tus aptitudes.',True,_RA),
4546:_K('Saliva kapak','Kapak.','el macho envenena su arma lamiéndola (1d6 de Destreza, 3 asaltos, acción de asalto completo); la hembra segrega un agente curativo.',True,_RA),
4565+1:_K('Transformación (shifter)','Shifter.','una vez por día asumís rasgos de tus ancestros: +2 a una característica y otro beneficio durante 3 + Constitución asaltos (más uno por dote de shifter).',True,_RA),
4965:_K('Fuerza de dos','Kalashtar.','+1 a Voluntad mientras estés concentrado psiónicamente; gastando 1 punto de poder y la concentración sube a +5 un asalto.',True,_RA),
5386:_K('Furia wildren','Wildren.','una vez por día, si recibiste daño, al empezar tu turno entrás en furia 1 asalto: +4 Fuerza y -2 CA.',True,_RA),
4683:('Fuego feérico','Un resplandor rodea a los objetivos: pierden la ocultación por oscuridad, contorno borroso, desplazamiento o invisibilidad.'),
25992:_K('Desafío vegetal','Poder detectar animales o plantas.','expulsás (sin destruir) criaturas vegetales como un clérigo bueno a los muertos vivientes, 3 + Carisma veces por día.',True,'General'),
25993:_K('Control de plantas','Desafío vegetal, poder hablar con las plantas.','reprendés o comandás plantas como un clérigo maligno a los muertos vivientes.',True,'General'),
3114:_K('Invocar ira divina','Saber 26, Expulsión adicional, conjuros de nivel 9, Castigar.','gastás una expulsión para fulminar a una criatura a 18 metros (Fortaleza CD 10 + la mitad del nivel de expulsión + Carisma).',True,'Épica'),
3115:_K('Vigor divino épico','Carisma 19, Vigor divino, Gran constitución.','gastás una expulsión: +20% de velocidad y +6 Constitución durante tu Carisma turnos; podés darlo a quienes toques.',True,'Épica'),
24025:_K('Presencia intimidante','Carisma 13, ataque base +1.','como acción estándar, un rival debe salvar Voluntad (CD 10 + la mitad de tu nivel + Carisma) o queda estremecido 10 minutos.',True,'General'),
24038:_K('Elegido del mal','Constitución 13 y otra dote vil.','como acción inmediata sufrís 1 de daño de Constitución y ganás un bonificador de perspicacia igual a tus dotes viles.',True,'Vil'),
5282:_K('Agonía profana','Expulsar, dominio de Muerte o Destrucción.','gastás una reprensión: una criatura a 9 metros sufre 3d6 y queda indispuesta 1 asalto (Fortaleza para resistir).',True,'General'),
5370:_K('Golpe imponente','Fuerza 25, Ataque poderoso, tamaño Grande.','restás 4 al ataque; un rival más pequeño debe salvar Reflejos o sale despedido.',True,'General'),
26013:_K('Llave estranguladora','Golpe sin arma mejorado, Presa mejorada, Puño aturdidor.','si inmovilizás a un rival 1 asalto completo, debe salvar Fortaleza o queda inconsciente.',False,'General'),
24738:_K('Salpicadura ácida','Poder lanzar conjuros de nivel 2.','mientras tengas un conjuro de ácido de nivel 2 o más disponible, lanzás un orbe ácido (toque a distancia, 1,5 metros y 1d6 por nivel de ese conjuro).',True,'De reserva'),
24749:_K('Velo de sombras','Poder lanzar conjuros de nivel 2.','mientras tengas un conjuro de oscuridad de nivel 2 o más, un objetivo a 9 metros que falle Voluntad ve a todos con ocultación.',True,'De reserva'),
4472:_K('Visionario parangón','Conocimiento de conjuros 24 y sus invocaciones previas.','ves como con Visión verdadera y sumás el doble de tu Sabiduría a Escuchar, Averiguar intenciones y Avistar.',False,'Épica'),
4473:_K('Maestro de las sombras','Conocimiento de conjuros 24 y sus invocaciones previas.','como acción estándar te envolvés en sombras: 50% de posibilidad de fallo contra vos.',True,'Épica'),
3516:_K('Furia poderosa','Fuerza 21, Constitución 21, furia.','una furia más potente. No hace nada si no sumás al menos 15 niveles de bárbaro o clases afines.',False,'General'),
3403:_K('Rayo: hechizar persona','Adepto ocular 1.','rayo de toque a distancia: Voluntad (CD 10 + la mitad del nivel + Carisma) o se vuelve amistoso por unos asaltos.',True),
3409:_K('Rayo: telequinesis','Adepto ocular 7.','rayo: dos salvaciones de Voluntad; si falla la primera suelta lo que empuña, y la segunda agrega otro efecto.',True),
3411:_K('Rayo: desintegrar','Adepto ocular 9.','rayo: Fortaleza o queda desintegrado y sus objetos caen al suelo.',True),
2562:_K('Perfección elemental','Sabio elemental 10.','ganás los beneficios de un elemental (inmune a veneno, sueño, parálisis, aturdimiento, críticos y furtivos) y sus ataques especiales.'),
2800:_K('Defensa astuta','Duelista 1 o Maestro de iaijutsu 1.','sumás Inteligencia a la CA sin armadura (el duelista, con el tope de su nivel).'),
3419:_K('Enardecer','Sacerdote de guerra 2.','con un discurso, los oyentes ganan un bonificador de moral contra efectos mentales: +2, y +2 más cada nivel par.',True),
3579:_K('Proyección','Baelnorn 3.','tres veces por día creás una proyección espectral con la que ves, oís, hablás y lanzás conjuros; sufrís la mitad de su daño.',True),
2691:_K('Presencia espantosa','Puño de Hextor 3.','una vez por día asustás a quienes fallen la salvación durante 5d6 asaltos; los que salvan quedan estremecidos.',True),
2758:_K('Censurar demonios','Caballero del Cáliz 1.','como expulsar: los demonios a 9 metros deben salvar Voluntad o quedan aturdidos 1 asalto.',True),
4188:_K('Hoja brillante','Hoja brillante 9.','tu espada larga gana 1d6 eléctrico, 2d6 divino contra el mal y +20 al ataque durante tu nivel + Carisma asaltos.',True),
4314:_K('Frenesí inmortal','Frenético 4.','en frenesí seguís luchando aunque tus puntos de golpe caigan a 0; los efectos se aplican al terminar.'),
4322:_K('Rencor','Cazador de enemigos 1.','un golpe potente que suma de 1d6 a 5d6 de daño contra tu enemigo odiado.',True),
4324:_K('Resistencia a conjuros contra el enemigo odiado','Cazador de enemigos 4.','contra sus conjuros tenés resistencia a conjuros 15 + tu nivel de clase.'),
4321:_K('Ambidestreza absoluta','Tempestad 8.','con armadura ligera o sin armadura, los penalizadores por dos armas se reducen en 2 más.'),
3000:_K('Maestría de los elementos (normal)','Archimago 1.','devuelve a su elemento original los conjuros de ácido, frío, fuego, electricidad o sonido.',True),
4418:_K('Golpe sin armas','Discípulo shou 1.','mejorás tu daño sin armas según tu nivel (sumando niveles de monje) y podés usar Ráfaga marcial con él.'),
3028:_K('Masa cenagosa','Maestro del cieno 2.','arrojás una masa del material de tus toques cenagosos, como arma arrojadiza con salpicadura.',True),
27145:_K('Ira de Corellon','Campeón de Corellon 8.','como acción gratuita, un arma gana +2 sagrado al ataque y 2d6 de daño extra.',True),
2913:('Opciones del cambiaformas','Elegí formas conocidas para Forma salvaje mayor o épica y asignalas a los espacios de cambio rápido.'),
2900:_K('Forma salvaje mayor','Cambiaformas.','elegís una criatura y adoptás su forma; los usos por día y los tipos disponibles aumentan con el nivel.',True),
2409:_K('Fabricar instrumentos musicales','Maestro arpista 5.','con la dote de fabricación de maestro arpista creás instrumentos mágicos.'),
5415:_K('Hoja enredadora reth dekala','Cruzado 4, una maniobra de Espíritu devoto.','un tajo a las piernas que, si impacta, frena el movimiento del rival 1 asalto.',True,_RA),
5412:_K('Golpe intimidante reth dekala','Cruzado 5, una maniobra de Espíritu devoto.','una llama azul cubre al rival golpeado durante 1 minuto (Voluntad niega).',True,_RA),
5416:_K('Muro de hojas reth dekala','Hoja de guerra 2.','como acción rápida, bloqueás un ataque con una tirada de ataque propia.',True,_RA),
5413:_K('Muerte desde arriba reth dekala','Maestro de la espada o hoja de guerra 4, una maniobra de Garra del tigre.','saltás y caés sobre el rival con un golpe demoledor.',True,_RA),
22863:_LK('Dejar tonto',1,'desde el nivel 6, los Guanteletes del matón aplican Toque de idiotez al dañar; si fallás el ataque, se pierde el uso.'),
22865:_LK('Puñetazo relámpago',3,'desde el nivel 19, una vez por día, cargás los guanteletes con Cadena de relámpagos para el siguiente golpe.'),
22741:_LK('Alarido de batalla',2,'desde el nivel 14, una vez por día, usás Grito (CD 16, o 14 + Carisma; nivel de lanzador 11); desde el 17, Grito mayor.'),
22758:_LK('Golpe aprisionador',3,'desde el nivel 20, una vez por día, aprisionás bajo tierra al enemigo golpeado (Voluntad niega).'),
4059:_DOM('Familia','Familia','acción gratuita: protegés a tantas criaturas como tu Carisma con +4 a la CA 1 asalto por nivel','Protección divina (1) y otros'),
4042:_DOM('Cieno','Cieno','reprender o comandar cienos 3 + Carisma veces por día (todavía no implementado)','Grasa (1) y otros'),
4057:_DOM('Escamosos','Escamosos','reprender o comandar reptiles 3 + Carisma veces por día (todavía no implementado)','Colmillo mágico (1) y otros'),
4055:_DOM('Nobleza','Nobleza','una vez por día, +2 a ataques, habilidades, daño y salvaciones de tus aliados durante tu Carisma asaltos','los de su lista'),
2003:_DOM('Muerte','Muerte','un toque mortal por día: tirás 1d6 por nivel de clérigo y, si iguala sus puntos de golpe, muere','los de su lista'),
4049:_DOM('Mediano','Mediano','una vez por día sumás Carisma a Saltar, Esconderse y Moverse sigilosamente durante 10 minutos','Camuflaje (1), Gracia felina y otros'),
25140:('Poderes del dominio de Suerte','Ganás la dote Suerte de los héroes. Conjuros: Escudo entrópico (1), Lanzar maldición (2), Protección contra los elementos (3), Libertad de movimiento (4), Romper encantamiento (5) y otros.'),
5038:_EP('Ráfaga de ánimas','Evocación de frío, alcance largo, 6 metros: 10d6 (Reflejos mitad). Hasta 10 enemigos que mueran pueden volver a servirte.'),
5040:_EP('Ventisca de ánimas','Evocación de frío, alcance largo, 6 metros: 20d6 (Reflejos mitad). Hasta 5 enemigos que mueran pueden volver a servirte.'),
5046:_EP('Salto de batalla','Teletransporte, 20 asaltos. Si un enemigo entra en tu aura de 3 metros, te alejás para seguir lanzando.'),
5048:_EP('Consejo celestial','Adivinación. Consultás a un ser de los planos celestiales en busca de conocimiento.'),
5082:_EP('Palabras diabólicas','Adivinación. Consultás a un ser del abismo en busca de conocimiento.'),
5056:_EP('Sentido certero','Transmutación, toque, de 5 a 10 turnos. Mejora mucho la puntería en combate.'),
5060:_EP('Invierno terrible','Evocación de frío, toda la zona, 20 horas. 2d6 de frío por asalto a las criaturas sin protección.'),
5062:_EP('Caballero dragón','Conjuración de fuego. Convocás un dragón rojo adulto durante 20 asaltos.'),
5068:_EP('Ladrón de magia','Abjuración, alcance medio. Robás el mejor conjuro de un lanzador y lo convertís en pergamino (Voluntad niega).'),
5074:_EP('Repulsión épica','Abjuración, toque, 24 horas. Un tipo de criatura elegido no puede acercarse al protegido.'),
5102:_EP('Potenciación hercúlea','Transmutación, toque, 20 horas. El objetivo gana los tres grandes atributos de Hércules.'),
5106:_EP('Campo sanguijuela','Nigromancia, alcance largo, 12 metros, 1 asalto por nivel: 4d6 de energía negativa por asalto y lo perdido te cura (Voluntad niega).'),
5108:_EP('Artesano legendario','Transmutación. Permite crear y mejorar objetos poderosos.'),
5136:_EP('Salva psiónica','Encantamiento mental, alcance medio: la criatura que falle Voluntad cae en una debilidad mental creciente.'),
5162:_EP('Diablos gemelos','Convocación maligna. Dos diablos de la sima avanzados te obedecen 1 turno por nivel.'),
}
_fam11={
3898:('Gracia arcana dracónica',_c('Dracónica','Hechicero 1, Herencia dracónica.','sacrificás un conjuro espontáneo para ganar a las salvaciones su nivel durante 1 asalto. Requiere los libros de conjuros nuevos.',True)),
4152:('Agrandamiento dracónico',_c(_CL,'Discípulo del dragón 15.','tu tamaño crece una categoría (y otra cada 10 niveles), hasta Colosal, con sus cambios de ataque, CA y daño.')),
}
_t11={f:_txt3(FT.rows[f]) for f in list(_ES11)+list(_fam11) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n11=0
def _grupo11(f): return _porTexto.get(_t11.get(f),[]) if _t11.get(f) else []
for _f,(_n,_t) in _ES11.items():
    for _g in _grupo11(_f): _n11+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam11.items():
    for _g in _grupo11(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n11+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 11',_n11)

# ---- tanda 12 ----
_LZ=lambda t: (t,'Los niveles de esta clase de prestigio dan conjuros nuevos por día (y conocidos) como un nivel más de una clase de conjuros divinos que ya tenías, según la progresión de la clase; no dan sus otros beneficios.')
_ES12={
25634:_K('Infusión experta','Señor verde 2.','identificás el conjuro y el nivel de lanzador de una infusión, y sumás tu nivel de señor verde a las pruebas de herboristería y plantas.'),
5470:('Tempestad épica','Progresión épica de la Tempestad: dado de golpe d10, 2 + Inteligencia puntos de habilidad y una dote adicional cada dos niveles.'),
3425:('Adepto ocular épico','Progresión épica del Adepto ocular: dado de golpe d8, 2 + Inteligencia puntos de habilidad y una dote adicional cada dos niveles.'),
2753:('Vengador rojo épico','Progresión épica del Vengador rojo: dado de golpe d8, 4 + Inteligencia puntos de habilidad, una dote adicional cada cuatro niveles y más usos de ki.'),
1915:_K('Crítico debilitante','Espadachín 14.','con un crítico hacés 2 de daño de Fuerza (no afecta a inmunes a críticos).'),
1916:_K('Crítico hiriente','Espadachín 19.','con un crítico hacés además 2 de daño de Constitución (no afecta a inmunes a críticos).'),
1905:_K('Golpe perspicaz','Espadachín 3.','sumás Inteligencia al daño (además de Fuerza) con armas ligeras o usadas con Sutileza con arma.'),
4139:('Arma de aliento dracónico','La forma y el elemento dependen de tu tipo de discípulo del dragón: 2d10 en el nivel 3, 4d10 en el 7, 6d10 en el 10, y sigue subiendo cada tres niveles desde el 13.'),
4163:_K('Mordisco y garras dracónicos','Discípulo del dragón 2.','ganás un mordisco (se usa además de tus armas) y dos garras (no junto con armas) como ataques naturales.'),
4519:('Mano de mago','Transmutación de nivel 0. Levantás y movés a distancia un objeto no mágico y sin dueño de hasta 2,5 kg mientras te concentrás.'),
22660:('Aliado de los planos mayor','Convocación de clérigo 8. Un ajeno acude a ayudarte; su tipo depende de tu alineamiento. 1 hora por nivel.'),
26018:_K('Toque doloroso','Puño aturdidor, Sabiduría 15, ataque base +2.','las víctimas de tu ataque aturdidor quedan además con náuseas 1 asalto.',False,'General'),
4471:_K('Sabio de los morfemas','Palabra ofensiva, Influencia seductora, Palabra de cambio, nivel 21.','usás Palabra de poder: matar o aturdir como acción estándar.',True,'Épica'),
27147:_K('Estilo de combate mejorado','Explorador 6.','con arquería contás con Disparo múltiple; con dos armas, con Combate con dos armas mejorado, aunque no cumplas sus requisitos.',False,'General'),
27148:_K('Maestría del estilo de combate','Explorador 11.','con arquería contás con Disparo perfecto; con dos armas, con Combate con dos armas mayor.',False,'General'),
25999:_K('Acechador marcial','Poder ki, competencia con armas marciales.','tus niveles de guerrero y ninja se suman para tu reserva de ki y tu bonificador a la CA.',False,'General'),
27142:_K('Defensa superior','Campeón de Corellon 3.','el máximo de Destreza de las armaduras medias y pesadas aumenta en 1.',False,'De clase'),
4403:_K('Crear muerto viviente mayor','Nigromante auténtico 7.','lanzás Crear muerto viviente mayor una vez por día; las criaturas mejoran con el nivel.',True),
4414:_K('Crear muerto viviente','Nigromante auténtico 4.','lanzás Crear muerto viviente una vez por día; las criaturas mejoran con el nivel.',True),
5426:('Forma alternativa','La forma natural del aranea es una araña grande; puede tomar además una forma humanoide Mediana o una híbrida. Cambiar es una acción estándar y conserva sus características y conjuros.'),
4977:_K('Exhalar inmunidad','Subtipo sangre de dragón y arma de aliento.','tu aliento, en vez de dañar, da al objetivo inmunidad a su energía (o al fuego) durante 1d4 asaltos.',True,'Canalización de aliento'),
4967:_K('Aliento persistente','Constitución 15, Aliento adherente.','tu aliento permanece como nube con la misma forma y sigue afectando a quienes estén dentro.',True,'Metaaliento'),
4966:_K('Aliento adherente','Constitución 13, arma de aliento con recarga.','quienes fallen la salvación siguen sufriendo cada asalto la mitad del daño anterior.',True,'Metaaliento'),
1806:_K('Tirano de almas','Hobgoblin alma guerrera.','como acción rápida, matás a un hobgoblin voluntario herido a 9 metros: recuperás 1 punto de golpe por DG y ganás un bonificador a las salvaciones.',True,_RA),
3238:_K('Lágrimas de Evergold','Custodio del corazón 8.','llorás lágrimas que equivalen a una poción de amor y sirven como agua bendita.',True),
3236:_K('Labios de éxtasis','Custodio del corazón 4.','tu beso da +2 de moral a ataques, daño, pruebas y salvaciones (y +2 contra encantamientos) durante 5 asaltos.',True),
2361:('Grabar cicatriz rúnica','Desde el nivel 1, el frenético rúnico graba en su piel cicatrices que guardan un conjuro, como un pergamino. Cuesta materiales, experiencia y 1d6 de daño.'),
3004:_K('Fabricar talismán de calavera','Nivel de lanzador 6.','guardás en un talismán cualquier conjuro que tengas preparado, pagando oro y experiencia.',True,'De creación de objetos'),
2224:('Rayo: desintegrar','Transmutación de hechicero o mago 6. Un rayo verde de toque a distancia desintegra al objetivo (Fortaleza parcial; se aplica resistencia a conjuros).'),
3113:_K('Desgarro con dos armas','Destreza 15, ataque base +9, Combate con dos armas mejorado.','si impactás con ambas armas en un asalto, desgarrás: daño extra igual al del arma más pequeña más tu Fuerza.',False,'Épica'),
5178:_K('Presa de escorpión','Golpe sin arma mejorado, Presa mejorada, Fuerza 13.','al impactar sin armas o con un arma ligera o de una mano, podés iniciar una presa como acción gratuita.',False,'General'),
8887:_K('Hoja de psicarnio','Constitución 13, poder manifestar una hoja de alma.','una vez por día invertís esencia: gastando tu concentración psiónica, la hoja mental suma 1d6 de daño por punto.',True,'De encarnación'),
8882:_K('Alma sanadora','Constitución 13, Sanar 1.','invertís esencia y, como acción rápida, te curás 2 puntos de golpe por punto invertido.',True,'De encarnación'),
24742:_K('Estallido de trueno','Poder lanzar conjuros de nivel 3.','mientras tengas un conjuro sónico de nivel 3 o más, tocás como acción estándar y hacés 1d6 sónico por nivel de ese conjuro.',True,'De reserva'),
24758:_K('Aliento huracanado','Poder lanzar conjuros de nivel 2.','mientras tengas un conjuro de aire de nivel 2 o más, empujás con viento a una criatura a 9 metros, como una embestida.',True,'De reserva'),
24748:_K('Custodia protectora','Acceso al dominio de Protección.','mientras tengas una abjuración disponible, como acción estándar ganás CA sagrada o profana igual a su nivel.',True,'De reserva'),
5034:_EP('Mártir aliado','Adivinación, toque, 20 horas. Un aliado voluntario pasa a ser tu fuente de salud y vitalidad.'),
5050:_EP('Valor del campeón','Transmutación, toque, de 5 a 10 turnos. Otorga las virtudes de un campeón.'),
5098:_EP('Bola infernal','Evocación, alcance medio, 12 metros: 10d6 de ácido, fuego, electricidad y sónico (Reflejos mitad).'),
5100:_EP('Alianza hercúlea','Transmutación, 6 metros a tu alrededor, 20 horas. Versión para aliados de Potenciación hercúlea.'),
5114:_EP('Pingüinos en masa','Transmutación, alcance largo, 20 horas: las criaturas Medianas o menores se vuelven pingüinos (Fortaleza niega).'),
5116:_EP('Memento mori','Nigromancia de muerte, alcance medio, sin componentes: matás con el pensamiento (Fortaleza parcial).'),
5128:_EP('Penitencia sin par','Evocación, 12 metros. Los dioses premian al penitente y castigan al hereje (Fortaleza mitad).'),
5138:_EP('Lluvia de fuego','Evocación de fuego, 22 metros, 20 horas: una tormenta que llueve fuego sobre todo lo desprotegido.'),
5140:_EP('Resucitado y reunido','Conjuración de curación. Resucitás a una criatura fallecida conocida, esté donde esté, y acude a vos.'),
5146:_EP('Gusano de conjuros','Encantamiento, alcance corto: un lanzador que falle Voluntad gasta compulsivamente sus conjuros del día.'),
5150:_EP('Convocar aberración','Convocación, alcance corto, 1 turno por nivel: una o más aberraciones pseudonaturales avanzadas.'),
}
_fam12={
19508:_LZ('Lanzamiento de sacerdote de guerra (sohei)'),
19553:_LZ('Lanzamiento de guardián de Tempus (chamán espiritual)'),
19501:_LZ('Lanzamiento de puño sagrado (sohei)'),
19574:_LZ('Lanzamiento de puño de Raziel (vasallo de Bahamut)'),
19596:_LZ('Lanzamiento de señor de los sudarios (archivista)'),
2512:('Ignorar fallo de conjuros',_c(_CL,'Espada de conjuros 1.','reducís el fallo de conjuros arcanos: 10%, 15%, 20%, 30% y 40% (45% y 50% en niveles épicos).')),
4697:('Canalizar conjuros múltiples',_c(_CL,'Espada de conjuros 10.','canalizás más de un conjuro en tu arma; afectan al siguiente objetivo que golpees.',True)),
}
_t12={f:_txt3(FT.rows[f]) for f in list(_ES12)+list(_fam12) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n12=0
def _grupo12(f): return _porTexto.get(_t12.get(f),[]) if _t12.get(f) else []
for _f,(_n,_t) in _ES12.items():
    for _g in _grupo12(_f): _n12+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam12.items():
    for _g in _grupo12(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n12+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 12',_n12)

# ---- tanda 13 ----
_PD=lambda n,poder,conj: ('Poderes del dominio de '+n, poder+(' Conjuros de dominio: '+conj+' y otros.' if conj else ''))
_RS=lambda n,req,ben: _K(n,req,ben,True,'De reserva')
_ES13={
25142:_PD('Locura','Expulsión aberrante: expulsás aberraciones como si fueran muertos vivientes.','Rociada de color (1), Atontar monstruo (2), Furia (3), Confusión (4), Niebla mental (5), Asesino fantasmal (6), Locura (7)'),
25139:_PD('Ley','Lanzás conjuros legales con +1 al nivel de lanzador.','Protección contra el caos (1), Calmar emociones (2), Círculo mágico contra el caos (3), Martillo divino (4), Aliado de los planos (5), Inmovilizar monstruo (6), Dictamen (7)'),
25138:_PD('Caos','Lanzás conjuros caóticos con +1 al nivel de lanzador.','Protección contra la ley (1), Rociada de color (2), Círculo mágico contra la ley (3), Confusión (4), Esfera del caos (5), Animar objetos (6), Palabra del caos (7)'),
25144:_PD('Luna','Expulsión de licántropos: los expulsás o destruís como a muertos vivientes.','Fuego feérico (1), Rayo de luna (2), Hoja lunar (3), Buena esperanza (4), Senda lunar (5), Contraluna (6)'),
25141:_PD('Gloria','Expulsión poderosa: +2 a la prueba de expulsión y +1d6 al daño de expulsión.','Trastornar muerto viviente (1), Bendecir arma (2), Luz abrasadora (3), Martillo de los dioses (4)'),
25143:_PD('Mente','+2 a Engañar, Persuadir y Averiguar intenciones, y +2 a Voluntad contra encantamientos.','Recordatorio de Nybor (1), Ceguera (2)'),
9136:_K('Expulsar vestigio','Poder vincular un vestigio.','una vez por día intentás expulsar antes de tiempo un vestigio vinculado, repitiendo su convocación.',True,'De vinculación'),
4199:_K('Compañero exaltado','Compañero animal, alineamiento bueno.','tu compañero recibe la plantilla celestial: Castigar el mal 1 vez por día, resistencia a conjuros y visión en la oscuridad.',False,'Exaltada'),
4235:('Opciones de teletransporte','Controles del teletransporte: marcar tu ubicación actual y abrir un diálogo para ver o borrar las ubicaciones guardadas.'),
2472:_K('Sintonizar gema','Inteligencia 13, conjuros arcanos de nivel 2.','guardás en una gema un conjuro arcano que tengas preparado, pagando oro y experiencia.',True,'De creación de objetos'),
4484:_K('Señor de los elementos','Conocimiento de conjuros 24 y sus invocaciones previas.','convocás un elemental anciano que te sirve tantos asaltos como tu nivel de lanzador.',True,'Épica'),
25994:_K('Favorecido de los Compañeros','Alineamiento bueno.','una vez por día, +1 de suerte a daño, ataque y salvaciones durante 9 segundos.',True,'Exaltada'),
2864:('Huesos de la tierra','Conjuración de druida 6. Cada asalto brota un pilar de piedra de 1,5 metros de diámetro (Reflejos niega).'),
3535:_K('Falsa agudeza','Duelista arcano 7.','volvés afilada tu arma elegida una vez por día por nivel, a cambio de restar su rango de amenaza del ataque.',True),
3420:_K('Enemigo implacable','Sacerdote de guerra 10.','tus aliados a 30 metros siguen luchando aun con heridas mortales mientras te concentrás.',True),
25636:_K('Espontaneidad','Señor verde 3.','podés cambiar un conjuro preparado por ciertos conjuros de curación, como el lanzamiento espontáneo del clérigo.',True),
25640:_K('Abrazo de Gaia','Señor verde 10.','te convertís en criatura vegetal: visión en penumbra e inmunidad a veneno, sueño, parálisis y aturdimiento.'),
23549:_K('Hedor','Troglodita.','enfadado o asustado, las criaturas a 9 metros deben salvar Fortaleza o quedan indispuestas 10 asaltos.',False,_RA),
26014:_K('Golpe de estrella fugaz','Golpe sin arma mejorado, Puño aturdidor, ataque base +4, Sabiduría 17.','un ataque sin armas contra un humanoide que puede cegarlo.',True,'General'),
27146:_K('Estilo de combate','Explorador 2.','elegís arquería o combate con dos armas, que define las dotes que ganás sin requisitos.',False,'General'),
24757:_RS('Alcance dimensional','Poder lanzar conjuros de nivel 3.','mientras tengas una conjuración de convocación de nivel 3 o más, traés a tu mano un objeto pequeño a la vista y sin dueño.'),
24755:_RS('Aguja invisible','Poder lanzar conjuros de nivel 3.','mientras tengas un conjuro de fuerza de nivel 3 o más, arrojás una aguja de fuerza como ataque a distancia.'),
24754:_RS('Mirada ahogadora','Poder lanzar conjuros de nivel 4.','mientras tengas un conjuro de agua de nivel 4 o más, llenás de agua los pulmones de un ser vivo a 9 metros.'),
24753:_RS('Miasma sepulcral','Acceso al dominio de Muerte.','mientras tengas un conjuro de ese dominio de nivel 2 o más, un enemigo a 9 metros debe salvar Voluntad o queda estremecido 1 minuto.'),
3897:_K('Sentidos dracónicos','Sangre de dragón, Carisma 11 o Ala veloz 2.','visión en penumbra o en la oscuridad y sentido ciego según tus dotes dracónicas, y bonificador a Escuchar, Buscar y Avistar.',False,'Dracónica'),
8884:_K('Aumento de medianoche','Constitución 13, poderes de nivel 2.','una vez por día invertís esencia en un poder: gastando tu concentración, aumentarlo cuesta menos puntos.',True,'De encarnación'),
4976:_K('Exhalar barrera','Sangre de dragón y arma de aliento.','tu aliento forma un muro de 3 metros durante 1d4 asaltos que daña a quien lo cruce.',True,'Canalización de aliento'),
5179:('Piedra mágica','Transmutación de nivel 1. Encantás hasta tres guijarros como proyectiles de honda durante 30 minutos o hasta usarlos.'),
3531:_K('Encantar arma elegida','Duelista arcano 2.','tu arma elegida actúa con un bonificador de mejora, que se suma al que ya tenga.',True),
4524:('Pisotón de semigigante','Poder de guerrero psíquico 1. Un pisotón lanza una onda de choque en cono de 6 metros (Reflejos niega).'),
2667:('Cazamagos épico','Progresión épica del Cazamagos: dado de golpe d4, puntos de habilidad y dotes adicionales propias.'),
1917:('Espadachín épico','Progresión épica del Espadachín: dado de golpe d10, 4 + Inteligencia puntos de habilidad, una dote cada tres niveles; la Esquiva del espadachín sigue subiendo.'),
5469:('Frenético épico','Progresión épica del Frenético: dado de golpe d12, 2 + Inteligencia puntos de habilidad, una dote cada tres niveles y más usos de frenesí.'),
5030:_EP('Talón de Aquiles','Abjuración, personal, 20 asaltos. Te vuelve casi impenetrable a los conjuros.'),
5036:_EP('Llamada de la anarquía','Evocación del caos, 12 metros: las criaturas legales pierden la vigilancia (Voluntad niega).'),
5124:_EP('Orden restaurado','Evocación de la ley, 12 metros alrededor (Voluntad niega; efecto según alineamiento).'),
5064:_EP('Paisaje onírico','Teletransporte. Vos y tu grupo viajan a la región de los sueños.'),
5086:_EP('Jaula de gema','Transmutación, alcance corto: atrapás a la criatura en una gema que tengas (Voluntad niega).'),
5088:_EP('Castigo divino','Evocación, alcance medio. La ira de los dioses cae sobre el objetivo según tu alineamiento y el suyo (Fortaleza mitad).'),
5112:_EP('Erupción de magma','Evocación de fuego, alcance largo, 12 metros: una erupción volcánica que quema y petrifica.'),
5132:_EP('Parlamento piadoso','Adivinación. Pedís consejo directo a tu deidad patrona.'),
5156:_EP('El marchitamiento','Nigromancia, alcance medio, 20 asaltos: el objetivo pierde facultades físicas (Fortaleza niega).'),
5168:_EP('Errante invisible','Ilusión, toque, permanente. El objetivo puede volverse invisible a voluntad.'),
5170:_EP('Látigo de Shar','Evocación de sombra, personal, 1 turno por nivel: un don de la diosa Shar.'),
}
_LZ13=lambda t: (t,'Los niveles de esta clase de prestigio dan conjuros nuevos por día (y conocidos) como un nivel más de una clase de conjuros que ya tenías, según su progresión; no dan sus otros beneficios.')
_fam13={
19515:_LZ13('Lanzamiento de hospitalario (soldado de la luz)'),
19518:_LZ13('Lanzamiento de maestro del cieno (soldado de la luz)'),
19535:_LZ13('Lanzamiento de custodio del corazón (chamán espiritual)'),
19551:_LZ13('Lanzamiento de señor de las tormentas (chamán espiritual)'),
19517:_LZ13('Lanzamiento de teúrgo místico (soldado de la luz)'),
19570:_LZ13('Lanzamiento de nigromante auténtico (ur-sacerdote)'),
3899:('Aliento dracónico',_c('Dracónica','Hechicero 1, Herencia dracónica.','gastás un conjuro espontáneo en un aliento (cono de 9 metros o línea de 18): 2d6 por nivel del conjuro, Reflejos.',True)),
2754:('Matademonios',_c(_CL,'Caballero del Cáliz 1.','ventajas contra ajenos malignos: bonificador de competencia al ataque (+1 al principio) y 1d6 o más de daño extra.')),
4688:('Canalizar conjuro',_c(_CL,'Espada de conjuros 4.','canalizás un conjuro en tu arma; afecta al siguiente objetivo que golpees.',True)),
}
_t13={f:_txt3(FT.rows[f]) for f in list(_ES13)+list(_fam13) if f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_n13=0
def _grupo13(f): return _porTexto.get(_t13.get(f),[]) if _t13.get(f) else []
for _f,(_n,_t) in _ES13.items():
    for _g in _grupo13(_f): _n13+=_p6(_g,_n,_t)
for _f,(_n,_t) in _fam13.items():
    for _g in _grupo13(_f):
        _m=_re6.search(r'(\([^)]*\)|\+?\d+%?|[IVX]+)$',_nom3(FT.rows[_g]).strip())
        _n13+=_p6(_g,_n+(' '+_m.group(1) if _m else ''),_t)
print('dotes traducidas tanda 13',_n13)

import os
# ---- tanda 14 ----
def _sangre(f):
    d=_txt3(FT.rows[f]); 
    if not d: return None
    en=_dbo.get(f)
    if not en: return None
    tipo=_re6.search(r'blood of an? (.+?) Dragon courses',en).group(1)
    T={'Red':'rojo','Gold':'de oro','Black':'negro','White':'blanco','Brass':'de latón','Brown':'pardo','Silver':'de plata','Copper':'de cobre','Ethereal':'etéreo','Styx':'del Estigia','Amethyst':'de amatista','Battle':'de batalla','Crystal':'de cristal','Green':'verde','Howling':'aullador','Emerald':'de esmeralda','Topaz':'de topacio','Blue':'azul','Sapphire':'de zafiro','Bronze':'de bronce','Oceanus':'oceánico','Fang':'colmilludo','Chaos':'del caos','Song':'del canto','Deep':'de las profundidades','Pyroclastic':'piroclástico','Shadow':'de las sombras','Rust':'de óxido','Radiant':'radiante','Tarterian':'del Tártaro'}
    nom=T.get(tipo, tipo)
    E_={'acid':'ácido','fire':'fuego','sonic':'sonido','cold':'frío','electricity':'electricidad','electrical':'electricidad','force':'fuerza','shadows':'sombras','light':'luz','acidic gas':'gas ácido','dehydration':'deshidratación','completely random energy':'energía totalmente aleatoria','corrosive gas':'gas corrosivo','half fire and half sonic damage':'mitad fuego y mitad sonido'}
    p=['La sangre de un dragón '+nom+' corre por tus venas. Además de la progresión normal de Discípulo del dragón:']
    if 'breath water' in en: p.append('en el nivel 10 respirás bajo el agua y sos inmune a los efectos de ahogamiento.')
    m=_re6.search(r'total immunity to (acid|cold|electrical|fire|sonic|poison)( damage)?',en)
    X={'poison':'al veneno'}
    if m: p.append('En el nivel 10 sos inmune '+X.get(m.group(1),'al daño de '+E_.get(m.group(1),m.group(1)))+'.')
    if 'as well as total immunity to poison' in en: p.append('También sos inmune al veneno.')
    if 'You also receive total immunity to electrical energy' in en: p.append('También sos inmune a la electricidad y al veneno.')
    if 'You also receive total immunity to fire.' in en: p.append('También sos inmune al fuego.')
    if 'immunity to energy drain' in en: p.append('En el nivel 10 sos inmune al consumo de energía.')
    if 'Disease and Poison' in en: p.append('En el nivel 10 sos inmune a enfermedades y venenos.')
    if "'confusion'" in en: p.append('En el nivel 10 sos inmune a la confusión.')
    if 'immunity to Charms' in en: p.append('En el nivel 10 sos inmune a los hechizos de encantamiento y tenés resistencia 10/- al fuego y al frío.')
    if '50% immunity' in en: p.append('En el nivel 10 tenés 50% de inmunidad al fuego y al sonido.')
    if 'do not gain any immunities' in en.lower() and '10 in' not in en: p.append('No ganás inmunidades.')
    m=_re6.search(r'breath a (\d+) foot (cone|line) of ([a-z ]+?)( damage)* once per day',en)
    if m:
        largo={'30':'9','60':'18'}[m.group(1)]
        forma='cono' if m.group(2)=='cone' else 'línea'
        p.append('En el nivel 3 ganás un aliento en %s de %s metros de %s, una vez por día: 2d10 de daño, 4d10 en el nivel 7 y 6d10 en el 10, y mejora en niveles épicos.'%(forma,largo,E_.get(m.group(3).strip(),m.group(3))))
    if 'negative level' in en: p.append('El cono impone 1 nivel negativo.')
    if 'roar' in en: p.append('No ganás un aliento especial: podés rugir tres veces por día y ensordecés sin salvación a todos a 18 metros.')
    if 'special bite attack' in en: p.append('No ganás arma de aliento: desde el nivel 3, tres veces por día, tu mordisco especial drena 1d4 de Constitución.')
    return ('Sangre de dragón: '+nom, ' '.join(p))
_dbo={}
for _l in open(os.path.join(os.path.dirname(os.path.abspath('/home/claude/rdov2ee/Tools/prc8/es_dotes.py')),'dragon_blood_en.txt'),encoding='utf-8'):
    _h,_t=_l.split('::',1); _dbo[int(_h.split()[0])]=_t.strip()
_n14=0; _ej=None
_res={_f:_sangre(_f) for _f in _dbo if _f in FT.rows}
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_t14={_f:_txt3(FT.rows[_f]) for _f in _res}
for _f,_v in _res.items():
    if not _v: continue
    _ej=_v
    for _g in _porTexto.get(_t14[_f],[]): _n14+=_p6(_g,_v[0],_v[1])
print('dotes traducidas tanda 14',_n14, len(_res))
print(_ej)

# ---- tanda 15: detalles que faltaban (traducciones hechas desde texto cortado) ----
_DOMS={
310:'Miedo (3), Enervación (5), Matar viviente (6), Lamento de la banshee (9)',
2013:'Escudo (1), Vestidura mágica (2), Custodia contra la muerte (3), Amortiguar energía (4), Piel pétrea mayor (6)',
2025:'Grasa (1), Flecha ácida de Melf (2), Tentáculos negros de Evard (5), Ahogar (6), Ahogar en masa (9)',
2028:'Telaraña (2), Piel de araña (3), Glóbulo viscoso (5), Condenación trepadora (8)',
2034:'Protección divina (1), Escudo de la fe de legión (3), Protección contra conjuros (7)',
2038:'Lanzar maldición (2), Frenesí de sangre (3), Poderío de la rectitud (4), Lamento de la banshee (9)',
2039:'Camuflaje (1), Gracia felina (2), Libertad de movimiento (3), Invisibilidad mejorada (6)',
2040:'Hechizar persona (2), Heroísmo (3), Heroísmo mayor (5), Dominar monstruo (9)',
2042:'Plegaria (2), Poder divino (3), Dominar monstruo (8), Palabra de poder: matar (9)',
2047:'Colmillo mágico (1), Suspiro de la serpiente (3), Colmillo mágico mayor (4), Glóbulo viscoso (5), Condenación trepadora (9)',
}
_ADD={
1806:'Además, tu siguiente conjuro gana +2 a la CD y a la tirada de ataque, y si hace daño suma tus DG al daño.',
1836:'Si sos Grande, el desgarro hace 3d8.',
1864:'En el nivel 9 el penalizador es de -8.',
1905:'No afecta a inmunes a furtivos o críticos, y se pierde con armadura media o pesada o con carga.',
1915:'Se calcula aparte de tus críticos normales: a veces el crítico especial hace daño de Fuerza en lugar de daño extra.',
1916:'Se calcula aparte de tus críticos normales: a veces el crítico especial hace daño de característica en lugar de daño extra.',
1917:'Además, +1 a Reflejos en los niveles 29 y 39.',
2049:'La dote de revisar ranuras de dominio te dice qué dominio está en cada una.',
2224:'Hace 2d6 por nivel de lanzador (máximo 40d6); si salva la Fortaleza recibe 5d6.',
2361:'Podés llevar hasta siete: dos en el pecho, dos en los brazos, dos en las manos y una en la cara. Solo te afectan a vos.',
2370:'No se acumula con reducción de daño de otros rasgos de clase.',
2441:'Sin ser drow ni semidrow no funciona y tendrás que rehacer el nivel.',
2472:'Cuesta nivel de conjuro × nivel de lanzador × 50 de oro (la mitad del coste base), 1/25 en experiencia y una gema de 50 × nivel del conjuro. Dura hasta usarse y afecta a quien la activa. Si no podés pagar, se pierde el conjuro.',
2519:'Aturde 3d4 asaltos a criaturas de hasta 50 puntos de golpe, 2d4 de 51 a 100 y 1d4 de 101 a 151.',
2562:'Sos inmune al elemento elegido, pero recibís el doble de daño del elemento opuesto.',
2571:'No cuenta contra los acompañantes de Liderazgo.',
2616:'Si no sos maligno no te dará ningún beneficio.',
2691:'CD 10 + nivel de clase + Carisma. Un uso más en los niveles 6, 9, 13, 16, 19, 23, 26 y 29.',
2754:'Mejora: nivel 3, +2 y 2d6; nivel 6, +3, 2d6 y 1d6 divino; nivel 9, +4, 2d6 y 2d6 divino; nivel 11, +5, 3d6 y 2d6 divino, y el patrón sigue en épico.',
2758:'Si el demonio tiene menos DG que el doble de tu nivel de clase, debe salvar otra vez o es destruido.',
2800:'El maestro de iaijutsu no tiene tope, pero debe empuñar una katana.',
2864:'Quien esté sobre el pilar sufre 4d6 y cae derribado 1 asalto (Reflejos niega). Se usa con la dote Huesos de la tierra del menú radial.',
2900:'Tipos: 1 humanoides Pequeños y Medianos; 2 monstruosos y animales; 3 Grandes, Menudos y bestias; 4 gigantes y sabandijas; 5 bestias mágicas; 6 aberraciones y cienos; 7 enormes y dragones; 8 muertos vivientes y constructos; 9 elementales y ajenos; 10 sin límite de usos.',
2906:'Sigue: 9 usos en el nivel 23, 11 en el 26 y 13 en el 29.',
2913:'También podés borrar formas y activar la conversión de Forma salvaje de druida en Forma salvaje mayor.',
2957:'Los asaltos no necesitan ser consecutivos.',
3000:'Solo sirve si tenés otra dote de Maestría de los elementos, para revertirla.',
3028:'Las criaturas a 1,5 metros sufren 1 punto de daño por salpicadura. Un uso por día en el nivel 2 y uno más cada dos niveles.',
3099:'Sin Ataque furtivo +8d6 no te da ningún beneficio.',
3113:'Suma 1,5 veces tu Fuerza (no solo tu Fuerza) y solo una vez por asalto.',
3114:'Si falla, sufre 1d8 de daño por cada dos niveles de clase.',
3115:'No podés potenciar a más criaturas que tu modificador de Carisma.',
}
_n15=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_DOMS)|set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    _n=_d
    if _f in _DOMS: _n=_re6.sub(r'(?i)conjuros adicionales: .*?\.(?=\s\s|\s*Uso|$)','conjuros adicionales: '+_DOMS[_f]+'.',_n)
    if _f==3113: _n=_n.replace('más tu Fuerza.','más 1,5 veces tu Fuerza, una vez por asalto.')
    elif _f in _ADD:
        _i=_n.find('  Uso:')
        _n=(_n+' '+_ADD[_f]) if _i<0 else (_n[:_i]+' '+_ADD[_f]+_n[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n15+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 15',_n15,len(_cambios))

# ---- tanda 16: segunda parte de la revision ----
_ADD={
3139:'Solo afecta a muertos vivientes.',
3163:'Podés sufrir tanto daño como quieras mientras sigas vivo y consciente. Cuando deje de sangrar podés volver a activarlo, aunque no hayas recuperado la Constitución.',
3165:'Las criaturas buenas reconocen la luz como señal de tu pureza.',
3236:'Usos por día iguales a tu bonificador de Carisma. El beso también atonta a quien lo recibe (salvación normal).',
3238:'Una vez por día; no cuesta oro pero sí 6 puntos de experiencia.',
3248:'Solo afecta a criaturas malignas.',
3257:'No atonta a constructos, cienos, plantas, muertos vivientes, incorpóreos ni inmunes a críticos.',
3353:'Si tomás la dote una segunda vez, el daño sube a 1d6.',
3403:'Los asaltos son iguales a tu nivel de lanzador. Solo funciona contra humanoides.',
3404:'Dura tantos asaltos como tu nivel de lanzador.',
3408:'Dura tantos asaltos como tu nivel de lanzador.',
3409:'Si falla la segunda, además sale despedido lejos de vos.',
3411:'Si salva, sufre 5d6 de daño.',
3419:'Dura 5 minutos más 1 por nivel de sacerdote de guerra, y vos también lo ganás.',
3420:'Es una acción de movimiento y exige concentración. La muerte llega igual a -20 puntos de golpe, y al terminar se aplica todo el daño.',
3516:'Al entrar en furia ganás +8 de Fuerza y Constitución y +4 de moral a Voluntad, en lugar de los bonos normales.',
3531:'El bonificador es +1 en el nivel 1, +2 en el 4, +3 en el 6 y +4 en el 8; puede superar +5 pero el total del arma no pasa de +10. Solo funciona en tus manos.',
3535:'Dura 1 asalto por nivel de duelista arcano y no se suma a Filo afilado ni a otros efectos similares.',
3579:'La proyección puede empujar o levantar objetos pequeños, pero no cargarlos, y no tiene tus poderes especiales.',
3897:'Con 2 dotes dracónicas o menos ganás visión en penumbra; con 3, visión en la oscuridad; con 4, además sentido ciego. El bonificador es igual a tu número de dotes dracónicas. Sin sangre de dragón ni Ala veloz perderás el nivel o no podrás subir.',
3898:'Si sos bardo o hechicero y no usás los libros de conjuros nuevos, se te convertirá a ellos.',
3899:'CD 10 + nivel del conjuro + Carisma. El aliento es cono con fuego, frío o sonido, y línea con ácido o electricidad.',
}
_n16=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    _i=_d.find('  Uso:')
    _n=(_d+' '+_ADD[_f]) if _i<0 else (_d[:_i]+' '+_ADD[_f]+_d[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n16+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 16',_n16,len(_cambios))

# ---- tanda 17: tercera parte de la revision ----
_NM17='Las criaturas según el nivel: '
_ADD={
3988:'No se puede tener junto con Siervo de dragones.',
4006:'Hace 3d6 de daño diabólico de fuego.',
4009:'Hace 5d6 de daño diabólico de fuego.',
4139:'Salvación de Reflejos CD 10 + Constitución + la mitad del nivel de discípulo; quien salva recibe la mitad.',
4152:'También puede cambiar Fuerza, Destreza y Constitución, según la configuración del servidor.',
4163:'Daño mordisco/garra: Pequeño 1d4/1d3, Mediano 1d6/1d4, Grande 1d8/1d6, Enorme 2d6/1d8, Gargantuesco 3d6/2d6, Colosal 4d6/3d6.',
4188:'6 usos por día en el nivel 9 y uno más cada dos niveles.',
4199:'Resistencia a conjuros 2 por DG (máximo 25). Resistencia a ácido, frío y electricidad y reducción de daño según DG: 1-3, 5 y ninguna; 4-7, 10 y 5/+1; 8-11, 15 y 5/+2; 12 o más, 20 y 10/+3.',
4282:'Según el nivel (4, 7, 10, 13, 16, 19, 22, 25, 28): criaturas cada vez más poderosas, desde mohrg hasta Portador de la perdición.',
4314:'No evita la muerte por conjuros como Matar viviente o Desintegrar.',
4321:'Con arma ligera en la otra mano no tenés penalizadores; si no es ligera, -2 con ambas manos.',
4322:'El daño extra se aplica aunque el enemigo sea inmune a críticos.',
4323:'No se acumula con otras reducciones de daño del cazador.',
4324:'Se suma a tu otra resistencia a conjuros.',
4418:'Daño: 1d6, 1d8, 1d10, 1d10 y 2d6 en los niveles 1 a 5; se usa el mejor entre este y el de monje.',
4419:'No funciona con kamas si tenés niveles de monje.',
4471:'Además, Influencia seductora da el doble de tu Carisma o +6 (lo mayor) a Engañar, Persuasión e Intimidar.',
4472:'El bonificador es el doble de tu Sabiduría o +6, lo que sea mayor.',
4473:'También podés crear ilusiones cuasirreales que imitan conjuraciones, como el conjuro Sombras.',
4484:'Podés usar Dominar monstruo sobre elementales y ganás resistencia 10 al ácido, frío, electricidad, fuego y sonido (o +10 donde ya la tengas por brujo).',
4519:'Como acción de movimiento podés desplazarlo hasta 4,5 metros; el conjuro termina si sale del alcance.',
4524:'Las criaturas que fallen caen derribadas y sufren 1d2 contundente, más 1d2 por punto de poder extra.',
4546:'La hembra cura 2d6 a otra criatura, una vez cada 4 horas por criatura, y no puede usarlo en sí misma.',
4566:'Ganás un uso diario más cada dos dotes de shifter.',
4608:'Si la elegís a nivel 1 sin cumplir los requisitos no podrás subir de nivel.',
4683:'No daña y apenas afecta a muertos vivientes o criaturas de la oscuridad.',
4688:'Aunque el conjuro sea de área o rayo, solo afecta al objetivo. Usos por día: 3 en el nivel 4, 4 en el 6, 5 en el 8 y uno más en los niveles 14, 16, 18, 24, 26 y 28.',
4697:'Se descargan en el orden en que los pusiste: dos conjuros en el nivel 10, tres en el 20 y cuatro en el 30.',
4966:'Solo con alientos de energía; el daño se reduce a la mitad cada asalto. Suma un asalto de recarga por cada asalto elegido.',
4967:'Quienes sigan en la nube salvan cada asalto. Suma dos asaltos de recarga por asalto de duración.',
4973:'Suma dos asaltos a la recarga.',
4976:'Hace el daño normal de tu aliento; si no es de energía hace fuego, y si no hace daño, 2d6 de fuego.',
5030:'A cambio, tu Constitución baja a 3 mientras dure.',
5034:'Todo el daño que recibas pasa al aliado. Los PNJ aceptan automáticamente; los jugadores deben aceptarlo.',
5036:'Los afectados sueltan lo que empuñan y huyen, o deambulan confundidos.',
}
_n17=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    _i=_d.find('  Uso:')
    _n=(_d+' '+_ADD[_f]) if _i<0 else (_d[:_i]+' '+_ADD[_f]+_d[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n17+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 17',_n17,len(_cambios))

# ---- tanda 18: cuarta parte de la revision ----
_REP={5289:'cae derribado',5290:'queda atontado 1 asalto'}
_ADD={
5038:'Esos muertos se levantan como esqueletos que te sirven indefinidamente.',
5040:'Esos muertos se levantan como tumularios que te sirven indefinidamente.',
5050:'Da inmunidad a derribo, conjuros mentales, críticos y ataques furtivos.',
5056:'Otorga +20 al ataque.',
5068:'El lanzador pierde ese espacio por el resto del día; vos podés usarlo ya o guardarlo.',
5076:'Se puede disipar.',
5080:'Cubre parálisis, enredar, inmovilizar persona, monstruo y animal, lentitud, aturdimiento y telaraña.',
5086:'Necesitás una gema de valor suficiente; podés liberar después a la criatura, con la misma actitud que tenía.',
5088:'Cuanto más distintos sean los alineamientos, más daño.',
5098:'Son 10d6 de cada tipo y también daña objetos.',
5100:'Exige haber investigado antes la versión individual. +1d4+5 a Fuerza, Destreza y Constitución.',
5102:'+1d4+5 a Fuerza, Destreza y Constitución.',
5106:'Los muertos vivientes, en cambio, se curan.',
5112:'La erupción hace 20d8 de fuego (Reflejos mitad) y la lava 10d8 por asalto (Fortaleza mitad). Tras 5 asaltos dentro, Fortaleza o petrificado.',
5114:'Conservan mente, nivel, puntos de golpe y aptitudes, con el cuerpo de un pingüino.',
5116:'Mata al instante a criaturas de menos de 50 DG (Fortaleza CD 30 + característica; si salva, 3d6+20).',
5120:'Dura hasta que muera o logre una salvación de Voluntad.',
5124:'Las criaturas caóticas quedan aturdidas un tiempo. Cada uso puede mermar tus tendencias caóticas.',
5126:'+50 a Avistar y Buscar durante 30 segundos.',
5130:'La enfermedad es la Perdición viscosa.',
5136:'Cada asalto, otra salvación o pierde 1 de Inteligencia y Sabiduría, hasta 3.',
5138:'1d6 de fuego por asalto (Reflejos niega cada vez). La tormenta queda fija aunque te vayas.',
5140:'Aparece una lista de jugadores muertos para elegir.',
5146:'Pierde cada asalto un conjuro o espacio, del nivel más alto al más bajo, sin darse cuenta.',
5148:'Cada barrera absorbe 1d12+10 niveles de conjuros antes de caer.',
5150:'Puede traer drider, contemplador, illithid, mole sombría o 2-3 devoradores de batalla, con 1 DG extra cada 2 niveles de lanzador.',
5156:'Tres salvaciones de Fortaleza por asalto; cada fallo quita 1 de Constitución, Fuerza o Destreza, sin bajar de 3.',
5160:'Inmunidad permanente a veneno y enfermedad, regeneración +1 y +5 a Constitución.',
5168:'Se activa desde el menú radial con Errar sin ser visto, las veces que quiera.',
5170:'Recibís un látigo de Shar que ciega a los alcanzados; al terminar queda sin encantamientos.',
5177:'No afecta a inmunes a críticos.',
5178:'Si la iniciás tenés que desequipar el arma de una mano; con arma ligera podés seguir atacando sin el -4.',
5179:'Alcance como piedras de honda, +1 a ataque y daño; cada piedra hace 1d6+1 (2d6+2 contra muertos vivientes).',
5213:'CD 10 + la mitad de tu nivel + Carisma.',
5269:'Es un efecto de miedo.',
5282:'La salvación (CD 10 + la mitad de tu nivel + Carisma) evita el daño pero no el malestar.',
5289:'CD 10 + la mitad de tu nivel + Fuerza.',
5290:'CD 10 + la mitad de tu nivel + Fuerza.',
5370:'CD de Reflejos igual al daño hecho; sale despedido 3 metros y cae derribado.',
5386:'Se acumula con efectos similares, como la furia de bárbaro.',
5410:'Cada golpe cura 2 puntos de golpe a vos o a un aliado a 9 metros.',
5411:'Quien intente moverse cerca provoca un ataque de oportunidad.',
}
_n18=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    if _f in _REP: _d0=_d; _dn=_d.replace('sufre un efecto adicional',_REP[_f])
    else: _d0=_d; _dn=_d
    _i=_dn.find('  Uso:')
    _n=(_dn+' '+_ADD[_f]) if _i<0 else (_dn[:_i]+' '+_ADD[_f]+_dn[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n18+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 18',_n18,len(_cambios))

# ---- tanda 19: quinta parte de la revision ----
_REP={}
_CL19='Si tenías varias clases de conjuros, elegís a cuál se suma.'
_ADD={
5412:'Si impacta, el objetivo salva contra CD 15 + Carisma o queda estremecido.',
5413:'Exige una prueba de Saltar CD 20: si la superás, el rival cuenta como desprevenido y hacés 4d6; si no, es un ataque normal.',
5415:'Hace 2d6 extra y reduce 6 metros la velocidad del objetivo.',
5416:'La tirada reemplaza tu CA, si es mayor, hasta el fin del asalto.',
5426:'En forma humanoide no usa telarañas ni veneno; en la híbrida puede usar armas y telarañas.',
5469:'Un frenesí extra cada dos niveles después del 9, e Inspirar frenesí cada dos después del 10.',
7720:'Cada vez que la tomás, la curación rápida sube además en 5.',
8882:'Usos por día iguales a la esencia invertida, que queda fija 24 horas. Si podés atar un molde al chakra del alma, cura 4 por punto. Ganás 1 de esencia.',
8884:'El coste nunca baja de 1 y no podés invertir más que el nivel del poder. La esencia queda fija 24 horas. Ganás 1 de esencia.',
8887:'Se decide antes de atacar; si fallás igual perdés la concentración. La esencia queda fija 24 horas. Ganás 1 de esencia.',
8891:'Una vez por asalto.',
9136:'Después sufrís -10 en tu próxima prueba de vinculación y en la siguiente vez que convoques al vestigio expulsado.',
13512:'Según tu alineamiento: maligno, vrock; neutral, slaad de la muerte; bueno, vengador celestial.',
18236:_CL19,18238:_CL19,18246:_CL19,19087:_CL19,19091:_CL19,19093:_CL19,19104:_CL19,19109:_CL19,19111:_CL19,19114:_CL19,19143:_CL19,
22716:'Si el disparo falla, se pierde el uso.',
22741:'El Grito mayor tiene CD 22 (o 18 + Carisma) y nivel de lanzador 15.',
22758:'CD 23, o 19 + Carisma; nivel de lanzador 17. Si fallás el ataque, se pierde el uso del día.',
22863:'Dos veces por día, nivel de lanzador 5.',
22865:'Los rayos secundarios alcanzan a otros a 9 metros. CD 19, o 16 + Carisma; nivel de lanzador 15.',
22872:'La ocultación es total y dura 15 asaltos.',
23549:'Quien salva queda inmune 24 horas. Retrasar o neutralizar veneno quita el efecto, y los inmunes al veneno no se ven afectados.',
24029:'El penalizador es de -2 a Avistar y Buscar.',
24038:'El bonificador se aplica a ataques, salvaciones o habilidades hasta el fin de tu siguiente turno.',
24738:'Además, +1 de competencia al nivel de lanzador con conjuros de ácido.',
24742:'El objetivo debe salvar Fortaleza o queda ensordecido 1 asalto. Además, +1 al nivel de lanzador con conjuros sónicos.',
}
_n19=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    if _f in _REP: _d0=_d; _dn=_d.replace('sufre un efecto adicional',_REP[_f])
    else: _d0=_d; _dn=_d
    _i=_dn.find('  Uso:')
    _n=(_dn+' '+_ADD[_f]) if _i<0 else (_dn[:_i]+' '+_ADD[_f]+_dn[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n19+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 19',_n19,len(_cambios))

# ---- tanda 20: fin de la revision ----
_REP={
25130:(' y otros.',', Capa del caos (8), Convocar criatura IX (9).'),
25131:(' y otros.',', Escudo de la ley (8), Convocar criatura IX (9).'),
25132:(' y otros.',', Desorientar (6), Retorno de conjuros (7), Momento de presciencia (8), Premonición (9).'),
25133:(' y otros.',', Espada sagrada (5), Rayo de gloria (6), Rayo solar (7), Aura de gloria (8), Umbral (9).'),
25134:(' y otros.',', Símbolo de locura (8), Horror extraño (9).'),
25135:(' y otros.',', Desesperación aplastante (3), Mente en blanco menor (4), Debilidad mental (5), Niebla mental (6), Severa reprimenda de Nybor (7), Mente en blanco (8), Horror extraño (9).'),
25136:(' y otros.',', Locura (7), Formas animales (8), Fuego lunar (9). Sin implementar: Rayo de luna, Hoja lunar, Buena esperanza, Senda lunar, Contraluna, Formas animales y Fuego lunar.'),
}
_ADD={k:'' for k in _REP}
_ADD.update({
24748:'La podés dar a vos o a un aliado a 9 metros, hasta tu próximo turno. Además, +1 al nivel de lanzador con abjuraciones.',
24749:'También sufre -5 a Avistar durante 1 asalto. Además, +1 al nivel de lanzador con conjuros de oscuridad.',
24753:'Si ya estaba estremecido, queda despavorido 1 minuto. Quien salva es inmune 24 horas. Además, +1 al nivel de lanzador con conjuros de muerte.',
24754:'Queda exhausto 1 asalto (fatigado si salva Fortaleza) y después es inmune 24 horas. No afecta a quien respira agua o no respira. +1 al nivel de lanzador con conjuros de agua.',
24755:'Exige un ataque a distancia normal; 1d4 por nivel del conjuro, 1,5 metros de alcance por nivel, y alcanza incorporales. +1 al nivel de lanzador con fuerza.',
24757:'Alcance 1,5 metros y hasta 1 kg por nivel del conjuro. +1 al nivel de lanzador con convocaciones.',
24758:'Tirás 1d20 + nivel del conjuro contra su Fuerza; si ganás lo empujás 1,5 metros. +1 al nivel de lanzador con conjuros de aire.',
25636:'Vale cualquier conjuro de regeneración de igual nivel o menor; los de dominio no se pueden cambiar.',
25640:'Sos también inmune a polimorfia, críticos y efectos mentales, y no sufrís nuevos penalizadores por envejecer.',
25992:'Usa tu mayor nivel de lanzador divino.',
25993:'3 + Carisma veces por día, con tu mayor nivel de lanzador divino.',
25994:'Solo da beneficios si sos bueno, y no podés tener además Siervo de los cielos ni Caballero de las estrellas.',
26004:'Puede superar la reducción de daño de algunos ajenos malignos.',
26013:'CD 10 + la mitad de tu nivel + Sabiduría; inconsciente 1d3 asaltos.',
26014:'Fortaleza CD 10 + la mitad de tu nivel + Sabiduría o queda ciego 1 asalto por nivel. Gasta un ataque aturdidor.',
26018:'No afecta a inmunes al aturdimiento ni a criaturas más de una categoría de tamaño mayores.',
26020:'Solo una vez por encuentro.',
27141:'También con cimitarra.',
27142:'Al nivel 6 aumenta en 2 y al 9 en 3.',
27145:'Dura 3 + Carisma asaltos (mínimo 1). Una vez por día.',
27146:'Solo con armadura ligera o sin armadura.',
27147:'Solo con armadura ligera o sin armadura.',
27148:'Solo con armadura ligera o sin armadura.',
})
_n20=0
_porTexto={}
for _f,_r_ in FT.rows.items(): _porTexto.setdefault(_txt3(_r_),[]).append(_f)
_cambios={}
for _f in set(_ADD):
    if _f not in FT.rows: continue
    _d=_txt3(FT.rows[_f])
    if not _d: continue
    _d0=_d; _dn=_d
    if _f in _REP: _dn=_d.replace(_REP[_f][0],_REP[_f][1])
    _i=_dn.find('  Uso:')
    _n=(_dn+(' '+_ADD[_f] if _ADD[_f] else '')) if _i<0 else (_dn[:_i]+(' '+_ADD[_f] if _ADD[_f] else '')+_dn[_i:])
    if _n!=_d: _cambios[_f]=(_d,_n)
for _f,(_d,_n) in _cambios.items():
    for _g in _porTexto.get(_d,[]): _n20+=_p6(_g,_nom3(FT.rows[_g]),_n)
print('dotes corregidas tanda 20',_n20,len(_cambios))

# ---- tanda 21: Talento oculto ----
_TO='Tipo de dote: General  Requisitos: Carisma 11; solo en nivel 1.  Beneficio: te volvés psiónico, con 2 puntos de poder y acceso a dotes psiónicas, y aprendés este poder (nivel de manifestación 1, o el mayor que tengas).'
def _th(row,n,txt):
    global _n21
    _n21+=_p6(row,'Talento oculto: '+n,_TO+'  Poder: '+txt)
_n21=0
_th(25900,'elección de poder','un poder de nivel 1 de cualquier lista psiónica. Los puntos se suman a tu reserva si tenés una clase psiónica.')
_th(25901,'Biorretroalimentación','acción estándar, personal, 1 min/nivel. Reducción de daño 2/-. Potenciar: +1 cada 3 puntos extra.')
_th(25902,'Mordisco del lobo','acción estándar, personal, 1 min/nivel. Ganás un mordisco natural de 1d8 (tamaño Mediano; varía con el tamaño), con +1d8 en guerrero psíquico 5, +2d8 en 10, +3d8 en 15 y +4d8 en 20.')
_th(25903,'Virote','creás 99 flechas, virotes o balas de honda +1, según tu arma. Potenciar: +1 de mejora cada 3 puntos extra.')
_th(25904,'Arranque','acción rápida, 1 asalto: tu velocidad aumenta 50%.')
_th(25905,'Traer a la mente','2 asaltos, +5 a Saber. Potenciar: +1 por punto extra.')
_th(25906,'Llamar armamento','1 asalto de manifestación, dura 1 min/nivel: aparece en tu mano un arma común del tipo que elijas, considerada mágica (las de proyectiles traen 3d6 municiones). Potenciar: +1 de mejora cada 4 puntos extra.')
_th(25907,'Camaleón','alcance corto, un humanoide, 1 hora/nivel (Voluntad niega): tu reputación ante él mejora 50%. Potenciar para afectar otros tipos de criatura o durar 1 día por nivel.')
_th(25908,'Garras de la bestia','acción rápida, 1 hora/nivel: dos garras naturales de 1d4 (1d6 si sos Grande o más, 1d3 si sos Pequeño o menos) más Fuerza, sin penalizador por dos armas ni ataques extra por ataque base. Potenciar: cada 2 o 4 puntos extra sube un paso el daño.')
_th(25909,'Compresión','1 asalto/nivel: bajás una categoría de tamaño, con +2 a Destreza, -2 a Fuerza, +1 al ataque y a la CA. No se acumula. Potenciar: con 6 puntos, dos categorías (+4, -4, +2, +2); con 2, dura 1 min/nivel.')
_th(25910,'Ocultar pensamientos','alcance corto, una criatura voluntaria, 1 hora/nivel: +10 a Engañar.')
_th(25911,'Crear sonido','alcance corto, 1 asalto/nivel: sonidos que disimulan los movimientos del objetivo, +4 a Moverse sigilosamente.')
_th(25912,'Esquirla de cristal','rayo de alcance corto (toque a distancia): 1d6 perforante. Potenciar: +1d6 por punto extra.')
_th(25913,'Atontar','alcance corto, un humanoide de 4 DG o menos, 1 asalto (Voluntad niega). Potenciar: +1 DG por punto extra.')
_th(25914,'Desaceleración','alcance corto, una criatura Mediana o menor, 1 min/nivel (Reflejos niega): su velocidad se reduce a la mitad, sin acumularse. Potenciar: una categoría de tamaño más cada 2 puntos.')
_th(25915,'Precognición defensiva','1 min/nivel: +1 de perspicacia a la CA y a las salvaciones. Potenciar: +1 cada 3 puntos extra.')
_th(25916,'Desmoralizar','9 metros a tu alrededor, 1 min/nivel: los enemigos que fallen Voluntad quedan estremecidos. Potenciar: cada 2 puntos, +1,5 metros y +1 a la CD.')
_th(25917,'Incapacitar','cono de 6 metros, 1 min/nivel (Voluntad niega): criaturas de 4 DG o menos, las más débiles primero, creen estar al borde de la inconsciencia. Potenciar: cada 2 puntos, +1,5 metros y +1 a la CD; cada punto así gastado suma 1 DG.')
_th(25918,'Toque disipador','ataque de toque cuerpo a cuerpo: 1d6 de daño. Potenciar: +1d6 por punto extra.')
_th(25919,'Distraer','alcance corto, una criatura, 1 min/nivel (Voluntad niega): -4 a Escuchar, Avistar y Buscar.')
_th(25920,'Vista élfica','1 hora/nivel: visión en penumbra, +2 a Buscar y Avistar, y notás puertas secretas al pasar a 1,5 metros. Con Mi luz, la luz llega a 12 metros.')
_th(25921,'Empatía','1 asalto/nivel: percibís emociones, +2 a Engañar, Persuadir e Intimidar.')
_th(25922,'Mente vacía','acción rápida, solo en tu turno, 1 asalto/nivel: +2 a Voluntad. Potenciar: +1 cada 2 puntos extra.')
_th(25923,'Rayo de energía','rayo de alcance corto (toque a distancia): 1d6 de frío, electricidad, fuego o sónico. Frío y fuego +1 por dado; electricidad +2 para superar resistencia; sónico -1 por dado e ignora dureza. Potenciar: +1d6 por punto extra.')
_th(25924,'Ectoplasma enredante','alcance corto, toque a distancia contra una criatura Mediana o menor: queda enredada 5 asaltos. Potenciar: una categoría de tamaño más cada 2 puntos.')
_th(25925,'Expansión','1 asalto/nivel: subís una categoría de tamaño, con +2 a Fuerza, -2 a Destreza, -1 al ataque y a la CA. No se acumula. Potenciar: con 6 puntos, dos categorías (+4, -4, -2, -2); con 2, dura 10 min/nivel.')
_th(25926,'Mano lejana','traés hasta vos un objeto sin dueño de hasta 2,5 kg a distancia media. Potenciar: +1 kg por punto extra. Aviso: se crea una copia y se destruye el original.')
_th(25927,'Pantalla de fuerza','1 min/nivel: +4 de escudo a la CA sin penalizador de armadura. Potenciar: +1 cada 4 puntos extra.')
_th(25928,'Grasa','charco de ectoplasma de 3 metros, 1 asalto/nivel; funciona como el conjuro Grasa.')
_th(25929,'Martillo','acción rápida, toque cuerpo a cuerpo: 1d8 contundente, sin Fuerza. Potenciar: +1d8 por punto extra.')
_th(25930,'Armadura inercial','1 hora/nivel: +4 de armadura a la CA, sin penalizadores ni acumularse con mejoras de armadura. Potenciar: +1 cada 2 puntos extra.')
_th(25931,'Agitar la materia','alcance corto, un objeto o criatura, 1 asalto/nivel: 1 de fuego el primer asalto, 1d4 el segundo y 1d6 desde el tercero.')
_th(25932,'Garra metafísica','1 min/nivel: tus garras o mordisco ganan +1 al ataque y al daño. Potenciar: con 4 puntos dura 1 hora/nivel, y cada 4 puntos +1.')
_th(25933,'Arma metafísica','toque, 1 min/nivel: +1 al ataque y daño de un arma o de hasta 99 proyectiles; no sirve con la mayoría de armas naturales. Potenciar: con 4 puntos dura 1 hora/nivel, y cada 4 puntos +1.')
_th(25934,'Embate mental','alcance corto, una criatura: 1d10 de daño (Voluntad niega). Potenciar: +1d10 por punto, y +1 a la CD cada 2d10 extra.')
_th(25935,'Mi luz','10 min/nivel: brillás con luz blanca en 6 metros.')
_th(25936,'Precognición ofensiva','1 min/nivel: +1 de perspicacia al ataque. Potenciar: +1 cada 3 puntos extra.')
_th(25937,'Presciencia ofensiva','1 min/nivel: +2 de perspicacia al daño. Potenciar: +1 cada 3 puntos extra.')
_th(25938,'Envenenar garra','1 min/nivel o hasta usarlo: tu próximo golpe de garra hace 2 de daño de Constitución (Fortaleza CD 10 + la mitad de tu nivel de manifestación + característica clave niega). Potenciar: +2 cada 6 puntos extra.')
_th(25939,'Envenenar arma','hasta usarlo, mientras sostengas el arma: tu próximo golpe hace 2 de daño de Constitución (Fortaleza CD 10 + la mitad de tu nivel de manifestación + característica clave niega). Potenciar: +2 cada 6 puntos extra.')
_th(25940,'Patinar','vos o una criatura voluntaria, 1 min/nivel: se desliza como sobre hielo sin perder el equilibrio, +50% de velocidad.')
_th(25942,'Sinestesia','10 min/nivel: percibís luz y sonido con la piel. +4 a Avistar, Buscar y Escuchar, y anula las penalizaciones de ceguera y sordera. Las ilusiones e invisibilidad te engañan igual.')
_th(25943,'Proyección telempática','distancia media, una criatura, 1 min/nivel: +4 a Engañar, Intimidar, Interpretar y Persuadir.')
_th(25944,'Piel engrosada','10 min/nivel: +1 de mejora natural a la CA. Potenciar: +1 cada 3 puntos extra.')
_th(25945,'Vigor','1 min/nivel: 5 puntos de golpe temporales, que reemplazan a los anteriores. Potenciar: +5 por punto extra.')
_th(25946,'Puño de hierro','acción inmediata, 1 asalto/nivel: +4 a las pruebas de presa. Potenciar: +2 cada 4 puntos extra.')
print('talentos ocultos',_n21)

# ---- conjuros activos ----
import json as _json
_SPG={x[0][0]:x[0] for x in _json.load(open('/tmp/m8/spells.json'))}
def _settxt(ref,text):
    k=int(ref)-B0
    if k<0: return 0
    f,snd,ln,_=newtlk[k]; newtlk[k]=(f|1,snd,ln,text.encode('cp1252')); return 1
_nSp=0
def _sp(i,nom,esc,alc,dur,salv,rc,texto):
    global _nSp
    cab='Escuela: %s.  Alcance: %s.  Duración: %s.'%(esc,alc,dur)
    if salv: cab+='  Salvación: %s.'%salv
    if rc is not None: cab+='  Resistencia a conjuros: %s.'%('Sí' if rc else 'No')
    for g in _SPG[i]:
        r=ST.rows[g]
        _nSp+=_settxt(r['spelldesc'],cab+'  '+texto)
        if nom and r.get('name','').isdigit(): _settxt(r['name'],nom)
_sp(8,None,'nigromancia','medio','1 asalto/nivel','Fortaleza niega',True,'El objetivo queda ciego y sordo.')
_sp(23,None,'conjuración','medio','1 min/nivel','Fortaleza parcial',False,'Niebla venenosa: mata sin salvación a seres vivos de 3 DG o menos; los de 4 a 6 DG mueren si fallan Fortaleza (si salvan, pierden 1d4 de Constitución por asalto); los de más DG pierden 1d4 de Constitución por asalto (Fortaleza mitad). Contener la respiración no sirve; los inmunes a veneno no se ven afectados.')
_sp(46,None,'encantamiento (mental)','medio','1 turno/nivel','Voluntad niega',True,'El objetivo sufre -2 a ataques, daño, salvaciones y pruebas de característica y habilidad.')
_sp(67,None,'abjuración','medio','instantánea','ninguna',True,'Intenta disipar los efectos mágicos de una criatura, o el más poderoso de cada criatura de un grupo: 1d20 + nivel de lanzador (máx. +20) contra CD 11 + nivel de lanzador del efecto.')
_sp(102,None,'conjuración (fuerza)','toque','1 hora/nivel',None,False,'El objetivo gana +4 de armadura a la CA.')
_sp(115,None,'conjuración (ácido)','largo','1 asalto + 1 cada 3 niveles','ninguna',False,'Flecha de ácido (toque a distancia): 2d4 de ácido. Cada 3 niveles (hasta 18) dura un asalto más, con otros 2d4.')
_sp(129,None,'nigromancia (veneno)','toque','instantánea','Fortaleza niega',True,'Con un toque cuerpo a cuerpo envenenás: 1d10 de daño de Constitución al momento y otro 1d10 un minuto después; cada uno se evita con Fortaleza CD 10 + la mitad de tu nivel + Sabiduría.')
_sp(135,None,'evocación','cono de 18 metros','instantánea','según el rayo',True,'Siete rayos de colores. Criaturas de 8 DG o menos quedan ciegas 2d4 asaltos. Cada una sufre uno o más (1d8): 1 rojo, 20 de fuego (Reflejos mitad); 2 naranja, 40 de ácido (Reflejos mitad); 3 amarillo, 80 de electricidad (Reflejos mitad); 4 verde, veneno mortal (Fortaleza: solo 1d6 de Constitución); 5 azul, petrificación (Fortaleza niega); 6 índigo, locura (Voluntad niega); 7 violeta, enviado a otro plano (Voluntad niega); 8 dos efectos.')
_sp(167,None,'evocación (sónico)','corto, 3 metros de radio','instantánea','Fortaleza parcial',True,'1d8 de daño sónico y, si falla Fortaleza, aturdido 1 asalto. Quien no oye no queda aturdido. Foco arcano: un instrumento musical.')
_sp(185,None,'transmutación','personal','1d4+1 asaltos','ninguna',False,'El tiempo se detiene para los demás: podés lanzar, moverte y atacar con normalidad.')
_sp(417,None,'abjuración','personal','1 turno/nivel','ninguna',False,'+4 de escudo a la CA e inmunidad a Proyectil mágico.')
_sp(424,None,'conjuración (ácido)','corto','instantánea','ninguna',False,'Orbe de ácido (toque a distancia): 1d3 de ácido.')
_sp(440,None,'evocación (fuego)','medio','instantánea','Reflejos mitad',True,'Una bola de fuego por nivel de lanzador golpea al azar a enemigos del área; si sobran enemigos, a los más cercanos, y las bolas sobrantes desaparecen. Cada una hace 1d6 por nivel (máx. 15d6).')
_sp(461,None,'evocación','largo','1 asalto/nivel','ninguna',True,'Una mano gigante ataca; si impacta y gana la prueba de presa (d20 + ataque base + Fuerza + tamaño), el objetivo queda inmovilizado mientras dure.')
_sp(463,None,'evocación','largo','1 asalto/nivel','Fortaleza',True,'Una mano gigante ataca; si impacta y gana la prueba de presa (d20 + ataque base + Fuerza + tamaño), inmoviliza al objetivo y le hace 2d6+12 por asalto.')
_sp(525,'Vigor mayor','conjuración (curación)','toque','10 asaltos + 1/nivel (máx. 35)','Voluntad niega (inofensivo)',True,'Como Vigor menor, pero da curación rápida 4.')
_sp(549,None,'abjuración','corto','permanente hasta activarse','Reflejos mitad',True,'Glifo casi invisible que daña a quien entre o abra lo protegido y a todos a 1,5 metros: 1d8 cada 2 niveles (máx. 5d8) de ácido, frío, fuego, electricidad o sónico, a elegir al lanzarlo. No lo activa quien pasa de forma etérea; se puede disipar. Material: incienso con polvo de diamante (200 po).')
_sp(1499,None,'evocación (luz)','medio','1 minuto','ninguna',False,'Creás hasta cuatro luces dentro de un radio de 3 metros entre sí; una se apaga si se aleja más que el alcance.')
_sp(1500,None,'adivinación','toque','instantánea',None,None,'Descifrás inscripciones mágicas en libros, pergaminos y objetos sin activarlas (salvo pergaminos malditos), lo que identifica el objeto. Foco: un prisma de cristal.')
_sp(1502,'Bendición del artesano','transmutación','toque','1 semana','Voluntad niega (inofensivo)',True,'+10 de competencia a las pruebas de Artesanía; el trabajo es más rápido y mejor. Material arcano: virutas de madera y metal.')
_sp(1503,'Maldición del artesano','transmutación','toque','1 semana','Voluntad niega',True,'-10 a las pruebas de Artesanía; fallar por 10 o más puede destruir materiales, perder el trabajo o causar heridas. La quitan Bendecir, Bendición del artesano, Levantar maldición o Romper encantamiento.')
_sp(1504,'Aliado de los planos menor','conjuración (llamada)','corto','1 hora/nivel','ninguna',False,'Un ajeno acude a ayudarte según tu alineamiento: maligno, diablillo; neutral, slaad rojo; bueno, arconte linterna.')
_sp(1508,'Arma de impacto','transmutación','corto','10 min/nivel','ninguna',False,'Un arma contundente cuerpo a cuerpo gana Afilada (más rango de crítico).')
_sp(1510,'Atontar monstruo','encantamiento (mental)','medio','1 asalto','Voluntad niega',True,'Una criatura viva de 6 DG o menos no actúa. No cuenta como aturdida.')
_sp(1511,'Maldecir agua','transmutación (maligno)','toque','instantánea','Voluntad niega (objeto)',True,'Convierte un frasco de agua en agua impía, que daña a ajenos buenos. Material: polvo de plata (25 po).')
_sp(1512,'Engaño mayor','ilusión','corto (8 metros)','1 asalto/nivel; el doble, concentración + 3 asaltos','Voluntad descree si interactúa',False,'Te volvés invisible (invisibilidad mejorada) y aparece un doble ilusorio que vos dirigís: habla y gesticula, pero no ataca ni lanza. Como secuaz acepta Seguir, Quedarse y Fingir atacar.')
_sp(1513,'Palabra de poder: cegar','encantamiento (mental)','corto','según puntos de golpe','ninguna',True,'Ciega a una criatura, oiga o no. Con 50 pg o menos, permanente; 51-100, 1d4+1 minutos; 101-200, 1d4+1 asaltos; con 201 o más no le afecta.')
_sp(1567,'Retorno de conjuros','abjuración','personal','10 min/nivel',None,False,'Devuelve al lanzador los conjuros dirigidos a vos (no los de área, efecto ni toque), hasta 1d4+6 niveles de conjuro; si uno excede lo que queda, se devuelve en parte. Si ambos tienen retorno, se reparte el riesgo.')
_sp(1568,None,'nigromancia (muerte, maligno)','toque','instantánea / 10 min por DG','Voluntad niega',True,'Tocás a un ser vivo con -1 pg o menos: muere y ganás 1d8 pg temporales, +2 a Fuerza y +1 al nivel de lanzador (sin conjuros nuevos), 10 minutos por DG de la víctima.')
_sp(1741,'Poder animal','transmutación','toque','1 min/nivel','Voluntad niega (inofensivo)',True,'+2 de mejora a Fuerza, Destreza y Constitución.')
_sp(1742,'Puño golpeador de Bigby','evocación (fuerza)','medio','instantánea','Reflejos mitad',True,'Un puño gigante golpea: ataque = nivel de lanzador + característica clave + 2; 1d6 no letal cada 2 niveles (máx. 5d6).')
_sp(1743,'Mano derribadora de Bigby','evocación (fuerza)','medio','instantánea','Reflejos niega',True,'Una mano gigante intenta derribar sin provocar ataques de oportunidad: ataque = nivel de lanzador + característica clave + 2, con +1 al derribo cada 3 niveles (máx. +5 en el 15).')
_sp(1744,'Hoja de sangre','nigromancia','toque','1 asalto/nivel o hasta descargarse','ninguna',False,'El próximo golpe del arma contra un ser vivo hace +1d6. Podés sufrir 5 de daño para sumar 2d6 más (3d6 en total). Se pierde si soltás el arma.')
for _i,_n,_c,_l in ((1785,'Convocar muerto viviente II','un osgo zombi',2),(1786,'Convocar muerto viviente III','un ogro zombi',3),(1787,'Convocar muerto viviente IV','un wyvern zombi',4),(1788,'Convocar muerto viviente V','una momia',5)):
    _sp(_i,_n,'conjuración (convocación, maligno)','corto','1 asalto/nivel','ninguna',False,'Convoca %s. No cuenta para el límite de DG de muertos vivientes que controlás, y no puede tener más DG que tu nivel de lanzador + 1.'%_c)
_sp(1790,'Animar objetos','transmutación','medio','1 asalto/nivel','ninguna',False,'Da movilidad y apariencia de vida a objetos no mágicos que nadie lleve; atacan de inmediato a quien designes.')
_sp(1791,'Toque gélido','nigromancia (frío)','toque','1d4 + 1 asalto/nivel','Fortaleza parcial',True,'Cada toque hace 1d6 de energía negativa y 1 de daño temporal de Fuerza (Fortaleza evita la pérdida de Fuerza), que dura 1d4 asaltos + 1 por nivel. Los muertos vivientes no sufren daño, pero si fallan Voluntad huyen 1d4 asaltos + 1 por nivel.')
_sp(1796,'Potenciar familiar','transmutación','corto (tu familiar)','concentración + 1 asalto/nivel','Fortaleza niega (inofensivo)',True,'Tu familiar gana +4 de mejora a Fuerza, Destreza y Constitución, reducción de daño 5/+1 y +2 de resistencia a salvaciones.')
_sp(1797,'Desviar','abjuración (fuerza)','personal','1 asalto o hasta usarse',None,None,'Acción inmediata: ganás CA de desvío contra un ataque igual a la mitad de tu nivel de lanzador.')
_sp(1799,'Vida falsa','nigromancia','personal','1 hora/nivel o hasta agotarse',None,None,'Ganás 1d10 + 1 por nivel (máx. +10) puntos de golpe temporales.')
_sp(1800,'Protección contra flechas','abjuración','toque','1 min/nivel','Voluntad niega (inofensivo)',True,'Reducción de daño 10/+1 contra armas a distancia; se agota al evitar 10 de daño por nivel (máx. 100).')
_sp(1801,'Toque de idiotez','encantamiento (mental)','toque','10 min/nivel','ninguna',True,'Toque cuerpo a cuerpo: -1d6 a Inteligencia, Sabiduría y Carisma, sin bajar de 1.')
_sp(1802,'Sueño profundo','encantamiento (mental)','medio, 3 metros de radio','1 min/nivel','Voluntad niega',True,'Duerme hasta 10 DG de criaturas vivas, las de menos DG primero y, a igualdad, las más cercanas al centro. Los DG que no alcancen se pierden.')
_sp(1804,'Repeler sabandijas','abjuración','3 metros a tu alrededor','10 min/nivel','ninguna o Voluntad niega',True,'Barrera invisible: las sabandijas con menos de un tercio de tu nivel en DG no pasan; las demás necesitan salvar Voluntad, y al cruzar sufren 2d6.')
print('conjuros traducidos',_nSp)
_nSp=0
_sp(1805,'Polimorfia funesta','transmutación','corto','permanente','Fortaleza niega; Voluntad parcial',True,'Convierte al objetivo en un animal Pequeño o menor de 1 DG; si la forma le fuera mortal, +4 a la salvación. Si además falla Voluntad, pierde aptitudes extraordinarias, sobrenaturales y conjuros, y adopta alineamiento, aptitudes, Inteligencia, Sabiduría y Carisma de la nueva forma, conservando clase y nivel. Incorporales y gaseosos son inmunes; los cambiaformas pueden revertir.')
_sp(1806,'Romper encantamiento','abjuración','corto, una criatura por nivel','instantánea','especial',False,'Libera de encantamientos, transmutaciones y maldiciones, incluso instantáneos: 1d20 + nivel de lanzador (máx. +15) contra CD 11 + nivel del efecto (25 para objetos malditos). Lo que Disipar magia no disipa, solo si es de nivel 5 o menos. No quita la maldición del objeto, pero libera a la víctima.')
_sp(1807,'Hoja maldita','nigromancia','toque (un arma)','1 min/nivel','ninguna',False,'El daño del arma (no el de sus propiedades especiales) no se puede curar hasta recibir Levantar maldición o similar. Los muertos por ella no pueden revivir sin ese conjuro sobre el cuerpo o Resurrección verdadera.')
_sp(1808,'Niebla sólida','conjuración','medio, 6 metros de radio','10 min/nivel','ninguna',False,'Niebla que tapa la vista más allá de 1,5 metros, incluso con visión en la oscuridad: ocultación 20% a 1,5 metros y 50% más lejos. Quien la cruza avanza 1,5 metros, sufre -2 al ataque cuerpo a cuerpo y no hay ataques a distancia eficaces salvo rayos.')
_sp(1809,'Detectar escudriñamiento','adivinación','12 metros a tu alrededor','24 horas','ninguna',False,'Notás cualquier intento de observarte con adivinación y dónde están los sensores. Si viene de fuera del área, prueba enfrentada de nivel de lanzador: si igualás, ves a quien escudriña y sabés dirección y distancia.')
_sp(1810,'Estallido ígneo canalizado','evocación (fuego)','medio','instantánea','Reflejos mitad',True,'Depende del tiempo: acción rápida, 1d4 cada 2 niveles (máx. 10d4) a un objetivo; estándar, 1d6 por nivel (máx. 10d6) en 3 metros; asalto completo, 1d8 por nivel en 4,5 metros; 2 asaltos, 1d10 por nivel en 6 metros.')
_sp(1815,'Corona de poder','transmutación','toque','1 hora/nivel o hasta descargarse','Voluntad niega (inofensivo)',True,'Corona que da +2 de mejora a Fuerza. Como acción inmediata se descarga: +8 por 1 asalto y termina. Ocupa la cabeza; si se quita, termina.')
_sp(1816,'Corona de protección','transmutación','toque','1 hora/nivel o hasta descargarse','Voluntad niega (inofensivo)',True,'Corona que da +1 de desvío a la CA y +1 de resistencia a salvaciones. Como acción inmediata se descarga: +4 y +4 por 1 asalto y termina. Ocupa la cabeza; si se quita, termina.')
_sp(1817,'Desviar menor','abjuración (fuerza)','personal','instantánea',None,None,'CA de desvío contra un ataque: +1 cada 3 niveles (máx. +5).')
_sp(1818,'Salto dimensional','conjuración (teletransporte)','toque','instantánea','Voluntad niega',True,'Teletransporta a la criatura 1,5 metros cada 2 niveles, a un sitio libre y a la vista.')
_sp(1819,'Toque disipador','abjuración','toque','instantánea','ninguna',False,'Intenta terminar un conjuro sobre una criatura u objeto: 1d20 + nivel de lanzador (máx. +10), empezando por el de mayor nivel y siguiendo con los menores hasta disipar uno. No afecta objetos mágicos que lleve.')
_sp(1820,'Escarabajos funestos','nigromancia','cono de 18 metros','instantánea','Voluntad mitad',True,'Un enjambre hace 1d6 cada 2 niveles (máx. 10d6), sin resistencia a conjuros. Por cada criatura cuya resistencia superes ganás 1d4 pg temporales (hasta 1 hora).')
_sp(1821,'Égida de energía','abjuración','corto','1 asalto','Voluntad niega (inofensivo)',True,'Elegís una energía: contra el próximo ataque de ese tipo, el objetivo tiene resistencia 20.')
_sp(1827,'Oleada de energía','transmutación','corto (un arma)','1 asalto','Voluntad niega (inofensivo)',True,'El arma se envuelve en la energía elegida (ácido, frío, electricidad, fuego o sónico) y hace 3d6 extra.')
_sp(1833,'Alto','transmutación','corto','1 asalto','Voluntad niega',True,'Los pies de la criatura se pegan al suelo: no puede moverse más ese turno. No afecta a voladores, y puede teletransportarse.')
_sp(1834,'Virote ígneo de Kelgore','evocación (fuego)','medio','instantánea','Reflejos mitad',True,'Orbe de roca: 1d6 de fuego por nivel (máx. 5d6). Si no superás su resistencia a conjuros, igual hace 1d6.')
_sp(1835,'Reagrupar','conjuración (teletransporte)','corto, una criatura voluntaria por nivel','instantánea','ninguna',False,'Teletransporta a tus compañeros junto a vos, lo más cerca posible.')
_sp(1836,'Despertar','encantamiento (mental)','corto, 3 metros de radio','instantánea','ninguna',False,'Despierta a los dormidos. No sirve con inconscientes por puntos de golpe negativos o daño no letal.')
_sp(1837,'Rayo buscador','evocación','medio','instantánea','ninguna',True,'Rayo de 4d6 de electricidad que rodea obstáculos (toque a distancia): ignora ocultación y cobertura no totales y no sufre el penalizador por disparar al cuerpo a cuerpo.')
_sp(1838,'Disipación cortante','abjuración','medio, una criatura o 6 metros de radio','instantánea','ninguna',False,'Como Disipar magia, y quien pierde un efecto sufre 2 de daño por nivel de cada conjuro disipado.')
_sp(1839,'Escudo sónico','evocación','personal','1 asalto/nivel',None,None,'+4 de desvío a la CA. Quien te golpee cuerpo a cuerpo sufre 1d8 sónico y debe salvar Fortaleza o sale despedido 1,5 metros; si no hay sitio, sufre 1d8 más.')
_sp(1840,'Golpe certero','adivinación','personal','1 asalto o hasta usarse',None,None,'Lanzalo justo antes de atacar: +1 de perspicacia cada 3 niveles en ese ataque.')
_sp(1849,'Cerrar heridas','conjuración (curación)','corto','instantánea','Voluntad mitad (inofensivo)',True,'Cura 2d4, con una palabra. Lanzado justo al recibir daño lo previene: quien llegó a -10 queda negativo pero estable. A los muertos vivientes les hace daño.')
_sp(1850,'Reavivar','conjuración (curación)','toque','instantánea','ninguna',True,'Revive a quien murió hace 1 asalto como máximo, sin perder nivel, Constitución ni conjuros; queda con -1 pg, estable.')
_sp(1852,'Calmar emociones','encantamiento (mental)','medio, 6 metros de radio','concentración, hasta 1 asalto/nivel','Voluntad niega',True,'Los afectados no pueden actuar con violencia (sí defenderse) ni destruir. Cualquier agresión o daño a uno rompe el conjuro en todos. Suprime bonificadores de moral, inspirar valor, furia, efectos de dotes y quita la confusión.')
_sp(1853,'Repulsión','abjuración','personal, hasta 3 metros por nivel','1 asalto/nivel','Voluntad niega',True,'Un campo móvil impide acercarse a quien falle. Pueden seguir atacando a distancia, lanzando o peleando con otros.')
_sp(1856,'Presciencia','adivinación','personal','10 min/nivel','Voluntad niega (inofensivo)',True,'Aviso inmediato del peligro: nunca te sorprenden ni quedás desprevenido, y ganás +2 de perspicacia a la CA y Reflejos (se pierde si perdés Destreza a la CA).')
_sp(1953,'Gritar','evocación (sónico)','cono de 9 metros','instantánea','Fortaleza parcial',True,'5d6 sónico y sordera 2d6 asaltos; si salva, mitad de daño y sin sordera. No atraviesa Silencio.')
_sp(1954,'Grito mayor','evocación (sónico)','cono de 18 metros','instantánea','Fortaleza parcial',True,'10d6 sónico, aturdido 1 asalto y sordo 4d6 asaltos; si salva, no se aturde y reduce a la mitad daño y sordera.')
_sp(1998,'Nube de niebla','conjuración','medio, 6 metros de radio','10 min/nivel','ninguna',False,'Niebla que tapa la vista más allá de 1,5 metros: ocultación 20% a 1,5 metros y 50% más lejos.')
_sp(2070,'Salto','transmutación','toque','1 min/nivel','Voluntad niega (inofensivo)',True,'+10 de mejora a Saltar; +20 en nivel 5 y +30 en nivel 9. Material: pata de saltamontes.')
_sp(2071,'Cuerpo de hierro','transmutación','personal','1 min/nivel',None,None,'Reducción de daño 15/adamantino; inmunidad a ceguera, sordera, críticos, daño de característica, enfermedad, ahogo, electricidad, veneno, aturdimiento y efectos físicos; mitad de daño de ácido y fuego; +6 a Fuerza. A cambio: -6 a Destreza (mín. 1), mitad de velocidad, 50% de fallo arcano, -8 de armadura, sin pociones ni instrumentos de viento, pesás diez veces más y te afecta lo que afecta al gólem de hierro. Golpe sin armas como garrote.')
_sp(2072,'Agrandar persona','transmutación','corto, un humanoide','1 min/nivel','Fortaleza niega',True,'Sube una categoría de tamaño: +2 a Fuerza, -2 a Destreza, -1 al ataque y CA; Grande ocupa y alcanza 3 metros. Si no cabe, crece lo que pueda. No se acumula; contrarresta Reducir persona y se puede hacer permanente. Material: hierro en polvo.')
_sp(2074,'Reducir persona','transmutación','corto, un humanoide','1 min/nivel','Fortaleza niega',True,'Baja una categoría de tamaño: +2 a Destreza, -2 a Fuerza, +1 al ataque y CA. No se acumula; contrarresta Agrandar persona y se puede hacer permanente. Material: hierro en polvo.')
print('conjuros traducidos tanda 23',_nSp)
_nSp=0
_sp(2076,'Campo antimagia','abjuración','3 metros a tu alrededor','10 min/nivel','ninguna',None,'Barrera móvil donde no funcionan conjuros, aptitudes sortílegas o sobrenaturales ni objetos mágicos (se suprimen, no se disipan, y su duración sigue corriendo). Criaturas convocadas y muertos vivientes incorporales desaparecen mientras estén dentro (con resistencia a conjuros, prueba de nivel de lanzador). No afecta a gólems, constructos, elementales, muertos corpóreos ni ajenos no convocados (sus poderes sí pueden anularse), a armas normales, muro de fuerza, esfera o muro prismático, artefactos ni deidades. Disipar magia no lo quita.')
_sp(2077,'Indetectabilidad','abjuración','toque','1 hora/nivel','Voluntad niega (inofensivo)',True,'Protege a la criatura y su equipo, u objeto, de adivinaciones y bolas de cristal: quien lo intente necesita 1d20 + nivel de lanzador contra CD 11 + tu nivel (15 + tu nivel si es sobre vos). Material: polvo de diamante (50 po).')
_sp(2078,'Dibujo de arcoíris','ilusión (pauta, mental)','medio, 6 metros de radio','concentración + 1 asalto/nivel','Voluntad niega',True,'Fascina hasta 24 DG, primero los de menos DG. Podés mover las luces 9 metros por asalto y los fascinados las siguen; si las llevás a un peligro tienen otra salvación. No afecta a quien no ve.')
_sp(2080,None,'adivinación','cono de 18 metros','concentración, hasta 1 min/nivel','ninguna',False,'Asalto 1: si hay muertos vivientes. Asalto 2: cuántos y la fuerza del aura mayor (si sos bueno y es abrumadora con el doble de tus DG, quedás aturdido 1 asalto y termina). Asalto 3: fuerza y lugar de cada uno. Auras: hasta 1 DG tenue, 2-4 moderada, 5-10 fuerte, 11+ abrumadora; persisten un tiempo al destruirse. La piedra, el metal, el plomo o la madera y tierra gruesas lo bloquean.')
_sp(2081,'Labia','transmutación','personal','10 min/nivel',None,None,'+30 a Engañar para convencer de que decís la verdad (no para fintar ni distraer). La magia que detecte mentiras necesita prueba de nivel de lanzador contra CD 15 + tu nivel.')
_sp(2091,'Luz negra','evocación (oscuridad)','corto, 6 metros de radio','1 asalto/nivel','Voluntad niega o ninguna',True,'Una oscuridad envuelve a todos en el área; solo vos ves a través de ella. La contrarresta Luz del día.')
_sp(2092,'Virote oscuro','abjuración (oscuridad)','medio','instantánea','Voluntad parcial',True,'Un virote cada 2 niveles (máx. 7): 2d8 y atontado 1 asalto si falla Voluntad. Los muertos vivientes no sufren daño, pero pueden quedar atontados.')
_sp(2096,'Muro de disipar magia mayor','abjuración','medio, muro de 9 metros','1 min/nivel','ninguna',True,'Barrera transparente: quien la atraviesa recibe Disipar magia mayor.')
_sp(2122,'Contagio en masa','nigromancia','corto, área enorme','instantánea','Fortaleza niega',True,'Contagia una enfermedad al azar: ceguera, fiebre de las carcajadas, fiebre mental, dolor rojo, temblores o perdición viscosa.')
_sp(2247,'Proyectil mayor de Snilloc','evocación (fuerza)','largo','instantánea','ninguna',True,'Proyectiles de fuerza que no fallan, de 1d4+1 cada uno: uno al nivel 1 y otro cada 2 niveles (máx. 15).')
_sp(2343,'Ráfaga de fuerza','evocación (fuerza)','medio','instantánea','Fortaleza parcial',True,'Rayo (toque a distancia): 1d6 cada 2 niveles (máx. 5d6) y, si falla Fortaleza, derribado (se aplican tamaño y estabilidad).')
_sp(2347,'Corcel fantasmal','conjuración (creación)','personal','1 hora/nivel','ninguna',False,'Convoca un caballo como la montura de un paladín.')
_sp(2479,'Perfección perseguida','transmutación','toque','1 min/nivel','Voluntad niega (inofensivo)',True,'+4 de mejora a todas las características. Material: estatuilla (50 po).')
_sp(2480,'Proyectiles de fuerza','evocación (fuerza)','medio, hasta cuatro criaturas','instantánea','ninguna',True,'Un proyectil cada 4 niveles, de 2d6, que no falla y estalla haciendo la mitad a los adyacentes. Se reparten por igual.')
_S='nigromancia'
_sp(2481,'Símbolo de muerte','nigromancia (muerte)','18 metros del símbolo','10 min/nivel tras activarse','Fortaleza niega',True,'Runa que al activarse mata criaturas cuyos puntos de golpe sumen hasta 150, las más cercanas primero. Quien entre mientras esté activa también salva. Debe estar a la vista; se quita con Disipar magia sobre la runa, y destruir la superficie la activa. Material: polvo de diamante y ópalo (5.000 po de cada uno).')
for _i,_n,_e,_t in ((2482,'Símbolo de miedo','nigromancia (miedo, mental)','las criaturas a 18 metros quedan despavoridas 1 asalto por nivel. Material: 1.000 po.'),(2484,'Símbolo de locura','encantamiento (mental)','las criaturas en el radio enloquecen para siempre, sin límite de puntos de golpe. Material: 5.000 po.'),(2485,'Símbolo de dolor','nigromancia (maligno)','-4 a ataques y pruebas, hasta 1 hora después de alejarse; sin límite de puntos de golpe. Material: 1.000 po.'),(2486,'Símbolo de persuasión','encantamiento (mental)','las criaturas quedan hechizadas por vos (como Hechizar monstruo) 1 hora por nivel; sin límite de puntos de golpe. Material: 5.000 po.'),(2487,'Símbolo de sueño','encantamiento (mental)','las criaturas de 10 DG o menos caen en sopor 3d6x10 minutos sin poder despertarlas por medios no mágicos. Material: 1.000 po.')):
    _sp(_i,_n,_e,'18 metros del símbolo','10 min/nivel tras activarse','Fortaleza niega' if _i==2485 else 'Voluntad niega',True,'Como Símbolo de muerte, pero '+_t)
_sp(2499,'Comandar muertos vivientes',_S,'corto, un muerto viviente','1 día/nivel','según inteligencia',True,'El inteligente te trata como amigo y no te ataca; el no inteligente no tiene salvación y obedece órdenes simples, incluso suicidas. Cualquier amenaza tuya o de tus aliados rompe el conjuro.')
_sp(2512,'Aberrar','transmutación (maligno)','toque','10 min/nivel','Fortaleza niega',True,'La criatura se vuelve aberración y gana +1 de armadura natural cada 4 niveles (máx. +5). El lanzador debe ser un ajeno maligno.')
_sp(2514,'Poder abisal','conjuración (maligno)','personal','10 min/nivel',None,None,'+2 de mejora a Fuerza, Constitución y Destreza, y +2 a tu resistencia a conjuros. Requiere ser demonio (ajeno caótico maligno).')
_sp(2515,'Dolor airado',_S,'corto, un ser vivo','1 min/nivel','Fortaleza niega',True,'-2 al ataque cada 4 niveles (máx. -10).')
_sp(2520,'Traspasar heridas','transmutación','toque, un ser vivo','instantánea','Fortaleza niega',True,'Si estás herido, el objetivo sufre tus heridas (1 por nivel o hasta completar tus puntos) y vos te curás lo mismo. Material: ágata (10 po).')
_sp(2522,'Hoja de hueso','nigromancia (maligno)','toque','10 min/nivel',None,None,'Un hueso de 15 cm se vuelve espada larga, corta o espadón con +1 cada 5 niveles (mín. +1, máx. +4), +1d6 contra vivos y otro +1d6 contra buenos. No da competencia. El lanzador debe ser muerto viviente.')
_sp(2526,'Estallido óseo','nigromancia (maligno)','toque, una criatura con esqueleto','instantánea','Fortaleza mitad o niega',True,'Rompe un hueso: 1d3 de daño de Constitución. El lanzador debe ser muerto viviente.')
for _i,_n,_b,_q in ((2527,'Llamar horda de dretch','dretch del Abismo','2d4'),(2528,'Llamar horda de lémures','lémures de los Nueve Infiernos','3d4')):
    _sp(_i,_n,'conjuración (llamada, maligno)','corto','un año','ninguna',False,'Llamás %s %s que te sirven a cambio del alma preparada; solo entienden órdenes muy simples. No controlás más de 2 DG de infernales por nivel de lanzador.'%(_q,_b))
print('conjuros traducidos tanda 24',_nSp)
_nSp=0
_M='nigromancia (maligno)'; _T='transmutación (maligno)'; _V='evocación (maligno)'
_sp(2530,'Garras del salvaje',_T,'toque','10 min/nivel',None,None,'Dos garras largas reemplazan las manos (daño según tamaño; 1d6 si es Mediano), con competencia, sin penalizador y +2 de mejora al ataque y daño. Si ya tenía garras, ganan +2 y dañan como dos tamaños más.')
_sp(2532,'Garra de Orcus',_M,'medio, un humanoide','concentración','Fortaleza niega',True,'Estruja el corazón: la víctima queda paralizada y sufre 1d3 por asalto; si está consciente, nueva salvación cada asalto. Si muere, su corazón aparece en tu mano.')
_sp(2533,'Puño aplastante del rencor','evocación (maligno, fuerza)','medio, cilindro de 1,5 m de radio y 9 de alto','1 asalto/nivel','Reflejos mitad',True,'Un puño de oscuridad golpea: 1d6 por nivel (máx. 20d6). Como acción gratuita lo movés a otra zona. Los voladores que salvan no sufren daño y salen del área. Material: mano cercenada de un clérigo bueno.')
_sp(2534,'Maldición de la cáscara pútrida','ilusión (fantasmagoría, miedo, maligno)','corto','1 asalto + 1d10 minutos','Voluntad niega',True,'La víctima cree que su carne se pudre: atontada 1 asalto y después inconsciente 1d10 minutos sin poder despertarla normalmente.')
_sp(2535,'Oscuridad condenatoria','evocación (oscuridad, maligno)','toque (objeto)','10 min/nivel','ninguna',False,'Como Oscuridad (6 metros de radio), pero hace 2d6 por asalto a los buenos y 1d6 a los neutrales. Cubrir el objeto la bloquea. Contrarresta o disipa luz de nivel igual o menor.')
_sp(2537,'Llamada demoníaca','adivinación (maligno)','personal','instantánea',None,None,'+10 profano a una prueba inmediata de Saber (arcano, planos o religión).')
_sp(2538,'Carne demoníaca',_T,'personal','1 min/nivel',None,None,'+1 de armadura natural cada 5 niveles (mín. +1, máx. +4). No funciona si sos ajeno maligno.')
_sp(2541,'Ojo diabólico','adivinación (maligno)','personal','1 min/nivel',None,None,'Ves en la oscuridad, incluso mágica, hasta 9 metros.')
_sp(2543,'Palabra pavorosa',_V,'corto, una criatura buena','instantánea','Fortaleza niega',True,'Una palabra del Habla Oscura: 1d3 de drenaje de Carisma. El conjuro te protege de ella.')
_sp(2544,'Resistencia a las drogas','encantamiento','toque','1 hora/nivel','Fortaleza niega (inofensivo)',True,'Inmune a volverse adicto (los efectos de la droga siguen); no cura adicciones previas. Material: tres gotas de agua pura.')
_sp(2545,'Mejora ectoplásmica',_M,'corto, un muerto viviente incorporal por nivel','24 horas','ninguna',False,'+1 de desvío a la CA, +1d8 pg temporales, +1 de mejora al ataque y +2 a resistencia a la expulsión; cada uno sube +1 cada 3 niveles.')
_sp(2547,'Mal de ojo','encantamiento (maligno)','corto','hasta el próximo amanecer','Voluntad niega',True,'-4 de suerte a ataques, salvaciones y pruebas. Termina también con Levantar maldición, al despedirlo o si la víctima te hace daño.')
_sp(2548,'Ojo de contemplador',_T,'personal','1 asalto/nivel',None,None,'Te crece un ojo de contemplador (+2 a Avistar) con un poder al azar (1d10), usable como acción estándar, nivel 13, alcance 45 m, CD 18: hechizar persona, hechizar monstruo, sueño, carne a piedra, desintegrar, miedo, lentitud, infligir heridas moderadas (2d8+10) o dedo de la muerte.')
_sp(2554,'Extraer droga','conjuración (creación)','toque','permanente',None,None,'Creás una dosis mágica de una droga a partir de un foco: metal (baccaran), piedra (vodare), agua (sannish) o madera (polvo de hongo); el material se deteriora. Hay que inhalar los vapores en 1 asalto.')
_sp(2560,'Claridad infernal','adivinación (maligno)','personal','10 min/nivel',None,None,'Visión en la oscuridad 18 m, ves en oscuridad mágica y lo invisible, y detectás el bien a voluntad.')
_sp(2561,'Armadura de carne','abjuración (maligno)','personal','10 min/nivel o hasta agotarse',None,None,'Reducción de daño 10/+1; se agota al evitar 5 por nivel (máx. 50). Exige la piel de una criatura de tu tamaño como foco y 1 de daño propio.')
_sp(2562,'Despellejadora',_V,'corto, un ser vivo','instantánea','ninguna',True,'Garra negra (toque a distancia): 1d8 por nivel (máx. 10d8). Un crítico además deja un sangrado de 1 por asalto hasta curarlo con magia. El lanzador debe ser muerto viviente o ajeno maligno.')
_sp(2563,'Venganza sombría',_M,'medio, un humanoide vivo','instantánea','Fortaleza niega',True,'Arranca una mano (6d6) que ataca a su dueño como un tumulario Diminuto, con +4 a CA y ataque; se puede expulsar. Solo Regenerar la restaura. El lanzador debe ser muerto viviente.')
_sp(2564,'Retorcer tripas','nigromancia (maligno, muerte)','corto, un ser vivo','instantánea','Fortaleza parcial',True,'Si falla, muere y ganás 4d6 pg temporales y +4 a Fuerza; si salva, sufre 10d6. No afecta a quien no tiene anatomía. El lanzador debe ser muerto viviente.')
_sp(2565,'Mal de amores','encantamiento (maligno, mental)','corto','1 asalto','Voluntad niega',True,'Pena abrumadora: queda indefenso sin moverse ni actuar 1 asalto.')
_sp(2566,'Arrancacorazones',_T,'corto','instantánea','Fortaleza parcial',True,'El corazón aparece en tu mano: muere en 1d3 asaltos salvo Sanar, Regenerar, Milagro o Deseo. Si salva, sufre 3d6 + 1 por nivel. No afecta a quien no tiene anatomía. Exige la enfermedad Podredumbre del alma.')
_sp(2571,'Dolor líquido','nigromancia','toque, un ser vivo','permanente','Fortaleza niega',True,'De alguien que ya sufre mucho extraés su dolor en forma líquida, para crear objetos, potenciar conjuros o como droga. Foco: un frasco.')
_sp(2572,'Moralidad deshecha','encantamiento (maligno, mental)','corto, una criatura no maligna','10 min/nivel','Voluntad niega',True,'Vuelve maligna a la criatura (no cambia legal o caótico). Conserva lealtades mientras no choquen, pero actúa de forma egoísta y cruel. Material arcano: un símbolo sagrado en polvo.')
_sp(2575,'Ceguera de la realidad','ilusión (fantasmagoría, maligno, mental)','corto','concentración','Voluntad niega',True,'Alucinaciones que ciegan y aturden; nueva salvación cada asalto. Después sufre pesadillas que impiden la curación natural hasta que mueras o salve Voluntad (una vez por noche); solo Levantar maldición las quita.')
_sp(2577,'Resistencia resonante','transmutación','personal','1 min/nivel',None,None,'Quien intente superar tu resistencia a conjuros tira dos veces y debe lograr ambas. Necesitás resistencia extraordinaria propia; la de objetos o conjuros no sirve. El lanzador debe ser ajeno maligno.')
_sp(2580,'Marchitar',_M,'corto, un ser vivo','instantánea','Reflejos mitad',True,'1d4 por nivel (máx. 10d4). Exige la enfermedad Podredumbre del alma.')
_sp(2581,'Canción de la muerte purulenta',_V,'corto, un ser vivo','concentración','Fortaleza niega',True,'Con una prueba de Interpretar CD 20, la carne de la víctima supura: 2d6 por asalto; si muere, revienta.')
print('conjuros traducidos tanda 25',_nSp)
_nSp=0
_M='nigromancia (maligno)'; _B='evocación (bien)'; _S=' Sacrificio: %s de daño de Fuerza. Los malignos no pueden lanzarlo.'
_sp(2582,'Aflicción','encantamiento (maligno, mental)','corto, un ser vivo','1 asalto/nivel','Voluntad niega',True,'-3 de moral a ataques, salvaciones y pruebas. Material: una lágrima.')
_sp(2584,'Esporas del vrock','conjuración (maligno)','1,5 metros a tu alrededor','instantánea','Fortaleza niega',True,'1d8 de daño y luego 1d2 por asalto durante 10 asaltos. Retrasar veneno las frena; Bendecir, Neutralizar veneno, Quitar enfermedad o agua bendita las matan. Material arcano: plumas de un ave inteligente.')
_sp(2585,'Chillido aturdidor','evocación (maligno, sónico)','9 metros, todas las criaturas','1 asalto','Fortaleza niega',True,'Aturdidas 1 asalto. Material: pluma; requiere la droga polvo de hongo.')
_sp(2586,'Parar corazón',_M,'toque, un humanoide o animal','instantánea','Fortaleza niega',True,'Cae a -8 pg, -9 al final del asalto y muere a -10 en el siguiente, salvo Sanar CD 15 o curación. Requiere la droga baccaran.')
_sp(2588,'Lengua de Baalzebul','transmutación (maligno)','personal','1 hora/nivel',None,None,'+2 de competencia a Engañar, Diplomacia y Reunir información. Material: una lengua; droga: polvo de hongo.')
_sp(2590,'Descielado','abjuración (maligno)','toque','10 min/nivel','Voluntad niega (inofensivo)',True,'+4 profano a salvaciones contra conjuros de ajenos buenos; los celestiales reconocen el halo. Requiere la droga vodare.')
_sp(2591,'Arma no muerta',_M,'toque, un muerto viviente','1 hora/nivel','Voluntad niega',True,'El muerto viviente explota al recibir daño o a la hora fijada: 3 metros de radio, 1d6 cada 2 niveles (máx. 10d6). Material: bilis y azufre.')
_sp(2592,'Oscuridad absoluta','conjuración (maligno)','corto, 30 metros de radio por nivel','1 hora/nivel','ninguna',False,'Oscuridad mágica fría que ninguna luz disipa; los malignos ven en ella como en penumbra. Material arcano: vara negra con sangre.')
_sp(2593,'Oleada de dolor por pérdida','encantamiento (maligno, mental)','corto, cono','1 asalto/nivel','Voluntad niega',True,'Todos en el cono sufren -3 de moral a ataques, salvaciones y pruebas. Material: tres lágrimas.')
_sp(2594,'Oleada de dolor',_M,'corto, cono','1 asalto cada 2 niveles','Fortaleza niega',True,'Los seres vivos quedan aturdidos; no afecta a quien no tiene anatomía. Material: una aguja.')
_sp(2595,'Tormento',_M,'corto, un humanoide','1 asalto/nivel','Fortaleza niega',True,'Cae retorcido de dolor, ciego e indefenso; al terminar ve pero sufre -2 a ataques, salvaciones y pruebas 3d10 minutos.')
for _i,_n,_d in ((2605,'Toque estremecedor menor','1d6'),(2606,'Toque estremecedor','3d6')):
    _sp(_i,_n,'nigromancia (frío)','toque','1 asalto/nivel','ninguna',True,'Toque cuerpo a cuerpo: %s de daño de Destreza. No afecta a criaturas de subtipo frío.'%_d)
_sp(2607,'Ráfaga radiante de Ayailla',_B,'cono de 18 metros','instantánea','Fortaleza niega la ceguera; Reflejos mitad',True,'Ciega 1 asalto a los malignos y les hace 1d6 cada 2 niveles (máx. 5d6).'+_S%'1d2')
_sp(2608,'Emanación brillante',_B,'30 metros + 3 por nivel','1d4 asaltos','Fortaleza parcial',True,'Tu equipo reflectante brilla: los malignos quedan ciegos; si salvan, -1 al ataque en el área.'+_S%'1d3')
_sp(2609,'Inspiración divina','adivinación','toque','1d4 asaltos','ninguna',True,'+3 sagrado al ataque contra criaturas malignas.'+_S%'1d2')
_sp(2610,'Rociada de diamantes',_B,'cono de 18 metros','instantánea','Reflejos mitad',True,'Deslumbra 2d6 asaltos a los malignos y les hace 1d6 por nivel (máx. 10d6); salvar no evita el deslumbramiento. Los malignos no pueden lanzarlo.')
_sp(2613,'Martillo de la rectitud','evocación (fuerza, bien)','medio','instantánea','Fortaleza mitad',True,'Martillo que no falla, ni a incorporales: 1d6 por nivel (1d8 contra malignos), letal, no letal o a medias.'+_S%'1d3')
_sp(2619,'Manto solar','abjuración','toque','1 asalto/nivel','ninguna',True,'Luz como Luz del día, reducción de daño 5/- y 5 de daño a quien te dañe cuerpo a cuerpo. Las criaturas sensibles a la luz sufren su penalizador.'+_S%'1d4')
_sp(2620,'Suerte crepuscular','abjuración (bien)','toque, una criatura no maligna','1 min/nivel','ninguna',True,'+1 de suerte a las salvaciones. Los malignos no pueden lanzarlo.')
_sp(2621,'Sarcófago de ámbar','evocación','corto','1 día/nivel','ninguna',True,'Con toque a distancia encierra al objetivo en ámbar, en estasis y protegido de todo, incluso ataques mentales. El ámbar tiene dureza 5 y 10 pg por nivel (máx. 200); al romperlo queda libre y desprevenido. Si no, desaparece al terminar antes de soltarlo. Material: esfera de ámbar (500 po).')
_sp(2622,'Gloria cegadora','conjuración (bien)','corto, 30 metros de radio por nivel','1 hora/nivel','ninguna',False,'Resplandor que ninguna oscuridad disipa; ciega a los malignos. Se anula donde se superpone con oscuridad mágica. Material arcano: vara de plata.')
_sp(2624,'Llamar siervos fieles','conjuración (llamada, bien)','corto','instantánea',None,None,'1d4 arcontes linterna te sirven hasta un año. No controlás más de 2 DG de celestiales por nivel. El lanzador debe ser ajeno bueno.')
_sp(2626,'Risa de Chaav','encantamiento (bien, mental)','12 metros a tu alrededor','1 min/nivel','Voluntad niega',True,'Los buenos ganan +2 de moral al ataque y contra miedo y 1d8 + nivel pg temporales (máx. +20); los malignos que fallen sufren -2. Hay que oírla; los neutrales no se ven afectados.')
_sp(2627,'Convertir varita','transmutación','toque (varita)','permanente','ninguna',False,'Convierte una varita en una de curación con las mismas cargas, según su nivel: 0 heridas mínimas, 1 leves, 2 moderadas, 3 graves, 4 críticas.')
_sp(2628,'Telaraña danzante',_B,'medio, 6 metros de radio','instantánea','Reflejos mitad',True,'1d6 no letal por nivel (máx. 10d6); los malignos que fallen quedan enredados 1d6 asaltos. Material arcano: telaraña.')
_sp(2630,'Júbilo','encantamiento (mental)','aliados a 24 metros','1 asalto/nivel','Voluntad niega (inofensivo)',True,'+2 de moral a Fuerza y Destreza y +1,5 metros de velocidad; compensa en gran parte la fatiga.')
_sp(2631,'Energizar poción','transmutación','corto, 3 metros de radio','instantánea','Reflejos mitad',True,'Arrojás una poción que estalla: 1d6 por nivel de la poción (máx. 3d6) de ácido, frío, electricidad, fuego o sónico.')
_sp(2632,'Ojos del avoral','transmutación','toque','10 min/nivel','Voluntad niega (inofensivo)',True,'+8 racial a Avistar.')
_sp(2634,'Luz de farol','evocación (bien, luz)','corto, rayo','1 asalto/nivel','ninguna',True,'Un rayo cada 2 niveles, uno por asalto como máximo: toque a distancia, 1d6.')
_sp(2635,'Juicio final','nigromancia (muerte, bien)','corto, un humanoide, humanoide monstruoso o gigante maligno cada 2 niveles','instantánea','Voluntad parcial',True,'Los que fallan mueren y van a los planos inferiores; los que salvan sufren 3d6 de daño de Sabiduría. Vuelven con Resurrección verdadera o Milagro (Resurrección solo si se recupera el cuerpo). El lanzador debe ser ajeno bueno.')
_sp(2636,'Armadura luminosa','abjuración','toque, una criatura buena','1 hora/nivel','ninguna',True,'+5 de armadura sin máximo de Destreza, penalizador ni fallo arcano (no se usa con otra armadura); da luz, disipa oscuridad de nivel 2 o menos y los atacantes cuerpo a cuerpo sufren -4.'+_S%'1d2')
_sp(2637,'Armadura luminosa mayor','abjuración','toque, una criatura buena','1 hora/nivel','ninguna',True,'Como Armadura luminosa, pero +8 de armadura.'+_S%'1d3')
print('conjuros traducidos tanda 26',_nSp)
_nSp=0
_M='nigromancia (maligno)'; _Q=' El foco es un quiste madre.'
_sp(2640,'Rayo de esperanza','encantamiento (bien, mental)','corto, un ser vivo','1 asalto/nivel','Voluntad niega (inofensivo)',True,'+2 de moral a salvaciones, ataques y pruebas.')
_sp(2642,'Manto estelar','abjuración','toque','1 min/nivel','ninguna',True,'Las armas y proyectiles no mágicos no te dañan y se destruyen. Contra los mágicos, Reflejos CD 15 para mitad de daño. Da luz. Material: polvo de ala de pixie (20 po).')
_sp(2643,'Tumba de luz','transmutación (bien)','toque, criatura extraplanar maligna','concentración','Fortaleza parcial',True,'Si falla queda inmovilizada (solo acciones mentales); cada asalto que mantengás, otra salvación o drenaje permanente de 1d6 de Constitución, y vos sufrís 1d6 no letal. Termina si salva o caés. Material: cristal (50 po).')
_sp(2644,'Masoquismo','encantamiento (maligno)','personal','1 asalto/nivel',None,None,'Por cada 10 de daño recibido en un asalto, +1 de suerte a ataques, salvaciones y habilidades el asalto siguiente. Material: correa con tu sangre.')
_sp(2645,'Adicción','encantamiento','toque','instantánea','Fortaleza niega',True,'Causás adicción a una droga según tu nivel: hasta 5, de índice bajo; 6-10, medio; 11-15, alto; 16+, extremo. Requiere la droga.')
_sp(2839,'Disfrazarse','ilusión','personal','10 min/nivel','Voluntad',False,'Cambiás tu apariencia y la de tu equipo, sin cambiar aptitudes. Quien interactúe salva Voluntad (CD 10 + tu Carisma) para reconocer la ilusión.')
_sp(2845,'Alterar el propio aspecto','transmutación','personal','10 min/nivel',None,None,'Tomás la forma de una criatura de tu mismo tipo, a una categoría de tamaño como máximo y con hasta 5 DG (tu nivel de lanzador). Conservás características, clase, nivel, puntos de golpe, alineamiento, bonificadores, conjuros (si la forma habla y manipula) y aptitudes de clase. Ganás tamaño, armadura y armas naturales y rasgos físicos, pero no aptitudes especiales, sobrenaturales ni sortílegas de la forma, ni ataques extra. No se admiten plantillas. El equipo que no encaje se funde en la forma.')
_sp(2851,'Desangrar','nigromancia (muerte, maligno)','corto','instantánea','Fortaleza parcial',True,'Toque a distancia a un ser vivo: pierde la mitad de sus puntos de golpe actuales y queda aturdido 1 asalto (salvar evita el aturdimiento).')
_sp(2852,'Masa avascular','nigromancia (muerte, maligno)','corto','1 asalto/nivel','Fortaleza parcial y Reflejos niega',True,'Como Desangrar, y los vasos forman una masa en 6 metros que enreda (Reflejos niega; el objetivo queda enredado): -2 al ataque, -4 a Destreza, sin moverse, y lanzar exige Concentración CD 30. Al soltarse se avanza muy despacio.')
_sp(2854,'Percepción necrótica','nigromancia','cono de 18 metros','concentración, hasta 1 min/nivel','ninguna',False,'Detectás portadores de quiste necrótico: asalto 1 si los hay, 2 cuántos, 3 dónde.'+_Q)
_sp(2855,'Quiste necrótico',_M,'toque, un ser vivo','instantánea','Fortaleza niega',True,'Implanta un quiste: -2 a salvaciones contra nigromancia y +1d6 de daño de armas naturales de muertos vivientes. Protección contra el mal lo impide.'+_Q)
_sp(2856,'Hinchazón necrótica',_M,'medio, portador de quiste','instantánea','ninguna',False,'1d6 por nivel (máx. 10d6); la mitad es daño vil, que solo se cura con magia en terreno consagrado.'+_Q)
_sp(2857,'Dominación necrótica',_M,'medio, portador de quiste','como Dominar persona',None,None,'Como Dominar persona, sobre cualquier humanoide con quiste.'+_Q)
_sp(2858,'Estallido necrótico',_M,'medio, portador de quiste','instantánea','Fortaleza parcial',False,'Si falla, muere; si salva, 1d6 por nivel (máx. 15d6), mitad daño vil.'+_Q)
_sp(2859,'Erupción necrótica',_M,'medio, portador y 6 metros de radio','instantánea','Fortaleza parcial',False,'Portador: si salva, 1d6 por nivel (máx. 15d6, mitad vil); si falla, muere y los demás a 6 metros sufren 1d6 por nivel (Reflejos mitad, mitad vil) y quedan expuestos a Quiste necrótico.'+_Q)
_sp(2860,'Potenciación necrótica',_M,'personal','1 asalto/nivel',None,None,'+8 de mejora a Destreza, Inteligencia y Sabiduría, +8 de armadura natural, +5 a Fortaleza y 100 pg temporales. No podés lanzar otros conjuros del quiste madre.'+_Q)
_sp(2861,'Extinción necrótica',_M,'medio, portador de quiste','instantánea','Fortaleza parcial',False,'Si falla, muere y su alma es devorada: no puede revivir. Si salva, 1d6 por nivel (máx. 25d6), mitad vil. Cuesta 1.000 PX.'+_Q)
_sp(2862,'Guantelete de necrófago','nigromancia (muerte, maligno)','toque','instantánea','Fortaleza niega',True,'La víctima sufre 3d6 por asalto y al llegar a 0 se vuelve necrófago. Quitar enfermedad, Disipar magia, Disyunción, Levantar maldición o Restablecimiento mayor lo detienen. Controlás hasta 2 DG de muertos vivientes por nivel.')
_sp(2863,'Reflujo de energía',_M,'rayo','1 asalto/nivel','Fortaleza niega',True,'Toque a distancia: un nivel negativo y otro cada asalto, hasta Sanar o Restablecimiento. A un muerto viviente le da 4d4x5 pg temporales hasta 1 hora.')
_sp(2864,'Caricia de la noche',_M,'toque','instantánea','Fortaleza parcial',True,'1d6 por nivel (máx. 15d6) y 1d6+2 de daño de Constitución (Fortaleza lo niega). Un muerto viviente no sufre daño, pero si falla Voluntad huye 1d4 asaltos + 1 por nivel.')
_sp(2888,'Laberinto','conjuración (teletransporte)','corto','hasta 10 minutos','ninguna',True,'Destierra a un laberinto extradimensional; cada turno puede probar Inteligencia CD 20 (asalto completo) para salir, o usar Cambio de plano. Teletransporte no sirve. No afecta a minotauros. Los jugadores eligen si intentan escapar.')
_sp(2889,'Ancla dimensional','abjuración','medio, rayo','1 min/nivel','ninguna',True,'Toque a distancia: impide viajar entre dimensiones (teletransporte, intermitencia, puerta dimensional, etereidad, umbral, cambio de plano y similares). No impide que desaparezcan las convocaciones.')
_sp(2890,'Puerta dimensional','conjuración (teletransporte)','largo','instantánea','ninguna',False,'Te teletransportás a un punto del alcance (en la dirección del objetivo, diciendo la distancia), con una criatura Mediana o menor voluntaria cada 3 niveles, a 3 metros de vos.')
_sp(2898,'Cerrojo dimensional','abjuración','medio, 6 metros de radio','1 día/nivel','ninguna',True,'Barrera que impide todo viaje extradimensional dentro y fuera del área. No impide que desaparezcan las convocaciones.')
print('conjuros traducidos tanda 27',_nSp)
_nSp=0
_sp(2971,'Luz del día','evocación (luz)','toque (objeto)','10 min/nivel','ninguna',False,'Luz plena en 18 metros de radio y tenue otros 18; penaliza a los sensibles a la luz pero no daña como el sol. Contrarresta o disipa oscuridad de nivel igual o menor y se anula donde se superpone con oscuridad mágica.')
_sp(3055,'Toque electrizante','evocación (electricidad)','toque','instantánea','ninguna',True,'Toque cuerpo a cuerpo: 1d6 por nivel (máx. 5d6); +3 al ataque contra armaduras de metal.')
_sp(3056,'Rayo abrasador','evocación (fuego)','corto, rayos','instantánea','ninguna',True,'Un rayo, más uno cada 4 niveles desde el 3 (máx. 3 en el 11): toque a distancia, 4d6 de fuego cada uno.')
_sp(3057,'Rayo de agotamiento','nigromancia','corto, rayo','1 min/nivel','Fortaleza parcial',True,'Toque a distancia: queda exhausto (fatigado si salva). Material: una gota de sudor.')
_sp(3058,'Oleadas de fatiga','nigromancia','cono de 9 metros','instantánea','ninguna',True,'Los seres vivos quedan fatigados; no afecta a quien ya lo está.')
_sp(3083,'Visión del cielo','encantamiento','corto, una criatura maligna','instantánea','Voluntad niega',True,'Atontada 1 asalto.')
_sp(3084,'Espada de la conciencia','encantamiento','corto, una criatura maligna','instantánea','Voluntad niega',True,'Daño de Sabiduría y Carisma igual a su poder maligno: criatura maligna DG/5, muerto viviente o elemental maligno DG/2, ajeno maligno sus DG, clérigo de deidad maligna su nivel de lanzador.')
_sp(3085,'Niebla de oscurecimiento','conjuración','6 metros de radio','1 min/nivel','ninguna',False,'Niebla fija: ocultación 20% a 1,5 metros y 50% más lejos. El viento la dispersa y el fuego la quema; no funciona bajo el agua.')
_ORD='Acercarse (corre hacia vos), Soltar (deja lo que sostiene, si puede ser desarmado), Caer (se tira al suelo), Huir o Alto (no actúa).'
_sp(3086,'Orden imperiosa mayor','encantamiento (mental)','corto, un ser vivo por nivel en 9 metros','1 asalto/nivel','Voluntad niega',True,'Una orden que obedecen; nueva salvación cada asalto. Órdenes: '+_ORD)
_sp(3092,'Orden imperiosa','encantamiento (mental)','corto, un ser vivo','1 asalto','Voluntad niega',True,'Una orden que obedece: '+_ORD)
_sp(3098,'Rayo polar','evocación (frío)','corto, rayo','instantánea','ninguna',True,'Toque a distancia: 1d6 de frío por nivel (máx. 25d6).')
_sp(3099,'Sangre del mártir','nigromancia (curación, bien)','medio, una criatura voluntaria','instantánea','ninguna',False,'Le transferís puntos de golpe propios (mínimo 20), que sufrís como daño; no supera su máximo.')
for _i,_n,_e,_ef in ((3100,'Orbe de ácido','ácido','aturdido'),(3101,'Orbe de frío','frío','cegado'),(3102,'Orbe eléctrico','electricidad','ralentizado'),(3103,'Orbe de fuego','fuego','atontado'),(3104,'Orbe sónico','sónico','ensordecido')):
    _sp(_i,_n,'evocación (%s)'%_e,'corto','instantánea','Fortaleza mitad',True,'1d6 de %s por nivel (máx. 15d6); si falla la salvación, queda %s 1 asalto.'%(_e,_ef))
_sp(3105,'Estallido de hielo','evocación (frío)','largo','instantánea','Reflejos parcial',True,'1d4+1 de frío por nivel (máx. 10d4+10).')
_sp(3106,'Tormenta ácida','evocación (ácido)','medio, área enorme','instantánea','Reflejos mitad',True,'Lluvia de ácido: 1d6 por nivel (máx. 15d6).')
_sp(3107,'Inmovilizar persona en masa','encantamiento','medio','1 asalto/nivel','Voluntad niega',True,'Paraliza hasta un humanoide por nivel. La contrarresta Libertad de movimiento.')
_sp(3108,'Inmovilizar monstruo en masa','encantamiento','medio','1 asalto/nivel','Voluntad niega',True,'Paraliza hasta un monstruo por nivel. La contrarresta Libertad de movimiento.')
_sp(3109,'Virote ardiente','evocación (fuego)','largo','instantánea','ninguna',True,'Toque a distancia: un virote, más otro cada 2 niveles, de 1d4+1 de fuego.')
_sp(3110,'Ráfaga de llamas','conjuración (fuego)','cono de 9 metros','instantánea','Reflejos mitad',False,'1d6 de fuego por nivel (máx. 10d6).')
_sp(3112,'Manto de poder egregio','transmutación','toque','10 min/nivel',None,None,'+4 de suerte (esquiva) a la CA y +4 de suerte a ataques, salvaciones y características.')
_sp(3113,'Inmunidad a la energía','transmutación','toque','24 horas',None,None,'Inmunidad a un elemento elegido: ácido, frío, electricidad, fuego o sónico.')
for _i,_n,_c in ((3119,'Fuerza de toro en masa','Fuerza'),(3120,'Gracia felina en masa','Destreza'),(3121,'Esplendor del águila en masa','Carisma'),(3122,'Aguante en masa','Constitución'),(3123,'Astucia del zorro en masa','Inteligencia'),(3124,'Sabiduría del búho en masa','Sabiduría')):
    _sp(_i,_n,'transmutación','corto, aliados en 6 metros','1 hora/nivel','inofensivo',False,'+1d4+1 a %s.'%_c)
_sp(3125,'Ultravisión en masa','transmutación','toque, aliados en 6 metros','1 hora/nivel','inofensivo',False,'Ven en total oscuridad, incluso mágica.')
_sp(3126,'Reducir resistencia a conjuros','transmutación','corto','1 min/nivel','Fortaleza niega (CD + tu nivel de lanzador)',False,'Reduce la resistencia a conjuros 1 por nivel (máx. 15).')
_sp(3127,'Suspiro de la serpiente','evocación (ácido, frío, electricidad, fuego)','chorro corto o cono de 9 metros','instantánea','Reflejos mitad',True,'Imitás un aliento de dragón (chorro de ácido o electricidad; cono de ácido, frío o fuego): 1d6 por nivel (máx. 10d6). Sufrís 1 pg de daño por cada dado.')
_sp(3133,'Heroísmo','encantamiento','toque','10 min/nivel',None,None,'+2 a ataques, salvaciones y habilidades.')
_sp(3134,'Heroísmo mayor','encantamiento','toque','1 turno/nivel',None,None,'+4 a ataques, salvaciones y habilidades, inmunidad al miedo y pg temporales igual a tu nivel de lanzador (máx. 20).')
_sp(3135,'Curar heridas leves en masa','conjuración','una criatura por nivel','instantánea','Voluntad mitad',True,'Cura 1d8 + 1 por nivel (máx. +25); daña a muertos vivientes.')
_sp(3136,'Curar heridas moderadas en masa','conjuración','una criatura por nivel','instantánea','Voluntad mitad',True,'Cura 2d8 + 1 por nivel (máx. +30); daña a muertos vivientes.')
_sp(3139,'Poder divino justiciero','transmutación','personal','1 asalto/nivel',None,None,'+8 a Fuerza, +4 a Constitución, +4 de armadura natural y reducción de daño 5/+2 (10/+2 en niveles 12-14, 15/+2 desde el 15).')
_sp(3140,'Recitación','conjuración (creación)','18 metros a tu alrededor','1 asalto/nivel','ninguna',True,'Tus aliados (y vos) presentes al lanzarlo ganan +2 de suerte a CA, ataques y salvaciones; +3 si adoran a tu deidad.')
_sp(3141,'Ráfaga de fuerza','evocación','medio','1 turno/nivel','Reflejos mitad',True,'1d4 de fuerza por nivel (máx. 10d4); las criaturas Grandes o menores que fallen quedan derribadas.')
_sp(3142,'Polvo brillante','conjuración','medio, área grande','1 asalto/nivel','Voluntad niega la ceguera',False,'Ciega y revela lo invisible; -40 a Esconderse.')
_sp(3143,'Mansión magnífica de Mordenkainen','conjuración','corto','hasta usarse',None,None,'Una morada extradimensional donde entra tu grupo a descansar; al salir alguien, todos vuelven al lugar de la puerta y desaparece.')
for _i,_n,_e in ((3144,'Orbe de ácido menor','ácido'),(3145,'Orbe de frío menor','frío'),(3146,'Orbe eléctrico menor','electricidad'),(3147,'Orbe de fuego menor','fuego'),(3148,'Orbe sónico menor','sónico')):
    _sp(_i,_n,'conjuración (%s)'%_e,'corto','instantánea','ninguna',False,'Toque a distancia: 1d8 de %s cada 2 niveles (máx. 5d8).'%_e)
_sp(3149,'Transposición funesta','conjuración','medio','instantánea','Voluntad niega',True,'Intercambiás posiciones con la criatura; si no es amiga, puede salvar.')
_sp(3150,'Transposición benigna','conjuración','medio','instantánea','ninguna',False,'Intercambiás posiciones con un miembro de tu grupo.')
for _i,_n,_al in ((3151,'Convicción','toque'),(3152,'Convicción de la legión','medio, aliados en área enorme')):
    _sp(_i,_n,'abjuración',_al,'1 min/nivel','ninguna',False,'+2 de moral a salvaciones, +1 más cada 6 niveles (máx. +5).')
for _i,_n,_al,_t in ((3153,'Maldición de las hojas inminentes','medio','-2 a la CA.'),(3154,'Maldición de las hojas inminentes de la legión','medio, área enorme','-2 a la CA.'),(3155,'Maldición del fallo mezquino','corto','-2 a ataques y salvaciones.')):
    _sp(_i,_n,'nigromancia',_al,'1 min/nivel','ninguna',True,_t)
print('conjuros traducidos tanda 28',_nSp)
_nSp=0
_sp(3156,'Maldición del fallo mezquino de la legión','nigromancia','medio, área enorme','1 min/nivel','ninguna',True,'-2 a ataques y salvaciones.')
_sp(3158,'Estallido de fuego','evocación (fuego)','personal, área pequeña','instantánea','Reflejos mitad',True,'Explosión a tu alrededor (no te daña): 1d8 de fuego por nivel (máx. 5d8).')
_sp(3159,'Estallido de fuego mayor','evocación (fuego)','personal, área mediana','instantánea','Reflejos mitad',True,'Explosión a tu alrededor (no te daña): 1d8 de fuego por nivel (máx. 15d8).')
_sp(3161,'No muerte en vida','nigromancia','toque','1 min/nivel','ninguna',False,'Inmunidad a críticos y -4 a Carisma, sin volverse muerto viviente.')
_sp(3162,'Panacea','conjuración','toque','instantánea','Voluntad mitad',True,'Quita ceguera, confusión, atontamiento, sordera, enfermedad, miedo, parálisis, veneno, sueño y aturdimiento, y cura 1d8 + 1 por nivel (máx. +20). A los muertos vivientes solo les hace daño.')
_sp(3163,'Escudo de fe de la legión','abjuración','medio, aliados en área enorme','1 turno/nivel','ninguna',False,'+2 de desvío a la CA, +1 más cada 6 niveles (máx. +5).')
_sp(3164,'Oscuridad cortante','evocación','medio, rayo','instantánea','ninguna',True,'1d8 cada 2 niveles (máx. 5d8); cura a los muertos vivientes.')
_sp(3165,'Abrasador de Agannazzar','evocación (fuego)','medio, línea','instantánea','Reflejos mitad',True,'Chorro de fuego: 1d8 cada 2 niveles (máx. 5d8).')
_sp(3166,'Crear tatuaje mágico','conjuración','toque','24 horas','ninguna',False,'Tatuaje con prueba de Saber; máximo 3 a la vez. CD 10: +2 a un tipo de salvación, +1 al ataque o +1 de desvío a la CA. Nivel 7, CD 15: +2 a todas las salvaciones o +2 al ataque. Nivel 13, CD 20: resistencia a conjuros 10 + 1 cada 6 niveles o +2 a una característica.')
_sp(3168,'Fogonazo','evocación (fuego)','largo, área enorme','instantánea','Voluntad parcial',True,'Deslumbra 1 asalto sin salvación (-1 al ataque) y ciega 2d8 asaltos (Voluntad niega).')
_sp(3169,'Desollar','evocación','corto','4 asaltos','Fortaleza parcial',True,'Cada asalto 2d6 de daño y 1d6 de Carisma y de Constitución; salvar reduce a la mitad el daño y evita las características.')
_sp(3170,'Rociada de sombras','ilusión','medio, área pequeña','instantánea','Fortaleza niega',True,'2 de daño de Fuerza, atontado 1 asalto y -2 contra miedo 1 asalto/nivel.')
_sp(3171,'Enjambre de bolas de nieve de Snilloc','evocación (frío)','medio','instantánea','Reflejos mitad',True,'2d6 de frío, +1d6 cada 2 niveles sobre el 3 (máx. 5d6).')
_sp(3172,'Sangre ardiente de Beltyn','nigromancia','medio','1 asalto/nivel','Fortaleza parcial',True,'Cada asalto 1d8 de ácido y 1d8 de fuego; si falla la salvación de ese asalto, sufre el daño y queda ralentizado.')
_sp(3173,'Manto de Ilyykur','abjuración','personal','1 asalto/nivel','ninguna',False,'+1 cada 3 niveles (máx. +5) a salvaciones contra conjuros y aptitudes sortílegas, y resistencia a electricidad 10.')
_sp(3174,'Armadura de mago mejorada','conjuración','toque','1 min/nivel','ninguna',False,'Armadura de fuerza: +3 +1 cada 2 niveles a la CA (máx. +8).')
_sp(3175,'Recordatorio de Nybor','encantamiento (mental)','corto','1 asalto/nivel','Fortaleza niega',True,'Dolor atroz: atontado 1 asalto y -2 a ataques, salvaciones y habilidades.')
_sp(3176,'Severa reprimenda de Nybor','encantamiento (mental)','corto','1 asalto/nivel','según efecto',True,'Fortaleza o muere; si sobrevive, atontado 1d4 asaltos (Voluntad niega) y -2 a ataques, salvaciones y habilidades sin salvación.')
_sp(3177,'Virote funesto de Sinsabur','nigromancia','medio, línea','instantánea','Reflejos mitad',True,'Drena Constitución y Fuerza: 1d3 +1 cada 4 niveles (máx. 1d3+3); se recupera 1 por día, no descansando.')
_sp(3178,'Bola de nieve de Snilloc','evocación (frío)','medio','instantánea','ninguna',True,'Toque a distancia: 1d6+1 de frío por nivel (máx. 5d6+5).')
_sp(3180,'Esfera de destrucción definitiva','conjuración','medio','1 asalto/nivel','Fortaleza parcial',True,'Una esfera ataca cada asalto con toque: Fortaleza o destrucción instantánea; si salva, 5d6.')
_sp(3183,'Granizada de piedras','conjuración','medio, área pequeña','instantánea','ninguna',True,'Toque a distancia contra cada objetivo del área: 1d4 contundente por nivel (máx. 5d4).')
_sp(3184,'Piel de araña','transmutación','toque','10 min/nivel','ninguna',False,'+1 de mejora a la armadura natural, contra veneno y a Esconderse cada 3 niveles (+2 en 6, +3 en 9, +4 en 12, +5 en 15). Material arcano: pata de araña.')
_sp(3185,'Glóbulo viscoso','conjuración','medio','1 min/nivel','Reflejos niega',True,'Toque a distancia: una criatura Mediana o menor queda pegada sin actuar; las Grandes o mayores no se mueven pero actúan.')
_sp(3201,'Detectar el mal','adivinación','cono de 18 metros','concentración, hasta 10 min/nivel','ninguna',False,'Asalto 1: si hay mal. Asalto 2: cuántas auras y la más fuerte (si sos bueno y es abrumadora con al menos el doble de tu nivel, quedás aturdido 1 asalto y termina). Asalto 3: fuerza y lugar de cada una. Fuerza según DG o nivel. Termina si te movés más de 2 metros.')
for _i,_n,_q,_op in ((3202,'Detectar el bien','el bien','malo'),(3203,'Detectar la ley','la ley','caótico'),(3204,'Detectar el caos','el caos','legal')):
    _sp(_i,_n,'adivinación','cono de 18 metros','concentración, hasta 10 min/nivel','ninguna',False,'Como Detectar el mal, pero detecta %s. Te aturde un aura abrumadora si tu alineamiento es el opuesto (%s).'%(_q,_op))
_sp(3205,'Alineamiento indetectable','abjuración','corto, criatura u objeto','24 horas','Voluntad niega (objeto)',True,'Oculta el alineamiento ante los conjuros de detección.')
_sp(3207,'Oscuridad profunda','evocación (oscuridad)','toque, 20 metros de radio','1 día/nivel','ninguna',False,'Oscuridad que solo se atraviesa con Ultravisión.')
_sp(3208,'Contorno borroso','ilusión','toque','1 min/nivel','inofensivo',None,'Ocultación: 20% de fallo contra el objetivo.')
_sp(3209,'Imagen múltiple','ilusión','personal','1 min/nivel','inofensivo',None,'1d4 imágenes más una cada 3 niveles (máx. 8) que imitan tus actos; cada ataque que acierta a una la destruye. CA de la imagen: 10 + tamaño + Destreza.')
_sp(3212,'Locura','encantamiento','medio','permanente','Voluntad',True,'La criatura queda confundida de forma continua.')
_sp(3213,'Infligir heridas leves en masa','nigromancia (negativa)','corto, una criatura por nivel','instantánea','Voluntad mitad',True,'1d8 + 1 por nivel (máx. +25) de daño; cura a los muertos vivientes.')
_sp(3219,'Escudriñamiento','adivinación (escudriñamiento)','especial','1 min/nivel','Voluntad niega',True,'Ves y oís a una criatura (monstruos de tu área o cualquier jugador) y su entorno. No podés lanzar mientras tanto.')
_sp(3388,'Aliado dragón','conjuración (convocación)','especial','1 minuto + 1 turno/nivel','ninguna',False,'Un dragón rojo joven llega al minuto y te ayuda en una tarea breve. Los hechiceros lo lanzan con +1 de nivel. Cuesta 250 PX.')
_sp(3397,'Flechas serpiente','transmutación','corto, hasta ocho proyectiles','hasta 10 min/nivel','ninguna',False,'Flechas, virotes o dardos que al impactar se vuelven serpientes: 1 de daño más veneno (Fortaleza CD 11, 1d6 de Constitución inicial y secundario). Luchan contra el alcanzado o la criatura más cercana; terminan si no queda ninguna.')
_sp(3399,'Respirar bajo el agua','transmutación','toque, aliados en 3 metros','2 horas/nivel','Voluntad niega (inofensivo)',True,'Vos y tus aliados respiran bajo el agua sin dejar de respirar aire.')
print('conjuros traducidos tanda 29',_nSp)
_nSp=0
_sp(3432,'Ocultarse de los muertos vivientes','abjuración','toque','10 min/nivel','Voluntad niega (inofensivo)',True,'Los muertos vivientes no los ven, oyen ni huelen, ni con sentidos especiales. Si alguno intenta expulsarlos, toca un muerto viviente o ataca, el conjuro termina para todos.')
_sp(3433,'Desesperación aplastante','encantamiento (mental)','cono de 9 metros','1 min/nivel','Voluntad niega',True,'-2 a ataques, salvaciones, pruebas, habilidades y daño de arma.')
_sp(3434,'Detener muertos vivientes','nigromancia','medio, tres muertos vivientes','1 asalto/nivel','Voluntad niega',True,'Quedan inmóviles, como con Inmovilizar persona.')
_sp(3435,'Ojos mordaces','nigromancia (maligno)','corto, un ser vivo','según efecto','Fortaleza niega',True,'Según sus DG: 10 o más, indispuesto; 5-9, además despavorido; 4 o menos, además en coma. Indispuesto: -2 a ataques, daño, salvaciones y pruebas 10 min/nivel (lo quita Levantar maldición). Despavorido 1d4 asaltos y luego estremecido 10 min/nivel, volviendo al pánico si te ve. Coma: 10 min/nivel, solo se termina disipando.')
_sp(3436,'Canción de la discordia','encantamiento (mental, sónico)','medio, 6 metros de radio','1 min/nivel','Voluntad niega',True,'Cada asalto, 50% de atacar al más cercano; si no, actúa con normalidad.')
_sp(3437,'Fuego en la sangre','nigromancia','personal','1 min/nivel',None,None,'Quien te golpee cuerpo a cuerpo sufre 4d6 de daño.')
_sp(3438,'Muerte vil','conjuración (llamada, maligno)','toque, un muerto viviente','permanente',None,None,'El muerto viviente gana la plantilla de infernal.')
_sp(3439,'Plaga de muertos vivientes','nigromancia (maligno)','corto','permanente',None,None,'Convoca 4 guerreros de huesos que duran hasta que mueran.')
for _i,_n,_b in ((3457,'Resistencia mayor',3),(3458,'Resistencia superior',6)):
    _sp(_i,_n,'abjuración','toque','24 horas','Voluntad niega (inofensivo)',True,'+%d de resistencia a las salvaciones. Material arcano: una capa en miniatura.'%_b)
_VG=' Estabiliza al moribundo; no cura hambre, sed ni asfixia ni restaura miembros. Los conjuros de vigor no se acumulan.'
_sp(3459,'Vigor','conjuración (curación)','toque','10 asaltos + 1/nivel (máx. 25)','Voluntad niega (inofensivo)',True,'Curación rápida 2.'+_VG)
_sp(3460,'Vigor menor','conjuración (curación)','toque','10 asaltos + 1/nivel (máx. 15)','Voluntad niega (inofensivo)',True,'Curación rápida 1.'+_VG)
_sp(3461,'Vigor menor en masa','conjuración (curación)','6 metros, una criatura cada 2 niveles','10 asaltos + 1/nivel (máx. 25)','Voluntad niega (inofensivo)',True,'Curación rápida 1 a cada una.'+_VG)
_sp(3655,'Escudriñamiento mayor','adivinación (escudriñamiento)','especial','1 hora/nivel','Voluntad niega',True,'Como Escudriñamiento (monstruos de tu área o cualquier jugador); mientras tanto podés lanzar Detectar caos, bien, mal o ley.')
_sp(3656,'Discernir ubicación','adivinación (escudriñamiento)','especial','instantánea','ninguna',False,'Sabés en qué área está una criatura: monstruos de tu área o cualquier jugador.')
_sp(3657,'Localizar criatura','adivinación','el área','instantánea','ninguna',False,'Sabés distancia y dirección de una criatura de tu área.')
_sp(3658,'Localizar objeto','adivinación','el área','instantánea','ninguna',False,'Sabés distancia y dirección de un objeto o colocable de tu área.')
_sp(3659,'Ojo arcano','adivinación (escudriñamiento)','ilimitado','1 min/nivel','ninguna',False,'Un sensor mágico que se mueve como un personaje y te informa de lo que ve.')
_sp(3660,'Oscurecer objeto','abjuración','toque, un objeto','8 horas','ninguna',False,'Las adivinaciones de escudriñamiento no lo encuentran. Material arcano: piel de camaleón.')
_sp(3661,'Secuestrar','abjuración','toque, criatura voluntaria u objeto pequeño','1 día/nivel','ninguna',False,'Invisible e indetectable por adivinación (sí al tacto). Las criaturas quedan en coma, en animación suspendida. Material: pestaña de basilisco, goma arábiga y cal.')
_sp(3663,'Flecha de hueso','nigromancia (muerte)','toque, un proyectil o arma arrojadiza','1 hora/nivel o hasta usarse','Fortaleza parcial',True,'+4 de mejora al ataque y daño; el ser vivo alcanzado muere si falla Fortaleza (si salva, 3d6 + 1 por nivel, máx. +20). Se destruye al atacar, acierte o no.')
_sp(3664,'Poder dracónico','transmutación','toque','1 min/nivel','Fortaleza niega (inofensivo)',True,'+4 de mejora a Fuerza, Constitución, Carisma y armadura natural, e inmunidad a sueño mágico y parálisis. Los hechiceros lo lanzan con +1 de nivel.')
_sp(3665,'Extraer elemental de agua','transmutación (agua)','corto, un ser vivo','instantánea','Fortaleza mitad',True,'Deshidrata: 1d6 por nivel (máx. 20d6). Si muere, su agua forma un elemental de su tamaño (hasta Enorme) a tu servicio 1 minuto.')
_sp(3666,'Arrancacorazón','nigromancia (muerte)','corto, un ser vivo','instantánea','Fortaleza niega',True,'Mata si falla; con más DG que tu nivel de lanzador, queda aturdido 1d4 asaltos. No afecta a quien no depende del corazón, carece de anatomía o es inmune a críticos.')
_sp(3667,'Virote de vida','nigromancia','medio, hasta cinco rayos','instantánea','ninguna',True,'Toque a distancia: 1d12 a muertos vivientes. Cada rayo te hace 1 de daño no letal; uno más cada 2 niveles (máx. 5 en el 9).')
_sp(3668,'Ráfaga arcoíris','evocación (luz)','línea de 36 metros','instantánea','Reflejos mitad',True,'Un dado de cada energía (ácido, frío, electricidad, fuego, sónico): 5d6, 5d8 al nivel 7, 5d10 al 9 y 5d12 al 11. La resistencia se aplica a cada tipo.')
_sp(3675,'Trastornar muerto viviente','nigromancia','corto, rayo','instantánea','ninguna',True,'Toque a distancia: 1d6 a un muerto viviente.')
_sp(3676,'Esfera flexible de Otiluke','evocación (fuerza)','corto','1 min/nivel','Reflejos niega',True,'Encierra a una criatura en una esfera que nada atraviesa ni mueve; respira con normalidad. Solo la destruyen desintegrar, disipar magia sobre ella o un cetro de cancelación o negación.')
_sp(3677,'Puño de piedra','transmutación (tierra)','personal','1 minuto',None,None,'+6 de mejora a Fuerza y un golpetazo natural de 1d6 + Fuerza (secundario, -5, en ataque completo).')
_sp(3678,'Hojas de fuego','conjuración (fuego)','toque, hasta dos armas tuyas','1 asalto','ninguna',None,'Tus armas cuerpo a cuerpo hacen +1d6 de fuego.')
_sp(3679,'Trampa de fuego','abjuración (fuego)','toque, un área','permanente hasta activarse','Reflejos mitad',True,'Explota al acercarse otro, en 1,5 metros de radio: 1d4 + 1 por nivel (máx. +20). Bajo el agua, mitad.')
_sp(3680,'Pirotecnia','transmutación','largo','1d4+1 asaltos','Voluntad o Fortaleza niega',True,'Convierte un fuego en fuegos artificiales que ciegan 1d4+1 asaltos a 36 metros (Voluntad; se aplica resistencia), o en humo de 6 metros, 1 asalto/nivel, que da -4 a Fuerza y Destreza (Fortaleza; sin resistencia).')
_sp(3681,'Cuchillo de hielo','conjuración (frío)','largo','instantánea','Fortaleza parcial o Reflejos mitad',True,'Ataque a distancia normal (+2 cada 2 niveles): 2d8 de frío y 2 de Destreza (Fortaleza evita la Destreza). Si falla, estalla: 1d8 en 3 metros (Reflejos mitad).')
_sp(3683,'Hoja giratoria','transmutación','línea de 18 metros','instantánea','ninguna',False,'Lanzás tu arma y ataca una vez a cada enemigo de la línea con tu mejor bono, pudiendo usar Inteligencia o Carisma en vez de Fuerza; vuelve a tu mano.')
_sp(3684,'Escudo de fuego','evocación (fuego o frío)','personal','1 asalto/nivel',None,True,'Quien te golpee sufre 1d6 + 1 por nivel (máx. +15), salvo con armas de gran alcance. Elegís: el escudo cálido reduce a la mitad el daño de frío y daña con fuego; el frío reduce a la mitad el de fuego y daña con frío. Si ese ataque permite Reflejos y salvás, no sufrís daño.')
print('conjuros traducidos tanda 30',_nSp)
_nSp=0
_sp(3685,'Anillo de hojas','conjuración (creación)','personal, 1,5 metros','1 min/nivel',None,None,'Cuchillas giran a tu alrededor y te siguen: cada asalto 1d6 + 1 por nivel (máx. +10). Son de hierro frío (clérigo legal), plata (caótico) o acero.')
_sp(3686,'Tormenta de aguanieve','conjuración (frío)','largo, 12 metros de radio','1 asalto/nivel','ninguna',False,'Impide toda visión y vuelve el suelo resbaladizo: se avanza a media velocidad con Equilibrio CD 10; si falla no se mueve, y por 5 o más cae.')
_sp(3687,'Orbe de fuerza','conjuración (fuerza)','medio','instantánea','ninguna',False,'Toque a distancia: 1d6 por nivel (máx. 10d6).')
_sp(3689,'Rayo prismático','evocación','medio, rayo','instantánea','según color',True,'Toque a distancia; con 6 DG o menos ciega 2d4 asaltos. Color al azar (1d8): rojo 20 de fuego, naranja 40 de ácido, amarillo 80 de electricidad (Reflejos mitad); verde veneno mortal (Fortaleza: 1d6 Con); azul petrifica (Fortaleza); índigo demencia, violeta a otro plano (Voluntad); 8, dos efectos.')
_sp(3691,'Esfera congelante de Otiluke','evocación (frío)','largo, 3 metros de radio','instantánea o 1 asalto/nivel','Reflejos mitad',True,'1d6 de frío por nivel (máx. 15d6); 1d8 a elementales de agua. Podés retenerla: si no la disparás, estalla sobre vos sin salvación.')
_sp(3692,'Oleadas de agotamiento','nigromancia','cono de 18 metros','instantánea','ninguna',True,'Deja exhaustos a los seres vivos; no afecta a quien ya lo está.')
_sp(3693,'Muro prismático','abjuración','corto','10 min/nivel','según color',True,'Muro inmóvil que podés cruzar. Ciega 2d4 asaltos a quien tenga menos de 8 DG a 6 metros. Quien pase sufre: 20 de fuego, 40 de ácido, 80 de electricidad (Reflejos mitad), veneno mortal (Fortaleza: 1d6 Con), petrificación (Fortaleza), demencia y viaje a otro plano (Voluntad). La resistencia se prueba por color.')
_sp(3694,'Patrón centelleante','ilusión (mental)','corto, 6 metros de radio','concentración + 2 asaltos','ninguna',True,'Afecta DG iguales a tu nivel (máx. 20), primero los de menos. 6 o menos: inconsciente, luego aturdido y confundido (1d4 asaltos cada uno). 7-12: aturdido y confundido. 13 o más: confundido. No afecta a quien no ve.')
_sp(3695,'Esfera prismática','abjuración','personal, 3 metros de radio','10 min/nivel','según color',True,'Como Muro prismático, en esfera inmóvil a tu alrededor; ciega 2d4x10 minutos a quien tenga menos de 8 DG. Podés entrar y salir, pero desde dentro nada se proyecta afuera.')
_sp(3698,'Trastornar muerto viviente mayor','nigromancia','corto, rayo','instantánea','ninguna',True,'Toque a distancia: 1d8 por nivel (máx. 10d8) a un muerto viviente. Si lo destruye, podés redirigirlo a otro a 4,5 metros: con un nuevo toque sufre la mitad.')
_sp(3848,'Escudar a otro','abjuración','corto, una criatura','1 hora/nivel','Voluntad niega (inofensivo)',True,'+1 de desvío a la CA y +1 a salvaciones; sufre la mitad del daño de puntos de golpe y vos la otra mitad. Termina si se separan más del alcance. Foco: un par de anillos de platino.')
_sp(3849,'Disco flotante de Tenser','evocación (fuerza)','corto','1 hora/nivel','ninguna',False,'Un disco que te sigue y carga 50 kg por nivel. Al terminar, los objetos vuelven a tu inventario. Termina si te alejás demasiado o el suelo cae. Material: una gota de mercurio.')
_sp(3851,'Lanzamiento certero','adivinación','personal','un conjuro',None,None,'Tu próximo conjuro (antes del fin del asalto siguiente) gana +10 introspectivo para superar resistencia a conjuros.')
_sp(3854,'Controlar el clima','transmutación','el área actual','4d12 horas','ninguna',False,'Tras 10 minutos de lanzamiento cambia el clima (nieve, lluvia o despejado); casi siempre solo visual. Un druida duplica la duración.')
for _i,_n,_d,_x in ((17094,'Reparar daño mínimo','1 punto',''),(17095,'Reparar daño leve','1d8 + 1 por nivel (máx. +5)',''),(17096,'Reparar daño moderado','2d8 + 1 por nivel (máx. +10)',''),(17097,'Reparar daño grave','3d8 + 1 por nivel (máx. +15)',''),(17098,'Reparar daño crítico','4d8 + 1 por nivel (máx. +20)','')):
    _sp(_i,_n,'transmutación','toque, un constructo','instantánea','ninguna',False,'Repara %s de daño a un constructo con al menos 1 punto de golpe.'%_d)
_sp(17238,'Descarga de adrenalina','transmutación','corto, tus convocados','1 asalto/nivel','Voluntad niega (inofensivo)',True,'+4 de mejora a Fuerza a tus criaturas convocadas mientras estén en el área.')
_sp(17248,'Gusano espiritual','nigromancia','toque, un ser vivo','1 asalto/nivel (máx. 5)','Fortaleza niega',True,'Si falla, 1 de Constitución por asalto (máx. 5); puede salvar cada asalto, lo que evita ese daño y termina el conjuro. Material: hueso ennegrecido tallado como gusano.')
print('conjuros traducidos tanda 31',_nSp)
