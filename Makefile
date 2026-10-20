COMPOSE := docker compose
EXEC    := $(COMPOSE) exec humble

export USER_UID := $(shell id -u)
export USER_GID := $(shell id -g)

.PHONY: build up stop down bash colcon

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d

stop:
	$(COMPOSE) stop

down:
	$(COMPOSE) down

bash:
	$(EXEC) bash

colcon:
	$(EXEC) bash -ic 'colcon build'
