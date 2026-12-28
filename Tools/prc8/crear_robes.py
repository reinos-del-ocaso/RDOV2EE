# Crea rdo_robes_fix.hak con las tunicas que faltan a caballo, volando y en los estilos de combate:
# copia el modelo del fenotipo 0 (o el 2, de cuerpo grande, si existe) y le cambia el supermodelo para que use las animaciones del fenotipo.
# No modifica ningun hak ni archivo del juego. Deja el resultado al lado de este archivo.
#   python3 crear_robes.py          crea el hak
#   python3 crear_robes.py fh       ademas deja sueltos en override_prueba_robes/ los de ese sexo+raza (mh, fh, me, fe...)
import os, re, struct, sys

HAKS = """rdo_2da_prc8 rdo_top_v1g rdo_phenos_v2 rdo_fly_v1 rdo_horses_v1 rdo_loads_v1 rdo_robes_v2
rdo_hands_v2 rdo_heads_v1 rdo_misc_v1 rdo_visup_2 rdo_visup_1 prc8_misc prc8_textures acpv40_rdo cep2_top_v22
cep2_add_sb_rdo cep2_core0 cep2_core1 cep2_core2 cep2_core3 cep2_core4 cep2_core5 cep2_core6 cep2_add_doors
nr_cfr nr_elf_int nr_goth_int nr_grcover nr_interiors nr_mountains nr_under nr_winter nr_woodswamp wsf10
wrm_scorche cep2_add_tiles dia_udrkspid2""".split()
HAKDIR = "/mnt/e/NeverwinterNights/NWN/hak"
JUEGO = "/mnt/e/SteamLibrary/steamapps/common/Neverwinter Nights"
FENOS = (3, 5, 13, 14, 15, 16, 17, 18, 19, 20, 21, 30, 31, 32, 33)
MDL = 2002
AQUI = os.path.dirname(os.path.abspath(__file__))
ROBE = re.compile(r"^p([mf][a-z])0_robe(\d+)$")

donde = {}                                   # nombre del modelo -> (archivo, inicio, tamano); el primero manda
archivos = {n.lower(): n for n in os.listdir(HAKDIR)}
for hak in HAKS:
    ruta = os.path.join(HAKDIR, archivos[hak + ".hak"])
    with open(ruta, "rb") as f:
        h = f.read(160)
        n = struct.unpack_from("<I", h, 16)[0]
        okeys, ores = struct.unpack_from("<II", h, 24)
        ancho = 16 if h[4:8] == b"V1.0" else 32
        f.seek(okeys); keys = f.read(n * (ancho + 8))
        f.seek(ores); res = f.read(n * 8)
    for i in range(n):
        p = i * (ancho + 8)
        if struct.unpack_from("<H", keys, p + ancho + 4)[0] == MDL:
            nombre = keys[p:p + ancho].split(b"\0")[0].decode("latin1").lower()
            donde.setdefault(nombre, (ruta,) + struct.unpack_from("<II", res, i * 8))
    print("leido", hak)

# juego base (nwn_base.key y sus .bif), con la menor prioridad
with open(os.path.join(JUEGO, "data", "nwn_base.key"), "rb") as f:
    key = f.read()
nbif, nkey, ofile, okey = struct.unpack_from("<IIII", key, 8)
bifs = []
for i in range(nbif):
    _, onom, lnom = struct.unpack_from("<IIH", key, ofile + i * 12)
    bifs.append(os.path.join(JUEGO, *key[onom:onom + lnom].rstrip(b"\0").decode().replace("\\", "/").split("/")))
tablas = {}
for i in range(nkey):
    p = okey + i * 22
    nombre = key[p:p + 16].split(b"\0")[0].decode("latin1").lower()
    tipo, rid = struct.unpack_from("<HI", key, p + 16)
    if tipo != MDL or nombre in donde:
        continue
    b = rid >> 20
    if b not in tablas:
        with open(bifs[b], "rb") as f:
            cab = f.read(20)
            cant, _, otab = struct.unpack_from("<III", cab, 8)
            f.seek(otab); tablas[b] = f.read(cant * 16)
    _, off, tam, _ = struct.unpack_from("<IIII", tablas[b], (rid & 0xFFFFF) * 16)
    donde[nombre] = (bifs[b], off, tam)
