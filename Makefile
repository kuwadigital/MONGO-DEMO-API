# Makefile for mongo-restapi project
SHELL := /bin/bash

OS=$(shell uname)

PROJECT_SRC= $(CURDIR)/project-data/app
PROJECT_SQL_FILE= $(CURDIR)/project-data/db
PROJECT_INFRASTRUCTURE= $(CURDIR)/docker
MODULES_SRC= $(CURDIR)/project-data/modules
MODULES_SRC_RELATIVE= ../modules

include $(shell find ${PROJECT_INFRASTRUCTURE} -maxdepth 1 -name '.env*' ! -name '*.dist' | sort -n )


USER_UID=$(shell id -u)
USER_GID=$(shell id -g)


# set docker build environment based on env variable DOCKER_BUILD_ENVIRONMENT
DOCKER_COMPOSE_FILES=-f ${PROJECT_INFRASTRUCTURE}/docker-compose.yml
ifeq (${DOCKER_BUILD_ENVIRONMENT},DEV)
	ifeq (${OS},Darwin)
		DOCKER_COMPOSE_FILES=-f ${PROJECT_INFRASTRUCTURE}/docker-compose.yml  -f ${PROJECT_INFRASTRUCTURE}/docker-compose.dev.yml -f ${PROJECT_INFRASTRUCTURE}/docker-compose.dev.macos.yml
	else
		DOCKER_COMPOSE_FILES=-f ${PROJECT_INFRASTRUCTURE}/docker-compose.yml  -f ${PROJECT_INFRASTRUCTURE}/docker-compose.dev.yml
	endif
else ifeq (${DOCKER_BUILD_ENVIRONMENT},PROD)
	DOCKER_COMPOSE_FILES=-f ${PROJECT_INFRASTRUCTURE}/docker-compose.yml
else ifeq (${DOCKER_BUILD_ENVIRONMENT},JENKINS)
	DOCKER_COMPOSE_FILES=-f ${PROJECT_INFRASTRUCTURE}/docker-compose.yml -f ${PROJECT_INFRASTRUCTURE}/docker-compose.jenkins.yml
endif


# set debug output option
ifeq (${MAKE_DEBUG_OUTPUT}, 0)
    DEBUG_OUTPUT_OPTION=2>&1> /dev/null
else
    DEBUG_OUTPUT_OPTION=
endif


