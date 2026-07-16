# Use the module to ensure APIs are enabled and create the subnet
module "service_project" {
  source = "github.com/jkwong888/tf-gcp-service-project"

  project_id                 = var.project_id
  shared_vpc_host_project_id = var.shared_vpc_host_project_id
  shared_vpc_network         = var.shared_vpc_network
  
  subnets = [
    {
      name            = var.subnetwork_name
      region          = var.region
      primary_range   = var.subnet_primary_range
      secondary_range = {
        pods     = var.subnet_pods_range
        services = var.subnet_services_range
      }
    }
  ]
}

# Data source to verify and reference existing VPC
data "google_compute_network" "shared_vpc" {
  name    = var.shared_vpc_network
  project = var.shared_vpc_host_project_id
}
