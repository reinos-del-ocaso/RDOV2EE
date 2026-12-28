#!/usr/bin/env python3
"""Descripciones de Convocar criatura I-IX (12/2026): dicen lo que hacen hoy los scripts (nw_s0_summon).
Uso: python3 -I convocar.py entrada.hak entrada.tlk salida.hak salida.tlk
Agrega los textos al final del tlk propio y apunta SpellDesc de spells.2da (filas 174-182 y 3189-3200)."""
import re, struct, sys

ROMANOS = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX']
CLASES = {1: ['Bardo', 'Clérigo', 'Druida', 'Explorador', 'Hechicero / Mago'],
          4: ['Bardo', 'Clérigo', 'Druida', 'Explorador', 'Hechicero / Mago'],
          5: ['Bardo', 'Clérigo', 'Druida', 'Hechicero / Mago'],
          7: ['Clérigo', 'Druida', 'Hechicero / Mago']}
# filas de spells.2da -> nivel del conjuro
FILAS = {174: 1, 175: 2, 176: 3, 177: 4, 179: 5, 180: 6, 181: 7, 182: 8, 178: 9}
for n in (7, 8, 9):
    for k in range(4):
        FILAS[3189 + (n - 7) * 4 + k] = n


def texto(n):
    clases = CLASES[max(k for k in CLASES if k <= n)]
    t = ('Nivel de lanzador: ' + ', '.join('%s %d' % (c, n) for c in clases) +
         '\nNivel innato: %d\nEscuela: Conjuración\nComponentes: Verbal, Somático\nAlcance: Corto'
         '\nÁrea de efecto / Objetivo: Punto\nDuración: 10 asaltos + 1 asalto por nivel de lanzador'
         '\nTiro de salvación: Ninguno\nResistencia a conjuros: No\n\n' % n)
    t += ('Convocas la criatura que hayas elegido para Convocar criatura %s en el Configurador de Summons '
          '(un objeto de tu inventario). Míralo antes de lanzar: si no elegiste nada, no aparece ninguna criatura.' % ROMANOS[n - 1])
    if n > 1:
        t += (' En vez de una criatura de este nivel, puedes elegir allí de 2 a 5 (1d4+1) de un nivel inferior.')
        if n == 9:
            t += ' Los aliados naturales de nivel IX son siempre una sola criatura.'
    t += ('\n\nLos druidas y exploradores eligen aliados naturales. El bien puede pedir criaturas celestiales, '
          'el mal infernales y los neutrales ambas. Con el dominio Animal el Configurador ofrece además las del nivel siguiente.'
          if n < 9 else '\n\nLos druidas y exploradores eligen aliados naturales.')
    t += ('\n\nFoco en la escuela de Conjuración: +10 asaltos de duración.'
          '\nFoco mayor en Conjuración: +10 asaltos más.'
          '\nExtender conjuro duplica toda la duración.'
          '\nAumentar convocación: las criaturas ganan +4 a Fuerza y Constitución.')
    return t


def tlk_agregar(d, textos):
    n, so = struct.unpack_from('<II', d, 12)
    entradas, datos = bytearray(d[20:20 + 40 * n]), bytearray(d[so:])
    refs = []
    for t in textos:
        b = t.encode('cp1252')
        refs.append(16777216 + n + len(refs))
        entradas += struct.pack('<I16sIIIIf', 1, b'', 0, 0, len(datos), len(b), 0.0)
        datos += b
    total = n + len(textos)
    cab = d[:12] + struct.pack('<II', total, 20 + 40 * total)
    return cab + bytes(entradas) + bytes(datos), refs


def hak_cambiar(d, refs):
    d = bytearray(d)
    n = struct.unpack_from('<I', d, 16)[0]
    ko, ro = struct.unpack_from('<II', d, 24)
    for i in range(n):
        nombre, rid, tipo = struct.unpack_from('<16sIH', d, ko + 24 * i)
        if nombre.rstrip(b'\0').lower() == b'spells' and tipo == 2017:
            break
    else:
        raise SystemExit('no hay spells.2da en el hak')
    off, tam = struct.unpack_from('<II', d, ro + 8 * rid)
    lineas = bytes(d[off:off + tam]).split(b'\n')
    cols = lineas[2].split()
    col = cols.index(b'SpellDesc') + 1  # +1 por el numero de fila
    hechas = 0
    for j in range(3, len(lineas)):
        partes = list(re.finditer(rb'"[^"]*"|\S+', lineas[j]))
        if not partes or not partes[0].group().isdigit():
            continue
        fila = int(partes[0].group())
        if fila not in FILAS:
            continue
        a, z = partes[col].span()
        lineas[j] = lineas[j][:a] + str(refs[FILAS[fila] - 1]).encode() + lineas[j][z:]
        hechas += 1
    assert hechas == len(FILAS), hechas
    nuevo = b'\n'.join(lineas)
    # reescribir los datos sin dejar la copia vieja dentro del hak
    res = [struct.unpack_from('<II', d, ro + 8 * i) for i in range(n)]
    inicio = min(o for o, t in res)
    salida = bytearray(d[:inicio])
    for i in sorted(range(n), key=lambda i: res[i][0]):
        o, t = res[i]
        datos = nuevo if i == rid else d[o:o + t]
        struct.pack_into('<II', salida, ro + 8 * i, len(salida), len(datos))
        salida += datos
    return bytes(salida)


if __name__ == '__main__':
    hak_in, tlk_in, hak_out, tlk_out = sys.argv[1:5]
    tlk, refs = tlk_agregar(open(tlk_in, 'rb').read(), [texto(n) for n in range(1, 10)])
    hak = hak_cambiar(open(hak_in, 'rb').read(), refs)
    open(tlk_out, 'wb').write(tlk)
    open(hak_out, 'wb').write(hak)
    print('textos', refs[0], '-', refs[-1])
