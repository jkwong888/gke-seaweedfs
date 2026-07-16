variable "project_id" {
  type        = string
  description = "The ID of the service project where GKE will be created."
}

variable "shared_vpc_host_project_id" {
  type        = string
  description = "The ID of the host project for shared VPC."
}

variable "shared_vpc_network" {
  type        = string
  description = "The name of the shared VPC network."
}

variable "subnetwork_name" {
  type        = string
  description = "The name of the subnetwork to create."
}

variable "region" {
  type        = string
  description = "The region to deploy resources."
}

variable "subnet_primary_range" {
  type        = string
}

variable "subnet_pods_range" {
  type        = string
}

variable "subnet_services_range" {
  type        = string
}

variable "cluster_name" {
  type        = string
  description = "The name of the GKE cluster."
}

variable "operator_machine_type" {
  type        = string
  description = "Machine type for GKE default/operator nodes."
}

variable "operator_max_node_count" {
  type        = number
  description = "Maximum total number of operator nodes."
}

variable "master_machine_type" {
  type        = string
  description = "Machine type for SeaweedFS master nodes."
}

variable "master_max_node_count" {
  type        = number
  description = "Maximum total number of master nodes."
}

variable "volume_machine_type" {
  type        = string
  description = "Machine type for SeaweedFS volume nodes (must support local SSDs, e.g., N2)."
}

variable "volume_max_node_count" {
  type        = number
  description = "Maximum total number of volume nodes."
}

variable "volume_local_ssd_count" {
  type        = number
  description = "Number of local SSDs to attach to volume nodes."
}

variable "filer_machine_type" {
  type        = string
  description = "Machine type for SeaweedFS filer nodes."
}

variable "filer_max_node_count" {
  type        = number
  description = "Maximum total number of filer nodes."
}

variable "use_spot_vms" {
  type        = bool
  description = "Whether to use Spot VMs for node pools."
}

variable "master_ipv4_cidr_block" {
  type        = string
  description = "The IP range in CIDR notation for the GKE cluster control plane."
}

variable "artifact_registry_project_id" {
  type        = string
  description = "The ID of the project hosting the Artifact Registry."
}

variable "artifact_registry_repository_name" {
  type        = string
  description = "The name of the Artifact Registry repository."
}

variable "artifact_registry_repository_location" {
  type        = string
  description = "The location of the Artifact Registry repository."
}
