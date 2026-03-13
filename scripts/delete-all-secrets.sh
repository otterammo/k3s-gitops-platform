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

echo -e "${YELLOW}Deleting Tailscale OAuth secret...${NC}"
kubectl -n tailscale delete secret operator-oauth --ignore-not-found

echo -e "${YELLOW}Deleting MinIO root secret...${NC}"
kubectl -n minio delete secret minio-root --ignore-not-found

echo -e "${YELLOW}Deleting Longhorn backup credentials secret...${NC}"
kubectl -n longhorn-system delete secret longhorn-backup-credentials --ignore-not-found

echo ""
echo -e "${GREEN}Bootstrap secrets deleted${NC}"
