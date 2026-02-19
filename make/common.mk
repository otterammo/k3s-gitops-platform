# Shared settings and helpers

GREEN := \033[0;32m
YELLOW := \033[1;33m
RED := \033[0;31m
NC := \033[0m

DEFAULT_KUBECONFIG := $(HOME)/.kube/config
REPO_KUBECONFIG := $(PWD)/kubeconfig
KUBECONFIG_FROM_ENV := $(strip $(KUBECONFIG))

ifneq ($(KUBECONFIG_FROM_ENV),)
  # Respect explicit KUBECONFIG when it exists or is a list; otherwise fall back.
  ifneq ($(findstring :,$(KUBECONFIG_FROM_ENV)),)
    KUBECONFIG := $(KUBECONFIG_FROM_ENV)
  else ifneq (,$(wildcard $(KUBECONFIG_FROM_ENV)))
    KUBECONFIG := $(KUBECONFIG_FROM_ENV)
  else ifneq (,$(wildcard $(DEFAULT_KUBECONFIG)))
    KUBECONFIG := $(DEFAULT_KUBECONFIG)
  else
    KUBECONFIG := $(REPO_KUBECONFIG)
  endif
else ifneq (,$(wildcard $(DEFAULT_KUBECONFIG)))
  KUBECONFIG := $(DEFAULT_KUBECONFIG)
else
  KUBECONFIG := $(REPO_KUBECONFIG)
endif
KUBE := KUBECONFIG=$(KUBECONFIG) kubectl
HELM := KUBECONFIG=$(KUBECONFIG) helm
ANSIBLE := ansible-playbook

.DEFAULT_GOAL := help

PHONY :=

# One-line shell helpers so they work inside recipes
require_kubeconfig = if echo "$(KUBECONFIG)" | grep -q ":"; then \
  found=0; \
  for f in $$(echo "$(KUBECONFIG)" | tr ':' ' '); do \
    if [ -f "$$f" ]; then found=1; break; fi; \
  done; \
  if [ "$$found" -eq 0 ]; then \
    echo "$(RED)Error: kubeconfig not found in KUBECONFIG list$(NC)"; \
    exit 1; \
  fi; \
elif [ ! -f "$(KUBECONFIG)" ]; then \
  echo "$(RED)Error: kubeconfig not found at $(KUBECONFIG)$(NC)"; \
  exit 1; \
fi

require_env = if [ -z "$$$(1)" ]; then \
  echo "$(RED)Error: $(1) not set$(NC)"; \
  echo "Please set it in .env (auto-loaded by Makefile)"; \
  exit 1; \
fi

confirm_destroy = read -p "$(1) " confirm && [ "$$confirm" = "yes" ] || exit 1

banner = echo "$(2)=========================================$(NC)"; \
  echo "$(2)  $(1)$(NC)"; \
  echo "$(2)=========================================$(NC)"
