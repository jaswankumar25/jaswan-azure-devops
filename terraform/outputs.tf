# Display Resource Group name

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

# Display Azure Container Registry name

output "acr_name" {
  value = azurerm_container_registry.main.name
}

# Display Azure Container Registry login server

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}
