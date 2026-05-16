# Restrict Azure User Access Administrator with ABAC

A sharp access-control pattern that turns the powerful Azure User Access Administrator role from a dangerous privilege into a controlled, policy-driven guardrail using Azure RBAC and ABAC conditions.

## Why this matters

The `User Access Administrator` role can manage role assignments, including the ability to grant elevated permissions. Without guardrails, it becomes a high-risk privilege for service principals and users.

This approach helps:

- prevent unauthorized elevation of access,
- reduce the blast radius of compromised principals,
- keep role assignment permissions under control.

A compromised or misconfigured principal can otherwise use this role to assign sensitive roles like `Owner` and take over the environment.

## The problem

A broad role assignment like this gives a principal full access to manage subscriptions:

```hcl
resource "azurerm_role_assignment" "owner" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Owner"
  principal_id         = var.user_principal_id
}
```

## The solution

Use ABAC conditions on the `User Access Administrator` role assignment to block specific role definitions from being granted.

This example keeps access management in place while preventing the principal from assigning the role IDs listed in the condition.

```hcl
resource "azurerm_role_assignment" "role" {
  role_definition_name = "User Access Administrator"
  scope                = data.azurerm_subscription.current.id
  principal_id         = var.user_principal_id
  principal_type       = "ServicePrincipal"
  description          = "Role Based Access Control Administrator role assignment with ABAC condition."
  condition_version    = "2.0"
  condition            = <<-EOT
 (
  !(@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {acdd72a7-3385-48ef-bd42-f606fba81ae7,9980e02c-c2be-4d73-94e8-173b1dc7cf3c})
 )
EOT
}
```

![AltTest](image.png)

## Key takeaway

Protect high-risk role assignments by adding fine-grained ABAC conditions instead of granting broad privileges unconditionally.

## Reference

- https://learn.microsoft.com/en-us/azure/role-based-access-control/conditions-role-assignments-portal
