variable "folder_id" { type = string }
variable "billing_account" { type = string }
variable "project_ids" { type = map(string) }

resource "google_project" "project" {
  for_each            = var.project_ids
  name                = each.value
  project_id          = each.value
  folder_id           = var.folder_id
  billing_account     = var.billing_account
  auto_create_network = false
  deletion_policy     = "PREVENT"
  labels              = { environment = "sandbox", managed_by = "terraform" }
}

locals {
  services = {
    host     = ["compute.googleapis.com", "logging.googleapis.com"]
    workload = ["compute.googleapis.com", "logging.googleapis.com", "orgpolicy.googleapis.com"]
    archive  = ["storage.googleapis.com", "logging.googleapis.com"]
  }
  enabled = merge([
    for key, services in local.services : {
      for service in services : "${key}/${service}" => { key = key, service = service }
    }
  ]...)
}

resource "google_project_service" "api" {
  for_each           = local.enabled
  project            = google_project.project[each.value.key].project_id
  service            = each.value.service
  disable_on_destroy = false
}

output "ids" {
  value = { for key, project in google_project.project : key => project.project_id }
}
output "workload_number" {
  value = google_project.project["workload"].number
}
