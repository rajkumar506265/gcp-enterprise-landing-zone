output "project_ids" {
  value = module.projects.ids
}

output "shared_subnet" {
  value = module.network.subnet_name
}
