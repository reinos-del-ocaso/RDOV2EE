output "ip_publica" {
  description = "IP fija del servidor (la que usan los jugadores para conectarse al puerto UDP 5121)"
  value       = oci_core_public_ip.nwn.ip_address
}

output "ssh" {
  description = "Comando para entrar al servidor"
  value       = "ssh -i ${abspath(local_sensitive_file.clave_ssh.filename)} ubuntu@${oci_core_public_ip.nwn.ip_address}"
}

output "clave_ssh_privada" {
  description = "Clave privada SSH (también guardada en claves/nwn_ssh). Ver con: terraform output -raw clave_ssh_privada"
  value       = tls_private_key.ssh.private_key_openssh
  sensitive   = true
}

output "ssh_permitido_desde" {
  value = local.ssh_cidr
}

output "disco_datos" {
  value = "Montado en ${var.punto_montaje}"
}

output "nwsync_url" {
  description = "Valor para NWN_NWSYNCURL en el compose"
  value       = "http://${oci_core_public_ip.nwn.ip_address}"
}
