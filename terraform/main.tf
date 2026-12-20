# ---------------- Acceso: tu IP y la clave SSH ----------------

# Tu IP pública actual, para la regla de SSH (si no fijaste ssh_allowed_cidr).
data "http" "mi_ip" {
  url = "https://api.ipify.org"
}

# Clave SSH propia del servidor. Se guarda en claves/nwn_ssh (fuera de Git) y queda en el estado.
resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "local_sensitive_file" "clave_ssh" {
  content         = tls_private_key.ssh.private_key_openssh
  filename        = "${path.module}/claves/nwn_ssh"
  file_permission = "0600"
}

locals {
  ssh_cidr = var.ssh_allowed_cidr != "" ? var.ssh_allowed_cidr : "${trimspace(data.http.mi_ip.response_body)}/32"
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

locals {
  ad = data.oci_identity_availability_domains.ads.availability_domains[var.ad_index].name
}

# Última imagen de Ubuntu para ARM compatible con la forma A1.
data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = var.ubuntu_version
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# ---------------- Red ----------------

resource "oci_core_vcn" "nwn" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.nombre}-vcn"
  cidr_blocks    = ["10.0.0.0/16"]
  dns_label      = "nwn"
}

resource "oci_core_internet_gateway" "nwn" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.nwn.id
  display_name   = "${var.nombre}-igw"
  enabled        = true
}

resource "oci_core_route_table" "nwn" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.nwn.id
  display_name   = "${var.nombre}-rutas"
  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.nwn.id
  }
}

resource "oci_core_security_list" "nwn" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.nwn.id
  display_name   = "${var.nombre}-seguridad"

  # salida libre (actualizaciones, descargar Releases de GitHub)
  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  # SSH solo desde tu IP
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = local.ssh_cidr
    description = "SSH desde mi IP"
    tcp_options {
      min = 22
      max = 22
    }
  }

  # Neverwinter Nights desde cualquier lado (UDP)
  ingress_security_rules {
    protocol    = "17" # UDP
    source      = "0.0.0.0/0"
    description = "Neverwinter Nights"
    udp_options {
      min = var.puerto_nwn
      max = var.puerto_nwn
    }
  }

  # NWSync (nginx) desde cualquier lado (TCP)
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    description = "NWSync por HTTP"
    tcp_options {
      min = var.puerto_nwsync
      max = var.puerto_nwsync
    }
  }

  # ICMP de "fragmentación necesaria", para que funcione bien el MTU
  ingress_security_rules {
    protocol = "1"
    source   = "0.0.0.0/0"
    icmp_options {
      type = 3
      code = 4
    }
  }
}

resource "oci_core_subnet" "nwn" {
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.nwn.id
  display_name      = "${var.nombre}-subred"
  cidr_block        = "10.0.1.0/24"
  dns_label         = "publica"
  route_table_id    = oci_core_route_table.nwn.id
  security_list_ids = [oci_core_security_list.nwn.id]
}

# ---------------- Máquina ----------------

resource "oci_core_instance" "nwn" {
  compartment_id      = var.compartment_ocid
  availability_domain = local.ad
  display_name        = var.nombre
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memoria_gb
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = var.disco_arranque_gb
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.nwn.id
    assign_public_ip = false # se le asigna la IP reservada de abajo, que no cambia si se recrea la máquina
    hostname_label   = var.nombre
  }

  # Solo la clave SSH. Todo lo demás (Docker, disco, compose) lo instala Terraform por SSH,
  # más abajo, y se puede volver a aplicar sin recrear la máquina.
  metadata = {
    ssh_authorized_keys = tls_private_key.ssh.public_key_openssh
  }

  # Que una imagen nueva de Ubuntu o un cambio de metadata no recreen la máquina sola,
  # y que Terraform se niegue a destruirla. Para recrearla a propósito, comentá prevent_destroy.
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [source_details[0].source_id, metadata]
  }
}

