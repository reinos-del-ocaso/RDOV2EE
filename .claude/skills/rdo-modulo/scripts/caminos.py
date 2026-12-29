#!/usr/bin/env python3
"""Calcula a que ciudad lleva cada camino y lo guarda como variables del area (en su .git).

Variables: RDOciudad (benz, bro, tob, bria, trom, mror), RDOciudadRef (resref del area de la ciudad), RDOvecina (area vecina
por donde se va), RDOdist (mapas hasta ella) y RDOcobro (ciudad 1..8 de qst_msj_inc donde paga la carreta).
Volver a correrlo al cambiar transiciones, mapas de camino o las listas de ciudades:
    python3 -I .claude/skills/rdo-modulo/scripts/caminos.py          # escribe
    python3 -I .claude/skills/rdo-modulo/scripts/caminos.py --ver    # solo muestra
"""
import collections, glob, os, re, struct, sys

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'src')

def leer(p):
    d = open(p, 'rb').read()
    so, sn, fo, fn, lo, ln, fdo, fdn, fio, fin, lio, lin = struct.unpack_from('<12I', d, 8)
    lab = [d[lo + 16 * i:lo + 16 * i + 16] for i in range(ln)]
    def st(i):
        sid, off, c = struct.unpack_from('<3I', d, so + 12 * i)
        ix = [] if c == 0 else [off] if c == 1 else struct.unpack_from('<%dI' % c, d, fio + off)
        out = []
        for j in ix:
            t, l, v = struct.unpack_from('<3I', d, fo + 12 * j)
            if t in (6, 7, 9):
                v = d[fdo + v:fdo + v + 8]
            elif t in (10, 12, 13):
                n = struct.unpack_from('<I', d, fdo + v)[0]; v = d[fdo + v + 4:fdo + v + 4 + n]
            elif t == 11:
                n = d[fdo + v]; v = d[fdo + v + 1:fdo + v + 1 + n]
            elif t == 14:
                v = st(v)
            elif t == 15:
                n = struct.unpack_from('<I', d, lio + v)[0]; v = [st(s) for s in struct.unpack_from('<%dI' % n, d, lio + v + 4)]
            elif t > 8:
                raise ValueError('tipo GFF %d en %s' % (t, p))
            out.append([lab[l].rstrip(b'\0').decode('latin1'), t, v])
        return [sid, out]
    return d[:8], st(0)

def armar(cabecera, raiz):
    S, F, L, fd, fi, li = [], [], [], bytearray(), bytearray(), bytearray()
    def etiqueta(x):
        if x not in L:
            L.append(x)
        return L.index(x)
    def st(s):
        i = len(S); S.append(None); sid, campos = s; ix = []
        for nombre, t, v in campos:
            k = len(F); F.append(None); ix.append(k)
            if t in (6, 7, 9):
                dv = len(fd); fd.extend(v)
            elif t in (10, 12, 13):
                dv = len(fd); fd.extend(struct.pack('<I', len(v)) + v)
            elif t == 11:
                dv = len(fd); fd.extend(bytes([len(v)]) + v)
            elif t == 14:
                dv = st(v)
            elif t == 15:
                subs = [st(x) for x in v]; dv = len(li); li.extend(struct.pack('<I%dI' % len(subs), len(subs), *subs))
            else:
                dv = v
            F[k] = (t, etiqueta(nombre), dv)
        if len(ix) == 1:
            off = ix[0]
        else:
            off = len(fi); fi.extend(struct.pack('<%dI' % len(ix), *ix))
        S[i] = (sid, off, len(ix))
        return i
    st(raiz)
    so = 56; fo = so + 12 * len(S); lo = fo + 12 * len(F); fdo = lo + 16 * len(L); fio = fdo + len(fd); lio = fio + len(fi)
    return (cabecera + struct.pack('<12I', so, len(S), fo, len(F), lo, len(L), fdo, len(fd), fio, len(fi), lio, len(li))
            + b''.join(struct.pack('<3I', *x) for x in S) + b''.join(struct.pack('<3I', *x) for x in F)
            + b''.join(x.encode('latin1').ljust(16, b'\0') for x in L) + bytes(fd) + bytes(fi) + bytes(li))

def campo(s, nombre, defecto=None):
    for n, t, v in s[1]:
        if n == nombre:
            return v
    return defecto

def texto(v):
    return (v or b'').decode('cp1252', 'replace')

def nombre_loc(v):  # CExoLocString: primer idioma
    if not v or len(v) < 16:
        return ''
    n = struct.unpack_from('<I', v, 12)[0]
    return v[16:16 + n].decode('cp1252', 'replace')

def variables(git):
    return {texto(campo(x, 'Name')): campo(x, 'Value') for x in campo(git, 'VarTable', [])}

