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
