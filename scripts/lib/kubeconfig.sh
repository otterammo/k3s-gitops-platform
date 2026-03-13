#!/usr/bin/env bash

ensure_kubeconfig() {
  local default_kubeconfig="${1:?default kubeconfig path is required}"

  : "${KUBECONFIG:=$default_kubeconfig}"
  export KUBECONFIG

  if [ ! -f "$KUBECONFIG" ]; then
    echo -e "${RED:-}Error: kubeconfig not found at $KUBECONFIG${NC:-}"
    exit 1
  fi
}
