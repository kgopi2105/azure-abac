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
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = var.user_principal_id
}

# Allow only Reader(acdd72a7-3385-48ef-bd42-f606fba81ae7) and VM Contributor(9980e02c-c2be-4d73-94e8-173b1dc7cf3c)Roles
resource "azurerm_role_assignment" "role" {
  role_definition_name = "User Access Administrator"
  scope                = data.azurerm_subscription.current.id
  principal_id =  var.user_principal_id
  principal_type       = "ServicePrincipal"
  description          = "Role Based Access Control Administrator role assignment with ABAC Condition."
  condition_version    = "2.0"
  condition            = <<-EOT
(
  !(
    @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {8e3af657-a8ff-443c-a75c-2fe8c4bcb635,b24988ac-6180-42a0-ab88-20f7382dd24c}
  )
 )
EOT
}