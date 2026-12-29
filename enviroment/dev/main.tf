module "resource_group" {
  source = "../../azureresourses/rg"
  rgs    = var.rgs
}

module "vnet" {
  depends_on = [module.resource_group]
  source     = "../../azureresourses/vnets"
  vnets      = var.vnets
}

module "subnet" {
  depends_on = [module.vnet]
  source     = "../../azureresourses/subnets"
  subnets    = var.subnets
}

module "public_ip" {
  depends_on = [module.resource_group]
  source     = "../../azureresourses/ips"
  ips        = var.ips
}

module "nic" {
  depends_on = [module.subnet, module.public_ip]
  source     = "../../azureresourses/nic"
  nics       = var.nics
}

module "keyvault" {
  depends_on                   = [module.resource_group]
  source                       = "../../azureresourses/keyvault"
  keyvaults                    = var.keyvaults
  kv_secrets                   = var.kv_secrets
  kv_secret_values             = var.kv_secret_values
  secret_user_role_assignments = var.secret_user_role_assignments
}

module "vm" {
  depends_on = [module.nic, module.keyvault]
  source     = "../../azureresourses/vms"
  vms        = var.vms
}

module "postgresql" {
  depends_on         = [module.resource_group, module.keyvault]
  source             = "../../azureresourses/postgresql"
  postgresql_servers = var.postgresql_servers
}