# ---------------- IP pública fija ----------------

data "oci_core_vnic_attachments" "nwn" {
  compartment_id = var.compartment_ocid
  instance_id    = oci_core_instance.nwn.id
}

data "oci_core_private_ips" "nwn" {
  vnic_id = data.oci_core_vnic_attachments.nwn.vnic_attachments[0].vnic_id
}

resource "oci_core_public_ip" "nwn" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.nombre}-ip"
  lifetime       = "RESERVED"
  private_ip_id  = data.oci_core_private_ips.nwn.private_ips[0].id

  lifecycle {
    prevent_destroy = true # la IP que usan los jugadores no se pierde con un destroy
  }
}

# ---------------- Disco de datos (sobrevive a la máquina) ----------------

resource "oci_core_volume" "datos" {
  compartment_id      = var.compartment_ocid
  availability_domain = local.ad
  display_name        = "${var.nombre}-datos"
  size_in_gbs         = var.disco_datos_gb

  lifecycle {
    prevent_destroy = true # no se borra aunque se destruya o recree la máquina
  }
}

resource "oci_core_volume_attachment" "datos" {
  attachment_type = "paravirtualized"
  instance_id     = oci_core_instance.nwn.id
  volume_id       = oci_core_volume.datos.id
  device          = "/dev/oracleoci/oraclevdb" # ruta fija que usa servidor-nwn/instalar.sh para montarlo
  display_name    = "${var.nombre}-datos"
}

# ---------------- Subida de hak, tlk y herramientas ----------------
# En cada apply, sincronizar.sh le pregunta al servidor por SSH qué archivos tiene (nombre,
# tamaño y fecha), lo compara con la carpeta de contenido de tu PC, sube por SCP solo lo que
# falta o es distinto, y borra del servidor lo que ya no está en tu carpeta.
# Corre con bash en Linux (usa ssh, scp y find de GNU).

# ---------------- Instalación del servidor (por SSH) ----------------
# Sube servidor-nwn/instalar.sh y lo ejecuta: firewall, disco de datos, Docker y carpetas.
# Corre al crear la máquina y cada vez que cambia instalar.sh. Es seguro repetirlo.
locals {
  conexion_ssh = {
    host        = oci_core_public_ip.nwn.ip_address
    private_key = tls_private_key.ssh.private_key_openssh
  }
}

resource "terraform_data" "instalar_servidor" {
  triggers_replace = [oci_core_instance.nwn.id, filemd5("${path.module}/servidor-nwn/instalar.sh")]
  depends_on       = [oci_core_volume_attachment.datos, oci_core_public_ip.nwn, oci_core_security_list.nwn]

  connection {
    type        = "ssh"
    host        = local.conexion_ssh.host
    user        = "ubuntu"
    private_key = local.conexion_ssh.private_key
    timeout     = "20m"
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/instalar.sh"
    destination = "/tmp/instalar.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo cloud-init status --wait >/dev/null 2>&1 || true", # que termine el arranque de Ubuntu
      "sudo bash /tmp/instalar.sh ${var.punto_montaje} ${var.puerto_nwn} ${var.puerto_nwsync}",
    ]
  }
}

resource "terraform_data" "sincronizar_contenido" {
  triggers_replace = [timestamp()] # revisar en cada apply
  depends_on       = [terraform_data.instalar_servidor, local_sensitive_file.clave_ssh]

  provisioner "local-exec" {
    interpreter = ["bash"]
    command     = "${path.module}/sincronizar.sh"
    environment = {
      SYNC_IP      = oci_core_public_ip.nwn.ip_address
      SYNC_CLAVE   = abspath(local_sensitive_file.clave_ssh.filename)
      SYNC_ORIGEN  = abspath(pathexpand(var.carpeta_contenido))
      SYNC_DESTINO = var.punto_montaje
    }
  }
}

