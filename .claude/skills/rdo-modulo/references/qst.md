# QST - Misiones de NPC

Archivos: `qst_inc.nss` (1832 lineas, todo el sistema) + wrappers de 6 lineas: `qst_onconv.nss` (dialogo), `qst_nui.nss` (evento NUI), `qst_muerte.nss`.
Autor: "Claude para Reinos del Ocaso (12/2026)". Indice con las ~90 funciones: `indice/qst.md`.

## Que hace

Cada 1 a 2 horas reales, un NPC fijo de un area con `Cr` 0 llama a un PJ (o al lider del grupo) y le pide matar a un **jefe** en una zona vacia de su CR,
a no mas de 10 areas. La zona sube a CR +2 y el encuentro se **genera de antemano, sin refuerzos**. Hay 30 minutos para matarlo y volver.
Al entregar: 1000-1500 XP (la caceria, el doble y un botin), oro como la varita de premios del DM; se puede regatear. La fama es persistente.
Variante **caceria** (`QST_ofrecerCaza`, `QST_buscarGrupoCaza`): 70/30 con jefe, SGE vecino (`QST_cazaSgeVecino`).

## Enganches (una linea cada uno)

| desde | llama a |
|---|---|
| `heartbeat_inc` | `QST_heartbeatPJ(oPC)` |
| `mod_ondeath` | `QST_onMuertePJ(pjMatado)` |
| `mod_onmoduleload` | `QST_onModuleLoad()` |
| `spc_inc` | marca "completada" a quien recibe XP del jefe (variables `QSTid`/`QSTest`) |
| `rs_sgeinterface` | captura las criaturas generadas (variable de area `QSTcapt`) |
| `rs_sgetools`, `rs_sgeinterface` | leen las marcas de area `QSTsolo` (una sola criatura; la pone `QST_prepararZona`, `qst_inc` L625) y `QSTsoloHecho` (ya creada: no generar mas; la pone `RS_marcarCriatura`) |

## Variables y persistencia

- Locales (se pierden al reiniciar el modulo, a proposito): PJ `QSTid, QSTest(1 en mision, 2 completada), QSTnpc, QSTnpcPend, QSTreloj, QSTenfriar`;
  NPC `QSTid, QSTestado(1 llamando, 2 ventana abierta, 3 mision activa), QSTpj, QSTdueno, QSTarea, QSTjefe, QSTforma, QSTcr, QSTinicio, QSTfin, QSTconvOrig`;
  Area `QSTid, QSTjefe, QSTcrOrig, QSTftaOrig, QSTpmcrOrig, QSTcN/QSTc<n>`.
- Persistente: campana `rdo_misiones` (`database/rdo_misiones.sqlite3`), tabla `qst_pj` (clave = CD key publica + "|" + nombre exacto; columnas `fama`, `reloj`, `visto`).
  El tiempo desconectado se suma al reloj a 1/4 (`QST_DIVISOR_OFFLINE`). Modo debug por CD key y tabla `qst_debug`. Editable con `sqlite3`.

## Puntos delicados

