.PHONY: help start stop clean logs status load-data

help: ## Muestra los comandos disponibles
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

start: ## Levanta PostgreSQL y Redis
	@cd infra && docker compose up -d
	@echo "Listo: PostgreSQL en 5432 y Redis en 6379"
	@echo "  Backend:  cd apps/backend && pnpm start:dev"
	@echo "  Frontend: cd apps/frontend && pnpm start"

stop: ## Detiene los contenedores
	@cd infra && docker compose down

clean: ## Detiene los contenedores y borra sus datos
	@cd infra && docker compose down -v

logs: ## Muestra los registros
	@cd infra && docker compose logs -f

status: ## Muestra el estado de los contenedores
	@cd infra && docker compose ps

load-data: ## Carga los datos de prueba (vacía las tablas antes)
	@cd apps/backend && pnpm seed
