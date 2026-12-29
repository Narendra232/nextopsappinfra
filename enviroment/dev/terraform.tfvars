rgs = {
  rg1 = {
    name     = "nextops-dev-rg"
    location = "Central india"
  }

}

vnets = {
  vnet1 = {
    name                = "nextops-dev-vnet"
    address_space       = ["10.0.0.0/16"]
    location            = "Central india"
    resource_group_name = "nextops-dev-rg"
  }
}

subnets = {
  subnet1 = {
    name                 = "nextops-dev-subnet1"
    location             = "Central india"
    resource_group_name  = "nextops-dev-rg"
    virtual_network_name = "nextops-dev-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }
  subnet2 = {
    name                 = "nextops-dev-subnet2"
    location             = "Central india"
    resource_group_name  = "nextops-dev-rg"
    virtual_network_name = "nextops-dev-vnet"
    address_prefixes     = ["10.0.2.0/24"]
  }
  # azurebastion = {
  #   name                 = "AzureBastionSubnet"
  #   location             = "Central india"
  #   resource_group_name  = "nextops-dev-rg"
  #   virtual_network_name = "nextops-dev-vnet"
  #   address_prefixes     = ["10.0.3.0/24"]
  # }
}

ips = {
  ip1 = {
    name                = "nextops-dev-pip1"
    location            = "Central india"
    resource_group_name = "nextops-dev-rg"
    allocation_method   = "Static"
  }
  ip2 = {
    name                = "nextops-dev-pip2"
    location            = "Central india"
    resource_group_name = "nextops-dev-rg"
    allocation_method   = "Static"
  }
}

nics = {
  nic1 = {
    name                          = "nextops-dev-nic1"
    location                      = "Central india"
    resource_group_name           = "nextops-dev-rg"
    virtual_network_name          = "nextops-dev-vnet"
    name_ip_configuration         = "ipconfig1"
    subnet_name                   = "nextops-dev-subnet1"
    private_ip_address_allocation = "Dynamic"
    pip_name                      = "nextops-dev-pip1"
  }
  nic2 = {
    name                          = "nextops-dev-nic2"
    location                      = "Central india"
    resource_group_name           = "nextops-dev-rg"
    virtual_network_name          = "nextops-dev-vnet"
    name_ip_configuration         = "ipconfig1"
    subnet_name                   = "nextops-dev-subnet2"
    private_ip_address_allocation = "Dynamic"
    pip_name                      = "nextops-dev-pip2"
  }
}

keyvaults = {
  kv1 = {
    name                       = "kv-nextops-dev-nk29"
    location                   = "Central india"
    resource_group_name        = "nextops-dev-rg"
    sku_name                   = "standard"
    rbac_authorization_enabled = true
    soft_delete_retention_days = 7
    purge_protection_enabled   = true
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}

kv_secrets = {
  vm1_admin_password = {
    key_vault_key   = "kv1"
    name            = "vm1-admin-password"
    content_type    = "vm-admin-password"
    generate_random = true
    password_length = 24
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
  vm2_admin_password = {
    key_vault_key   = "kv1"
    name            = "vm2-admin-password"
    content_type    = "vm-admin-password"
    generate_random = true
    password_length = 24
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
  psql1_admin_password = {
    key_vault_key   = "kv1"
    name            = "psql1-admin-password"
    content_type    = "postgresql-admin-password"
    generate_random = true
    password_length = 24
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}

vms = {
  vm1 = {
    name                       = "nextops-dev-frontend"
    location                   = "Central india"
    resource_group_name        = "nextops-dev-rg"
    size                       = "Standard_D2lds_v6"
    admin_username             = "adminuser"
    nic_name                   = "nextops-dev-nic1"
    key_vault_name             = "kv-nextops-dev-nk29"
    admin_password_secret_name = "vm1-admin-password"
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
  vm2 = {
    name                       = "nextops-dev-backend"
    location                   = "Central india"
    resource_group_name        = "nextops-dev-rg"
    size                       = "Standard_D2lds_v6"
    admin_username             = "adminuser"
    nic_name                   = "nextops-dev-nic2"
    key_vault_name             = "kv-nextops-dev-nk29"
    admin_password_secret_name = "vm2-admin-password"
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}

postgresql_servers = {
  psql1 = {
    name                               = "nextopspsql"
    resource_group_name                = "nextops-dev-rg"
    location                           = "Central india"
    version                            = "18"
    administrator_login                = "psqladmin"
    key_vault_name                     = "kv-nextops-dev-nk29"
    administrator_password_secret_name = "psql1-admin-password"
    sku_name                           = "B_Standard_B1ms"
    storage_mb                         = 32768
    auto_grow_enabled                  = true
    backup_retention_days              = 7
    geo_redundant_backup_enabled       = false
    public_network_access_enabled      = false
    databases = [
      {
        name = "nextopsdb"
      }
    ]
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}
