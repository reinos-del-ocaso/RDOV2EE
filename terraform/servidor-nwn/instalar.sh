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

echo "== Emulación amd64 (box64)"
# nwserver y NWNX corren la imagen amd64: en ARM se emula x86-64. Antes con qemu-user-static; NWNX crasheaba ahí
# (SIGSEGV de qemu al arrancar), así que ahora es box64, compilado ESTÁTICO y registrado en binfmt_misc con el flag F
# (el núcleo lo carga al registrarlo, así funciona dentro de cualquier contenedor, igual que qemu-user-static).
# Seguro: se prueba con un contenedor amd64 antes de quitar qemu; si la prueba falla, qemu queda como estaba.
BOX64=/usr/local/bin/box64
APT="apt-get -o DPkg::Lock::Timeout=600"
if [ ! -x "$BOX64" ] || ! file "$BOX64" | grep -q "statically linked"; then
  for i in $(seq 1 30); do
    $APT update && DEBIAN_FRONTEND=noninteractive $APT install -y git cmake build-essential python3 file && break
    echo "apt ocupado o con error, reintento en 20 s ($i/30)"; sleep 20
  done
  SRC=/usr/local/src/box64
  [ -d "$SRC/.git" ] || git clone https://github.com/ptitSeb/box64 "$SRC"
  git -C "$SRC" fetch --tags -q
  TAG=$(git -C "$SRC" tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -1)
  echo "box64 $TAG"
  git -C "$SRC" checkout -q "$TAG"
  rm -rf "$SRC/build"; mkdir -p "$SRC/build"
  (cd "$SRC/build" && cmake .. -DARM_DYNAREC=ON -DSTATICBUILD=ON -DCMAKE_BUILD_TYPE=RelWithDebInfo && make -j"$(nproc)")
  install -m 755 "$SRC/build/box64" "$BOX64"
fi
file "$BOX64" | grep -q "statically linked" || { echo "box64 no quedó estático: no se cambia el emulador (sigue qemu si estaba)"; exit 1; }

BINFMT=/proc/sys/fs/binfmt_misc
mountpoint -q "$BINFMT" || mount binfmt_misc -t binfmt_misc "$BINFMT"
MAGIC='\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x3e\x00'
MASK='\xff\xff\xff\xff\xff\xfe\xfe\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff'
REGISTRO=":box64:M::${MAGIC}:${MASK}:${BOX64}:OCF"
# el núcleo solo deja un emulador por formato: se desactivan los actuales (qemu) y se registra box64
for e in qemu-x86_64 box64; do
  if [ -e "$BINFMT/$e" ]; then echo -1 > "$BINFMT/$e"; fi
done
printf '%s' "$REGISTRO" > "$BINFMT/register"

# la prueba lleva limite de tiempo: si box64 se cuelga, el contenedor se borra y se vuelve a qemu
docker rm -f rdo-box64-test >/dev/null 2>&1 || true
PRUEBA=$(timeout 120 docker run --rm --name rdo-box64-test --platform linux/amd64 -e BOX64_LOG=1 debian:bookworm-slim uname -m 2>&1 || true)
docker rm -f rdo-box64-test >/dev/null 2>&1 || true
if echo "$PRUEBA" | grep -qx x86_64; then
  echo "box64 funciona con un contenedor amd64"
  # persistente: systemd-binfmt registra box64 en cada arranque y se quita qemu
  mkdir -p /etc/binfmt.d
  printf '%s\n' "$REGISTRO" > /etc/binfmt.d/box64.conf
  DEBIAN_FRONTEND=noninteractive $APT purge -y qemu-user-static >/dev/null 2>&1 || true
  rm -f /usr/lib/binfmt.d/qemu-x86_64.conf
else
  echo "box64 NO pudo ejecutar un contenedor amd64: se vuelve a qemu"
  echo "--- salida de la prueba (BOX64_LOG=1) ---"; echo "$PRUEBA" | tail -30; echo "---"
  echo -1 > "$BINFMT/box64"
  if [ ! -e "$BINFMT/qemu-x86_64" ]; then
    systemctl restart systemd-binfmt 2>/dev/null || update-binfmts --enable 2>/dev/null || true
  else
    echo 1 > "$BINFMT/qemu-x86_64"
  fi
  exit 1
fi

echo "== Carpetas"
mkdir -p "$MONTAJE"/nwn/modules "$MONTAJE"/nwn/hak "$MONTAJE"/nwn/tlk "$MONTAJE"/nwn/database \
         "$MONTAJE"/nwsync "$MONTAJE"/nwsync-script "$MONTAJE"/herramientas
chown -R ubuntu:ubuntu "$MONTAJE"

echo "== fail2ban (baneo de IP que escanean nginx)"
# nginx corta (444) y anota en nginx-logs/bloqueados.log toda URL que no sea de NWSync (ver nginx/default.conf).
# 3 intentos en 10 minutos = baneo permanente (bantime = -1; se quita a mano con fail2ban-client). El baneo va en la cadena DOCKER-USER porque el puerto lo publica Docker.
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
bantime = -1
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
