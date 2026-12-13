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
rm -rf "$STAGE"
mkdir -p "$STAGE"

cp "$SRC"/* "$STAGE"/
cp "$OUT"/ncs/*.ncs "$STAGE"/      # pisa los .ncs viejos del repo (quedan solo si un script no compiló)

rm -f "$OUT/$MODULE_NAME.mod"
# shellcheck disable=SC2086
"$ERF" $ERF_ARGS -f "$OUT/$MODULE_NAME.mod" "$STAGE"

echo "Módulo: $OUT/$MODULE_NAME.mod ($(du -h "$OUT/$MODULE_NAME.mod" | cut -f1), $(ls "$STAGE" | wc -l) archivos)"
