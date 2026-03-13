##@ GitOps
all: ## Run full GitOps bootstrap (ArgoCD, secrets, apps, status)
	@$(MAKE) bootstrap-argocd
	@$(MAKE) create-all-secrets
	@$(MAKE) register-apps
	@$(MAKE) gitops-status

bootstrap-argocd: ## Install ArgoCD on the cluster
	@echo "$(GREEN)Bootstrapping ArgoCD...$(NC)"
	@bash scripts/bootstrap-argocd.sh

unbootstrap-argocd: ## Undo bootstrap-argocd (remove ArgoCD bootstrap resources)
	@$(call banner,Removing ArgoCD Bootstrap,$(RED))
	@echo ""
	@$(call confirm_destroy,This will remove ArgoCD controllers and bootstrap resources. Type 'yes' to continue:)
	@echo ""
	@bash scripts/unbootstrap-argocd.sh

create-all-secrets: ## Create all application secrets (Tailscale, MinIO, Longhorn)
	@echo "$(GREEN)Creating application secrets...$(NC)"
	@bash scripts/create-all-secrets.sh

delete-all-secrets: ## Undo create-all-secrets (delete bootstrap secrets)
	@$(call banner,Deleting Bootstrap Secrets,$(RED))
	@echo ""
	@$(call confirm_destroy,This will delete Tailscale/MinIO/Longhorn bootstrap secrets. Type 'yes' to continue:)
	@echo ""
	@bash scripts/delete-all-secrets.sh

register-apps: ## Register application repos with ArgoCD
	@echo "$(GREEN)Registering ArgoCD applications...$(NC)"
	@bash scripts/register-apps.sh

unregister-apps: ## Undo register-apps (delete bootstrap ArgoCD Applications)
	@$(call banner,Unregistering ArgoCD Applications,$(RED))
	@echo ""
	@$(call confirm_destroy,This will delete bootstrap ArgoCD Application resources. Type 'yes' to continue:)
	@echo ""
	@bash scripts/unregister-apps.sh

gitops-status: ## Show ArgoCD application sync status
	@$(call require_kubeconfig)
	@echo "$(GREEN)ArgoCD Application Status$(NC)"
	@echo ""
	@$(KUBE) get applications -n argocd 2>/dev/null || echo "ArgoCD not installed"

gitops-destroy: ## Remove ArgoCD and all managed applications
	@$(call banner,Removing ArgoCD,$(RED))
	@echo ""
	@$(call confirm_destroy,This will remove ArgoCD and all managed applications. Type 'yes' to continue:)
	@echo ""
	@$(KUBE) delete namespace argocd --timeout=120s 2>/dev/null || echo "ArgoCD namespace already removed"
	@echo "$(GREEN)ArgoCD removed$(NC)"

PHONY += all bootstrap-argocd unbootstrap-argocd create-all-secrets delete-all-secrets register-apps unregister-apps gitops-status gitops-destroy
