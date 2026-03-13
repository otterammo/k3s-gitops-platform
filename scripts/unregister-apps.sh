#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_DIR="$ROOT_DIR/manifests/bootstrap"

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

if ! kubectl get namespace argocd > /dev/null 2>&1; then
  echo -e "${YELLOW}ArgoCD namespace not found; nothing to unregister${NC}"
  exit 0
fi

echo -e "${YELLOW}Deleting bootstrap ArgoCD applications...${NC}"
echo ""

for tpl in "$TEMPLATE_DIR"/app-*.yaml; do
  [ -f "$tpl" ] || continue

  app_name=$(awk '
    /^metadata:[[:space:]]*$/ {in_meta=1; next}
    in_meta && /^[[:space:]]*name:[[:space:]]*/ {print $2; exit}
    in_meta && /^[^[:space:]]/ {in_meta=0}
  ' "$tpl")

  if [ -z "$app_name" ]; then
    app_name=$(basename "$tpl")
    app_name="${app_name#app-}"
    app_name="${app_name%.yaml}"
  fi

  echo -e "${YELLOW}Deleting ${app_name}...${NC}"
  kubectl -n argocd delete application "$app_name" --ignore-not-found --wait=false
done

echo ""
echo -e "${GREEN}Bootstrap applications unregistered${NC}"
