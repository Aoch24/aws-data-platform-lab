variable "region" {
  type        = string
  description = "Región AWS de la cuenta (fija en la cuenta new)"
  default     = "us-east-2"
}
variable "budget_alert_email" {
  type        = string
  description = "Email que recibe las alertas del budget (valor en terraform.tfvars, fuera de Git)"
}