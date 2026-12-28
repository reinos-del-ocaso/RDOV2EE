# (12/2026) Dote "Buscar huellas" (27152, conjuro 19623 -> script rdo_huellas): feat.2da, spells.2da, radial de las clases base y textos.
# La usa mezcla.py al final, sobre ./out. Tambien corrige un hak y un tlk ya armados:
#   python3 -I huellas.py hak_entrada tlk_entrada hak_salida tlk_salida
import re, struct, sys

DOTE, CONJURO, B0 = 27152, 19623, 16777216
NOMBRE = 'Buscar huellas'
TEXTO = ('Tipo de dote: especial\n\nBeneficio: te agachas 3 segundos y buscas huellas. Tiras Supervivencia contra la dificultad del terreno: es más fácil '
         'en la nieve o la arena que en la roca o la ciudad.\n\nSi aciertas, una ventana te dice hacia dónde están los grupos de criaturas de la zona. A los '
         'humanoides no los distingues; a las demás criaturas puedes reconocerlas con el Saber que corresponda: naturaleza, arcano, religión, planos o mazmorras. Si pasó otro jugador cerca, ves sus huellas en el '
         'suelo y hacia dónde van; con un buen resultado sabes también su tamaño, si iba en grupo y su raza.\n\nSin la dote Rastrear solo puedes seguir los '
         'rastros más fáciles (dificultad 10 o menos).\n\nTambién puedes escribir /huellas, o /huellas otro para seguir un rastro distinto.')
BASES = ('barb', 'bard', 'cler', 'druid', 'fight', 'monk', 'pal', 'rang', 'rog', 'sorc', 'swash', 'wiz')
CELDA = re.compile(r'"[^"]*"|\S+')

def _lineas(b):
    t = b.decode('cp1252')
    nl = '\r\n' if '\r\n' in t else '\n'
    return t.replace('\r\n', '\n').rstrip('\n').split('\n'), nl

def _fila(b, fila, modelo, cambios):
    """Pone la fila `fila` copiando `modelo` y cambiando las columnas dadas."""
    L, nl = _lineas(b)
    cab = [c.lower() for c in L[2].split()]
    idx = {int(CELDA.findall(l)[0]): i for i, l in enumerate(L) if i > 2 and l.strip()}
    c = CELDA.findall(L[idx[modelo]])
    c = c + ['****'] * (len(cab) + 1 - len(c))
    c[0] = str(fila)
    for k, v in cambios.items():
        c[cab.index(k) + 1] = v
    if fila in idx:
        L[idx[fila]] = ' '.join(c)
    else:
        assert fila == max(idx) + 1, (fila, max(idx))
        L.append(' '.join(c))
    return (nl.join(L) + nl).encode('cp1252')

def feat(b, nombre, desc):
    return _fila(b, DOTE, 27134, {'label': 'RDO_BUSCAR_HUELLAS', 'feat': str(nombre), 'description': str(desc), 'icon': 'ife_X1CrTrap',
                                  'spellid': str(CONJURO), 'constant': 'FEAT_RDO_BUSCAR_HUELLAS', 'targetself': '1'})

def spells(b, nombre, desc):
    return _fila(b, CONJURO, 19605, {'label': 'RDO_BUSCAR_HUELLAS', 'name': str(nombre), 'iconresref': 'ife_X1CrTrap', 'range': 'P', 'targettype': '0x01',
                                     'impactscript': 'rdo_huellas', 'spelldesc': str(desc), 'featid': str(DOTE)})

def clase(b):
    """Fila en la tabla de dotes de una clase base: nivel 1 y visible en el radial. Va primera (ver mezcla.py)."""
    L, nl = _lineas(b)
    cab = [c.lower() for c in L[2].split()]
    filas = [CELDA.findall(l) for l in L[3:] if l.strip()]
    k = cab.index('featindex') + 1
    filas = [f for f in filas if f[k] != str(DOTE)]
    n = ['****'] * (len(cab) + 1)
    for c, v in (('featlabel', 'RDO_BUSCAR_HUELLAS'), ('featindex', str(DOTE)), ('list', '3'), ('grantedonlevel', '1'), ('onmenu', '1')):
        n[cab.index(c) + 1] = v
    filas.insert(0, n)
    for i, f in enumerate(filas):
        f[0] = str(i)
    return (nl.join(L[:3] + [' '.join(f) for f in filas]) + nl).encode('cp1252')

def tlk(b, textos):
    """Agrega textos al final (o reusa los que ya estan). Devuelve (tlk, [strref])."""
    n, so = struct.unpack_from('<II', b, 12)
    ent = [b[20 + i * 40:60 + i * 40] for i in range(n)]
    datos = bytearray(b[so:])
    refs = []
    for t in textos:
        s = t.encode('cp1252')
        for i, e in enumerate(ent):
            of, sz = struct.unpack_from('<II', e, 28)
            if sz == len(s) and datos[of:of + sz] == s:
                break
        else:
            i = len(ent)
            ent.append(struct.pack('<I16sIIIIf', 1, b'', 0, 0, len(datos), len(s), 0.0))
            datos += s
        refs.append(B0 + i)
    return b[:12] + struct.pack('<II', len(ent), 20 + 40 * len(ent)) + b''.join(ent) + bytes(datos), refs

def hak(b, cambios):
    n, = struct.unpack_from('<I', b, 16)
    ok, ore = struct.unpack_from('<II', b, 24)
    tab, datos, hechos = [], bytearray(), set()
    for i in range(n):
        ref = b[ok + i * 24:ok + i * 24 + 16].rstrip(b'\0').decode('latin1').lower()
        tipo, = struct.unpack_from('<H', b, ok + i * 24 + 20)
        o, s = struct.unpack_from('<II', b, ore + i * 8)
        d = b[o:o + s]
        if tipo == 2017 and ref in cambios:
            d = cambios[ref](d); hechos.add(ref)
        tab.append((ore + 8 * n + len(datos), len(d)))
        datos += d
    assert hechos == set(cambios), set(cambios) - hechos
    return b[:ore] + b''.join(struct.pack('<II', *t) for t in tab) + bytes(datos)

def cambios(nombre, desc):
    c = {'feat': lambda d: feat(d, nombre, desc), 'spells': lambda d: spells(d, nombre, desc)}
    for x in BASES:
        c['cls_feat_' + x] = clase
    return c

if __name__ == '__main__':
    t, (r1, r2) = tlk(open(sys.argv[2], 'rb').read(), [NOMBRE, TEXTO])
    h = hak(open(sys.argv[1], 'rb').read(), cambios(r1, r2))
    open(sys.argv[3], 'wb').write(h); open(sys.argv[4], 'wb').write(t)
    print('strref', r1, r2)
