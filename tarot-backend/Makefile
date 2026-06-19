.PHONY: help run build tidy swag migrate-up migrate-down up down logs seed

# Local DSN (host = localhost) for running outside Docker.
LOCAL_DB ?= postgres://tarot:tarot@localhost:5432/tarot?sslmode=disable

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

run: ## Run the API locally (needs pg+redis up, .env present)
	go run ./cmd/api

build: ## Build the API binary
	go build -o bin/api ./cmd/api

tidy: ## go mod tidy
	go mod tidy

swag: ## Regenerate Swagger docs
	swag init -g cmd/api/main.go -o docs --parseDependency --parseInternal

migrate-up: ## Apply migrations to LOCAL_DB
	migrate -path migrations -database "$(LOCAL_DB)" up

migrate-down: ## Roll back one migration on LOCAL_DB
	migrate -path migrations -database "$(LOCAL_DB)" down 1

up: ## Start the full stack (pg, redis, migrate, api)
	docker compose up -d --build

down: ## Stop the stack
	docker compose down

logs: ## Tail api logs
	docker compose logs -f api
