rgs = {

  nextops-rg-prod = {
    name     = "nextops-rg-prod"
    location = "Central india"
  }


}
storage = {
  stg1 = {
    name                     = "nextopsstorageaccount123654"
    resource_group_name      = "nextops-rg-prod"
    location                 = "Central india"
    account_tier             = "Standard"
    account_replication_type = "GRS"
  }
}
cnt = {
  cnt1 = {
    name = "container123654"

    storage_account_name = "nextopsstorageaccount123654"
    resource_group_name  = "nextops-rg-prod"

    container_access_type = "private"
  }
}

vnets = {
  nextops-vnet = {
    name                = "nextops-vnet"
    address_space       = ["10.0.0.0/16"]
    location            = "Central india"
    resource_group_name = "nextops-rg-prod"
  }
}

subnets = {
  nextops-subnet = {
    name                 = "nextops-subnet"
    location             = "Central india"
    resource_group_name  = "nextops-rg-prod"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }
  nextops-subnet2 = {
    name                 = "nextops-subnet2"
    location             = "Central india"
    resource_group_name  = "nextops-rg-prod"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.2.0/24"]
  }
  azurebastion = {
    name                 = "AzureBastionSubnet"
    location             = "Central india"
    resource_group_name  = "nextops-rg-prod"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.3.0/24"]
  }
}

nics = {
  nic1 = {
    name                          = "nextops-nic"
    location                      = "Central india"
    resource_group_name           = "nextops-rg-prod"
    virtual_network_name          = "nextops-vnet"
    name_ip_configuration         = "ipconfig1"
    subnet_name                   = "nextops-subnet"
    private_ip_address_allocation = "Dynamic"
    pip_name                      = "pip1"
  }
}
ips = {
  ip1 = {
    name                = "nextops-pip1"
    location            = "Central india"
    resource_group_name = "nextops-rg-prod"
    allocation_method   = "Dynamic"
  }
}

postgresql_servers = {
  psql1 = {
    name                          = "nextopspsql"
    resource_group_name           = "nextops-rg-prod"
    location                      = "Central india"
    version                       = "18"
    administrator_login           = "psqladmin"
    sku_name                      = "B_Standard_B1ms"
    storage_mb                    = 32768
    auto_grow_enabled             = true
    backup_retention_days         = 7
    geo_redundant_backup_enabled  = false
    public_network_access_enabled = false
    databases = [
      {
        name = "nextopsdb"
      }
    ]

  }
}
