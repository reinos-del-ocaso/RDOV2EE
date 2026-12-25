#!/usr/bin/env bash
# Compila todos los scripts del módulo y falla si alguno no compila.
# Un script "falla" si tiene main o StartingConditional y no se generó su .ncs.
# Los scripts listados en Tools/compile_ignore.txt (nombres o patrones, por ejemplo prc_*) pueden
# fallar sin romper la acción: sirve para los errores conocidos de PRC.
set -euo pipefail
export LC_ALL=C

SRC="${MODULE_SRC:-src}"
OUT="${BUILD_DIR:-build}"
COMPILER="${COMPILER:-Tools/nwn_script_comp}"
INCLUDE_DIRS="${INCLUDE_DIRS:-Tools/include}"   # solo si no hay NWN_ROOT: nwscript.nss e includes base
IGNORE_FILE="${IGNORE_FILE:-Tools/compile_ignore.txt}"
chmod +x "$COMPILER"

USUARIO_VACIO="$(mktemp -d)"
if [ -n "${NWN_ROOT:-}" ] && [ -d "$NWN_ROOT/data" ]; then
    # Con el juego instalado (la imagen del servidor en GitHub): nwscript.nss y los scripts base
    # salen de sus datos.
    echo "Usando los datos del juego en $NWN_ROOT"
    COMPILER_ARGS="${COMPILER_ARGS:---root $NWN_ROOT --userdirectory $USUARIO_VACIO --dirs ${SRC} -y --max-include-depth=32}"
else
    # Sin el juego: una instalación vacía, con nwscript.nss y los includes base en INCLUDE_DIRS.
    mkdir -p "$USUARIO_VACIO/data" "$USUARIO_VACIO/ovr" "$USUARIO_VACIO/lang/en/data"
    COMPILER_ARGS="${COMPILER_ARGS:---root $USUARIO_VACIO --userdirectory $USUARIO_VACIO --no-keys --dirs ${SRC},${INCLUDE_DIRS} -y --max-include-depth=32}"
fi
rm -rf "$OUT/ncs"
mkdir -p "$OUT/ncs"
LOG="$OUT/compilacion.log"

# scripts compilables: los que tienen main o StartingConditional
mapfile -t SCRIPTS < <(grep -l -i -E '(void[[:space:]]+main|int[[:space:]]+StartingConditional)[[:space:]]*\(' "$SRC"/*.nss || true)
# En GitHub se reparte entre varias máquinas: esta compila uno de cada PARTES, empezando en PARTE (desde 0)
PARTES="${PARTES:-1}"
PARTE="${PARTE:-0}"
if [ "$PARTES" -gt 1 ]; then
    mapfile -t SCRIPTS < <(printf '%s\n' "${SCRIPTS[@]}" | awk -v n="$PARTES" -v i="$PARTE" '(NR-1)%n==i')
fi
echo "Scripts a compilar: ${#SCRIPTS[@]} (parte $PARTE de $PARTES)"
if [ "${#SCRIPTS[@]}" -eq 0 ]; then
    echo "No se encontraron scripts en $SRC"; exit 1
fi

# compilar todo de una vez; los errores se revisan después, por los .ncs que faltan
# shellcheck disable=SC2086
"$COMPILER" $COMPILER_ARGS -d "$OUT/ncs" -c "${SCRIPTS[@]}" > "$LOG" 2>&1 || true

# .ncs generados (en minúsculas, para comparar sin importar mayúsculas)
declare -A GENERADOS=()
for f in "$OUT"/ncs/*.ncs; do
    [ -e "$f" ] || continue
    n=$(basename "$f" .ncs); GENERADOS["${n,,}"]=1
done

if [ "${#GENERADOS[@]}" -eq 0 ]; then
    echo "::error::El compilador no generó ningún .ncs"; tail -20 "$LOG"; exit 1
fi

# scripts que el compilador marcó con error (líneas "E ... src/nombre.nss:").
# Los que no generan .ncs y no tienen error son includes sin main real (el compilador los saltea).
declare -A CON_ERROR=()
while IFS= read -r n; do CON_ERROR["${n,,}"]=1; done < <(grep -E '^E ' "$LOG" | grep -o -E '[^/ ]+\.nss:' | sed 's/\.nss://' || true)

# patrones a ignorar
IGNORAR=()
if [ -f "$IGNORE_FILE" ]; then
    while IFS= read -r linea; do
        linea="${linea%%#*}"; linea="$(echo "$linea" | tr -d '[:space:]')"
        [ -n "$linea" ] && IGNORAR+=("${linea,,}")
    done < "$IGNORE_FILE"
fi

FALLARON=(); IGNORADOS=0
for s in "${SCRIPTS[@]}"; do
    n=$(basename "$s" .nss); n="${n,,}"
    [ -n "${GENERADOS[$n]:-}" ] && continue
    [ -z "${CON_ERROR[$n]:-}" ] && continue   # salteado: include sin punto de entrada
    ignorado=0
    for p in "${IGNORAR[@]}"; do
        # shellcheck disable=SC2053
        if [[ "$n" == $p ]]; then ignorado=1; break; fi
    done
    if [ "$ignorado" -eq 1 ]; then IGNORADOS=$((IGNORADOS + 1)); else FALLARON+=("$n"); fi
done

echo "Compilados: ${#GENERADOS[@]}  Fallos ignorados: $IGNORADOS  Fallos: ${#FALLARON[@]}"
if [ "${#FALLARON[@]}" -gt 0 ]; then
    echo "::error::No compilaron ${#FALLARON[@]} scripts: ${FALLARON[*]}"
    echo "----- errores del compilador -----"
    grep -E '^(E|F) ' "$LOG" | head -n 200 || tail -n 200 "$LOG"
    exit 1
fi

# lista de lo compilado: empaquetar.sh comprueba que estén todos, para no meter nunca un .ncs viejo del repo
printf '%s\n' "${!GENERADOS[@]}" > "$OUT/ncs/lista-$PARTE.txt"
