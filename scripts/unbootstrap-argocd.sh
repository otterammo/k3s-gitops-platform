#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m"

: "${KUBECONFIG:=$ROOT_DIR/kubeconfig}"
export KUBECONFIG

if [ ! -f "$KUBECONFIG" ]; then
  echo -e "${RED}Error: kubeconfig not found${NC}"
  exit 1
fi

ARGOCD_VERSION="${ARGOCD_VERSION:-v2.13.3}"
ARGOCD_INSTALL_URL="https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

echo -e "${YELLOW}Removing bootstrap service and projects...${NC}"
kubectl delete -f "$ROOT_DIR/manifests/bootstrap/argocd-tailscale-service.yaml" --ignore-not-found
kubectl delete -f "$ROOT_DIR/manifests/bootstrap/projects.yaml" --ignore-not-found

echo -e "${YELLOW}Removing ArgoCD install resources...${NC}"
kubectl delete -n argocd -f "$ARGOCD_INSTALL_URL" --ignore-not-found --wait=false || true

echo -e "${YELLOW}Removing argocd namespace...${NC}"
kubectl delete namespace argocd --ignore-not-found --wait=false

echo ""
echo -e "${GREEN}ArgoCD bootstrap resources removed${NC}"
