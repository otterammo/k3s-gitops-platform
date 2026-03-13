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

# Verify ArgoCD is running
if ! kubectl get namespace argocd > /dev/null 2>&1; then
  echo -e "${RED}Error: ArgoCD not installed. Run 'make bootstrap-argocd' first.${NC}"
  exit 1
fi

# Require all repo URLs used by bootstrap templates
required_repo_vars=(
  REPO_MINIO
  REPO_LONGHORN
  REPO_TAILSCALE_OPERATOR
  REPO_JELLYFIN
)

missing_repo_vars=()
for var_name in "${required_repo_vars[@]}"; do
  if [ -z "${!var_name:-}" ]; then
    missing_repo_vars+=("$var_name")
  fi
done

if [ "${#missing_repo_vars[@]}" -gt 0 ]; then
  echo -e "${RED}Error: Missing required application repo URLs in .env${NC}"
  printf '  - %s\n' "${missing_repo_vars[@]}"
  echo "Set all required REPO_* variables before running make register-apps"
  exit 1
fi

echo -e "${YELLOW}Registering ArgoCD applications...${NC}"
echo ""

TEMPLATE_DIR="$ROOT_DIR/manifests/bootstrap"

# Substitute env vars and apply
for tpl in "$TEMPLATE_DIR"/app-*.yaml; do
  [ -f "$tpl" ] || continue
  name=$(basename "$tpl")
  echo -e "${YELLOW}Applying ${name}...${NC}"
  envsubst '${REPO_MINIO} ${REPO_LONGHORN} ${REPO_TAILSCALE_OPERATOR} ${REPO_JELLYFIN}' < "$tpl" | kubectl apply -f -
done

echo ""
echo -e "${GREEN}Applications registered!${NC}"
echo -e "Check status: ${YELLOW}kubectl get applications -n argocd${NC}"
