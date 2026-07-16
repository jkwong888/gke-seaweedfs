# Dedicated service account for GKE nodes
resource "google_service_account" "gke_sa" {
  account_id   = "seaweedfs-gke-sa"
  display_name = "SeaweedFS GKE Nodes Service Account"
  project      = module.service_project.project_id
}

# GKE Cluster
resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.region
  project  = module.service_project.project_id

  # Disable deletion protection for dev cluster
  deletion_protection = false

  # We use a separate node pool, so delete the default one
  remove_default_node_pool = true
  initial_node_count       = 1

  network    = data.google_compute_network.shared_vpc.id
  subnetwork = module.service_project.subnets[0].id

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }

  enable_shielded_nodes = true

  release_channel {
    channel = "REGULAR"
  }

  workload_identity_config {
    workload_pool = "${module.service_project.project_id}.svc.id.goog"
  }

  # Ensure APIs and subnet are ready before creating cluster
  depends_on = [module.service_project]
}

# Default Node Pool (for system workloads like SeaweedFS Operator)
resource "google_container_node_pool" "default_nodes" {
  name       = "default-node-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  project    = module.service_project.project_id
  
  # Start with 0 and let autoscaler scale to min (1)
  initial_node_count = 0
  
  autoscaling {
    total_min_node_count = 1
    total_max_node_count = var.operator_max_node_count
  }

  node_config {
    spot         = var.use_spot_vms
    machine_type = var.operator_machine_type

    service_account = google_service_account.gke_sa.email
    oauth_scopes    = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "seaweedfs.com/role" = "operator"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}

# Master Node Pool
resource "google_container_node_pool" "master_nodes" {
  name       = "master-node-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  project    = module.service_project.project_id
  
  initial_node_count = 0
  
  autoscaling {
    total_min_node_count = 0
    total_max_node_count = var.master_max_node_count
  }

  node_config {
    spot         = var.use_spot_vms
    machine_type = var.master_machine_type

    service_account = google_service_account.gke_sa.email
    oauth_scopes    = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "seaweedfs.com/role" = "master"
    }

    taint {
      key    = "seaweedfs.com/role"
      value  = "master"
      effect = "NO_SCHEDULE"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}

# Volume Node Pool (with local SSDs)
resource "google_container_node_pool" "volume_nodes" {
  name       = "volume-node-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  project    = module.service_project.project_id
  
  initial_node_count = 0
  
  autoscaling {
    total_min_node_count = 0
    total_max_node_count = var.volume_max_node_count
  }

  node_config {
    spot         = var.use_spot_vms
    machine_type = var.volume_machine_type

    service_account = google_service_account.gke_sa.email
    oauth_scopes    = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "seaweedfs.com/role" = "volume"
    }

    taint {
      key    = "seaweedfs.com/role"
      value  = "volume"
      effect = "NO_SCHEDULE"
    }

    # Configure Local SSDs (NVMe)
    local_ssd_count = var.volume_local_ssd_count

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}

# Filer Node Pool
resource "google_container_node_pool" "filer_nodes" {
  name       = "filer-node-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  project    = module.service_project.project_id
  
  initial_node_count = 0
  
  autoscaling {
    total_min_node_count = 0
    total_max_node_count = var.filer_max_node_count
  }

  node_config {
    spot         = var.use_spot_vms
    machine_type = var.filer_machine_type

    service_account = google_service_account.gke_sa.email
    oauth_scopes    = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "seaweedfs.com/role" = "filer"
    }

    taint {
      key    = "seaweedfs.com/role"
      value  = "filer"
      effect = "NO_SCHEDULE"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}
