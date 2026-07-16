# Grant GKE nodes access to pull images from Artifact Registry in jkwng-images project
resource "google_artifact_registry_repository_iam_member" "ar_reader" {
  project    = var.artifact_registry_project_id
  location   = var.artifact_registry_repository_location
  repository = var.artifact_registry_repository_name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.gke_sa.email}"
}

# Grant GKE default node service account role for logging, monitoring, and metrics
resource "google_project_iam_member" "gke_node_default_sa" {
  project = module.service_project.project_id
  role    = "roles/container.defaultNodeServiceAccount"
  member  = "serviceAccount:${google_service_account.gke_sa.email}"
}
