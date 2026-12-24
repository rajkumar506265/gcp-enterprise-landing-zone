module "projects" {
  source          = "../../modules/project-factory"
  folder_id       = var.folder_id
  billing_account = var.billing_account
  project_ids     = var.project_ids
}

module "network" {
  source           = "../../modules/shared-vpc"
  host_project     = module.projects.ids.host
  service_project  = module.projects.ids.workload
  region           = var.region
  subnet_cidr      = var.subnet_cidr
  depends_on       = [module.projects]
}

module "network_access" {
  source         = "../../modules/iam"
  host_project   = module.projects.ids.host
  region         = var.region
  subnet_name    = module.network.subnet_name
  network_users  = var.network_users
}

module "guardrail" {
  source         = "../../modules/organization-policy"
  count          = var.enable_key_creation_guardrail ? 1 : 0
  project_number = module.projects.workload_number
  depends_on     = [module.projects]
}

module "logging" {
  source            = "../../modules/cloud-logging"
  count             = var.enable_log_archive ? 1 : 0
  archive_project   = module.projects.ids.archive
  source_projects   = { host = module.projects.ids.host, workload = module.projects.ids.workload }
  location          = var.region
  depends_on        = [module.projects]
}
