ARG DOCKER_REPO_URL=registry.hub.docker.com/library
ARG DOCKERIMAGE=mongo:5.0.3
FROM $DOCKER_REPO_URL/$DOCKERIMAGE as prod


FROM prod as dev


FROM dev as review
# install unzip
RUN apt-get update && apt-get install -y \
        unzip\
    && rm -rf /var/lib/apt/lists/*

