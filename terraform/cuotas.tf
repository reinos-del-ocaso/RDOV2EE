# Cuotas: Oracle rechaza cualquier pedido que pase estos números, aunque la cuenta sea de pago.
# Así, ni un error de Terraform ni un clic en la consola pueden crear algo que se cobre.
# Si algún día querés algo más grande a propósito, cambiás estos números (o borrás este archivo) y aplicás.
resource "oci_limits_quota" "solo_gratis" {
  compartment_id = var.tenancy_ocid
  name           = "solo-gratis"
  description    = "Tope en lo que entra en Always Free"

  statements = [
    # Núcleos: todo en cero salvo las ARM, hasta lo que pide esta máquina.
    "zero compute-core quotas in tenancy",
    "set compute-core quota standard-a1-core-count to ${var.ocpus} in tenancy",
    "set compute-core quota standard-a1-core-regional-count to ${var.ocpus} in tenancy",

    # Memoria: igual, solo ARM.
    "zero compute-memory quotas in tenancy",
    "set compute-memory quota standard-a1-memory-count to ${var.memoria_gb} in tenancy",
    "set compute-memory quota standard-a1-memory-regional-count to ${var.memoria_gb} in tenancy",

    # Discos: el gratis total es 200 GB (arranque + datos).
    "set block-storage quota total-storage-gb to 200 in tenancy",
  ]
}

# --- Alerta de presupuesto ---
# No corta nada: solo manda un mail. Presupuesto mensual de 1 (en la moneda de tu cuenta).
variable "email_alertas" {
  type        = string
  description = "Mail que recibe los avisos de gasto"
}

resource "oci_budget_budget" "presupuesto" {
  compartment_id = var.tenancy_ocid
  display_name   = "presupuesto-1"
  description    = "Aviso si algo empieza a cobrar"
  amount         = 1
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [var.tenancy_ocid]
}

# Apenas se gaste un centavo real.
resource "oci_budget_alert_rule" "gasto_real" {
  budget_id      = oci_budget_budget.presupuesto.id
  display_name   = "gasto-real"
  type           = "ACTUAL"
  threshold_type = "ABSOLUTE"
  threshold      = 0.01
  recipients     = var.email_alertas
  message        = "Oracle Cloud empezó a cobrar algo. Revisá Billing > Cost Analysis."
}

# Si la proyección del mes llega a 1.
resource "oci_budget_alert_rule" "gasto_previsto" {
  budget_id      = oci_budget_budget.presupuesto.id
  display_name   = "gasto-previsto"
  type           = "FORECAST"
  threshold_type = "PERCENTAGE"
  threshold      = 100
  recipients     = var.email_alertas
  message        = "La proyección de gasto del mes en Oracle Cloud llegó a 1."
}
