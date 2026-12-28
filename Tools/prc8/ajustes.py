# Ajustes finales sobre ./out (los ejecuta mezcla.py antes de terminar)
import glob, os, re

def _leer(p):
    return open(p, 'rb').read().decode('cp1252').split('\n')

def _guardar(p, lineas):
    open(p, 'wb').write('\n'.join(lineas).encode('cp1252'))

def _celdas(l):
    return re.findall(r'"[^"]*"|\S+|\s+', l)

def _editar(p, fn):
    """fn(numero_de_fila, dict) -> dict con las celdas a cambiar"""
    L = _leer(p)
    cab = [c.lower() for c in L[2].split()]
    for j in range(3, len(L)):
        c = _celdas(L[j])
        pos = [k for k, x in enumerate(c) if not x.isspace()]
        if len(pos) < 2 or not c[pos[0]].isdigit():
            continue
        fila = {n: c[pos[i + 1]] for i, n in enumerate(cab) if i + 1 < len(pos)}
        cambios = fn(int(c[pos[0]]), fila)
        for n, v in cambios.items():
            c[pos[cab.index(n) + 1]] = v
        if cambios:
            L[j] = ''.join(c)
    _guardar(p, L)

# 0) Columnas con texto que la mezcla dejaba apuntando a la numeracion de PRC8.
# ref8 agrega los textos al final del TLK: lo que ya existia no cambia de numero.
_COLS = ('hint', 'crafteddescription', 'gamestring', 'short', 'baseitemstatref')
for _p in sorted(glob.glob('out/*.2da')):
    _t = T_('p8', os.path.basename(_p)[:-4])
    if not _t:
        continue
    def _fix(i, f, t=_t):
        orig = t.rows.get(i, {})
        r = {}
        for c in _COLS:
            v = f.get(c, '')
            if v.isdigit() and int(v) >= B0 and orig.get(c) == v:
                n = ref8(v)
                if n != v:
                    r[c] = n
        return r
    _editar(_p, _fix)
wtlk('rdo_v1_prc8.tlk', rdo_head, newtlk)

# 1) Circulo magico (caos, mal, bien, ley): sus scripts estan deshabilitados, que no se puedan elegir
_CIRCULOS = {'103', '104', '105', '106'}
_CLASES = ('bard', 'cleric', 'druid', 'paladin', 'ranger', 'wiz_sorc')
_editar('out/spells.2da', lambda i, f: {c: '****' for c in _CLASES if str(i) in _CIRCULOS and f.get(c, '****') != '****'})
for _p in glob.glob('out/cls_spell_*.2da'):
    _editar(_p, lambda i, f: {'level': '****'} if f.get('realspellid') in _CIRCULOS and f.get('level', '****') != '****' else {})
# dominios Mal y Bien: su conjuro de nivel 3 era un circulo (se cambia por Animar muertos y Rezo)
_SUPLENTE = {'105': '2', '104': '133'}
_editar('out/domains.2da', lambda i, f: {'level_3': _SUPLENTE[f['level_3']]} if f.get('level_3') in _SUPLENTE else {})

# 2) Consejos de carga: fuera los de PRC8 (en ingles); las filas se renumeran
_L = _leer('out/loadhints.2da')
_filas = [l for l in _L[3:] if l.strip() and not re.match(r'\s*\d+\s+PRC', l)]
_L = _L[:3] + [re.sub(r'^(\s*)\d+', lambda m, n=n: m.group(1) + str(n), l) for n, l in enumerate(_filas)] + ['']
_guardar('out/loadhints.2da', _L)

# 3) La lanza (fila 58) se usa con una mano y escudo: sin empunadura de asta, como en PRC8
_editar('out/baseitems.2da', lambda i, f: {'weaponwield': '****'} if i == 58 else {})

# 4) Habilidades de clase segun 3.5 (ver habilidades.py)
import importlib.util as _iu
_sp = _iu.spec_from_file_location('habilidades', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'habilidades.py'))
_hab = _iu.module_from_spec(_sp); _sp.loader.exec_module(_hab)
for _n in _hab.CAMBIOS:
    _b = open('out/%s.2da' % _n, 'rb').read()
    open('out/%s.2da' % _n, 'wb').write(_hab.tabla(_n, _b))
_b = open('out/classes.2da', 'rb').read()
open('out/classes.2da', 'wb').write(_hab.clases(_b))