print("leido el juego base")

def leer(nombre):
    ruta, off, tam = donde[nombre]
    with open(ruta, "rb") as f:
        f.seek(off); return f.read(tam)

def cambiar(d, viejo, nuevo, superm):
    """Devuelve (supermodelo original, modelo con nombre y supermodelo nuevos)."""
    if d[:4] == b"\0\0\0\0":
        s = d[180:244].split(b"\0")[0].decode("latin1").lower()
        if superm is None:
            return s, None
        r = bytearray(d)
        r[20:84] = nuevo.encode().ljust(64, b"\0")
        r[180:244] = superm.encode().ljust(64, b"\0")
        return s, bytes(r)
    m = re.search(rb"(?im)^\s*setsupermodel\s+\S+\s+(\S+)", d)
    s = m.group(1).decode("latin1").lower() if m else ""
    if superm is None:
        return s, None
    r = re.sub(rb"(?im)^(\s*setsupermodel\s+)\S+(\s+)\S+", lambda x: x[1] + nuevo.encode() + x[2] + superm.encode(), d)
    r = re.sub(rb"(?im)^(\s*(?:newmodel|donemodel|beginmodelgeom|endmodelgeom)\s+)" + viejo.encode() + rb"\b",
               lambda x: x[1] + nuevo.encode(), r)
    return s, r

nuevos, propios, sin_esqueleto = [], set(), set()
for nombre in sorted(donde):
    m = ROBE.match(nombre)
    if not m:
        continue
    pre, num = m.group(1), m.group(2)
    for feno in FENOS:
        destino = "p%s%d_robe%s" % (pre, feno, num)
        if destino in donde:
            continue
        grande = "p%s2_robe%s" % (pre, num)
        fuente = grande if feno in (5, 14) and grande in donde else nombre
        datos = leer(fuente)
        s = cambiar(datos, fuente, destino, None)[0]
        if not re.match(r"^p[mf][a-z][02]$", s):        # supermodelo propio: no se toca
            propios.add(nombre); break
        superm = s[:-1] + str(feno)
        if superm not in donde:                      # ese cuerpo no existe en este fenotipo
            sin_esqueleto.add(superm); continue
        nuevos.append((destino, cambiar(datos, fuente, destino, superm)[1], pre))

total = sum(len(d) for _, d, _ in nuevos)
print("faltaban %d modelos (%.0f MB)" % (len(nuevos), total / 1e6))
print("con supermodelo propio, sin tocar:", len(propios))
print("esqueletos que no existen:", " ".join(sorted(sin_esqueleto)) or "ninguno")

if not nuevos:
    sys.exit()
n = len(nuevos)
okey = 160; ores = okey + n * 24; pos = ores + n * 8
with open(os.path.join(AQUI, "rdo_robes_fix.hak"), "wb") as f:
    f.write((b"HAK V1.0" + struct.pack("<IIIIIIIII", 0, 0, n, 160, okey, ores, 126, 1, 0xFFFFFFFF)).ljust(160, b"\0"))
    for i, (nombre, d, _) in enumerate(nuevos):
        f.write(nombre.encode().ljust(16, b"\0") + struct.pack("<IHH", i, MDL, 0))
    for _, d, _ in nuevos:
        f.write(struct.pack("<II", pos, len(d))); pos += len(d)
    for _, d, _ in nuevos:
        f.write(d)
print("creado rdo_robes_fix.hak")

if len(sys.argv) > 1:
    carpeta = os.path.join(AQUI, "override_prueba_robes"); os.makedirs(carpeta, exist_ok=True)
    c = 0
    for nombre, d, pre in nuevos:
        if pre == sys.argv[1].lower():
            open(os.path.join(carpeta, nombre + ".mdl"), "wb").write(d); c += 1
    print("para probar:", c, "modelos en override_prueba_robes")