help:
	@tabs 4
	@echo ""
	@echo ""
	@echo "usage: make COMMAND"
	@echo ""
	@echo "Application commands:"
	@echo "====================="
	@echo "  app-build-start			Create, start the docker containers and load the application dependencies and database."
	@echo "  app-destroy				Destroy the docker containers and delete the application dependencies."
	@echo "  app-rebuild-start			Execute app-destroy and app-build-start."
	@echo "  app-start					Start the docker containers and update the application dependencies."
	@echo "  app-stop					Stop the docker containers."
	@echo "  app-restart				Execute app-stop and app-start."
	@echo "  app-logs					Show logs of your application."
	@echo "  app-db-import				Import dev-data from SQL-File into the database."
	@echo "  app-db-export				Export dev-data from database into SQL-File."
	@echo "  app-component-init			Load the application dependencies."
	@echo "  app-component-clean		Delete the application dependencies."
	@echo "  app-component-recreate		Execute app-component-clean and app-component-init"
	@echo "  app-component-update		Update the application dependencies."
	@echo "  app-assets-init			Build application assets."
	@echo "  app-assets-clean			Delete the application assets."
	@echo "  app-assets-recreate		Execute app-assets-clean and app-assets-init"
	@echo "  app-clear-cache			Clear cache of your application."
	@echo "  app-cli					Run application command inside of web container: make app-cli param=\"help\"."
	@echo "  app-codestyle				Run code style check"
	@echo "  app-unittest				Run app unit test"
	@echo "  app-functionaltest			Run app funcational test"
	@echo "  app-smoketest				Run smoke test - infrastructur- / service dependencies"
	@echo "  app-fixtures-load:			Load fixture data in the database"
	@echo "  app-deployment-post:		Run some step after deployment (e.g. db-migration etc..)"
	@echo ""
	@echo ""
	@echo "Sonarqube service:"
	@echo "====================="
	@echo "  sonarqube-scan				Start sonarqube scanner and analyze source code. Open the url ${SONARQUBE_URL} with your browser and open the project \"${COMPOSE_PROJECT_NAME}\"."
	@echo ""
	@echo ""
	@echo "Apache service:"
	@echo "====================="
	@echo "  apache-shell				Login into the container."
	@echo "  apache-shell-root			Login into the container with root user."
	@echo "  apache-logs                Show logs of apache service."
	@echo "  apache-cron-logs           Show logs of cronjob."
	@echo "  apache-restart				Restart docker container."
	@echo "  apache-macos-magicsync-logs Show macOS magicsync logs."
	@echo ""
	@echo ""
	@echo "MySQL service:"
	@echo "====================="
	@echo "  mysql-shell				Login into the container."
	@echo "  mysql-shell-root			Login into the container with root user."
	@echo "  mysql-logs                 Show logs of service."
	@echo "  mysql-restart				Restart docker container."
	@echo "  mysql-macos-magicsync-logs	Show macOS magicsync logs."
	@echo ""
	@echo ""
	@echo "Mongo service:"
	@echo "====================="
	@echo "  mongo-shell				Login into the container."
	@echo "  mongo-shell-root			Login into the container with root user."
	@echo "  mongo-logs                 Show logs of service."
	@echo "  mongo-restart				Restart docker container."
	@echo "  mongo-macos-magicsync-logs	Show macOS magicsync logs."
	@echo ""
	@echo ""
	@echo "MacOS magicsync service:"
	@echo "====================="
	@echo "  macos-magicsync-start      Start docker containers for syncing."
	@echo "  macos-magicsync-stop       Stop docker containers for syncing."
	@echo "  macos-magicsync-clean      Destroy docker containers for syncing."
	@echo "  macos-magicsync-sync       Execute syncing processes."
	@echo "  macos-magicsync-logs       Prints last 100 lines of daemon log. Only for use with docker-sync started in background."
	@echo ""
	@echo ""
	@echo "Docker commands:"
	@echo "====================="
	@echo "  docker-build-start			Create and start the docker containers."
	@echo "  docker-destroy				Destroy the docker containers."
	@echo "  docker-rebuild-start		Execute docker-destroy and docker-build-start."
	@echo "  docker-start				Start the docker containers."
	@echo "  docker-stop				Stop the docker containers."
	@echo "  docker-restart				Execute docker-stop and docker-start."
	@echo "  docker-service-restart     Restart single docker-compose service: make docker-service-restart service=docker-compose-service-name"
	@echo "  docker-container-restart	Restart single docker container: make docker-container-restart container=docker-container-name"
	@echo "  docker-status				Show running status of the docker containers."
	@echo "  docker-logs				Show logs of the docker containers or given docker-compose service : make docker-logs service=\"docker-compose-service-name\""
	@echo "  docker-container-logs		Show logs of the docker given container: make docker-container-logs container=\"docker-container-name\""
	@echo "  docker-cli					Execute a bash command on the given docker-compose service: make docker-cli service=\"docker-compose-service-name\" command=\"ls -la\""
	@echo "  docker-container-cli       Execute a bash command on the given container: make docker-cli container=\"docker-container-name\" command=\"ls -la\""
	@echo "  docker-cli-root			Execute a bash command as root on the given docker-compose service: make docker-cli service=\"docker-compose-service-name\" command=\"ls -la\""
	@echo "  docker-container-cli-root  Execute a bash command as root on the given container: make docker-cli container=\"docker-container-name\" command=\"ls -la\""
	@echo "  docker-config				Show docker container config"
	@echo ""
	@echo ""

#####################
#### HELPER FUNCTION
#####################
create-init-folder:
	@if [ ! -d  "$(HOME)/.composer" ]; then mkdir $(HOME)/.composer; fi
	@if [ ! -d  "$(HOME)/.ssh" ]; then mkdir $(HOME)/.ssh; fi


macos-waiting-for-magicsync:
	@if [ "${OS}" == "Darwin" ]; then sleep ${MAGICSYNC_WAITINGTIME}; fi


macos-magicsync-start:
	@if [ "${OS}" == "Darwin" ]; then docker-sync start -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi


macos-magicsync-stop:
	@if [ "${OS}" == "Darwin" ]; then docker-sync stop -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi


macos-magicsync-clean:
	@if [ "${OS}" == "Darwin" ]; then docker-sync clean -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi


macos-magicsync-sync:
	@if [ "${OS}" == "Darwin" ]; then docker-sync sync -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi

macos-magicsync-list:
	@if [ "${OS}" == "Darwin" ]; then docker-sync list -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi


macos-magicsync-logs:
	@if [ "${OS}" == "Darwin" ]; then docker-sync logs -c ${PROJECT_INFRASTRUCTURE}/docker-sync.yml; fi


#####################
### APPLICATION
#####################
app-build-start: docker-build-start app-db-import app-component-init


app-destroy: app-component-clean docker-destroy


app-rebuild-start: app-destroy app-build-start


