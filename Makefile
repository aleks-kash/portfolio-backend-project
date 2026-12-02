.DEFAULT_GOAL := help

ifneq ($(filter artisan composer,$(firstword $(MAKECMDGOALS))),)
forwarded := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS)) $(ARGS)
.PHONY: artisan composer $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
artisan:
	docker compose exec app php artisan $(forwarded)
composer:
	docker compose exec app composer $(forwarded)
$(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS)):
	@:
else
.PHONY: help init install up down build restart logs ps shell bash artisan composer migrate fresh test clear db

help:
	@echo "help            Show available commands"
	@echo "init / install  Build and initialize the application"
	@echo "up / down       Start or stop containers"
	@echo "build           Rebuild and start containers"
	@echo "restart         Restart containers"
	@echo "logs / ps       Follow logs or show container status"
	@echo "shell / bash    Open a shell in the app container"
	@echo "artisan / composer  Run commands in the app container"
	@echo "migrate / fresh Run migrations / reset and seed the database"
	@echo "test / clear    Run tests / clear Laravel caches"
	@echo "db              Open the MariaDB client"

init install:
	@test -f .env || cp .env.example .env
	docker compose up -d --build
	docker compose exec -T app chmod -R a+rwX storage bootstrap/cache
	docker compose exec -T app composer install --no-interaction
	@grep -q '^APP_KEY=.' .env || docker compose exec -T app php artisan key:generate
	docker compose exec -T app php artisan migrate --force

up:
	docker compose up -d
down:
	docker compose down
build:
	docker compose up -d --build
restart:
	docker compose restart
logs:
	docker compose logs -f
ps:
	docker compose ps
shell bash:
	docker compose exec app bash
artisan:
	docker compose exec app php artisan $(ARGS)
composer:
	docker compose exec app composer $(ARGS)
migrate:
	docker compose exec app php artisan migrate
fresh:
	docker compose exec app php artisan migrate:fresh --seed
test:
	docker compose exec app php artisan test
clear:
	docker compose exec app php artisan optimize:clear
db:
	docker compose exec db mariadb -u laravel -psecret laravel
endif
