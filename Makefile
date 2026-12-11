SHELL := /bin/bash

.PHONY: help setup db-up db-down db-logs backend-install backend-run backend-lint backend-test migrate mobile-get mobile-check mobile-build check

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

setup: ## Install backend and mobile dependencies
	cd backend && uv sync --frozen
	cd mobile && flutter pub get

db-up: ## Start local PostgreSQL with Docker Compose
	docker compose --env-file .env -f infra/docker-compose.yml up -d db

db-down: ## Stop local PostgreSQL
	docker compose --env-file .env -f infra/docker-compose.yml down

db-logs: ## Follow PostgreSQL logs
	docker compose --env-file .env -f infra/docker-compose.yml logs -f db

backend-install: ## Install backend dependencies
	cd backend && uv sync --frozen

backend-run: ## Run the API with reload
	cd backend && uv run uvicorn app.main:app --reload --no-access-log

backend-lint: ## Format check, lint, and type-check the backend
	cd backend && uv run ruff format --check .
	cd backend && uv run ruff check .
	cd backend && uv run mypy app tests

backend-test: ## Run backend tests (requires PostgreSQL)
	cd backend && uv run pytest

migrate: ## Apply database migrations
	cd backend && uv run alembic upgrade head

mobile-get: ## Resolve Flutter dependencies
	cd mobile && flutter pub get

mobile-check: ## Format check, analyze, and test the mobile app
	cd mobile && dart format --output=none --set-exit-if-changed lib test
	cd mobile && flutter analyze
	cd mobile && flutter test

mobile-build: ## Build a debug APK
	cd mobile && flutter build apk --debug

check: backend-lint backend-test mobile-check ## Run all local checks
