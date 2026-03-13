#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/scripts/lib/kubeconfig.sh"

GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m"

ensure_kubeconfig "$ROOT_DIR/kubeconfig"

ARGOCD_VERSION="${ARGOCD_VERSION:-v2.13.3}"

echo -e "${YELLOW}Installing ArgoCD ${ARGOCD_VERSION}...${NC}"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

echo -e "${YELLOW}Waiting for ArgoCD server to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s

echo -e "${YELLOW}Creating ArgoCD projects...${NC}"
kubectl apply -f "$ROOT_DIR/manifests/bootstrap/projects.yaml"

echo -e "${YELLOW}Exposing ArgoCD on Tailscale NodePort...${NC}"
kubectl apply -f "$ROOT_DIR/manifests/bootstrap/argocd-tailscale-service.yaml"
ARGOCD_NODEPORT=$(kubectl -n argocd get svc argocd-server-tailscale -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || true)

# Control plane Tailscale IP from .env (set CONTROL_PLANE_TS_IP in .env or environment)
CONTROL_PLANE_TS_IP="${CONTROL_PLANE_TS_IP:-}"
CONTROL_PLANE_TS_HOST="${CONTROL_PLANE_TS_IP#http://}"
CONTROL_PLANE_TS_HOST="${CONTROL_PLANE_TS_HOST#https://}"
CONTROL_PLANE_TS_HOST="${CONTROL_PLANE_TS_HOST%%/*}"
CONTROL_PLANE_TS_HOST="${CONTROL_PLANE_TS_HOST%%:*}"

echo ""
echo -e "${GREEN}ArgoCD installed successfully!${NC}"
echo ""
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d 2>/dev/null || echo "(already changed)")
echo -e "Admin password: ${YELLOW}${ARGOCD_PASSWORD}${NC}"
echo ""
if [ -n "$CONTROL_PLANE_TS_HOST" ]; then
  echo -e "Access UI on Tailnet:"
  echo -e "  ${YELLOW}https://${CONTROL_PLANE_TS_HOST}:${ARGOCD_NODEPORT:-<nodeport>}${NC}"
else
  echo -e "${YELLOW}Access via Tailscale IP (set CONTROL_PLANE_TS_IP in .env):${NC}"
  echo -e "  https://<tailscale-ip>:${ARGOCD_NODEPORT:-<nodeport>}"
fi
echo ""
echo -e "Alternative (local): ${YELLOW}kubectl port-forward svc/argocd-server -n argocd 8080:443${NC}"
