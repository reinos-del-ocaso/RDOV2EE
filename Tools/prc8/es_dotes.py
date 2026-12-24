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
