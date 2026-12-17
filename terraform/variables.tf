# --- Credenciales de la API de OCI (Perfil > API keys en la consola) ---
variable "tenancy_ocid" { type = string }
variable "user_ocid" { type = string }
variable "fingerprint" { type = string }
variable "private_key_path" { type = string }
variable "region" {
  type    = string
  default = "eu-madrid-1"
}

# Compartimento donde se crea todo (puede ser el OCID del tenancy, que es el compartimento raíz).
variable "compartment_ocid" { type = string }

# --- Acceso ---
# Desde dónde se permite SSH (22). Vacío: se detecta tu IP pública actual en cada apply (/32).
variable "ssh_allowed_cidr" {
  type    = string
  default = ""
}

# --- Máquina (dentro de Always Free: 2 OCPU y 12 GB para Ampere A1) ---
variable "nombre" {
  type    = string
  default = "nwn"
}
variable "ocpus" {
  type    = number
  default = 2
}
variable "memoria_gb" {
  type    = number
  default = 12
}
variable "ubuntu_version" {
  type    = string
  default = "24.04"
}
# Qué availability domain usar (0, 1, 2). Si da "Out of host capacity", probá con otro.
variable "ad_index" {
  type    = number
  default = 0
}

# --- Discos (Always Free: 200 GB en total entre disco de arranque y volúmenes) ---
variable "disco_arranque_gb" {
  type    = number
  default = 50
}
variable "disco_datos_gb" {
  type    = number
  default = 100
}
# Donde se monta el disco de datos (ahí va el servidor de NWN y sus archivos).
variable "punto_montaje" {
  type    = string
  default = "/srv/nwn"
}

variable "puerto_nwsync" {
  type    = number
  default = 80
}

variable "puerto_nwn" {
  type    = number
  default = 5121
}

# Carpeta local (en el mismo repositorio que este Terraform) con lo que se sube al servidor:
#   contenido/nwn/hak/           -> los hak
#   contenido/nwn/tlk/           -> el tlk
#   contenido/herramientas/      -> nwn_nwsync_write para linux arm64
# En cada apply se compara con lo que hay en el servidor y se sube solo lo nuevo o distinto.
variable "carpeta_contenido" {
  type    = string
  default = "../contenido"
}


# --- Contraseñas del servidor (van al .env del servidor, nunca al repo) ---
variable "clave_dm" {
  type      = string
  sensitive = true
}

variable "clave_admin" {
  type      = string
  sensitive = true
}
