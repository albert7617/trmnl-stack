REPO_TW_POWER_PLANT=https://github.com/albert7617/PowerPlant.git
REPO_TRMNL_JAPANESE=https://github.com/albert7617/trmnl-japanese.git
REPO_TRMNL_STEAM_PL=https://github.com/albert7617/trmnl-steam-current-player.git
TW_POWER_PLANT_DIR=tw-power-plant
TRMNL_JAPANESE_DIR=trmnl-japanese
TRMNL_STEAM_PL_DIR=trmnl-steam-current-player
ENV_FILE=.env

.PHONY: all clone build clean composebuild composeup composedown composeclean

all: clone composebuild composeup

clone:
	git clone $(REPO_TW_POWER_PLANT) $(TW_POWER_PLANT_DIR)
	mkdir -p $(TW_POWER_PLANT_DIR)/data
	git clone $(REPO_TRMNL_JAPANESE) $(TRMNL_JAPANESE_DIR)
	mkdir -p $(TRMNL_JAPANESE_DIR)/data
	git clone $(REPO_TRMNL_STEAM_PL) $(TRMNL_STEAM_PL_DIR)
	mkdir -p $(TRMNL_STEAM_PL_DIR)/data

build:
	docker-compose -f docker-compose.yml build

up:
	docker-compose -f docker-compose.yml --env-file $(ENV_FILE) up -d

down:
	docker-compose -f docker-compose.yml down

clean: down
	docker-compose -f docker-compose.yml rm -fv
	docker volume prune -f

rebuild: down
	docker-compose -f docker-compose.yml --env-file $(ENV_FILE) up --build -d

update: down
	@echo "Updating services..."
	@if [ -d "$(TW_POWER_PLANT_DIR)" ] && [ -d "$(TW_POWER_PLANT_DIR)/.git" ]; then \
		echo "Updating tw-power-plant from git..."; \
		cd $(TW_POWER_PLANT_DIR) && git pull; \
	else \
		echo "tw-power-plant directory not found or not a git repo"; \
	fi
	@if [ -d "$(TRMNL_JAPANESE_DIR)" ] && [ -d "$(TRMNL_JAPANESE_DIR)/.git" ]; then \
		echo "Updating trmnl-japanese from git..."; \
		cd $(TRMNL_JAPANESE_DIR) && git pull; \
	else \
		echo "trmnl-japanese directory not found or not a git repo"; \
	fi
	@if [ -d "$(TRMNL_STEAM_PL_DIR)" ] && [ -d "$(TRMNL_STEAM_PL_DIR)/.git" ]; then \
		echo "Updating trmnl-steam-current-player from git..."; \
		cd $(TRMNL_STEAM_PL_DIR) && git pull; \
	else \
		echo "trmnl-japanese directory not found or not a git repo"; \
	fi
	docker-compose -f docker-compose.yml --env-file $(ENV_FILE) up --build -d


distclean:
	rm -rf $(TW_POWER_PLANT_DIR)
	rm -rf $(TRMNL_JAPANESE_DIR)
	rm -rf $(TRMNL_STEAM_PL_DIR)