- **Quién puede dar misiones** (`QST_esNpcDador`): además de no ser asociado, mercenario ni criatura del RS, tiene que poder caminar (`QST_puedeCaminar`): quedan fuera los `WalkRate` 1 (guardias de puesto) y las apariencias con `RUNDIST` 0 (Armor Stand, `zep_armorstand*`, que tienen diálogo). Tampoco animales, sabandijas ni bestias (raza `ANIMAL`, `VERMIN`, `BEAST`): el perro Midos (`benzormercad`) ofreció una (12/2026).
- **CR efectivo**: `QST_crEfectivo(area)` (L289) usa el CR del area **con el factor de transito**, igual que el RS (PR #3 `qst-cr-efectivo`, commit `ef1177e6`).
  Si cambia como el RS calcula `dificultadEncuentro`, hay que cambiar tambien aqui.
- `QST_prepararZona` / `QST_deshacerZona(Reintento)` **modifican variables del area** (`Cr`, factor de transito, `QSTcrOrig/QSTftaOrig/QSTpmcrOrig` guardan los originales).
  Cualquier camino de error que no llame a `QST_deshacerZona*` deja el area con CR +2.
- La XP de mision **no pasa por el SPC ni por la curva de sobrenivel**: `QST_entregar` la da directo con `Experience_dar(m, QST_premio(m))`. `QST_premio` (L126) es la variable `QSTxp` del NPC o,
  si no existe, el promedio de `QST_XP_MIN`/`QST_XP_MAX`. El oro sale de `QST_oroDeXp(XP)` = XP x `QST_ORO_POR_XP` (2), sin depender del nivel (12/2026; antes XP x nivel x 0,4). Lo usan jefe/caceria (con el bono de regateo), escolta (pago y rescate, `QST_escOro`) y mensajero. Siguen escalando la apuesta de Gloin (`ARN_apuesta`) y el tablon (`TABoro` por CR del evento).
- `QST_onModuleLoad` registra `qst_nui` y llama a `QST_grafoConstruir()` (grafo de areas, armado por lotes con `QST_grafoLote`); `QST_camino(origen, destino, nMax = 0)` mide la distancia en areas (0 = `QST_DIST_AREAS` + 1; mas lejos devuelve 0 pasos y camino vacio).
- La interfaz es NUI (`QST_abrirOferta`, `QST_abrirEntrega`, `json`): los textos estan en el propio `qst_inc` (textos neutros, `QST_tratamiento`, `QST_fraseLlamado`).

- **Desconexion y reconexion (12/2026)**: `mod_onleave` ejecuta `qst_salida` (`QST_onSalirPJ`): cancela su oferta pendiente, guarda en el NPC su estado (`QSTm_<clave>e`) y, si era el responsable (`QSTdueno`), la mision pasa a otro miembro conectado (`QST_heredarDueno`: lider del grupo, alguien del grupo o cualquiera con la mision; en escolta en viaje el plebeyo pasa a seguirlo). No es un fallo ni resta fama. Al aceptar, el NPC anota a cada miembro (`QSTm_<clave>` = id, clave `QST_clave`); `QST_salirMiembro` lo borra. Al volver a entrar, `QST_vigilarPJ` llama a `QST_reincorporar`: lo suma con el estado mas avanzado entre el guardado y el de los demas miembros conectados, y si la mision no tiene responsable lo toma. Queda marcado `QSTreinc`: al entregar (quien sea el responsable) cobra aunque todavia no lo hayan vuelto a sumar al grupo. El mensajero (tipo 4) queda afuera: tiene su propia persistencia.
- **Jefe oculto (12/2026, solo mision de jefe)**: opcion de `QST_prepararZona`: si el area tiene la marca `QSTocultarJefe` (hoy solo la pone `QST_ofrecer`), llama a `QST_ocultarJefe`: plot + invisibilidad, paralisis y fantasma de cutscene (efecto con tag `QSToculto`, marca `QSToculto` en el area; el plot original queda en `QSTplotOrig`). El area guarda la lista de ocultos (`QSTocN`/`QSToc<i>`) y, mientras tanto, su OnEnter pasa a `qst_jefe_enter` (corre el original, guardado en `QSTenterOrig`; `QST_restaurarEnter` lo devuelve al revelar o en `QST_deshacerZona`). `QST_revelarJefe` (al entrar, en el acto; respaldo desde `QST_heartbeatPJ`, cada 6 s) lo muestra solo cuando entra al area el dueno de la mision (`QSTdueno` del NPC; si hereda otro, ese). Tablon y escolta no lo usan (la escolta crea al otro plebeyo y a los bandidos recien al llegar).
- **Credito al morir (12/2026)**: El jefe de la propia mision cuenta con solo estar en el area al morir, aunque lo mate cualquiera. `spc_cre_ondeath` recorre los PJ del area con mision (o si la criatura es de un tablon) y llama a `qst_muerte` por cada uno cuyo grupo la remato o le hizo dano (`<lider>.SEdA` en la criatura). Antes solo el grupo del golpe final y solo si lo daba un PJ.

## Escolta y eventos de tablon (12/2026)

- **Nadie traba tablones ni puertas de paso** (`rdo_traba_inc`, 12/2026): `RDO_noTrabar(o)` quita Lockable y pone el evento OnLock `rdo_notrabar` (destraba solo; el DM si puede). La llama `QST_grafoArea` por cada objeto al cargar el modulo y `sub_load` con los tablones de subasta. Quedan afuera: lo que empieza trabado o usa llave, las puertas sin transicion, las `rw_*` y los contenedores con `ctn_onclose`. Todo placeable usable creado por script debe pasar por ella.
- Plazo del jefe (12/2026): `QST_plazoJefe(dist)` = `QST_PLAZO` (30 min) + `QST_JEFE_PLAZO_EXTRA` (4 min) por cada area por encima de `QST_JEFE_DIST_MIN` (5); la distancia se mide antes de `QST_prepararZona`, que lee `QSTplazoZona` del area para el temporizador de inactividad de los spawns.
- Tipos de oferta: 60 % jefe, 20 % caceria (`QST_PROB_CAZA`), 20 % escolta (`QST_PROB_ESCOLTA`). `QSTtipo` del NPC: 0 jefe, 2 caceria, 3 escolta. Diario: entradas 5/6 de `rdo_misionN`.
- **Escolta** (seccion "escolta" de `qst_inc`): un plebeyo (`plebeyo`/`plebeyo001`, el script de aparicion le pone nombre) se crea junto al PJ, sin scripts salvo
  `qst_onconv`, `qst_escmuerte`, `qst_escblock`; pasa a ser asociado (`AddHenchman`), HP = 6 x CR. Destino: area exterior sin ciudad con CR efectivo = nivel maximo del grupo (+-1, se prefiere el exacto; antes era CR 0 sin SGE) (`QSTciudad`, se marca al armar el grafo con las
  puertas `puertaciudad*`/`puertasur*`), a 4 areas o mas. Variante (`QSTvar`): 1 A (70 %, XP 500-750), 2 B rescate (25 %), 3 C traicion (5 %); B y C pagan 1500-2250. Fases en `QSTescFase`
  (1 viaje, 2 reencuentro, 3 cumplida, 4 lider llama, 5/7 bandidos hostiles). Bandidos: SGE `sgehumanbandit` via `QST_prepararZona` con `QSTcrForzado`/`QSTforzarGrupo` (minimo 4, tipo jefe).
- La escolta solo se ofrece si desde ese NPC tambien se podria ofrecer otro tipo (`QST_buscarZona` valida o `QST_buscarGrupoCaza` > 0); si no, se descarta (12/2026). En depuracion con tipo forzado no se aplica.
- **Debug**: ademas de `qst_debug`, la tabla `qst_debug_forzar(cdkey, tipo, sub)` de la misma base fuerza el tipo (1 jefe, 2 caceria, 3 escolta) y el subtipo (jefe: 1 solo, 2 grupo; escolta: 1 A, 2 B, 3 C).
- **Eventos de tablon** (`tablon_inc`, scripts `tab_*`): hasta 2 a la vez, 1 hora; `TAB_crear` elige tablon y cruz de areas, con sesgo hacia el nivel de un PJ conectado. Boss de `QST_prepararZona`
  con `QSTforzarSolo`; vecinas con `QST_cazaAlterarArea`. Cobro por variables del PJ (`TABc<i>_*`) en el tablon; journal `rdo_tablon1..4`. Los tablones (`TABLON_*`) se vuelven usables al armar el grafo. En Brosna se reusa el letrero que ya existia en `bropuertaocc` (solo se le cambio el tag a `TABLON_BROSNA`; conserva nombre y descripcion): antes de agregar un tablon a una ciudad, buscar si ya tiene un `zep_noticebrd001`.
- `druida_inc` (`Druida_ajustarAnimales`): reputacion de los animales segun sea druida o no; la usan `gatein`/`gateout` (area de inicio).

Para entender un tramo: `rdo.py leer qst_inc --funcion <nombre>` (cada funcion es corta; el archivo entero no vale la pena cargarlo).

## Vida real de la escolta con NWNX (12/2026)
`QST_escCrearPlebeyo`: HP = 6xCR. Con NWNX sube la vida del nivel 1 (`RDO_vidaCambiar`); a los 0.3 s `QST_escVidaVerificar` fija la vida maxima real con NWNX Object (`RDO_vidaFijarMaxima`, plugin `NWNX_OBJECT_SKIP: "n"`) y solo si eso tampoco sirve completa con puntos temporales permanentes si NWNX no hizo efecto y cura al maximo. Includes NWNX en `src/` (`nwnx_core.nss`, `nwnx_creature.nss`, commit 4674a24f); helper `src/rdo_nwnx_inc.nss`. Servidor: imagen `nwnxee/unified:build8193.37.17` con `NWNX_CREATURE_SKIP: "n"` en `terraform/servidor-nwn/compose.yml` (el tag debe seguir al build de nwserver).

### Rumbo en las rutas (12/2026)
`QST_camino` y `TAB_ruta` arman "al norte hasta A, baja a B" con `QST_paso`. El rumbo de cada conexion se guarda al armar el grafo en `qst_rumbo(a, b, r)` (`QST_rumbo`):
primero el piso que dice el nombre del area (`QST_piso`: subsuelo, sotano, nivel, piso, planta alta, falla up/down), luego el tag (subir/arriba/bajar/abajo/trampilla), bajo tierra o interior contra exterior y, si no, el borde del area donde esta la salida.

### Ruta del tablón (12/2026)
`TAB_ruta(areaTablon, centro)` (alcance `TAB_DIST_MAX`) se calcula al armar el evento y se guarda en `TABruta<k>`; sale en el chat al aceptar, en el NUI del anuncio y en el diario (token `62000+cat*10+4`, entrada 1 de `rdo_tablonN`).

### Un solo tipo de invasion por evento (12/2026)
`TAB_armar` elige el SGE UNA vez (`sTema`) y lo usa en el area central y en todas las vecinas (no llamar `TAB_temaSge()` dos veces). La frase (`TAB_frasePorSge`) va en `TABfrase<k>`, en el NUI y en el token `62000+cat*10+5` del diario. `TAB_aceptar` fija el token de minutos (`+2`) al valor actual antes de escribir la entrada 1.

Tipos de invasion (12/2026): `TAB_temaSge` sortea entre `sgeundeadnecro`, `sgediablos`, `sgedemonios` y `sgeorcos` (25 % cada uno). Para sumar otro: el SGE, el `case` en `TAB_temaSge`, la frase en `TAB_frasePorSge` y 3 rumores en `TAB_rumorTexto`.

### Jefe y vecinas del tablon (12/2026)
El jefe del evento puede ser solo o grupo con lider (como la mision de BOSS, `QST_PROB_JEFE_SOLO`); solo el dragon fuerza `QSTforzarSolo`. `TAB_vecinas` prefiere vecinas con CR efectivo entre central-3 y central+1 (minimo 2 vecinas, el resto solo si cumplen). Sin sesgo hacia un PJ, el area central exige CR efectivo >= `TAB_CR_MIN_SIN_SESGO` (5). CR efectivo = `Cr` * (100+fta)/100: p.ej. El Penon (area091) Cr 12, fta -44 => 7.

### Grupos extra en la zona del jefe (12/2026)
`QST_gruposExtra` (llamado al final de `QST_prepararZona`): 2-3 encuentros comunes del SGE con el CR propio de la zona (no el +2 del jefe, para que no salga una criatura igual de fuerte; vale para BOSS e invasiones del tablon), en puntos lejanos del jefe y entre si (mejor de 8 al azar), sin `QSTcapt` => sin marca Boss ni `RS_FACTOR_PREMIO_EXTRA`. No se generan con `QSTforzarSolo` (dragon), `QSTforzarGrupo`/`QSTcrForzado` (escolta) ni `QSTdbgSolo`. Los limpia el RS al vaciarse la zona (`QST_limpiarAlVaciar`).

### NPC que llama (12/2026)
`QST_cicloLlamado` corre cada `QST_LLAMADO_PULSO` (6 s): si el PJ esta a mas de 4 m, el NPC (cualquier tipo) corre hacia el; habla cada 3 pulsos. Espera `QST_ESPERA_ATENCION` (210 s) y la escolta `QST_ESC_ESPERA_ATENCION` (120 s). Al rechazar, `QST_cancelarOferta` -> `QST_liberarNpc` le corta las acciones (deja de perseguir) y el NPC se libera de inmediato.

### NPC que reclama al PJ con la mision cumplida (12/2026)
`QST_cicloReclamo` (lo arranca `QST_aceptar`, salvo escolta; pulso `QST_LLAMADO_PULSO`): si un PJ del grupo con `QSTest == 2` esta en la misma area a <= `QST_RECLAMO_DIST` (25 m) y el NPC lo ve (o esta a <= 8 m), lo llama (`SpeakString`) y corre hacia el. Guarda su puesto en `QSTcasa` y `QST_liberarNpc` lo devuelve ahi al terminar. El saludo usa `QSTforma` (reconocimiento tirado al ofrecer, segun la fama del dueno de la mision): solo para el `QSTdueno`; a los demas del grupo los trata como desconocidos (forma 0).

Escolta (12/2026): plazo `QST_PLAZO_ESCOLTA` = 900 s (15 min) + `QST_ESC_PLAZO_EXTRA` = 120 s por cada area por encima de `QST_ESC_DIST_MIN` (`QST_plazoEscolta`); el dialogo y el diario ya no dicen "volver a hablar". Los blueprints `plebeyo`/`plebeyo001` NO traen ropa; las ~98 instancias colocadas en las ciudades (Benzor, Brosna...) si, pero con tags distintos (PleBen*, plebeyobrosna*...). `QST_plebeyosModelo` las recorre una vez (por resref, no por tag) y guarda la lista (`QSTpleb<i>`, `QSTplebN`); `QST_escCrearPlebeyo` copia una al azar (no sentada). Si igual sale sin pechera se le equipa `nw_cloth001`. `QST_escVidaVerificar` solo cura lo que falta (antes EffectHeal con vida llena dejaba 'healed 0 hitpoints' en el log).

Jefe animal/vermin (12/2026): `QST_prepararZona` descarta el intento si el jefe (lider o, si no hay, la criatura de mayor nivel) es `RACIAL_TYPE_ANIMAL` o `RACIAL_TYPE_VERMIN` (`QST_jefeEsBestia`); `QST_INTENTOS_ENCUENTRO` paso de 4 a 6. Aplica a la mision de jefe y a los eventos de tablon; no a la escolta (`QSTforzarGrupo`). Si ningun intento sirve (zona de pura fauna), esa zona no ofrece mision y se prueba con el SGE de la zona de origen.

### Zona del evento/mision de BOSS: limpieza y SGE (12/2026)
`QST_prepararZona` borra antes el spawn normal que ya anda por el area (`QST_limpiarSpawnPrevio`: criaturas RS no exentas ni de otra mision) y pone el SGE del encuentro (el del evento, p. ej. `sgedemonios`) como `RS_sge_PN` del area mientras dura, para que lo que genere el RS (entradas, refuerzos) sea del mismo tipo; `QST_deshacerZona` devuelve el SGE propio (`QSTsgeOrig`). Los grupos extra (`QST_gruposExtra`) se comprueban tras generarse: el RS decide donde caen, asi que si algun miembro queda a menos de `QST_GRUPOS_SEPARACION` (25 m) del jefe o de otro grupo se borra el grupo y se reintenta (hasta `QST_GRUPOS_INTENTOS`; si no, se omite).

### Tablones: un evento se anuncia en todos los que llegan (12/2026)
Un evento se arma con un tablon de origen (a TAB_DIST_MIN..TAB_DIST_MAX areas del area central), pero se anuncia en TODOS los tablones desde los que se llega al area central (`TAB_alcanza`, a TAB_DIST_MAX areas o menos, incluidos los mas cercanos). Cada tablon muestra su propia ruta (`TAB_rutaDesde`, tambien en el chat y el diario al aceptar) y el cobro se hace en cualquier tablon.

### Rumores de taberna (12/2026)
`TAB_rumores` (`tablon_inc`, desde `TAB_heartbeatPJ`, cada 30 s): en areas con `MercSpawn_isActive_VN` (tabernas con mercenarios) el PJ tira d20 + Reunir informacion (`SKILL_GATHER_INF`) contra 5 + CR efectivo del evento (`TABoro`/300, o sea el CR previo a la suba) por cada evento activo que aun no conoce (`TABrumor<k>` = id del evento); una tirada cada 60 s por jugador. Si sale, recibe un mensaje (`TAB_rumorTexto`, 3 frases por tipo: no-muertos, diablos, demonios, orcos y dragon, segun `TABtema<k>`) con el epicentro y hasta 3 tablones donde esta publicado (`TAB_tablonesDe`, via `TAB_alcanza`). Sin probar en el juego.

### Escolta A: spawn del destino y salida de los dos plebeyos (12/2026)
- Desde que se reserva el destino (al ofrecer la escolta, en todas las variantes) `QST_escApagarSpawn(area)` pone el CR del area en 0 (sin spawn) y guarda el original en `QSTescCrOrig`; no lo hace si el area ya tiene una mision de jefe (`QSTid`) o de caceria (`QSTcazaAlt`). Al llegar (A, B y C) el escoltado dice "Llegamos... ahora debemos encontrar a <nombre del otro>." (y el PJ lo recibe como mensaje); en A las exclamaciones de reconocimiento salen cuando se ven a menos de 15 m (`QSTescVisto`).
- Al terminar la escolta (`QST_escLimpiar`) se despiden los DOS plebeyos: ademas de las referencias (`QSTotro`) se busca en el destino y en el area del escoltado a todo NPC con `QSTescDe` = id de la mision. El spawn vuelve (`QST_escRestaurarSpawn`) cuando no queda ningun PJ en el area, o a los 5 minutos (`QST_ESC_SPAWN_SALVA`) como maximo.

### Areas ocupadas (12/2026)
Un area que es parte de una mision (jefe `QSTid`, caceria `QSTcaza`/`QSTcazaAlt`, destino de escolta `QSTescDest`/`QSTescApag`) o de un evento de tablon (`TABid`) no puede elegirla otra mision ni otro evento. El registro es `QST_areaLibre(area, bVacia)` (qst_inc); todo selector de areas debe usarla: `QST_buscarZona`, `QST_buscarGrupoCaza`, `QST_escBuscarDestino` y `TAB_libre`. Las marcas se ponen al ofrecer la mision (no al aceptar), asi dos ofertas simultaneas no eligen la misma area. Si agregas un tipo de mision o marca nuevos, agregalos ahi.
- En B y C, al llegar `QST_escLlegada` restaura el CR antes de `QST_escEmboscada` (la emboscada prepara el area con su propio CR y lo deshace al terminar); si la emboscada falla y pasa a A, se vuelve a apagar.

### Como te llaman los NPC de mision (nombre o "aventurero/a") y el disfraz (12/2026)
- `QST_formaDeLlamar(pc, npc)` (qst_inc) decide el trato una vez por mision: si el nivel de fama es menor que `QST_FAMA_NOMBRE`, "aventurero/a" (forma 0); si no, tirada d20 + Saber local del NPC + nivel de fama contra 10; si la gana: forma 1 (nombre de pila) o, con fama >= `QST_FAMA_TITULO`, forma 2 ("Lord/Lady" + apellido). `QST_tratamiento` arma la palabra a partir de `GetName(pc)` (nombre real) y `QST_fraseLlamado` las frases de llamada.
- **Con el Kit de disfraz puesto** (`kit_disfraz`, estado `RDOdisfTok` en el PJ, ver `rdo_nom_inc`) la tirada es contra el disfraz: la dificultad suma solo Disfrazarse (`SKILL_DISGUISE`, igual que `guardia_inc`). El sistema de nombres (`rdo_nom_inc`) tambien usa Disfrazarse en su contratirada contra Spot. Sin disfraz no suma ninguna habilidad (antes sumaba siempre Disfrazarse).
- **Retrato con disfraz**: `RDO_nomRetratoPoner/Devolver` (`rdo_nom_inc`) ponen `po_hu_m_99_`/`po_hu_f_99_` (unico generico del juego) para todas las razas y para todos los que miran; el propio queda en `nom_retrato` y vuelve al quitarse el disfraz o al entrar si vencio.
- **Fama con disfraz**: al entregar, `QST_famaEntrega` solo suma (o resta) fama si `QST_reconoce(pc, npc)`: d20 + Saber local + nivel de fama contra 10 + Disfrazarse, a cualquier nivel de fama, una tirada por mision y por puesta de disfraz (la misma que decide el trato). El tablon (`TAB_pagarReclamo`) no da fama a quien cobra disfrazado. Como la fama del gremio sale de la de sus miembros, tampoco suma ahi. La penalizacion por mision fallida no cambia.

## Mensajero (12/2026, sin probar en juego)
`qst_msj_inc` (lo incluye `qst_inc` al final; prototipos antes de "NPC que ofrece"). `QSTtipo` 4, diario entrada 7 de `rdo_misionN`, debug tipo 4.
- **Oferta**: nivel de fama > `QST_FAMA_NOMBRE` (5) y solo en las ciudades de `QST_msjAreas` (Benzor, Brosna, Tobaro, Trommel Pueblo Alto y El Cruce, Bria, Ornal, Sholo); destino a un paso (`QST_msjVecinas`). Probabilidades con fama alta: jefe 40, caceria 20, escolta 20, mensajero 20. Mensajero = copia de `PonySurBria`. Respaldo si la copia falla (visto en Brosna, causa sin confirmar): copia junto al PJ y, si no, un `plebeyo` vestido con `rdo_ropa_pony.uti` (uniforme copiado de `PonySurBria`, sirve para vestir NPC creados por script). NUI con Aceptar/Rechazar.
- **Carreta**: con la carta (`QSTcarta`) en el inventario el cochero no vende viajes: en `cochero.dlg` la respuesta de pago lleva a un rechazo (`cochero_carta`) y `cochero_04a02` no cobra.
- **Estado**: al aceptar, una placa `plc_invisobj` ocupa el lugar del "NPC" de la mision (ranura, plazo, `QST_cicloMision`); el mensajero se va. El encargo es individual.
- **Pago**: XP/fama 1000-1500 + 100 por mapa sobre 5; plazo 15 min + 2 por mapa sobre 5. Fallar resta la misma fama. La distancia y la ruta salen de `QST_camino(origen, destino, QST_MSJ_DIST_MAX)` (30): con el tope comun (`QST_DIST_AREAS` + 1 = 11) los destinos lejanos (Benzor-Trommel ~17, Benzor-Tobaro ~22, Benzor-Bria ~14) daban 0 mapas, sin ruta ni minutos extra (corregido 12/2026). `QST_msjMarcarSalida` usa el mismo tope.
- **Carta** (`posurbriben`, tag `QSTcarta`): impide teletransportarse (`RDO_TP_puede`, `GetCanTeleport`); un henchman la devuelve (`mod_onacquire`); cambiar de mapa sin ella falla (`QST_msjPulsoPj`, desde `QST_heartbeatPJ`); una carta sin mision vigente se borra.
- **Destinatario**: copia de un guardia del area (`QST_msjEsGuardia`), dialogo normal `qst_msj.dlg` (scripts `qst_msj_sc/c1/a1/a2`; es el unico dialogo, lo demas es NUI). 25 % impostor (Avistar CD 10 + CR avisa; tirada oculta: el jugador solo ve el aviso si acierta). Si responde mal aparece el verdadero, que manda arrestar al impostor (los guardias corren y el impostor grita una frase de `QST_msjRuego`). Solo se copian guardias que puedan caminar (`GetMovementRate != 1`; muchos colocados son inmoviles, en la Fortaleza de Tobaro todos); si no hay, se crea `mbenguard06lsm`.
- **Asesino** (esperar no es seguro): con el santo y seña correcto (`qst_msj_a2` -> `QST_msjEsperar`), si en `QST_MSJ_ESPERA` (20 s) no se entrego, `QST_msjDisparar` crea dos arqueros invisibles e inmoviles, elevados (transform Z), con linea de tiro, ataque +20 y dano +20 (`mbenguard06lsm` con `nw_wbwln001`); atacan cada segundo hasta que el destinatario recibe dano (o 30 s); ahi muere por el veneno y la mision falla. Ataques reales, no proyectiles simulados (pedido del responsable). Desde que aparecen ya no se puede entregar. Con el PJ fuera del mapa o caido, espera.
- **Sigilo/invisibilidad** (`QST_oculto`, qst_inc): con el PJ en sigilo o invisible (normal o mejorada) no se ofrecen misiones (jefe, caza, escolta, mensajero) no gasta el sorteo. El nino perdido SI aparece (no busca al PJ).
- **Resultado**: tabla de campana `qst_msj`; a los 3 min, en area CR 0 con un NPC valido y con el sorteo normal, llega otro mensajero (con uniforme del Pony, `QST_msjCrearEmpleado`, el mismo de la oferta) y, al hacerle clic (`qst_msj_hab`; espera ~2 min), paga o resta fama (ventana `qst_msj_res`). Mientras esta pendiente no hay otras ofertas para ese PJ y el diario muestra la entrada 4 de `rdo_mision` (se repone al reconectar). Las copias de guardias se sacan del modo detectar (caminaban). Emboscadas junto a la salida (`QST_msjMarcarSalida`, locales de area `QSTmsjSalida*`): el jefe a 8 m de la transicion al mapa siguiente de la ruta, los demas encuentros cerca pero separados 25 m o mas; el grupo del jefe avanza recien con el PJ a 30 m y camina hasta el punto por donde entro al mapa (`QSTmsjEntrada`), para cruzarlo; no lo persigue. Solo en la mision de la carta (`QST_msjCruzarEmboscada`); en el viaje del mercenario herido se acerca al PJ (`QST_msjAvanzarEmboscada`). Si la salida esta a menos de 35 m de la entrada, caen como siempre.
- **Emboscadas** (`rs_onenter` -> `qst_msj_area`, antes del spawn): 20 % por mapa con CR, vacio de otros jugadores y sin spawn activo; hasta 2 normales (SGE `sgehumanbandit`, CR de la mision) (con hechicero solo el 35 %, `FGE_BANDIDOS_PROB_CASTER`; el del jefe, siempre) y 1 boss (`QST_prepararZona` = CR+2 y marca Boss, mas `QST_gruposExtra` al CR de la mision). `QST_msjRestaurar` devuelve el area cuando queda vacia.

## Reto de la arena de Gloin (12/2026)
`arn_inc` + `arn_load` (lo llama `QST_onModuleLoad`, asigna `arn_gloin` como OnConversation de `LastRestGLOIN`), `ARN_onNui` en `qst_nui` y `ARN_onMuertePJ` en `mod_ondeath`.
- Nivel efectivo 4 a 13 (`QST_nivelPj`, incluye subraza); criatura de CR = nivel + 2 (`ARN_lista`, CR 6 a 15): sin golems, demonios, diablos, dragones, humanoides (ni formícidas) ni beholder, y cada nombre una sola vez.
- Apuesta: oro de misión de jefe. Ganar: doble + fama 1000-1500 (sin XP de misión). Morir: pierde el oro y revive. Salir del recinto o desconectarse: pierde oro y esa fama (`ARN_huida`; desconectado, directo en `qst_pj`).
- Trato de jefe, XP/botín por `RS_marcarCriatura`; el área toma el CR de la criatura y se restaura en `ARN_cerrar`.
- Retador en (31,45), criatura en (59,45), recinto 24-66 en x e y; puertas `FenceDoor` trabadas, guardias `LastRest3` vitorean. Criatura desaparecida o 15 min: `ARN_anular` (devuelve la apuesta).
- Espera de 5 h por personaje (campaña `rdo_arena`, tabla `reto`) y pausa global de 5 min tras morir criatura o retador. La criatura viva sale con `ARN_red`; `ARN_reaccion` según infamia o fama; la propuesta (`ARN_propuesta`) cambia con la fama.
- `ARN_despejar`: al empezar manda junto a Gloin a todo PJ/NPC ajeno al mapa (incluidos compañeros del retador) antes de crear la criatura; cada pulso repite con quien entre al recinto. Los guardias solo se sacan si están adentro, y `ARN_publico` los mueve al borde por fuera (no les hace `ClearAllActions` mientras están dentro: cancelaría el salto). Si otro jugador (o su compañero) ataca a la criatura (`ARN_intruso`), `ARN_interrumpir`: devuelve el oro, borra el registro de 5 h y deja la pausa de 5 min. Sin oro para la apuesta Gloin no acepta.
- Desde eventos NUI, `OBJECT_SELF` es el módulo: cobrar con `AssignCommand(pc, TakeGoldFromCreature(n, pc, TRUE))`.
- En ventanas NUI, `NuiText` necesita `NuiWidth`: sin ancho se dibuja en una columna angosta.
- Sin probar en el juego.

## Nino perdido (12/2026, `qst_nino_inc`, prefijo `NIN_`)

Encuentro aparte de las misiones de NPC (sin ranura ni diario; avisos por chat y NUI `qst_nin`). Diseno completo en el doc "Mision del nino perdido".
- **Disparo**: `rs_onenter` (RS_onPcEntersArea, antes del spawn) ejecuta `qst_nino_enter` -> `NIN_onEnter`. Requisitos: `NINlisto` en el PJ (lo pone `NIN_onDescanso` desde `RestMeUp` de `mod_onrest` a todo el grupo; se borra al tirar: el 10 % se tira una sola vez por descanso, salga o no, y solo cuando se cumple todo lo demas), XP transitoria promedio del grupo > 2000 (`SPC_xpTransitoriaPorMil_VN`/1000), 10 %, nadie del grupo con nino (`NINnino`), `NIN_areaApta` (SGE, CR > 0, no ciudad/segura, sin otra mision/tablon/escolta, area PASIVA y sin PJ ajenos, CR efectivo >= nivel max del grupo - 1), sin enfriamiento (tabla `qst_nino(clave, hasta)` en `rdo_misiones`, 2 dias reales al cumplir) y zona segura (`NIN_ciudadCercana`: area `NIN_esSegura` mas cercana por `qst_vec`; cuenta `QSTciudad`, `seguro` o la lista `NIN_AREAS_SEGURAS` (aldeas, barrios y posadas sin puerta de ciudad; no todo CR 0, hay cuevas sin spawn); agregar ahi las nuevas) a 3 mapas o mas.
- **Area**: se apaga el SGE (CR 0, `NINapagada`/`NINcrOrig`); `NIN_restaurarArea(area, bSpawn)` devuelve el CR y regenera el spawn con `qst_nino_rs` (vuelve el area a PASIVA y llama a `RS_onPcEntersArea`). Vuelve 10-20 s despues de aceptar o rechazar.
- **Arma inteligente**: un PJ con la local `RDOarmaIntel` a menos de 10 m del demonio disfrazado recibe el aviso del arma y habilita las preguntas, igual que Detectar el mal (`NIN_senales`).
- **Spawn apagado**: `NIN_onEnter` pone el CR del area en 0 (`NINapagada`); `NIN_restaurarArea` lo devuelve y marca `NINsinSpawn`: si no quedaba ningun PJ, `qst_nino_enter` pone el area PASIVA en la proxima entrada. `RS_routine` usa `RSgen` para que nunca queden dos rutinas.
- **Nino**: `plebeyo`/`plebeyo001` (dan el genero) con apariencia `KID_MALE`/`KID_FEMALE` (ropa incluida en el modelo), se llama "Niño"/"Niña" hasta que le preguntan el nombre (`NINnombre`/`NINsabido`; `NIN_ref` para los avisos), sin IA; la ventana NUI la usa un PJ a la vez (`NINhablaCon`); llora en fases 1 y 3 y grita al huir (`QST_huirDeHostiles`, tambien la escolta), `qst_onconv` (-> `NIN_hablar`) y `qst_nino_muerte`. Fases `NINfase`: 1 llama (al acercarse un PJ del grupo pide ayuda; la ventana se abre solo al hablarle), 2 lo llevan (asociado del que acepto; si se va, pasa a otro miembro), 3 abandonado (huye; al dejar de verse o morir, grito en el area). Pulso `NIN_pulso` cada 2 s. Miembros en `NINmiembros` (`|clave|`) del nino. Llegar a una zona segura (`NIN_esSegura`) paga `NIN_XP_POR_MAPA` (200) x mapas a los miembros presentes y los enfria.
- **Demonio** (`NINdemonio`, 10 %; no si alguien del grupo, en el area o no, ya tiene Vision verdadera o Detectar el mal al aparecer el nino, `NIN_SPELL_DETECTAR_MAL` 3201): `NIN_senales` (Vision verdadera revela; Detectar el mal habilita el boton de preguntas, 3 veces revela; en fase 2 un miembro bajo el 60 % de HP revela), a 2 mapas o menos de la zona segura (`NINcerca`) y teleport (`rdo_spellhook` -> `qst_nino_tp` -> `NIN_onTeleport`, hechizos con ImpactScript `sp_teleport`). `NIN_revelar` usa `QST_prepararZona` con `QSTcrForzado` = nivel del grupo + 2, `QSTforzarSolo`, y dos opciones nuevas de area: `QSTjefeLoc` (lugar del jefe) y `QSTsinExtras` (sin limpiar el spawn previo ni grupos extra). SGE `sgedemonios` o `sgediablos`. El demonio lleva `NINid`/`NINmiembros`/`NINxp`: al morir (`spc_cre_ondeath` cuenta a todo PJ en el area con `NINid` en la criatura -> `qst_muerte` -> `NIN_onMuerteCriatura`) paga la XP del viaje y enfria. Si nadie lo mata, la zona se deshace a los 30 min.
- **Tiempos**: la llegada y la revelacion por distancia se evaluan `NIN_SEG_MAPA` (5 s) despues de cambiar de mapa (`NINcambio`). `NIN_revelar` solo dice la frase (`NINrevelando`, nino en plot y quieto) y `NIN_transformar` arma el demonio `NIN_SEG_TRANSFORMA` (3,5 s) despues. Orden (12/2026): frase, 3,5 s, portal y el niño deja de verse, 1,5 s (`NIN_SEG_DEMONIO`), aparece el demonio (`NIN_aparecerDemonio`).
- **Huida**: `QST_huirDeHostiles(o)` (qst_inc) corre en sentido contrario del hostil mas cercano a menos de 20 m; la usan el nino y el plebeyo de la escolta (`QST_escPulso`, salvo en la fase 4).
- **Debug**: con `qst_debug` sale siempre, sin XP, CR, descanso ni enfriamiento (el minimo de 3 mapas se mantiene); `qst_debug_forzar` tipo 5: sub 1 nino, 2 demonio.

## Mercader ambulante (12/2026, `qst_amb_inc`, prefijo `AMB_`)

- **Disparo**: `qst_nino_enter` (desde `rs_onenter`, antes del spawn) llama a `AMB_onEnter` despues del nino. 2 % (`AMB_PROB`) en areas con `RDOcamino` = 1 (ver rs-sge.md) o con "ruta"/"camino" en el nombre, con SGE, PASIVAS, sin ciudad/seguro/otra mision/tablon/nino. Debug: `qst_debug` + `qst_debug_forzar` tipo 6 (sale siempre y el nino no sale).
- **Depurar**: con la CD key en `qst_debug`, en mapas de ruta se dice por que sale o no (`AMB_onEnter`); `AMB_log` manda al log del servidor y a los PJ en debug cuando sale, falla la creacion o se va.
- **Lugar parejo** (`AMB_lugarBueno`): carreta, mercader y caballos en suelo caminable y con desnivel máximo `AMB_DESNIVEL` (0,75 m) respecto de la carreta; prueba 15 corrimientos y si ninguno sirve el mercader no sale.
- **Escena** (`AMB_crear`, delante de quien entra): mercader `vendedor` (sin IA, plot, `qst_onconv` -> `AMB_hablar` abre la tienda), carreta `zep_wagon001` girada 180 y dos `caballo90` (como `Carreta_ponerCuerpoPlaceable` del sistema de carretas). Mercenarios (`AMB_crearMercenarios`, 4): blueprints `party*` de las posadas (`AMB_resrefMercenario`: grupo de nivel 4/6/8/11/14 mas cercano al CR; NO se usa SGE ni `QST_prepararZona`), tag de RandomSpawn para que la limpieza del area los saque, sin dialogo de contratacion, faccion `MERCHANT`, sin oro y con todo no soltable. El area se marca con los mismos locales que `QST_prepararZona` (`QSTid`, `*Orig`) para que `QST_deshacerZona` la restaure.
- **Tienda**: `CreateObject` de la tienda `armaduras` (MarkUp 400) con `amb_tienda_open`/`amb_tienda_close` (las reglas de `store_def_onopen/onclos` sin persistencia) y `amb_tienda_stock` (5-10 objetos de `RTG_generateItem` con la distribucion humana, CR = nivel del PJ que lo encontro (`QST_nivelPj`) + 2, no el CR del area (nivel del objeto CR^1.25; Benzor usa StoreItemsCr 10 y Brosna 22 como nivel base), sin malditos, `IPS_Item_setAsKnown`). No compra: oro 0 y `SetStoreMaxBuyPrice` 0.
- **Final** (`AMB_pulso` cada 2 s): si un grupo de PJ ataca o dana al mercader o a un mercenario (o muere uno), `AMB_irse(npc, TRUE)`: los mercenarios pasan a hostiles y atacan; el mercader se agacha, humo en el, la carreta y los caballos, y desaparecen con la tienda. Sin ataque se va igual a los 30 min o tras 3 min sin PJ en el area, y los mercenarios desaparecen con el (humo). Los mercenarios no tienen dialogo (`amb_guardia`): 1 o 2 veces contestan que estan de guardia (4 variantes) y despues "....". Al irse, `QST_deshacerZona(area, FALSE)`; solo si hubo traicion los mercenarios quedan.

## Grupos de mercenarios (`qst_mer_inc`, 12/2026, sin probar en juego)
`MER_onEnter` (desde `qst_nino_enter`): 1% en areas con spawn que no son ruta/camino. A los 15 s, 4 `party*` junto a una criatura del spawn (al menos uno letra b o e). Nivel = CR efectivo (minimo 4; `LevelUpHenchman` completa entre niveles de blueprint). Faccion mercader, tag del spawn, sin XP/oro/botin. El primero es el lider: saluda (`MER_pulso`) y al hablarle abre `qst_mer` con un relato de ida o vuelta (de a un PJ). Los demas lo derivan. `OnDialogue` = `qst_onconv` (`MERnpc`; los gritos van a `x2_def_onconv`). Debug: `qst_debug_forzar` tipo 7.

## Mercenario conocido (`qst_vie_inc`, prefijo `VIE_`, 12/2026, sin probar en juego)
Subtipo del mercenario herido. Al llegar a la ciudad (`ASE_llegar`) cada miembro guarda al salvado (tabla `qst_amigo`: `ObjectToJson`, trato, disfraz, veces, enfriamiento) y él pregunta el nombre (ventana `qst_vie`: se lo das o no; lo llama "mi salvador"; disfrazado sin haberlo estado, "no recuerdo bien tu nombre").
- **Reencuentro**: mismo disparo que `ASE_onEnter` (2 %, `/quest 8 2`, `8 3` = muerto); quien tiene amigo no recibe rescate (ni su grupo). A 4+ mapas de una ciudad, área sin spawn, él solo. Enfriamiento propio de 1 día desde que se lo ve.
- **25 % muerto**: un bandido se burla y desaparece en humo; se borra el amigo y el rescate vuelve.
- **Misión**: jefe en un mapa vecino (`QSTcrForzado` = nivel + 2) con `QST_ofrecer` + `QST_aceptar`; él va como dominado (`EffectCutsceneDominated`, etiqueta `VIEdominio`; se quita al morir el jefe para poder hablarle y cobrar). Si muere, fracasa y se borra.
- **En grupos de mercenarios**: 20 % de que lo lidere él (`VIE_unirseAlGrupo` desde `MER_crear`; `/quest 8 4` lo fuerza), sin enfriamiento; si muere ahí no se borra.

## Emboscada de represalia (`qst_emb_inc`, prefijo `EMB_`, 12/2026, sin probar en juego)
Con el hito `detuvo_asesinato`, 5 % al entrar a un área con spawn, PJ de nivel 5+; bandidos y CD por el nivel del PJ (`QST_nivelPj`), no por el mapa; máximo una por día real (tabla `qst_emb`). 3-4 bandidos (`qst_ase_band`, la mitad de las veces con lanzador), área sin spawn, encuentro normal. La ventana `qst_emb` se abre sola (excepción pedida): persuadir/engañar/intimidar (CD 10 + CR) o atacar; 40 s sin respuesta = atacan. Debug: `/quest 8 5`. Todo lo del mercenario se prueba con `/quest 8 <sub>` (1 herido).

## Comerciante de aspecto dudoso (`qst_ddc_inc`, prefijo `DDC_`, 12/2026, sin probar en juego)
Sale en lugar de una misión: 3 % de las ofertas (con su sorteo ya ganado) en ciudad (`ASE_esCiudad`) y solo si el PJ lleva más de 5000 de oro (el debug no lo pide). Se acerca y llama; el enfriamiento de 1 semana (tabla `qst_ddc`) corre solo si se le habla. Por 5000 vende `paq_aventurero` (icono de la carpa): 50 % cierto (1d10 curas, 1d6 pociones de la característica principal, 1d6 trampas y 1d6 ganzúas según habilidades, y el mago elige 1 pergamino de su nivel máximo, 2 de máx-2 o 3 de máx-3 que no conoce) y 50 % porquerías con texto cómico al azar. Averiguar intenciones oculta (CD 15 + nivel/2): con éxito, si es engaño, "te huele raro". Abrir: 30 s (`qst_ddc_usar`); él se va al cobrar, corre al abrirlo y desaparece a los 10 s. Debug: `/quest 10 1` (cierto), `10 2` (engaño).

## Mercenario herido (`qst_ase_inc`, prefijo `ASE_`, 12/2026, sin probar en juego)
Bandidos a punto de matar a un mercenario derribado, entre sus companeros muertos.
- **Disparo**: `qst_nino_enter` -> `ASE_onEnter`: 2 % en areas con spawn que NO son ruta (`AMB_esRuta`), PASIVAS, libres (`QST_areaLibre`), CR efectivo >= 5 (los bandidos mas flojos son CR 3) y sin otros grupos. Una semana real sin repetir por personaje (tabla `qst_ase(clave, hasta)`), que corre desde que la escena empieza, no desde que se crea. Debug: `qst_debug_forzar` tipo 8.
- **Lugar** (`ASE_buscarLugar`): a 25-40 m de la entrada, hacia el centro del mapa; todo el circulo (8 puntos a 2,5 m y 8 a 5,5 m) caminable y con desnivel maximo `AMB_DESNIVEL`, y a 2 m como mucho de la altura del PJ. Prefiere linea de vision; bajo techo es obligatoria.
- **Escena**: el area se marca como la del mercader (`QSTid`, `*Orig`, ACTIVA) y se devuelve con `QST_deshacerZona` cuando se vacia. Los 3-4 bandidos los crea `qst_ase_band` (aparte porque `RS_ADE` es muy grande): cada uno aporta ~1/N de un encuentro del CR efectivo; dan XP y botin normales. Faccion mercader hasta que se rompe el trato. Los cuerpos son `party*` sin botin (`ASEm<i>`). El herido esta derribado con `EffectKnockdown` (etiqueta `ASEderribo`), respaldo `ReplaceObjectAnimation` a `kdfntps`; es plot hasta que se decide su suerte.
- **Pulso** (`ASE_pulso`, en el area, cada 1 s), `ASEfase`: 1 espera a que un PJ los perciba, 2 charla (una frase cada 5 s; a los 30 s lo matan y se van; con la ventana abierta el tiempo se detiene hasta 45 s), 3 pelea, 4 salvado, 5 fin. A 10 m del jefe se abre sola la ventana `qst_ase` (no si el PJ va oculto).
- **Negociar** (`ASE_negociar`): d20 + Persuadir/Enganar/Intimidar contra 10 + CR. Exito: se van; por 10 o mas dejan 250-500 de oro fijo. Fallo: solo queda atacar o irse (`ASEultima`). Fallo por 10 o mas: matan al herido y atacan.
- **Viaje** (`ASEviaje` en el mercenario, asociado sin IA, huye con `QST_huirDeHostiles`): a cualquier `ASE_esCiudad` (`QSTciudad` o lista `ASE_CIUDADES`; las posadas no cuentan). Paga 300 XP por mapa de distancia a la ciudad mas cercana, a cada miembro presente. `ASE_alEntrar`: emboscadas como las del mensajero (20 % por mapa nuevo, 2 normales y 1 con jefe) y bloquea los otros encuentros de `qst_nino_enter`.
- **Hito**: al cumplir, `RDO_hitoPoner(pc, RDO_HITO_DETUVO_ASESINATO)`.

## Hitos permanentes del personaje (`rdo_hito_inc`)
Tabla `rdo_hitos(clave, hito, veces, fecha)` en `rdo_misiones`. `RDO_hitoPoner(pc, hito)` y `RDO_hitoVeces(pc, hito)` (0 = nunca). Para que los NPC reaccionen a lo que hizo un PJ. Agregar ahi las constantes nuevas.

## Cuadro abierto (`rdo_habla_inc`)
**Regla del responsable (12/2026): ninguna ventana se abre sola, solo al hacer clic** (el NPC llama con una frase). Despues de `NuiCreate` llamar `RDO_gestoHablar(npc, pc, idVentana)`: gesto de hablar mientras siga abierta. Todo ciclo que llame la atencion (frase o acercarse) debe saltearse si `RDO_hablando(npc)`. Usado en oferta, entrega, rescate, mensajero, nino y mercenarios.

Infamia: los mercenarios de la carreta y de los grupos llevan `INFcivil`; `grd_agresion` los cuenta como civiles (infamia al matarlos, en la ciudad segun el area) aunque ya sean hostiles.

Recorrido (`MER_pulso`, sobre el area): los que vuelven salen hacia la ciudad mas cercana; los que van cazan enemigos del spawn (`MER_buscarEnemigo`, max 8 min) y salen para el lado contrario. La orientacion esta en `rdo_ciudad_inc` (`PAT_buscarCiudad`, `PAT_salida`, `PAT_salidaOpuesta`), compartida con la patrulla. Si cae el lider dirige el siguiente.

Grafo de areas (`qst_vec`): sale de `GetTransitionTarget`, asi que una puerta decorativa enlazada a un tag repetido crea un paso falso. Paso en `brotemple` (puerta `FancyDoor` -> `FancyDoor`, unia Brosna con Tobaro; corregido 12/2026).
- (27/12/2026) **Gesto de hablar y despedidas**: `RDO_gestoCiclo` repite la animacion cada 2 s mientras el cuadro siga abierto y eso frena cualquier movimiento. Mira cada 0,25 s si el cuadro se cerro y ahi corta el gesto en el momento (vale para todos los que usan `RDO_gestoHablar`). `QST_escDespedir` borra `HABtok` para cortarlo; el mensajero que trae el resultado espera a que se cierre el cuadro (`QST_msjResultadoIrse`, maximo 1 minuto). Si otro sistema mueve a un NPC con el cuadro abierto, borrar antes `HABtok`. Sin probar en el juego.

## Carreta rota: defensa (`qst_car_inc`, 12/2026, sin probar en juego)
Scripts: `qst_car_inc` (todo), `qst_car_spawn` (crea un enemigo con las tablas ADE; aparte para no cargar `rs_ade` en `qst_inc`), `qst_car_obj` (OnUsed de carreta y cosas, OnConversation del mercader). Enganches: `qst_nino_enter` (`CAR_onEnter`), `qst_nui` (`CAR_onNui`), `QST_heartbeatPJ` (`CAR_pulsoPj`). Constantes `CAR_*` al inicio del include.
- **Sale**: 1 de cada 4 mercaderes ambulantes (`CAR_UNO_DE`, o sea 0,5 % al entrar a un mapa de ruta vacio; o `/quest 6 2`, que fuerza la rota aflojando las condiciones de sitio y nunca pone el mercader sano; `CAR_buscarSitio` prueba 12 direcciones hasta 80 m y elige el sitio mas lejano del PJ y de las transiciones, con camino recto caminable; en juego normal a 25 m o mas del PJ; mercader y guardias nacen junto a la carreta (`AMB_crearMercenarios(..., bJunto)`); `/quest 6 1` mercader normal, `/quest 6` sortea), carreta a 45 m o mas de toda transicion (`CAR_DIST_SALIDA`, tres bolas de fuego) y con las 6 cosas en suelo caminable a su misma altura (`CAR_parejo`, 0,3 m; si no hay sitio no sale), mercader, 4 guardias (blueprints de mercenario, CR grupo -3) y 6 cosas. CR del grupo = nivel de party de `SPC_calcularParty` con fantasmas (`CAR_nivelParty`, en `qst_amb_inc`), tope 10 (`CAR_NIVEL_MAX`); un PJ solo entra hasta nivel 13. Con nivel de party mayor que 10 sale el mercader normal (salvo `/quest 6 2`; `/quest 6 1` mercader normal, `/quest 6` sortea).
- **Ofrecimiento**: a 15 m el mercader pide ayuda a gritos; la NUI `qst_car` se abre solo al hacerle clic. Si se rechaza, cuando todos los PJ estan a 70 m (`CAR_LEJOS`, ya no importa la linea de vision) o fuera del mapa, entran atacantes, grito y mueren todos; sin perdida de fama. **La escena nunca se limpia con PJ presentes** (rechazo, huida o muerte del mercader: fase 4): cuerpos, carreta y cosas quedan hasta que no haya PJ en el area.
- **Oleadas**: la primera a los 10 s; la siguiente 30 s despues de limpiar la anterior (`CAR_RESPIRO`), o a los 150 s si no la limpian en 2 min (`CAR_PLAZO`): 3 atacantes (grupo -1/-2) y 3 ladrones (-3/-4) de un tipo (bandidos, trasgos, orcos, gnolls) por la transicion mas cercana. Minimo 3, hasta 5 mientras no este arreglada. Jefe solo (+2, grito) desde la 3a con 50 %, seguro en la 5a. El jefe sale con vida maxima (`Boss`), los demas con el promedio.
- **Ladrones**: sin IA; levantan una cosa y caminan a la transicion (si llegan se pierde); al morir la sueltan. Van tras ellos los guardias (uno por ladron), que tambien devuelven las cosas y, arreglada la carreta, cargan junto con el mercader.
- **Guardias** (`CAR_defensor`): sin IA propia (solo dialogo y muerte), los mueve el pulso. Pelean con quien los ataca (hasta 20 m; a un PJ solo si apunta al guardia) o tienen a 4 m (`CAR_EN_LA_CARA`); ademas sale un solo guardia tras cada ladron que lleva algo, o tras quien ataca al mercader (`CAR_ladronDe`, hasta 20 m).
- **Cosas** (`CAR_cosaAlSuelo`): placeables `plc_barrel`/`plc_crate` sin ningun script del blueprint (salvo el OnUsed propio) ni contenido. Al levantar una, el PJ recibe `car_barril`/`car_cajon` (tag `CARitem`, maldito, poder unico: usarlo la suelta, `qst_car_item` desde `mod_onactivate`). Se quita en `CAR_frenado(pj, FALSE)`; si el PJ se desconecto cargando, en `CAR_pulsoPj`.
- **Carga** (carreta arreglada): los guardias dejan de perseguir y solo pelean con quien los ataca o tienen a 4 m. `CAR_ir` detecta trabados (rodea a los 2 s, salta un tramo a los 4 s) y van al borde de la carreta (6 m valen para cargar).
- **Arreglo**: avanza siempre. El mercader solo y sin limpiar nada termina al minuto 12; cada guardia trabajando suma 10 % (`CAR_AYUDA`) y cada oleada llegada acelera 25 % (`CAR_ACELERA`). Limpiar una oleada en 60 s sin que escape un ladron suma 36 % (`CAR_PREMIO`): con oleadas rapidas la rueda queda lista a mitad de la 3a; con una sola rapida, en la 4a; lentos, en la 5a (9 a 11 min).
- **Final**: arreglada y todo cargado o perdido (minimo 3 oleadas), aunque queden enemigos vivos. Si al minuto 12:30 quedan enemigos, huyen en panico. Fallar despues de aceptar: -600 de fama. Si matan al mercader (`CAR_sinLider`, fase 4) los guardias huyen corriendo y la carreta y las cosas quedan hasta que no haya ningun PJ en el area.
- **Pago**: 600 + 150 por cosa cargada (XP, oro x2 y fama) en la ciudad mas cercana por caminos; pendiente en `rdo_misiones`, tabla `qst_car_pago`. Un solo pagador por area (`CARpagador`) llama a los que faltan; cada PJ le hace clic (`qst_car_pago`) y cobra en la NUI `qst_carp` con el regateo de siempre (CD 10 + CR, guardado en `qst_car_cr`).

**Salvados** (12/2026): el mercader de la carreta sale con nombre propio; al salvarlo, `CAR_recordar` guarda por PJ en `qst_car_salvado` (misiones) su nombre, el CR y la criatura serializada. `CAR_salvado(pj, loc)` recrea al ultimo (ya es quien paga la carreta). Base para una mision futura en la que vuelve con su gente a pedir ayuda (sin hacer).

**Ciudad de cada camino**: precalculada en las variables del area (`RDOciudad`, `RDOciudadRef`, `RDOvecina`, `RDOdist`, `RDOcobro`) con `python3 -I .claude/skills/rdo-modulo/scripts/caminos.py`; volver a correrlo si cambian transiciones, mapas de camino o las listas de ciudades. La usan `PAT_buscarCiudad` (patrullas, mercaderes) y `CAR_ciudadCercana`.


## Encargos del tablon: cargar mercancias (12/2026)

Scripts: `qst_enc_inc` (todo), `qst_enc_npc` (hablar/usar), `qst_enc_abrir` (`/quest 9`), `qst_enc_switch` (`/mercaderes`), `qst_enc_tp` (desde `rdo_spellhook`). Constantes `ENC_*` al inicio del include. Base `rdo_misiones`: `enc_estado`, `enc_bulto`, `enc_acepta`, `enc_switch`.

- **Interruptor**: apagado por defecto. `/mercaderes` (modo de prueba) lo prende o apaga para todos. Apagado, solo los ven los PJs en modo de prueba y no se sortean; `/quest 9` los abre todos.
- **Tablon**: `TAB_abrirLista` (tablon_inc) muestra un boton por evento y por encargo de la ciudad (`TABLON_<CIUDAD>`); el detalle del encargo es la ventana `enc_detalle`.
- **Encargos** (`ENC_ciudad/origen/destino/item/titulo`): 1-4 Benzor (hierro x2, lana, hierbas), 5-6 Brosna (puerto <-> Sholo), 7 Trommel -> Tobaro, 8 Tobaro (traer de Trommel). M'ror sin encargos.
- **Pedido compartido**: 9 bultos (`enc_hierro`, `enc_lana`, `enc_cajon` + 100 lb) o 30 `enc_hierba`. Paga 1500 de oro repartido por unidad, fama 20/6 por unidad solo con nivel de fama < 3, sin XP.
- **Activacion**: tras completarse, 24 h de enfriamiento; despues 10 % por hora, y a las 24 h mas se abre igual.
- **Vencimiento**: cada unidad retirada esta en `enc_bulto`; si pasa 15 min sin verse en el inventario de un PJ conectado, vuelve a quedar disponible y el item se destruye al reaparecer.
- **Puntos** (`ENC_areaDe/ancla/nombreNpc`): NPC `vendedor` creado junto a un ancla (en la mina un cajon `plc_box1`). Los placeables se apoyan con sonda. Las hierbas (`plc_shrub`) salen en areas naturales a 2 mapas o menos de Benzor, hasta 4 por area cada 10 min.
- **Sin enemigos**: al entrar con el encargo aceptado al area de retiro, `ENC_onEnter` pone `Cr` en 0 (se restaura cuando no queda nadie).
- **Teletransporte** (`sp_teleport`): se cancela si lleva carga y supera la carga "Normal" de `encumbrance.2da`.
- Sin probar en juego.

### Partes de criaturas (ids 9-14)

- 9-11 magos y 12-14 peleteros de Benzor, Brosna y Tobaro. Se aceptan en el tablon; entrega a un "Aprendiz" junto al vendedor.
- Cada pedido sortea 5 criaturas de `qst_enc_lista` (generado: SGE a 10 mapas o menos del vendedor, CR declarado 1-10; magos: alimanas, bestias magicas, aberraciones, dragones, elementales, fatas, cienos, ajenos; peleteros: animales y bestias). Coincide por nombre original del blueprint. Si cambian los SGE hay que regenerar la lista.
- Puntos de CR (`GetChallengeRating` de la criatura muerta): peletero 40 por 1500 de oro, mago 80 por 3000, proporcional. Items `enc_parte` / `enc_piel` (tag `ENCparte`, sin peso), uno por muerte (`spc_cre_ondeath` -> `qst_enc_muerte`), solo a quien acepto; dejan de caer al juntar lo que falta.
- El pedido vence a los 2 dias (tabla `enc_parte`): lo juntado se pudre. El baul personal y el cofre del gremio rechazan las partes.

**Regateo al cobrar** (12/2026): `QST_botonesRegateo` + `QST_regatear` (en `qst_inc.nss`) los usan el mensajero (solo si salio bien; NUI `qst_msj_res`, `QST_msjCobrar`, CR en `qst_msj_cr`) y la carreta. El pago queda pendiente hasta que elige.

**Dominio en la carreta** (12/2026): al aceptar, mercader y guardias quedan dominados (`EffectCutsceneDominated`, tag `CARdominio`, `CAR_dominar` cada pulso) por quien acepto; se liberan al terminar, huir o si el motor los arrastra a otro mapa. No cuentan para la XP (solo PJ y mercenarios de taberna). **Sin ordenes** (`CAR_trabar`): durante el ataque quedan `SetCommandable(FALSE)` salvo los 0,1 s del pulso, que les ordena; toda salida nueva que les de ordenes fuera del pulso tiene que llamar antes `CAR_trabar(area, FALSE)`.

**Guardias y enemigos de la carreta**: guardias cuerpo a cuerpo (mercenarios `partya`/`partyd`; arco se cambia por espada) y recuperan lo robado (uno por ladron); los enemigos humanos se llaman "Bandido"/"Bandida"; si OnBlocked dispara, `qst_car_bloq` los corre y reintenta la orden (`CARorden`).

**Frases de la carreta**: variantes al azar con `CAR_una`; `CAR_perseguidores` nombra al tipo (`CARtipo`); el jefe recibe nombre propio por raza (`CAR_nombreJefe`); el mercader (`CAR_dice`) anuncia pedido, oleadas, jefe, perdidas y avance; un guardia (`CAR_diceGuardia`) comenta el arreglo.

**Persuadir / enganar / intimidar** (12/2026): los textos de los botones y las respuestas salen de `QST_alAzar("a|b|c")` (qst_inc); una mision nueva con estas opciones debe traer variantes. Frases cortas (boton de 550 px).

**Carreta, sin comportamiento**: `CAR_sinComportamiento` repone cada pulso los scripts de evento de mercader y guardias y anota en el log ("tenia el script") lo que encontro; `RDOsinOrdenes` hace que `x2_def_onconv` y `nw_ch_ac4` ignoren las ordenes.

**Exito de la carreta**: arreglada, sin cosas sueltas ni cargadas y con al menos 3 oleadas; no hace falta matar a los enemigos (los que quedan desaparecen en la limpieza).

**Modo de prueba**: con `/prueba` encendido no se ofrece nada solo; cada disparador pregunta `QST_permitida(pc, desde, hasta)` y solo pasa el tipo pedido con `/quest`. Un disparador nuevo tiene que llamarla.

## Puertas abiertas en el camino (`rdo_ruta_inc`, 12/2026, sin probar en juego)
Al aceptar una misión (jefe, cacería, escolta, mensajero, tablón, rescate del mercenario) `RUTA_abrir(origen, destino, segundos)` marca cada área de la ruta (`RDOrutaHasta`), destraba y abre sus puertas. `sc_closedoor` y `sc_autolockdoor` cierran con `RUTA_cerrar`, que no hace nada en un área marcada: un script de autocierre nuevo debe usarla. Las puertas con llave obligatoria solo se abren si son el paso de la ruta. Al vencer (plazo + 10 min) y sin PJ en el área, vuelven a como estaban.
