# SeaweedFS Cluster Deployment (Dev & Prod Flavors)

This directory contains the custom resource configurations for deploying SeaweedFS clusters using the SeaweedFS Operator.

## Operational Flavors

| Setting | Dev (`seaweedfs-dev.yaml`) | Prod (`seaweedfs-prod.yaml`) |
|---|---|---|
| **Environment Label** | `environment: dev` | `environment: prod` |
| **Volume Storage** | GCP Persistent Disk (`standard-rwo`) | Local SSD (`local-storage` via Local PV) |
| **Node Pool Type** | Spot / Preemptible VMs | On-Demand VMs (`use_spot_vms = false`) |
| **S3 Gateway Placement** | `filer-node-pool` (`seaweedfs.com/role: filer`) | `filer-node-pool` (`seaweedfs.com/role: filer`) |
| **Component Placement** | Full Node (Requests/Limits) + Pod Anti-Affinity | Full Node (Requests/Limits) + Pod Anti-Affinity |

## Deployment Instructions

### Deploying Dev Environment:
```bash
# 1. Apply the Dev Custom Resource (Persistent Disk backed)
kubectl apply -f cluster/seaweedfs-dev.yaml

# 2. Watch pod startup and node scaling
kubectl get pods -w
```

### Deploying Prod Environment:
```bash
# 1. Deploy the Local Volume Provisioner first
kubectl apply -f resources/local-volume-provisioner/

# 2. Update Terraform to use On-Demand node pools if provisioning prod cluster:
# cd terraform && terraform apply -var-file=terraform.prod.tfvars

# 3. Apply the Prod Custom Resource (Local SSD backed)
kubectl apply -f cluster/seaweedfs-prod.yaml
```
