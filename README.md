# k3s-gitops-platform

ArgoCD bootstrap, secret creation, and application registration for the k3s homelab cluster.

Extracted from `k3s-infra` as part of the Phase 1 repository decomposition.
See [REPO-SPLIT.md](https://github.com/OWNER/k3s-infra/blob/main/docs/REPO-SPLIT.md) for the full plan.

## Prerequisites

- `kubectl` configured (place `kubeconfig` in repo root or set `KUBECONFIG` env var)
- `.env` populated from `.env.example`

Input contracts consumed from upstream repos:
- `kubeconfig` — from `k3s-cluster-bootstrap`
- `CONTROL_PLANE_TS_IP` — from `k3s-cluster-bootstrap` `artifacts/cluster-info.env`

## Usage

```bash
cp .env.example .env
# edit .env

make bootstrap-argocd      # Install ArgoCD
make create-all-secrets    # Create Tailscale/MinIO/Longhorn secrets
make register-apps         # Register app repos with ArgoCD
make gitops-status         # Check sync status
make all                   # Run full GitOps bootstrap flow
```

### Undo targets

```bash
make unregister-apps       # Remove ArgoCD Application CRDs
make delete-all-secrets    # Delete bootstrap secrets
make unbootstrap-argocd    # Remove ArgoCD bootstrap resources
make gitops-destroy        # Remove ArgoCD namespace entirely
```

## Structure

```
manifests/bootstrap/   ArgoCD Application CRDs and Projects
scripts/               Bootstrap automation scripts
make/                  Modular Makefile includes
```

## Sync Wave Order

| Wave | App |
|------|-----|
| 10 | MinIO (no dependencies) |
| 15 | Tailscale Operator |
| 20 | Longhorn (depends on MinIO for S3 backups) |
| 30 | Jellyfin (depends on Longhorn for PVCs) |
