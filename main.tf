# Pipeline smoke test for azure-iac-template. Zero cost: a user-assigned
# managed identity and one role assignment. Delete the repo after the test.

data "azurerm_resource_group" "smoke" {
  name = "rg-iac-smoke-aue"
}

resource "azurerm_user_assigned_identity" "smoke" {
  name                = "id-iac-smoke"
  location            = data.azurerm_resource_group.smoke.location
  resource_group_name = data.azurerm_resource_group.smoke.name
  tags = {
    ManagedBy = "terraform"
    Purpose   = "pipeline smoke test"
  }
}

# Exercises the CD identity's restricted RBAC Administrator: Reader is allowed.
# Test 2 changes this to "Owner", which the condition must reject.
resource "azurerm_role_assignment" "smoke_reader" {
  scope                = data.azurerm_resource_group.smoke.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.smoke.principal_id
  principal_type       = "ServicePrincipal"
}
