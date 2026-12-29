rgs = {

  nextops-rg-qa = {
    name     = "nextops-rg-qa"
    location = "Central india"
  }
  rg2 = {
    name     = "rg2"
    location = "Central india"
  }
}
storage = {
  stg1 = {
    name                     = "nextops-qa-storageaccount123654"
    resource_group_name      = "nextops-rg-qa"
    location                 = "Central india"
    account_tier             = "Standard"
    account_replication_type = "GRS"
  }
}
cnt = {
  cnt1 = {
    name = "container123654"

    storage_account_name = "nextops-qa-storageaccount123654"
    resource_group_name  = "nextops-rg-qa"

    container_access_type = "private"
  }
}

vnets = {
  nextops-vnet = {
    name                = "nextops-vnet"
    address_space       = ["10.0.0.0/16"]
    location            = "Central india"
    resource_group_name = "nextops-rg-qa"
  }
}

subnets = {
  nextops-subnet1 = {
    name                 = "nextops-subnet1"
    location             = "Central india"
    resource_group_name  = "nextops-rg-qa"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }
  nextops-subnet2 = {
    name                 = "nextops-subnet2"
    location             = "Central india"
    resource_group_name  = "nextops-rg-qa"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.2.0/24"]
  }
  azurebastion = {
    name                 = "AzureBastionSubnet"
    location             = "Central india"
    resource_group_name  = "nextops-rg-qa"
    virtual_network_name = "nextops-vnet"
    address_prefixes     = ["10.0.3.0/24"]
  }
}

nics = {
  nic1 = {
    name                          = "nic1"
    location                      = "Central india"
    resource_group_name           = "nextops-rg-qa"
    virtual_network_name          = "nextops-vnet"
    name_ip_configuration         = "ipconfig1"
    subnet_name                   = "nextops-subnet2"
    private_ip_address_allocation = "Dynamic"
    pip_name                      = "pip1"
  }
}
ips = {
  ip1 = {
    name                = "pip1"
    location            = "Central india"
    resource_group_name = "nextops-rg-qa"
    allocation_method   = "Dynamic"
  }
}
vms = {
  vm1 = {
    name                  = "vm1"
    location              = "Central india"
    resource_group_name   = "nextops-rg-qa"
    network_interface_ids = ["${azurerm_network_interface.nic1.id}"]
    vm_size               = "Standard_DV2s_v3"

    storage_image_reference = {
      publisher = "Canonical"
      offer     = "UbuntuServer"
      sku       = "18.04-LTS"
      version   = "latest"
    }

    storage_os_disk = {
      name              = "myosdisk1"
      caching           = "ReadWrite"
      create_option     = "FromImage"
      managed_disk_type = "Standard_LRS"
    }

    os_profile = {
      computer_name  = "hostname"
      admin_username = "adminuser"
      admin_password = "Password1234!"
    }

    os_profile_linux_config = {
      disable_password_authentication = false
    }
  }
}
postgresql_servers = {
  psql1 = {
    name                          = "nextopspsql"
    resource_group_name           = "nextops-rg-qa"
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
