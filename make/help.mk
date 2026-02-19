##@ Meta
help: ## Show this help
	@echo "========================================="
	@echo "  k3s GitOps Platform"
	@echo "========================================="
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make <target>\n"} \
		/^##@/ {printf "\n%s\n", substr($$0,5)} \
		/^[a-zA-Z0-9_.-]+:.*##/ {printf "  \033[0;32m%-28s\033[0m %s\n", $$1, $$2}' \
		$(MAKEFILE_LIST)

PHONY += help
