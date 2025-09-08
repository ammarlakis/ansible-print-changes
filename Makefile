# Makefile for Ansible Galaxy Collection
# Author: Ammar Lakis <ammar.lakis@gmail.com>

# Variables
COLLECTION_NAME = ammarlakis-print_changes
BUILD_DIR = build
NAMESPACE = ammarlakis
NAME = print_changes
VERSION = $(shell grep '^version:' galaxy.yml | cut -d' ' -f2)
TARBALL = $(BUILD_DIR)/$(COLLECTION_NAME)-$(VERSION).tar.gz

# Default target
.PHONY: help
help: ## Show this help message
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

# Build the collection
.PHONY: build
build: clean ## Build the Ansible Galaxy collection
	@echo "Building Ansible Galaxy collection..."
	@mkdir -p $(BUILD_DIR)
	ansible-galaxy collection build --output-path $(BUILD_DIR)
	@echo "Collection built successfully: $(TARBALL)"

# Install the collection
.PHONY: install
install: build ## Build and install the collection
	@echo "Installing collection..."
	ansible-galaxy collection install $(TARBALL) --force
	@echo "Collection installed successfully!"

# Test the collection
.PHONY: test
test: ## Run test playbook
	@echo "Running test playbook..."
	cd tests && ansible-playbook test-playbook.yml

# Test with the callback plugin enabled
.PHONY: test-callback
test-callback: install ## Install and test with callback plugin
	@echo "Testing with callback plugin enabled..."
	cd tests && ANSIBLE_STDOUT_CALLBACK=$(NAMESPACE).$(NAME).changed_only ansible-playbook test-playbook.yml

# Clean build artifacts
.PHONY: clean
clean: ## Clean build artifacts
	@echo "Cleaning build artifacts..."
	rm -rf $(BUILD_DIR)
	rm -f *.tar.gz

# Lint the collection
.PHONY: lint
lint: ## Run ansible-lint on the collection
	@echo "Linting collection..."
	ansible-lint plugins/

# Check collection structure
.PHONY: check
check: ## Validate collection structure
	@echo "Checking collection structure..."
	@echo "Files in collection:"
	@find . -type f -not -path './$(BUILD_DIR)/*' -not -path './.git/*' | sort
	@echo ""
	@echo "Validating galaxy.yml..."
	@python3 -c "import yaml; yaml.safe_load(open('galaxy.yml'))" && echo "galaxy.yml is valid YAML"

# Show collection info
.PHONY: info
info: ## Show collection information
	@echo "Collection Information:"
	@echo "  Namespace: $(NAMESPACE)"
	@echo "  Name: $(NAME)"
	@echo "  Version: $(VERSION)"
	@echo "  Tarball: $(TARBALL)"
	@echo ""
	@echo "Plugins:"
	@find plugins -name "*.py" -not -name "__init__.py" | sed 's|^|  |'

# Publish to Ansible Galaxy (requires API key)
.PHONY: publish
publish: build ## Publish collection to Ansible Galaxy
	@echo "Publishing to Ansible Galaxy..."
	@if [ -z "$(GALAXY_API_KEY)" ]; then \
		echo "Error: GALAXY_API_KEY environment variable not set"; \
		echo "Set it with: export GALAXY_API_KEY=your_api_key"; \
		exit 1; \
	fi
	ansible-galaxy collection publish $(TARBALL) --api-key $(GALAXY_API_KEY)

# Development targets
.PHONY: dev-install
dev-install: ## Install collection in development mode (editable)
	@echo "Installing collection in development mode..."
	@mkdir -p ~/.ansible/collections/ansible_collections/$(NAMESPACE)
	@ln -sf $(PWD) ~/.ansible/collections/ansible_collections/$(NAMESPACE)/$(NAME)
	@echo "Collection linked for development"

.PHONY: dev-uninstall
dev-uninstall: ## Uninstall development mode collection
	@echo "Removing development mode installation..."
	@rm -f ~/.ansible/collections/ansible_collections/$(NAMESPACE)/$(NAME)
	@echo "Development mode uninstalled"

# Create a release
.PHONY: release
release: clean lint check build ## Create a release (clean, lint, check, build)
	@echo "Release $(VERSION) created successfully!"
	@echo "Tarball: $(TARBALL)"
	@echo ""
	@echo "To publish to Ansible Galaxy:"
	@echo "  make publish GALAXY_API_KEY=your_api_key"

# Show collection dependencies
.PHONY: deps
deps: ## Show collection dependencies
	@echo "Collection dependencies:"
	@python3 -c "import yaml; deps = yaml.safe_load(open('galaxy.yml')).get('dependencies', {}); print('  None' if not deps else '\n'.join(f'  {k}: {v}' for k, v in deps.items()))"

# All targets for tab completion
.PHONY: all
all: release ## Build everything (alias for release)
