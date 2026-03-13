#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m"

set -a
if [ -f "$ROOT_DIR/.env" ]; then
  # shellcheck disable=SC1090
  source "$ROOT_DIR/.env"
fi
set +a

: "${KUBECONFIG:=$ROOT_DIR/kubeconfig}"
export KUBECONFIG

if [ ! -f "$KUBECONFIG" ]; then
  echo -e "${RED}Error: kubeconfig not found${NC}"
  exit 1
fi

# --- Tailscale OAuth secret ---
if [ -n "${TAILSCALE_OAUTH_CLIENT_ID:-}" ] && [ -n "${TAILSCALE_OAUTH_CLIENT_SECRET:-}" ]; then
  echo -e "${YELLOW}Creating Tailscale OAuth secret...${NC}"
  kubectl create namespace tailscale --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n tailscale create secret generic operator-oauth \
    --from-literal=client_id="$TAILSCALE_OAUTH_CLIENT_ID" \
    --from-literal=client_secret="$TAILSCALE_OAUTH_CLIENT_SECRET" \
    --dry-run=client -o yaml | kubectl apply -f -
  echo -e "${GREEN}Tailscale OAuth secret created${NC}"
else
  echo -e "${YELLOW}Skipping Tailscale OAuth secret (credentials not set in .env)${NC}"
fi

echo ""

# --- MinIO root secret ---
MINIO_ROOT_USER="root"
MINIO_ROOT_PASSWORD="${MINIO_ROOT_PASSWORD:-}"

if [ -z "$MINIO_ROOT_PASSWORD" ]; then
  set +o pipefail
  MINIO_ROOT_PASSWORD="$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 32)"
  set -o pipefail
  echo -e "${YELLOW}Auto-generated MinIO root password${NC}"
fi

echo -e "${YELLOW}Creating MinIO root secret...${NC}"
kubectl create namespace minio --dry-run=client -o yaml | kubectl apply -f -
kubectl -n minio create secret generic minio-root \
  --from-literal=MINIO_ROOT_USER="$MINIO_ROOT_USER" \
  --from-literal=MINIO_ROOT_PASSWORD="$MINIO_ROOT_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -
echo -e "${GREEN}MinIO root secret created${NC}"

echo ""

# --- Longhorn backup secret (uses MinIO creds) ---
echo -e "${YELLOW}Creating Longhorn backup secret...${NC}"
kubectl create namespace longhorn-system --dry-run=client -o yaml | kubectl apply -f -
kubectl -n longhorn-system create secret generic longhorn-backup-credentials \
  --from-literal=AWS_ACCESS_KEY_ID="$MINIO_ROOT_USER" \
  --from-literal=AWS_SECRET_ACCESS_KEY="$MINIO_ROOT_PASSWORD" \
  --from-literal=AWS_ENDPOINTS="${MINIO_ENDPOINT:-http://minio.minio.svc.cluster.local:9000}" \
  --dry-run=client -o yaml | kubectl apply -f -
echo -e "${GREEN}Longhorn backup secret created${NC}"

echo ""
echo -e "${GREEN}All secrets created!${NC}"
