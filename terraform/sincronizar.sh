#!/usr/bin/env bash
# Sincroniza la carpeta de contenido de tu PC con el disco de datos del servidor, por SSH y SCP.
# 1. Pregunta al servidor qué archivos tiene (ruta, tamaño y fecha).
# 2. Sube solo los que faltan o son distintos (tamaño o fecha), conservando la fecha (scp -p).
# 3. Borra del servidor los que ya no están en tu carpeta.
# Solo mira estas carpetas: nwn/hak, nwn/tlk y herramientas.
# Lo llama Terraform con las variables de entorno SYNC_IP, SYNC_CLAVE, SYNC_ORIGEN y SYNC_DESTINO.
set -euo pipefail

IP="$SYNC_IP"
CLAVE="$SYNC_CLAVE"
ORIGEN="${SYNC_ORIGEN%/}"
DESTINO="${SYNC_DESTINO%/}"
CARPETAS=(nwn/hak nwn/tlk herramientas)

OPC=(-i "$CLAVE" -o StrictHostKeyChecking=accept-new -o BatchMode=yes)
SRV="ubuntu@$IP"

# comillas simples para el shell remoto (escapando las que tenga el nombre)
citar() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# scp nuevo usa SFTP y no interpreta comillas; con -O vuelve al modo clásico, donde sí.
SCP_EXTRA=()
if ! scp -O 2>&1 | grep -qiE 'unknown option|illegal option'; then SCP_EXTRA=(-O); fi

declare -A LOCAL=() REMOTO=()

# --- archivos locales: ruta -> "tamaño|segundos" ---
cd "$ORIGEN"
existentes=()
for d in "${CARPETAS[@]}"; do [ -d "$d" ] && existentes+=("$d"); done
if [ "${#existentes[@]}" -gt 0 ]; then
    while IFS='|' read -r ruta tam fecha; do
        LOCAL["$ruta"]="$tam|${fecha%.*}"
    done < <(find "${existentes[@]}" -type f ! -name LEEME.txt -printf '%p|%s|%T@\n')
fi

# --- archivos en el servidor ---
listar="cd $(citar "$DESTINO") && for d in ${CARPETAS[*]}; do [ -d \$d ] && find \$d -type f -printf '%p|%s|%T@\n'; done; true"
salida=$(ssh "${OPC[@]}" "$SRV" "$listar")
while IFS='|' read -r ruta tam fecha; do
    [ -n "$ruta" ] && REMOTO["$ruta"]="$tam|${fecha%.*}"
done <<< "$salida"

# --- comparar ---
SUBIR=(); BORRAR=()
for r in "${!LOCAL[@]}"; do
    [ "${REMOTO[$r]:-}" = "${LOCAL[$r]}" ] || SUBIR+=("$r")
done
for r in "${!REMOTO[@]}"; do
    [ -n "${LOCAL[$r]:-}" ] || BORRAR+=("$r")
done
if [ "${#SUBIR[@]}" -gt 0 ]; then mapfile -t SUBIR < <(printf '%s\n' "${SUBIR[@]}" | sort); fi
if [ "${#BORRAR[@]}" -gt 0 ]; then mapfile -t BORRAR < <(printf '%s\n' "${BORRAR[@]}" | sort); fi

echo "Servidor: ${#REMOTO[@]} archivos. Tu carpeta: ${#LOCAL[@]}. Subir: ${#SUBIR[@]}. Borrar: ${#BORRAR[@]}."

# --- crear carpetas y subir ---
if [ "${#SUBIR[@]}" -gt 0 ]; then
    dirs=""
    for r in "${SUBIR[@]}"; do dirs+=" $(citar "$DESTINO/$(dirname "$r")")"; done
    ssh "${OPC[@]}" "$SRV" "mkdir -p$dirs"
    n=0
    for r in "${SUBIR[@]}"; do
        n=$((n + 1))
        echo "[$n/${#SUBIR[@]}] $r"
        scp "${OPC[@]}" "${SCP_EXTRA[@]}" -p -q "$ORIGEN/$r" "$SRV:$(citar "$DESTINO/$r")"
        case "$r" in herramientas/*) ssh "${OPC[@]}" "$SRV" "chmod +x $(citar "$DESTINO/$r")" ;; esac
    done
fi

# --- borrar lo que ya no está en tu carpeta ---
if [ "${#BORRAR[@]}" -gt 0 ]; then
    lista=""
    for r in "${BORRAR[@]}"; do echo "Borrando $r"; lista+=" $(citar "$r")"; done
    ssh "${OPC[@]}" "$SRV" "cd $(citar "$DESTINO") && rm -f$lista"
fi

echo "Sincronización terminada."
