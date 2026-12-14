# Budget mensual creado en la consola (actividad de créditos) e importado a Terraform.
resource "aws_budgets_budget" "monthly" {
  account_id       = data.aws_caller_identity.me.account_id
  billing_view_arn = "arn:aws:billing::${data.aws_caller_identity.me.account_id}:billingview/primary"
  name             = "lab-monthly-budget"
  budget_type      = "COST"
  limit_amount     = "20.0"
  limit_unit       = "USD"
  time_unit        = "MONTHLY"
  metrics          = ["UnblendedCost"]

  # Medir el consumo REAL: excluir créditos y reembolsos
  filter_expression {
    not {
      dimensions {
        key           = "RECORD_TYPE"
        match_options = []
        values        = ["Credit", "Refund"]
      }
    }
  }

  # NUEVA: aviso temprano al 25% (USD 5)
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    threshold                  = 25
    threshold_type             = "PERCENTAGE"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  # 85% real (USD 17)
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    threshold                  = 85
    threshold_type             = "PERCENTAGE"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  # 100% real (USD 20)
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "ACTUAL"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  # 100% proyectado a fin de mes
  notification {
    comparison_operator        = "GREATER_THAN"
    notification_type          = "FORECASTED"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    subscriber_email_addresses = [var.budget_alert_email]
  }
}