app-start: docker-start


app-stop: docker-stop


app-restart: app-stop app-start


app-logs:
	@tail -f ${PROJECT_SRC}/var/log/dev.log


app-db-import: app-db-import-mongo app-db-import-mysql


app-db-available-mysql:
	@echo "CHECK AVAILABILITY OF MYSQL-SERVICE ..."

	@while ! (docker-compose ${DOCKER_COMPOSE_FILES} exec -T ${MYSQL_SERVICE} mysql -u ${MYSQL_USER} -p${MYSQL_PASSWORD} --execute='show databases;'); do \
  		sleep 1; \
		WAIT=$$(($$WAIT + 1));  \
		echo  ">> Mysql service is not available - Waiting $${WAIT}s";  \
		if [ "$$WAIT" -gt 120 ]; then  \
			echo ">> Error: Timeout 120s by waiting for Mysql service";  \
			exit 1;  \
		fi  \
	done
	@echo ">> Mysql service is now available"
	@sleep 2;
	@echo
	@echo


app-db-import-mysql: app-db-available-mysql
	@echo "IMPORT MYSQL-DATABASE ..."
	@for dbName in ${MYSQL_DATABASE}; do  \
			if [ -f "${PROJECT_SQL_FILE}/$$dbName.sql" ]; then \
				echo ">> Import database ${PROJECT_SQL_FILE}/$$dbName.sql on ${MYSQL_SERVICE}"; \
				docker-compose ${DOCKER_COMPOSE_FILES} exec -T  ${MYSQL_SERVICE} sh -c "mysqldump -u${MYSQL_USER} -p${MYSQL_PASSWORD} --no-data --add-drop-table $$dbName | grep ^DROP | mysql --init-command='SET SESSION FOREIGN_KEY_CHECKS=0;' -u${MYSQL_USER} -p${MYSQL_PASSWORD} -v $$dbName";  \
				docker-compose ${DOCKER_COMPOSE_FILES} exec -T  ${MYSQL_SERVICE} mysql --init-command='SET SESSION FOREIGN_KEY_CHECKS=0;' -u root -p${MYSQL_ROOT_PASSWORD} --force $$dbName < "${PROJECT_SQL_FILE}/$$dbName.sql"; \
			fi \
	done
	@echo
	@echo ">> Import proccess is finished"
	@echo
	@echo


app-db-available-mongo:
	@echo "CHECK AVAILABILITY OF MONGO-SERVICE ..."

	@while ! (docker-compose ${DOCKER_COMPOSE_FILES} exec -T ${MONGO_SERVICE} mongosh --authenticationDatabase admin -u ${MONGO_INITDB_ROOT_USERNAME} -p ${MONGO_INITDB_ROOT_PASSWORD} --eval='show dbs;'); do \
  		sleep 1; \
		WAIT=$$(($$WAIT + 1));  \
		echo  ">> Mongo service is not available - Waiting $${WAIT}s";  \
		if [ "$$WAIT" -gt 120 ]; then  \
			echo ">> Error: Timeout 120s by waiting for Mongo service";  \
			exit 1;  \
		fi  \
	done
	@echo ">> Mongo service is now available"
	@sleep 2;
	@echo
	@echo


app-db-import-mongo: app-db-available-mongo
	@echo "IMPORT MONGO-DATABASE ..."
	@for dbName in ${MONGO_INITDB_DATABASES}; do  \
			if [ -f "${PROJECT_SQL_FILE}/$$dbName.dump" ]; then \
				echo ">> Import database ${PROJECT_SQL_FILE}/$$dbName.dump on ${MONGO_SERVICE}"; \
				docker-compose ${DOCKER_COMPOSE_FILES} exec -T  ${MONGO_SERVICE} mongorestore --authenticationDatabase admin -u ${MONGO_INITDB_ROOT_USERNAME} -p ${MONGO_INITDB_ROOT_PASSWORD} --nsInclude $$dbName.*  --drop  --archive < "${PROJECT_SQL_FILE}/$$dbName.dump"; \
			fi \
	done
	@echo
	@echo ">> Import proccess is finished"
	@echo
	@echo


app-db-export: app-db-export-mongo app-db-export-mysql


app-db-export-mysql:
	@echo "EXPORT MYSQL-DATABASE ..."
	@for dbName in ${MYSQL_DATABASE}; do \
		docker-compose ${DOCKER_COMPOSE_FILES} exec -T  ${MYSQL_SERVICE} mysqldump --single-transaction -u${MYSQL_USER} -p${MYSQL_PASSWORD} $$dbName > "${PROJECT_SQL_FILE}/$$dbName.sql"; \
	done
	@echo ">> Export proccess is finished"
	@echo
	@echo


