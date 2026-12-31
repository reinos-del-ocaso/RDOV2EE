# (12/2026) Propiedad de objeto "Arma inteligente" (itempropdef/itemprops fila 200, subtipos en iprp_rdoarma.2da, niveles 1-3).
# El módulo la agrega con ItemPropertyCustom(200, nivel). La usa mezcla.py al final, sobre ./out. También corrige un hak y un tlk ya armados:
#   python3 -I arma_intel.py hak_entrada tlk_entrada hak_salida tlk_salida
import importlib.util, os, struct, sys

_s = importlib.util.spec_from_file_location('huellas', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'huellas.py'))
hue = importlib.util.module_from_spec(_s); _s.loader.exec_module(hue)

FILA, SUBTIPOS = 200, 'iprp_rdoarma'
ARMAS = ('0_melee', '1_ranged', '2_thrown', '3_staves')
TEXTOS = ['Arma inteligente', 'Nivel 1', 'Nivel 2', 'Nivel 3',
          'El arma piensa, habla y ayuda por sí sola a quien la empuña. Solo se deja empuñar por quien tiene fama suficiente '
          '(nivel de fama 3, 5 y 10 según su nivel). Sus poderes crecen con la fama del portador.']

# Arma danzante: la fila 25 (Dancing_Scimitar) existe en el juego base sin efecto; solo cambia el texto y en qué armas entra
FILA_DANZA = 25
TEXTOS_DANZA = ['Arma danzante', 'Al usar su poder el arma se suelta y pelea sola durante 10 asaltos, con el ataque base de quien la soltó.']

def danza_def(b, r):
    return hue._fila(b, FILA_DANZA, FILA_DANZA, {'name': str(r[0]), 'subtyperesref': '****', 'cost': '0', 'costtableresref': '****',
                                                 'param1resref': '****', 'gamestrref': str(r[0]), 'description': str(r[1])})

def danza_props(b, r):
    return hue._fila(b, FILA_DANZA, FILA_DANZA, {'0_melee': '1', '3_staves': '1', 'stringref': str(r[0]), 'label': 'RDO_Arma_Danzante'})

def _fila(b, cambios):
    """Pone la fila FILA; las columnas que no se dan quedan en ****."""
    L, nl = hue._lineas(b)
    cab = [c.lower() for c in L[2].split()]
    idx = {int(hue.CELDA.findall(l)[0]): i for i, l in enumerate(L) if i > 2 and l.strip()}
    c = [str(FILA)] + ['****'] * len(cab)
    for k, v in cambios.items():
        c[cab.index(k) + 1] = v
    if FILA in idx:
        assert hue.CELDA.findall(L[idx[FILA]]) == c or 'RDO_Arma_Inteligente' in L[idx[FILA]], 'la fila %d ya está ocupada' % FILA
        L[idx[FILA]] = ' '.join(c)
    else:
        assert FILA == max(idx) + 1, (FILA, max(idx))
        L.append(' '.join(c))
    return (nl.join(L) + nl).encode('cp1252')

def itempropdef(b, r):
    return _fila(b, {'name': str(r[0]), 'label': 'RDO_Arma_Inteligente', 'subtyperesref': SUBTIPOS.upper(), 'cost': '0',
                     'gamestrref': str(r[0]), 'description': str(r[4])})

def itemprops(b, r):
    c = {col: '1' for col in ARMAS}
    c.update({'stringref': str(r[0]), 'label': 'RDO_Arma_Inteligente'})
    return _fila(b, c)

def subtipos(r):
    filas = ['0 **** ****'] + ['%d %d Nivel_%d' % (n, r[n], n) for n in (1, 2, 3)]
    return ('\r\n'.join(['2DA V2.0', '', '    Name Label'] + filas) + '\r\n').encode('cp1252')

def agregar_2da(b, resref, datos):
    """Agrega (o reemplaza) un 2da en un hak ERF V1.0 y lo vuelve a armar."""
    idiomas, tloc, n, oloc, ok, ore = struct.unpack_from('<6I', b, 8)
    res = []
    for i in range(n):
        k = b[ok + i * 24:ok + i * 24 + 24]
        o, s = struct.unpack_from('<II', b, ore + i * 8)
        res.append([k[:16].rstrip(b'\0').decode('latin1').lower(), struct.unpack_from('<H', k, 20)[0], k[:16], b[o:o + s]])
    for r in res:
        if r[0] == resref and r[1] == 2017:
            r[3] = datos
            break
    else:
        res.append([resref, 2017, resref.encode().ljust(16, b'\0'), datos])
    loc = b[oloc:oloc + tloc]
    n = len(res)
    nloc = 160
    nk = nloc + len(loc)
    nre = nk + 24 * n
    pos = nre + 8 * n
    claves, lista, cuerpo = [], [], bytearray()
    for i, (_, tipo, crudo, d) in enumerate(res):
        claves.append(crudo + struct.pack('<IHH', i, tipo, 0))
        lista.append(struct.pack('<II', pos + len(cuerpo), len(d)))
        cuerpo += d
    cab = b[:8] + struct.pack('<6I', idiomas, len(loc), n, nloc, nk, nre) + b[32:160]
    return cab + loc + b''.join(claves) + b''.join(lista) + bytes(cuerpo)

if __name__ == '__main__':
    t, r = hue.tlk(open(sys.argv[2], 'rb').read(), TEXTOS + TEXTOS_DANZA)
    d = r[len(TEXTOS):]
    h = hue.hak(open(sys.argv[1], 'rb').read(), {'itempropdef': lambda x: danza_def(itempropdef(x, r), d),
                                                 'itemprops': lambda x: danza_props(itemprops(x, r), d)})
    h = agregar_2da(h, SUBTIPOS, subtipos(r))
    open(sys.argv[3], 'wb').write(h); open(sys.argv[4], 'wb').write(t)
    print('strref', r)
