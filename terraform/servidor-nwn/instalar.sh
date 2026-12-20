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

echo "== fail2ban (baneo de IP que escanean nginx)"
# nginx corta (444) y anota en nginx-logs/bloqueados.log toda URL que no sea de NWSync (ver nginx/default.conf).
# 3 intentos en 10 minutos = baneo de 24 h (crece si reincide). El baneo va en la cadena DOCKER-USER porque el puerto lo publica Docker.
if ! command -v fail2ban-client >/dev/null; then
  APT="apt-get -o DPkg::Lock::Timeout=600"
  for i in $(seq 1 30); do
    $APT update && DEBIAN_FRONTEND=noninteractive $APT install -y fail2ban && break
    echo "apt ocupado o con error, reintento en 20 s ($i/30)"; sleep 20
  done
fi
command -v fail2ban-client >/dev/null || { echo "No se pudo instalar fail2ban"; exit 1; }
mkdir -p "$MONTAJE/nginx-logs" /etc/systemd/system/fail2ban.service.d
touch "$MONTAJE/nginx-logs/bloqueados.log"
cat > /etc/fail2ban/filter.d/rdo-nginx.conf <<'EOF'
[Definition]
failregex = ^<HOST> - \[
datepattern = \[%%d/%%b/%%Y:%%H:%%M:%%S %%z\]
EOF
cat > /etc/fail2ban/jail.d/rdo-nginx.local <<EOF
[rdo-nginx]
enabled = true
filter = rdo-nginx
logpath = $MONTAJE/nginx-logs/bloqueados.log
backend = polling
maxretry = 3
findtime = 600
bantime = 86400
bantime.increment = true
bantime.maxtime = 4w
ignoreip = 127.0.0.1/8 ::1 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16
banaction = iptables-multiport
chain = DOCKER-USER
port = 80
protocol = tcp
EOF
# la cadena DOCKER-USER la crea Docker: fail2ban debe arrancar despues
cat > /etc/systemd/system/fail2ban.service.d/docker.conf <<'EOF'
[Unit]
After=docker.service
Wants=docker.service
EOF
systemctl daemon-reload
systemctl enable fail2ban
systemctl restart fail2ban

echo "== Servidor preparado"
