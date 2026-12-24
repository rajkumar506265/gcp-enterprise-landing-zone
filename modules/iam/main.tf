variable "host_project" { type = string }
variable "region" { type = string }
variable "subnet_name" { type = string }
variable "network_users" { type = set(string) }

resource "google_compute_subnetwork_iam_member" "network_user" {
  for_each   = var.network_users
  project    = var.host_project
  region     = var.region
  subnetwork = var.subnet_name
  role       = "roles/compute.networkUser"
  member     = each.value
}