def poner(git, nuevas):
    tabla = None
    for x in git[1]:
        if x[0] == 'VarTable':
            tabla = x[2]
    if tabla is None:
        tabla = []
        git[1].append(['VarTable', 15, tabla])
    tabla[:] = [x for x in tabla if texto(campo(x, 'Name')) not in
                ('RDOciudad', 'RDOciudadRef', 'RDOvecina', 'RDOdist', 'RDOcobro')]
    for nombre, v in nuevas:
        tipo, valor = (1, ['Value', 5, v & 0xffffffff]) if isinstance(v, int) else (3, ['Value', 10, v.encode('cp1252')])
        tabla.append([0, [['Name', 10, nombre.encode()], ['Type', 4, tipo], valor]])

def nss(nombre):
    return open(os.path.join(SRC, nombre), 'rb').read().decode('cp1252')

def main():
    ver = '--ver' in sys.argv
    gits, areas = {}, {}
    for p in sorted(glob.glob(os.path.join(SRC, '*.git'))):
        ref = os.path.basename(p)[:-4]
        gits[ref] = leer(p)
        are = leer(p[:-4] + '.are')[1]
        areas[ref] = (texto(campo(are, 'Tag')), nombre_loc(campo(are, 'Name')))
    por_tag = {}
    for ref, (tag, _) in areas.items():
        por_tag.setdefault(tag, ref)

    # transiciones, igual que GetTransitionTarget: puertas y triggers con LinkedTo (a puerta = 1, a waypoint = 2)
    destinos = {1: {}, 2: {}}
    for ref, (_, git) in gits.items():
        for flag, lista in ((1, 'Door List'), (2, 'WaypointList')):
            for o in campo(git, lista, []):
                destinos[flag].setdefault(texto(campo(o, 'Tag')), ref)
    vecinas = collections.defaultdict(set)
    for ref, (_, git) in gits.items():
        for lista in ('Door List', 'TriggerList'):
            for o in campo(git, lista, []):
                flag, a = campo(o, 'LinkedToFlags', 0), texto(campo(o, 'LinkedTo'))
                b = destinos.get(flag, {}).get(a) if a else None
                if b and b != ref:
                    vecinas[ref].add(b)
                    vecinas[b].add(ref)

    vars_ = {r: variables(g) for r, (_, g) in gits.items()}
    paso = {r for r in gits if vars_[r].get('RDOcamino') or (vars_[r].get('Cr') or 0) in (0,) or areas[r][0] == 'Mror'}
    es_ruta = [r for r in gits if vars_[r].get('RDOcamino') or re.search('ruta|camino', areas[r][1], re.I)]

    ciudades = [(c, por_tag[t]) for c, t in re.findall(r'case \d+: return "(\w+):(\w+)";', nss('rdo_ciudad_inc.nss')) if t in por_tag]
    cobro = {int(n): set(l.strip('|').split('|')) for n, l in
             re.findall(r'case (\d): return "(\|[^"]+\|)";', nss('qst_msj_inc.nss').split('string QST_msjVecinas')[0])}

    def buscar(origen, filtro, maximo=30):
        """BFS: {area: (distancia, primera vecina)} desde origen."""
        vistos, cola = {origen: (0, None)}, collections.deque([origen])
        while cola:
            a = cola.popleft()
            d, primera = vistos[a]
            if d >= maximo:
                continue
            for b in sorted(vecinas[a]):
                if b not in vistos and (filtro is None or b in filtro):
                    vistos[b] = (d + 1, primera or b)
                    cola.append(b)
        return vistos

    cambiados, sin = 0, []
    for r in sorted(es_ruta):
        nuevas = []
        for filtro in (paso, None):  # primero solo por caminos y ciudades, como las patrullas
            v = buscar(r, filtro)
            hallada = None
            for c, ref in ciudades:  # en empate gana la primera de la lista
                if ref != r and ref in v and (hallada is None or v[ref][0] < v[hallada[1]][0]):
                    hallada = (c, ref)
            if hallada:
                c, ref = hallada
                nuevas = [('RDOciudad', c), ('RDOciudadRef', ref), ('RDOvecina', v[ref][1]), ('RDOdist', v[ref][0])]
                break
        v = buscar(r, None)
        cerca = sorted((v[a][0], n) for n, l in cobro.items() for a in l if a in v and a != r)
        if cerca:
            nuevas.append(('RDOcobro', cerca[0][1]))
        if not nuevas:
            sin.append(r)
            continue
        d = dict(nuevas)
        print('%-18s %-45s %-5s a %2s  por %-18s cobro %s' % (r, areas[r][1][:45], d.get('RDOciudad', '-'), d.get('RDOdist', '-'),
                                                              d.get('RDOvecina', '-'), d.get('RDOcobro', '-')))
        cabecera, git = gits[r]
        antes = armar(cabecera, git)
        poner(git, nuevas)
        despues = armar(cabecera, git)
        if antes != despues:
            cambiados += 1
            if not ver:
                open(os.path.join(SRC, r + '.git'), 'wb').write(despues)
    print('%d caminos, %d areas %s; sin ciudad alcanzable: %s' % (len(es_ruta), cambiados, 'a cambiar' if ver else 'escritas', sin or 'ninguna'))

main()
