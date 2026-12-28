# (12/2026) Habilidades de clase segun D&D 3.5 (decidido con el responsable; Sanar queda como regla de la casa).
# La usa ajustes.py sobre ./out. Tambien corrige un hak ya armado:
#   python3 -I habilidades.py entrada.hak salida.hak
import re, struct, sys

ID = {'Equilibrio': 28, 'Saltar': 27, 'Interpretar': 11, 'Disfrazarse': 31, 'Escapismo': 32, 'JuegoDeManos': 42, 'UsarCuerda': 41,
      'Descifrar': 30, 'UsarObjetoMagico': 19, 'FabricarTrampas': 22, 'FabricarArmaduras': 25, 'FabricarArmas': 26, 'Escuchar': 6,
      'Enganar': 23, 'Profesion': 35, 'DetectarIntenciones': 37, 'Nadar': 40, 'Trepar': 29}
SABERES = list(range(43, 53))
RARO = ['Equilibrio', 'Interpretar', 'Disfrazarse', 'Escapismo', 'JuegoDeManos', 'UsarCuerda']  # grupo de bardo que tenian varias tablas

# tabla: (dejan de ser de clase, pasan a ser de clase)
CAMBIOS = {
    'cls_skill_sorc':   (RARO + ['Saltar', 'Descifrar'], []),
    'cls_skill_wiz':    (RARO + ['Saltar'], []),
    'cls_skill_cler':   (['UsarObjetoMagico'], ['FabricarTrampas', 'FabricarArmaduras', 'FabricarArmas']),
    'cls_skill_bard':   ([], ['Escuchar']),
    'cls_skill_eldkni': (['Equilibrio', 'Escapismo'], []),
    'cls_skill_redwiz': ([], ['Enganar', 'Profesion'] + SABERES),
    'cls_skill_swash':  ([], ['DetectarIntenciones', 'Escapismo', 'Profesion', 'Nadar', 'Trepar', 'UsarCuerda']),
    'cls_skill_shadow': ([], ['Enganar']),
    'cls_skill_duel':   ([], ['Saltar']),
    'cls_skill_mystic': ([], ['FabricarTrampas']),
    # prestigio de otros libros: solo se quita el grupo raro
    'cls_skill_warpr':  (RARO + ['Saltar', 'Descifrar'], []),
    'cls_skill_spells': (RARO, []),
    'cls_skill_tempst': (RARO + ['Descifrar'], []),
    'cls_skill_thaykt': (RARO + ['Descifrar'], []),
}
PUNTOS = {7: 6}  # classes.2da SkillPointBase: explorador 6
SIN_CRUZADA = {19}  # Usar Objeto Magico: quien no la tiene de clase no la tiene en su tabla
ETIQUETA = {23: 'Bluff', 35: 'Profesion', 37: 'DetectarIntenciones', 32: 'Escapista', 40: 'Swim', 29: 'Trepar', 41: 'UsarCuerda', 27: 'Jump',
            22: 'CraftTrap', 25: 'CraftArmor', 26: 'CraftWeapon', 6: 'Listen', 43: 'LoreArcana', 44: 'LoreArchitecture', 45: 'LoreDungeon',
            46: 'LoreGeography', 47: 'LoreHistory', 48: 'LoreLocal', 49: 'LoreNature', 50: 'LoreNobility', 51: 'LoreReligion', 52: 'LorePlanes'}

def _lineas(b):
    t = b.decode('cp1252')
    nl = '\r\n' if '\r\n' in t else '\n'
    return t.replace('\r\n', '\n').rstrip('\n').split('\n'), nl

def tabla(nombre, b):
    """Devuelve la tabla cls_skill_* corregida (bytes)."""
    quita, pone = [[ID.get(x, x) for x in l] for l in CAMBIOS[nombre]]
    L, nl = _lineas(b)
    h = next(i for i in range(1, len(L)) if 'skillindex' in L[i].lower())
    cab = [c.lower() for c in L[h].split()]
    ci, cc = cab.index('skillindex') + 1, cab.index('classskill') + 1
    filas = [re.findall(r'"[^"]*"|\S+', l) for l in L[h + 1:] if l.strip()]
    vistos, sale = set(), []
    for f in filas:
        s = int(f[ci]) if f[ci].isdigit() else -1
        vistos.add(s)
        if s in quita:
            if s in SIN_CRUZADA:
                continue
            f[cc] = '0'
        elif s in pone:
            f[cc] = '1'
        sale.append(f)
    for s in pone:
        if s not in vistos:
            f = ['0'] * (len(cab) + 1)
            f[1], f[ci], f[cc] = ETIQUETA[s], str(s), '1'
            sale.append(f)
    for i, f in enumerate(sale):
        f[0] = str(i)
    return (nl.join(L[:h + 1] + [' '.join(f) for f in sale]) + nl).encode('cp1252')

def clases(b):
    L, nl = _lineas(b)
    h = next(i for i in range(1, len(L)) if 'skillpointbase' in L[i].lower())
    c = [x.lower() for x in L[h].split()].index('skillpointbase') + 1
    for j in range(h + 1, len(L)):
        p = re.findall(r'"[^"]*"|\S+|\s+', L[j])
        k = [i for i, x in enumerate(p) if not x.isspace()]
        if len(k) > c and p[k[0]].isdigit() and int(p[k[0]]) in PUNTOS:
            p[k[c]] = str(PUNTOS[int(p[k[0]])])
            L[j] = ''.join(p)
    return (nl.join(L) + nl).encode('cp1252')

def hak(entrada, salida):
    b = open(entrada, 'rb').read()
    n, = struct.unpack_from('<I', b, 16)
    ok, ore = struct.unpack_from('<II', b, 24)
    cuerpo, tab, hechos = bytearray(b[:ore]), [], set()
    base = ore + 8 * n
    datos = bytearray()
    for i in range(n):
        ref = b[ok + i * 24:ok + i * 24 + 16].rstrip(b'\0').decode('latin1').lower()
        tipo, = struct.unpack_from('<H', b, ok + i * 24 + 20)
        o, s = struct.unpack_from('<II', b, ore + i * 8)
        d = b[o:o + s]
        if tipo == 2017 and ref in CAMBIOS:
            d = tabla(ref, d); hechos.add(ref)
        elif tipo == 2017 and ref == 'classes':
            d = clases(d); hechos.add(ref)
        tab.append((base + len(datos), len(d)))
        datos += d
    assert hechos == set(CAMBIOS) | {'classes'}, set(CAMBIOS) - hechos
    open(salida, 'wb').write(bytes(cuerpo) + b''.join(struct.pack('<II', *t) for t in tab) + bytes(datos))

if __name__ == '__main__':
    hak(sys.argv[1], sys.argv[2])
