resource "azurerm_storage_account" "sa" {
  #checkov:skip=CKV2_AZURE_1 :Storage account customer managed keys are not required for this use case.
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
  location            = var.location
  account_tier        = var.account_tier
  account_replication_type = var.account_replication_type
  public_network_access_enabled = var.public_network_access_enabled
  shared_access_key_enabled = false
  min_tls_version = "TLS1_2"
  allow_nested_items_to_be_public = false
  

  blob_properties {
    # Blob soft delete - retains deleted blobs
    delete_retention_policy {
      days = 30  # Retain deleted blobs for 30 days
    }
    
    # Container soft delete - retains deleted containers
    container_delete_retention_policy {
      days = 30  # Retain deleted containers for 30 days
    }
    
    # Versioning (optional - helps with data protection)
    versioning_enabled = true
    
    # Change feed (optional - tracks changes)
    change_feed_enabled = true

    
  }

  queue_properties {
    logging {
      delete                = true
      read                  = true
      write                 = true
      version               = "1.0"
      retention_policy_days = 7
    }
  }

  tags = var.tags
}

# Resource for diagnostics settings 
resource "azurerm_monitor_diagnostic_setting" "sa_diag" {

  name                       = "test-diagnostic-setting"
  target_resource_id         = "${azurerm_storage_account.sa.id}/blobServices/default"
  log_analytics_workspace_id = var.log_analytics_workspace_id # changed to existing log analytics workspace

  dynamic "log" {
    for_each = toset(["StorageRead", "StorageWrite", "StorageDelete"])
    content {
      category = log.value
      enabled  = true
      retention_policy {
        enabled = true
        days    = 7
      }
    }
  }

  metric {
    category = "Transaction"
    enabled  = true
    retention_policy {
      enabled = true
      days    = 7
    }
  }
}

resource "azurerm_network_security_group" "nsg" {
  name                = "nsg1"
  location            = var.location
  resource_group_name = "abc"
}

resource "azurerm_subnet" "sub" {
  name                 = "sub1"
  resource_group_name  = "abc"
  virtual_network_name = "vn1"


  network_security_group_id = azurerm_network_security_group.nsg.id
}


resource "azurerm_api_management" "test" {
  name                = "apim-test"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name = "Developer"

  publisher_name  = "test"
  publisher_email = "test@example.com"

  policy {
    xml_content = "<policies><inbound/><backend/><outbound/></policies>"
  }
}

resource "azurerm_kubernetes_cluster" "test" {
  name                = "aks-test"
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = "testaks"
  default_node_pool {
    name = "default"
    node_count = 1
    vm_size = "Standard_DS2_v2"
  }
  ebpf_data_plane = "cilium"
}


resource "azurerm_synapse_workspace" "test" {
  name                                 = "synapse-test"
  location                             = var.location
  resource_group_name                  = var.resource_group_name
  storage_data_lake_gen2_filesystem_id = "https://storageaccountname.dfs.core.windows.net/filesystemname"
  aad_admin {
    login     = "testuser"
    object_id = "00000000-0000-0000-0000-000000000000"
  }
}

# Service Bus resources with deprecated attributes (deprecated in v3.112.0)
resource "azurerm_servicebus_namespace" "test" {
  name                = "sb-namespace-test"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  
  # Deprecated attribute (v4.0): zone_redundant field is deprecated
  zone_redundant = false
}

resource "azurerm_servicebus_queue" "test" {
  name         = "sb-queue-test"
  namespace_id = azurerm_servicebus_namespace.test.id

  # Deprecated attributes (v3.112.0): Should use batched_operations_enabled, express_enabled, partitioning_enabled
  enable_batched_operations = true
  enable_express           = false
  enable_partitioning      = true
}

resource "azurerm_servicebus_subscription" "test" {
  name     = "sb-subscription-test"
  topic_id = azurerm_servicebus_topic.test.id

  # Deprecated attribute (v3.112.0): Should use batched_operations_enabled
  enable_batched_operations = true
}

resource "azurerm_servicebus_topic" "test" {
  name         = "sb-topic-test"
  namespace_id = azurerm_servicebus_namespace.test.id

  # Deprecated attributes (v3.112.0): Should use batched_operations_enabled, express_enabled, partitioning_enabled
  enable_batched_operations = true
  enable_express           = false
  enable_partitioning      = true
}

# Redis Cache with deprecated attributes
resource "azurerm_redis_cache" "test" {
  name                = "redis-test"
  location            = var.location
  resource_group_name = var.resource_group_name
  capacity            = 1
  family              = "C"
  sku_name            = "Basic"
  
  # Deprecated attributes: enable_non_ssl_port superseded by non_ssl_port_enabled
  # and redis_configuration.enable_authentication superseded by redis_configuration.authentication_enabled
  enable_non_ssl_port = false
  
  redis_configuration {
    enable_authentication = true
  }
}

# Event Hub Namespace with deprecated attributes (deprecated in v4.0)
resource "azurerm_eventhub_namespace" "test" {
  name                = "eh-namespace-test"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  
  # Deprecated attribute (v4.0): zone_redundant field is deprecated
  zone_redundant = false
}
