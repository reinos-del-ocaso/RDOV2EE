#!/bin/bash
# Prepara el servidor: firewall, disco de datos, Docker y carpetas.
# Lo sube y lo ejecuta Terraform por SSH (terraform_data.instalar_servidor). Se puede correr
# las veces que haga falta: no repite lo que ya está hecho y nunca formatea un disco con datos.
# Uso: sudo bash instalar.sh <punto_montaje> <puerto_nwn> <puerto_nwsync>
set -euo pipefail

MONTAJE="${1:-/srv/nwn}"
PUERTO_NWN="${2:-5121}"
PUERTO_NWSYNC="${3:-80}"
DISCO=/dev/oracleoci/oraclevdb   # ruta fija del disco de datos (ver oci_core_volume_attachment.datos)

echo "== Firewall"
# El firewall interno de las imágenes de Ubuntu de Oracle bloquea todo salvo SSH.
iptables -C INPUT -p udp --dport "$PUERTO_NWN" -j ACCEPT 2>/dev/null || iptables -I INPUT -p udp --dport "$PUERTO_NWN" -j ACCEPT
iptables -C INPUT -p tcp --dport "$PUERTO_NWSYNC" -j ACCEPT 2>/dev/null || iptables -I INPUT -p tcp --dport "$PUERTO_NWSYNC" -j ACCEPT
command -v netfilter-persistent >/dev/null && netfilter-persistent save

echo "== Disco de datos"
for i in $(seq 1 120); do [ -e "$DISCO" ] && break; sleep 5; done
[ -e "$DISCO" ] || { echo "No apareció el disco de datos en $DISCO"; exit 1; }
REAL=$(readlink -f "$DISCO")
if ! blkid "$REAL" >/dev/null 2>&1; then
  echo "Disco nuevo: se formatea"
  mkfs.ext4 -L nwn-datos "$REAL"
fi
mkdir -p "$MONTAJE"
UUID=$(blkid -s UUID -o value "$REAL")
grep -q "$UUID" /etc/fstab || echo "UUID=$UUID $MONTAJE ext4 defaults,nofail,noatime 0 2" >> /etc/fstab
mountpoint -q "$MONTAJE" || mount "$MONTAJE"

echo "== Docker"
if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  # En el primer arranque Ubuntu corre sus propias actualizaciones y tiene apt tomado un rato:
  # se espera el bloqueo (hasta 10 min por intento) y se reintenta.
  APT="apt-get -o DPkg::Lock::Timeout=600"
  for i in $(seq 1 30); do
    $APT update && $APT install -y docker.io docker-compose-v2 && break
    echo "apt ocupado o con error, reintento en 20 s ($i/30)"; sleep 20
  done
fi
command -v docker >/dev/null || { echo "No se pudo instalar Docker"; exit 1; }
systemctl enable --now docker

echo "== Emulación amd64 (qemu)"
# nwserver corre la imagen amd64: en ARM tiene un bug, así que se emula x86-64 con qemu.
if [ ! -e /proc/sys/fs/binfmt_misc/qemu-x86_64 ]; then
  APT="apt-get -o DPkg::Lock::Timeout=600"
  for i in $(seq 1 30); do
    $APT update && DEBIAN_FRONTEND=noninteractive $APT install -y qemu-user-static binfmt-support && break
    echo "apt ocupado o con error, reintento en 20 s ($i/30)"; sleep 20
  done
  systemctl restart systemd-binfmt 2>/dev/null || update-binfmts --enable 2>/dev/null || true
fi
[ -e /proc/sys/fs/binfmt_misc/qemu-x86_64 ] || { echo "No quedó registrada la emulación x86-64"; exit 1; }

echo "== Carpetas"
mkdir -p "$MONTAJE"/nwn/modules "$MONTAJE"/nwn/hak "$MONTAJE"/nwn/tlk "$MONTAJE"/nwn/database \
         "$MONTAJE"/nwsync "$MONTAJE"/nwsync-script "$MONTAJE"/herramientas
chown -R ubuntu:ubuntu "$MONTAJE"

echo "== Servidor preparado"