app-db-export-mongo: app-db-available-mongo
	@echo "EXPORT MONGO-DATABASE ..."
	@for dbName in ${MONGO_INITDB_DATABASES}; do \
		docker-compose ${DOCKER_COMPOSE_FILES} exec -T  ${MONGO_SERVICE} mongodump --authenticationDatabase admin -u ${MONGO_INITDB_ROOT_USERNAME} -p ${MONGO_INITDB_ROOT_PASSWORD} -d $$dbName --archive > "${PROJECT_SQL_FILE}/$$dbName.dump"; \
	done
	@echo ">> Export proccess is finished"
	@echo
	@echo


app-component-init:
	@echo "APP COMPONENT INITIALIZING ..."
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="composer install" ${DEBUG_OUTPUT_OPTION}
	$(MAKE) app-assets-init ${DEBUG_OUTPUT_OPTION}
	@echo
	@echo


app-component-clean:
	@echo "APP COMPONENT CLEANING ..."
	@FILES=( \
		"${PROJECT_SRC}/node_modules*" \
		"${PROJECT_SRC}/vendor*" \
		"${PROJECT_SRC}/public/bundles" \
		"${PROJECT_SRC}/var" \
		); \
	for file in "$${FILES[@]}" ; do \
		echo "Deleting file: $$file" ; \
		rm -rf $$file; \
	done
	@echo
	@echo


app-component-update:
	@echo "APP COMPONENT UPDATING ..."
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="composer update --no-scripts" ${DEBUG_OUTPUT_OPTION}
	@echo
	@echo


app-component-recreate: app-component-clean app-component-init


app-assets-init:
	$(MAKE) app-cli param="assets:install" ${DEBUG_OUTPUT_OPTION}
	@echo
	@echo


app-assets-clean:
	@echo "So far there is no functionality here!"
	@echo
	@echo


app-assets-recreate: app-assets-clean app-assets-init


app-clear-cache:
	$(MAKE) app-cli param="cache:clear" ${DEBUG_OUTPUT_OPTION}
	$(MAKE) app-cli param="cache:clear --env=prod" ${DEBUG_OUTPUT_OPTION}
	@echo
	@echo


app-cli:
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="${APACHE_APP_PATH}/bin/console $(param)"
	@echo
	@echo


app-codestyle:
	@echo "So far there is no functionality here!"
	@echo
	@echo


app-unittest:
	$(MAKE) app-fixtures-load ${DEBUG_OUTPUT_OPTION}
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="${APACHE_APP_PATH}/bin/phpunit --testsuite unittests"
	@echo
	@echo


app-functionaltest:
	$(MAKE) app-fixtures-load ${DEBUG_OUTPUT_OPTION}
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="${APACHE_APP_PATH}/bin/phpunit --testsuite functionaltests"
	@echo
	@echo


app-smoketest:
	$(MAKE) app-cli param="monitor:health -g service_dependencies"
	@echo
	@echo


app-fixtures-load:
	@echo "So far there is no functionality here!"
	#$(MAKE) app-cli param="doctrine:schema:drop -f --full-database -e test"
	#$(MAKE) app-cli param="doctrine:migrations:migrate  -n -e test"
	#$(MAKE) app-cli param="hautelook:fixtures:load -n -e test"
	@echo
	@echo


app-deployment-post:
	$(MAKE) app-cli param="doctrine:migrations:migrate --allow-no-migration --no-interaction"
	@echo
	@echo


#####################
### SONARQUBE SERVICE
#####################
sonarqube-scan:
	@docker run \
		--rm \
		--user="$(USER_UID):$(USER_GID)" \
		-e SONAR_PROJECTKEY="" \
		-e SONAR_HOST_URL="${SONARQUBE_URL}"  \
		-e SONAR_LOGIN="${SONAR_LOGIN_TOKEN}" \
		-v $(CURDIR):/usr/src \
		sonarsource/sonar-scanner-cli -Dsonar.projectKey=${COMPOSE_PROJECT_NAME}


#####################
### APACHE SERVICE
#####################
apache-shell:
	$(MAKE) docker-cli service="${APACHE_SERVICE}" command="${SHELL}"
	@echo
	@echo


apache-shell-root:
	$(MAKE) docker-cli-root service="${APACHE_SERVICE}" command="${SHELL}"
	@echo
	@echo


apache-logs:
	$(MAKE) docker-logs service="${APACHE_SERVICE}"
	@echo
	@echo


