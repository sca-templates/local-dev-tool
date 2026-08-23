SHELL := /bin/bash
.ONESHELL:
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := help

COMPOSE_FILE := compose.yml
COMPOSE_PROJECT_NAME := dev
COMPOSE := docker compose -f $(COMPOSE_FILE) -p $(COMPOSE_PROJECT_NAME)
NETWORK_NAME := kafka-network

.PHONY: help
help:
	@echo 'dev — MinIO + MailHog (local S3 & email sink)'
	@echo ''
	@echo '  make all       setup + up + validate (all-in-one)'
	@echo '  make setup     Create .env and kafka-network if missing (idempotent)'
	@echo '  make up        Start MinIO + MailHog'
	@echo '  make validate  Containers healthy + MinIO/MailHog endpoints reachable'
	@echo ''
	@echo '  make down      Stop and remove containers'
	@echo '  make restart   down + up'
	@echo '  make stop      Stop without removing'
	@echo '  make logs      Live logs'
	@echo '  make ps        Container status'
	@echo '  make clean     down -v + remove .env'

.PHONY: env
env:
	@test -f .env || { echo 'Creating .env from .env.example...'; cp .env.example .env; chmod 600 .env; }

.PHONY: network
network:
	@docker network inspect $(NETWORK_NAME) > /dev/null 2>&1 || { \
		echo "Creating network $(NETWORK_NAME)..."; \
		docker network create $(NETWORK_NAME); }

.PHONY: setup
setup: env network
	@echo '=== Setup complete. Next: make up ==='

.PHONY: up
up: env network
	@echo '=== Starting MinIO + MailHog ==='
	$(COMPOSE) up -d

.PHONY: validate
validate:
	@echo '=== Validating dev stack ==='
	scripts/validate.sh

.PHONY: all
all: setup up validate
	@echo ''
	@echo '============================================'
	@echo '  dev stack ready:'
	@echo '  MinIO   : S3 http://localhost:9000 · console http://localhost:9001'
	@echo '  MailHog : SMTP localhost:1025 · UI http://localhost:8025'
	@echo '============================================'

.PHONY: down
down:
	@echo '=== Stopping MinIO + MailHog ==='
	$(COMPOSE) down

.PHONY: restart
restart: down up

.PHONY: stop
stop:
	$(COMPOSE) stop

.PHONY: logs
logs:
	$(COMPOSE) logs -f

.PHONY: ps
ps:
	$(COMPOSE) ps

.PHONY: clean
clean:
	@echo '=== Removing containers, volume and .env (MinIO data lost) ==='
	$(COMPOSE) down -v
	rm -f .env
	@echo 'Done.'
