variable "user_principal_id" {
  type = string
  default = ""
}

variable "subscription_id" {
  type = string
}

data "azurerm_subscription" "current" {
  subscription_id = var.subscription_id
}

resource "azurerm_role_assignment" "reader" {
  scope              =  data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id       = var.user_principal_id
}

resource "azurerm_role_assignment" "owner" {
  scope              =  data.azurerm_subscription.current.id
  role_definition_name = "Owner"
  principal_id       = var.user_principal_id
}