apache-cron-logs:
	$(MAKE) docker-cli option="-T" service="${APACHE_SERVICE}" command="tail -f ${APACHE_APP_PATH}/../app-data/var/log/cron.log"
	@echo
	@echo


apache-restart:
	$(MAKE) docker-service-restart service="${APACHE_SERVICE}"
	@echo
	@echo


apache-macos-magicsync-logs:
	$(MAKE) docker-container-logs container="${MAGICSYNC_CONTAINERNAME}-web"
	@echo
	@echo


#####################
### MYSQL SERVICE
#####################
mysql-shell:
	$(MAKE) docker-cli service="${MYSQL_SERVICE}" command="${SHELL}"
	@echo
	@echo


mysql-shell-root:
	$(MAKE) docker-cli-root service="${MYSQL_SERVICE}" command="${SHELL}"
	@echo
	@echo


mysql-logs:
	$(MAKE) docker-logs service="${MYSQL_SERVICE}"
	@echo
	@echo


mysql-restart:
	$(MAKE) docker-service-restart service="${MYSQL_SERVICE}"
	@echo
	@echo


mysql-macos-magicsync-logs:
	$(MAKE) docker-container-logs container="${MAGICSYNC_CONTAINERNAME}-db"
	@echo
	@echo


#####################
### Mongo SERVICE
#####################
mongo-shell:
	$(MAKE) docker-cli service="${MONGO_SERVICE}" command="${SHELL}"
	@echo
	@echo


mongo-shell-root:
	$(MAKE) docker-cli-root service="${MONGO_SERVICE}" command="${SHELL}"
	@echo
	@echo


mongo-logs:
	$(MAKE) docker-logs service="${MONGO_SERVICE}"
	@echo
	@echo


mongo-restart:
	$(MAKE) docker-service-restart service="${MONGO_SERVICE}"
	@echo
	@echo


mongo-macos-magicsync-logs:
	$(MAKE) docker-container-logs container="${MAGICSYNC_CONTAINERNAME}-mongo"
	@echo
	@echo


#####################
### DOCKER
#####################
docker-init:
	@if [ -z  $(shell docker ps -a -q) ]; then  \
		  echo "No docker container is running.";  \
	else  \
		  docker stop $(shell docker ps -a -q);  \
	fi


docker-build:
	@docker-compose ${DOCKER_COMPOSE_FILES} build


docker-build-start: create-init-folder docker-build docker-start


docker-destroy:
	@docker-compose ${DOCKER_COMPOSE_FILES} down --remove-orphans -v
	$(MAKE) macos-magicsync-clean


docker-images-destroy:
	@docker-compose ${DOCKER_COMPOSE_FILES} down --rmi all
	$(MAKE) macos-magicsync-clean


docker-rebuild-start: docker-destroy docker-build-start


docker-start: macos-magicsync-start
	@docker-compose ${DOCKER_COMPOSE_FILES} up -d


docker-stop:
	@docker-compose ${DOCKER_COMPOSE_FILES} stop
	$(MAKE) macos-magicsync-stop


docker-restart: docker-stop docker-start


docker-service-restart:
	@docker-compose ${DOCKER_COMPOSE_FILES} restart ${service}


docker-container-restart:
	@docker restart ${container}


docker-status:
	@docker ps
	@echo
	@echo '================================================='
	@echo 'DOCKER-SERVICE NAMES'
	@docker-compose ${DOCKER_COMPOSE_FILES} config --service


docker-logs:
	@docker-compose ${DOCKER_COMPOSE_FILES} logs -f ${service}


docker-container-logs:
	@docker logs -f $(container)


docker-cli:
	@docker-compose ${DOCKER_COMPOSE_FILES} exec -u $(USER_UID) ${option} ${service} ${command}


docker-container-cli:
	@docker exec -u $(USER_UID) -it $(container) ${command}


docker-cli-root:
	@docker-compose ${DOCKER_COMPOSE_FILES} exec -u root ${service} ${command}


docker-container-cli-root:
	@docker exec -u root -it $(container) ${command}


docker-config:
	@docker-compose ${DOCKER_COMPOSE_FILES} config


docker-wait-until-stop:
	@while (docker-compose ${DOCKER_COMPOSE_FILES} exec -T ${service} ls >/dev/null); do \
  		sleep 1; \
		WAIT=$$(($$WAIT + 1));  \
		echo  ">> Docker composer service $${service} is still running - Waiting $${WAIT}s";  \
		if [ "$$WAIT" -gt $${timeout} ]; then  \
			echo ">> Waiting Timeout $${timeout}s until docker composer service $${service} stop is over";  \
			exit 0;  \
		fi  \
	done


.PHONY: help

.EXPORT_ALL_VARIABLES:
