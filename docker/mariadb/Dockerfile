ARG DOCKER_REPO_URL=registry.hub.docker.com/library
ARG DOCKERIMAGE=mariadb/server:10.4
FROM $DOCKER_REPO_URL/$DOCKERIMAGE as prod

ADD mysql-additional.prod.cnf /etc/mysql/conf.d/90-mysql-additional.cnf


FROM prod as dev
ADD mysql-additional.dev.cnf /etc/mysql/conf.d/91-mysql-additional.cnf


FROM dev as review
# install unzip
RUN apt-get update && apt-get install -y \
        unzip\
    && rm -rf /var/lib/apt/lists/*

RUN rm -f /tmp/*.zip
COPY dist/*.zip /tmp/
RUN unzip -qq /tmp/*.zip -d /ind-entrypoint-initdb.d/
