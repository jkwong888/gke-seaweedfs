# SeaweedFS Operator Installation

This directory contains configuration for installing the SeaweedFS Operator.

## Pre-requisites
*   Helm v3 (installed locally, e.g., in `~/bin/helm`)
*   Access to the GKE cluster `seaweedfs-gke`

## Installation Steps

1.  **Configure Cluster Access:**
    Ensure you have the credentials for the GKE cluster:
    ```bash
    gcloud container clusters get-credentials seaweedfs-gke --region=us-central1 --project=jkwng-kueue-dev
    ```

2.  **Add Helm Repository:**
    Add the official SeaweedFS Operator Helm repository:
    ```bash
    helm repo add seaweedfs-operator https://seaweedfs.github.io/seaweedfs-operator/
    helm repo update
    ```

3.  **Install the Operator:**
    Install the operator using Helm, passing the local `values.yaml` file (even if empty, it's good practice to reference it for future customization):
    ```bash
    helm install seaweedfs-operator seaweedfs-operator/seaweedfs-operator \
      --namespace seaweedfs-operator \
      --create-namespace \
      --values values.yaml
    ```

## Verification

To verify that the operator is running:
```bash
kubectl get pods -n seaweedfs-operator
```

The pods should be running on the `default-node-pool` (operator nodes) as it is the only untainted pool.
