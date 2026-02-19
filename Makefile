MAKE_DIR := make

# Load .env if present so make targets can access required vars
ifneq (,$(wildcard .env))
  include .env
  export
endif

include $(MAKE_DIR)/common.mk
-include $(MAKE_DIR)/local.mk
include $(MAKE_DIR)/help.mk
include $(MAKE_DIR)/gitops.mk

.PHONY: $(PHONY)
