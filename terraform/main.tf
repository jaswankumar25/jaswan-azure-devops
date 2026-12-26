# --------------------------------------------------
# 1. CREATE AZURE RESOURCE GROUP
# --------------------------------------------------

resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# 2. GENERATE RANDOM SUFFIX FOR ACR
# --------------------------------------------------

resource "random_string" "acr_suffix" {
  length  = 6
  special = false
  upper   = false
}


# --------------------------------------------------
# 3. CREATE AZURE CONTAINER REGISTRY
# --------------------------------------------------

resource "azurerm_container_registry" "main" {
  name                = "jaswannotes${random_string.acr_suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.resource_location

  sku           = "Basic"
  admin_enabled = false

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# 4. CREATE LOG ANALYTICS WORKSPACE
# --------------------------------------------------

resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-${var.project_name}"
  location            = var.resource_location
  resource_group_name = azurerm_resource_group.main.name

  sku               = "PerGB2018"
  retention_in_days = 30

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# 5. CREATE CONTAINER APPS ENVIRONMENT
# --------------------------------------------------

resource "azurerm_container_app_environment" "main" {
  name                       = "cae-${var.project_name}"
  location                   = var.resource_location
  resource_group_name        = azurerm_resource_group.main.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
    minimum_count         = 0
    maximum_count         = 0
  }

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# 6. CREATE USER ASSIGNED MANAGED IDENTITY
# --------------------------------------------------

resource "azurerm_user_assigned_identity" "main" {
  name                = "id-${var.project_name}"
  location            = var.resource_location
  resource_group_name = azurerm_resource_group.main.name

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# 7. GIVE MANAGED IDENTITY ACR PULL PERMISSION
# --------------------------------------------------

resource "azurerm_role_assignment" "acr_pull" {
  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.main.principal_id
}


# --------------------------------------------------
# 8. BUILD DOCKER IMAGE USING TERRAFORM
# --------------------------------------------------

resource "docker_image" "main" {
  name = "${azurerm_container_registry.main.login_server}/${var.project_name}:${var.image_tag}"

  build {
    context    = "${path.module}/.."
    dockerfile = "Dockerfile"
  }

  triggers = {
    app          = filesha1("${path.module}/../app.py")
    dockerfile   = filesha1("${path.module}/../Dockerfile")
    requirements = filesha1("${path.module}/../requirements.txt")
  }

  depends_on = [
    azurerm_container_registry.main
  ]
}



# --------------------------------------------------
# 10. CREATE AZURE CONTAINER APP
# --------------------------------------------------

resource "azurerm_container_app" "main" {
  name                         = "ca-${var.project_name}"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name

  revision_mode = "Single"

  # Assign managed identity to Container App

  identity {
    type = "UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.main.id
    ]
  }

  # Configure ACR authentication

  registry {
    server   = azurerm_container_registry.main.login_server
    identity = azurerm_user_assigned_identity.main.id
  }

  template {
    min_replicas = 0
    max_replicas = 2

    container {
      name = "notes-api"

      cpu    = 0.25
      memory = "0.5Gi"
      image  = "${azurerm_container_registry.main.login_server}/${var.project_name}:${var.image_tag}"
      env {
        name  = "PORT"
        value = tostring(var.container_port)
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = var.container_port
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  depends_on = [
    azurerm_role_assignment.acr_pull
  ]

  tags = {
    project     = var.project_name
    environment = "internship"
    managed_by  = "terraform"
  }
}