# ---------------- Compose del servidor ----------------
# Sube servidor-nwn/compose.yml y el script de NWSync, escribe la IP pública en .env y levanta
# los contenedores. Corre cada vez que cambian esos archivos: el repo es la fuente de verdad,
# lo que se edite a mano en el servidor se pisa en el próximo apply.
resource "terraform_data" "levantar_compose" {
  triggers_replace = [
    terraform_data.instalar_servidor.id,
    oci_core_public_ip.nwn.ip_address,
    filemd5("${path.module}/servidor-nwn/compose.yml"),
    filemd5("${path.module}/servidor-nwn/nwsync-script/90-nwsync.sh"),
    filemd5("${path.module}/servidor-nwn/nginx/default.conf"),
    sha256("${var.clave_dm}|${var.clave_admin}"),
  ]
  depends_on = [terraform_data.sincronizar_contenido] # primero los hak, así NWSync los encuentra

  connection {
    type        = "ssh"
    host        = local.conexion_ssh.host
    user        = "ubuntu"
    private_key = local.conexion_ssh.private_key
    timeout     = "5m"
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/compose.yml"
    destination = "${var.punto_montaje}/compose.yml"
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/nwsync-script/90-nwsync.sh"
    destination = "${var.punto_montaje}/nwsync-script/90-nwsync.sh"
  }

  # nginx: solo rutas de NWSync (ver servidor-nwn/nginx/default.conf); el resto se anota para fail2ban
  provisioner "remote-exec" {
    inline = ["mkdir -p ${var.punto_montaje}/nginx ${var.punto_montaje}/nginx-logs"]
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/nginx/default.conf"
    destination = "${var.punto_montaje}/nginx/default.conf"
  }

  # settings.tml del servidor (el compose lo monta en /nwn/run, la carpeta de usuario de nwserver)
  provisioner "remote-exec" {
    inline = ["mkdir -p ${var.punto_montaje}/config"]
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/settings.tml"
    destination = "${var.punto_montaje}/config/settings.tml"
  }

  # .env con la IP y las contraseñas. Los valores van entre comillas simples para que docker compose
  # no interprete un "$" dentro de una contraseña como variable.
  provisioner "file" {
    content     = <<-EOT
      IP_PUBLICA='${oci_core_public_ip.nwn.ip_address}'
      CLAVE_DM='${var.clave_dm}'
      CLAVE_ADMIN='${var.clave_admin}'
    EOT
    destination = "${var.punto_montaje}/.env"
  }

  provisioner "remote-exec" {
    inline = [
      "cd ${var.punto_montaje}",
      "chmod 600 .env",
      "chmod 755 nwsync-script/90-nwsync.sh",
      # --remove-orphans: borra contenedores que ya no están en el compose (por ejemplo ocupar-recursos)
      "sudo docker compose up -d --remove-orphans",
      "sudo docker ps --format '{{.Names}}: {{.Status}}'",
    ]
  }
}

# ---------------- settings.tml del servidor ----------------
# nwserver solo lee settings.tml al arrancar: si cambia servidor-nwn/settings.tml, lo sube y reinicia el
# contenedor nwserver (sin aviso a los jugadores; conviene aplicarlo con el servidor vacío). El primer
# levantar_compose ya lo sube antes de crear el contenedor, para que docker no monte una carpeta en su lugar.
resource "terraform_data" "settings_servidor" {
  triggers_replace = [filemd5("${path.module}/servidor-nwn/settings.tml")]
  depends_on       = [terraform_data.levantar_compose]

  connection {
    type        = "ssh"
    host        = local.conexion_ssh.host
    user        = "ubuntu"
    private_key = local.conexion_ssh.private_key
    timeout     = "5m"
  }

  provisioner "file" {
    source      = "${path.module}/servidor-nwn/settings.tml"
    destination = "${var.punto_montaje}/config/settings.tml"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo docker restart nwserver",
    ]
  }
}
