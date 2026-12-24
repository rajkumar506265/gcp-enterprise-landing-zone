variable "host_project" { type = string }
variable "service_project" { type = string }
variable "region" { type = string }
variable "subnet_cidr" { type = string }

resource "google_compute_network" "shared" {
  project                 = var.host_project
  name                    = "sandbox-shared-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}
resource "google_compute_subnetwork" "workload" {
  project                  = var.host_project
  name                     = "sandbox-workload"
  region                   = var.region
  network                  = google_compute_network.shared.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}
resource "google_compute_shared_vpc_host_project" "host" {
  project = var.host_project
}
resource "google_compute_shared_vpc_service_project" "service" {
  host_project    = google_compute_shared_vpc_host_project.host.project
  service_project = var.service_project
}
output "subnet_name" {
  value = google_compute_subnetwork.workload.name
}
