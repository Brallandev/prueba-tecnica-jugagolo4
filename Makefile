# Makefile for managing the Docker Compose environment

# Default target
.DEFAULT_GOAL := help

# ==============================================================================
# VARIABLES
# ==============================================================================
COMPOSE_FILES := -f docker-compose.yml
PROJECT_NAME := scraper-project

# ==============================================================================
# MAIN TARGETS
# ==============================================================================

.PHONY: up
up: ## ✨ Start all services in detached mode
	@echo "Starting all services..."
	docker compose $(COMPOSE_FILES) up --build -d

.PHONY: down
down: ## 🛑 Stop and remove all services and volumes
	@echo "Stopping and removing all services..."
	docker compose $(COMPOSE_FILES) down -v --remove-orphans

.PHONY: restart
restart: down up ## 🔄 Restart all services

.PHONY: logs
logs: ## 📜 View logs for all services (or a specific one)
	@echo "Tailing logs. Use 'make logs service=scraper-api' for a specific service."
	docker compose $(COMPOSE_FILES) logs -f $(service)

.PHONY: ps
ps: ## 📊 Show the status of all running services
	@docker compose $(COMPOSE_FILES) ps

.PHONY: init
init: ## 🚀 Initialize Airflow (run this only the first time)
	@echo "Initializing Airflow..."
	docker compose $(COMPOSE_FILES) up airflow-init

.PHONY: test
test: ## 🧪 Run the test suite for the scraper-service
	@echo "Running tests for scraper-service..."
	docker compose $(COMPOSE_FILES) run --rm scraper-api pytest

# ==============================================================================
# HELPER TARGETS
# ==============================================================================

.PHONY: help
help: ## 🙋 Show this help message
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: clean
clean: ## 🧹 Clean up dangling Docker images and volumes
	@docker system prune -f
	@docker volume prune -f

.PHONY: shell
shell: ## 🐚 Get a shell inside a running service (e.g., make shell service=scraper-api)
	@docker compose $(COMPOSE_FILES) exec $(service) bash

.PHONY: db-shell
db-shell: ## 🐘 Connect to the PostgreSQL database
	@docker compose $(COMPOSE_FILES) exec postgres-db psql -U airflow -d proyectos_ley
