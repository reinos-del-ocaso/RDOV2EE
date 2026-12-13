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

  metadata = {
    ssh_authorized_keys = tls_private_key.ssh.public_key_openssh
    user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
      punto_montaje = var.punto_montaje
      puerto_nwn    = var.puerto_nwn
      puerto_nwsync = var.puerto_nwsync
      # archivos del compose, en base64 para que el template no toque sus "$"
      compose_b64 = base64encode(file("${path.module}/servidor-nwn/compose.yml"))
      nwsync_b64  = base64encode(file("${path.module}/servidor-nwn/nwsync-script/90-nwsync.sh"))
    }))
  }

  # Que una imagen nueva de Ubuntu o un cambio del cloud-init no recreen la máquina sola.
  # (el cloud-init, con el compose, solo corre al crear la máquina; después se edita en el servidor)
  lifecycle {
    ignore_changes = [source_details[0].source_id, metadata]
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
  device          = "/dev/oracleoci/oraclevdb" # ruta fija que usa el cloud-init para montarlo
  display_name    = "${var.nombre}-datos"
}

# ---------------- Subida de hak, tlk y herramientas ----------------
# En cada apply, sincronizar.sh le pregunta al servidor por SSH qué archivos tiene (nombre,
# tamaño y fecha), lo compara con la carpeta de contenido de tu PC, sube por SCP solo lo que
# falta o es distinto, y borra del servidor lo que ya no está en tu carpeta.
# Corre con bash en Linux (usa ssh, scp y find de GNU).

# Una sola vez por máquina: esperar a que termine el arranque y dar permisos de escritura.
resource "terraform_data" "preparar_subida" {
  triggers_replace = [oci_core_instance.nwn.id]
  depends_on       = [oci_core_volume_attachment.datos, oci_core_public_ip.nwn, oci_core_security_list.nwn]

  connection {
    type        = "ssh"
    host        = oci_core_public_ip.nwn.ip_address
    user        = "ubuntu"
    private_key = tls_private_key.ssh.private_key_openssh
    timeout     = "20m"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo cloud-init status --wait >/dev/null 2>&1 || true",
      "sudo mkdir -p ${var.punto_montaje}/nwn/hak ${var.punto_montaje}/nwn/tlk ${var.punto_montaje}/herramientas",
      "sudo chown -R ubuntu:ubuntu ${var.punto_montaje}",
    ]
  }
}

resource "terraform_data" "sincronizar_contenido" {
  triggers_replace = [timestamp()] # revisar en cada apply
  depends_on       = [terraform_data.preparar_subida, local_sensitive_file.clave_ssh]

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
