#!/usr/bin/env bash
# Arma el .mod con todos los archivos del módulo más los .ncs recién compilados.
set -euo pipefail

SRC="${MODULE_SRC:-src}"
OUT="${BUILD_DIR:-build}"
ERF="${ERF:-Tools/nwn_erf}"
MODULE_NAME="${MODULE_NAME:-RDO}"
ERF_ARGS="${ERF_ARGS:--c -e MOD --quiet}"

chmod +x "$ERF"
STAGE="$OUT/mod"
# Tienen que estar las listas de todas las partes y cada .ncs que anotan (ver compilar.sh). Si falta
# algo, el módulo llevaría el .ncs viejo de src: mejor no armarlo.
PARTES="${PARTES:-1}"
for ((i = 0; i < PARTES; i++)); do
    lista="$OUT/ncs/lista-$i.txt"
    [ -s "$lista" ] || { echo "::error::Falta la parte $i de la compilación"; exit 1; }
done
declare -A HAY=()
for f in "$OUT"/ncs/*.ncs; do n=${f##*/}; n=${n%.ncs}; HAY["${n,,}"]=1; done
faltan=0
while IFS= read -r n; do
    [ -n "${HAY[$n]:-}" ] || { echo "Falta el compilado de $n"; faltan=$((faltan + 1)); }
done < <(cat "$OUT"/ncs/lista-*.txt)
[ "$faltan" -eq 0 ] || { echo "::error::Faltan $faltan scripts compilados"; exit 1; }
echo "Compilados nuevos: ${#HAY[@]}"

rm -rf "$STAGE"
mkdir -p "$STAGE"

# Todo se copia con el nombre en minúsculas: NWN no distingue mayúsculas y nwn_erf rechaza
# dos archivos que solo difieren en eso (por ejemplo un .ncs viejo "acp_s35_MA_shoto" y el nuevo).
# Primero src y después los .ncs nuevos, que pisan a los viejos.
# (en un solo proceso: lanzar tr y cp por cada uno de los ~25.000 archivos tardaba minutos)
python3 -I - "$SRC" "$OUT/ncs" "$STAGE" <<'PY'
import os, shutil, sys
src, ncs, destino = sys.argv[1:]
for carpeta, extension in ((src, ""), (ncs, ".ncs")):
    for nombre in sorted(os.listdir(carpeta)):
        ruta = os.path.join(carpeta, nombre)
        if nombre.endswith(extension) and os.path.isfile(ruta):
            shutil.copyfile(ruta, os.path.join(destino, nombre.lower()))
PY

echo "Archivos copiados a los $SECONDS s"
rm -f "$OUT/$MODULE_NAME.mod"
# shellcheck disable=SC2086
"$ERF" $ERF_ARGS -f "$OUT/$MODULE_NAME.mod" "$STAGE"

echo "Módulo: $OUT/$MODULE_NAME.mod ($(du -h "$OUT/$MODULE_NAME.mod" | cut -f1), $(ls "$STAGE" | wc -l) archivos)"
