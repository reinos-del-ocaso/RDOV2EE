#!/bin/sh
# Lo ejecuta el entrypoint de nginx al arrancar (carpeta /docker-entrypoint.d).
# Deja corriendo en segundo plano un ciclo que, cada INTERVALO segundos, calcula una huella
# propia de los hak y tlk (nombre, tamaño y fecha de cada archivo). Si la huella cambió,
# regenera el repositorio NWSync con nwn_nwsync_write en la carpeta que sirve nginx.
HAK_DIRS="${HAK_DIRS:-/nwn/home/hak /nwn/home/tlk}"
MODULO="/nwn/home/modules/${MODULE_NAME:-RDO}.mod"
SALIDA=/usr/share/nginx/html
ESTADO="$SALIDA/.huella_haks"
NWSYNC_WRITE="${NWSYNC_WRITE:-/herramientas/nwn_nwsync_write}"
INTERVALO="${INTERVALO:-300}"
DESCRIPCION="${DESCRIPCION:-Reinos del Ocaso}"

(
  while true; do
    if [ -f "$MODULO" ]; then
      HUELLA=$(find $HAK_DIRS -type f -printf '%P %s %T@\n' 2>/dev/null | sort | sha256sum | cut -d' ' -f1)
      if [ "$HUELLA" != "$(cat "$ESTADO" 2>/dev/null)" ]; then
        echo "nwsync: cambiaron los hak o tlk, regenerando"
        # la descripción va aparte para que sus espacios no partan los argumentos
        # shellcheck disable=SC2086
        if "$NWSYNC_WRITE" --description "$DESCRIPCION" $NWSYNC_ARGS "$SALIDA" "$MODULO"; then
          echo "$HUELLA" > "$ESTADO"
          echo "nwsync: listo, manifiesto $(cat "$SALIDA/latest" 2>/dev/null)"
        else
          echo "nwsync: fallo nwn_nwsync_write, se reintenta en el próximo ciclo"
        fi
      fi
    fi
    # mientras no haya repositorio generado (todavía no bajó el .mod o falló), revisar seguido
    if [ -f "$SALIDA/latest" ]; then sleep "$INTERVALO"; else sleep 30; fi
  done
) &
