ARG DOCKER_REPO_URL=registry.hub.docker.com/library
ARG DOCKERIMAGE=php:7.2.7-apache
FROM $DOCKER_REPO_URL/$DOCKERIMAGE as prod

# add cronjob
ADD app-cron /etc/cron.d/app-cron

# Configure Apache2
ADD apache2-additional.conf /etc/apache2/sites-enabled/z10-apache2-additional.conf
ADD php-additional.prod.ini /usr/local/etc/php/conf.d/z20-php-additional.ini

# add mongoDB
RUN apt update && apt-get -qy install openssl libssl-dev \
# api/Dockerfile
	&& pecl install mongodb 1.10.0 \
	&& pecl clear-cache \
	&& docker-php-ext-enable mongodb \
	&& docker-php-source delete \
    && rm -r /tmp/*


FROM prod as dev
ADD php-additional.dev.ini /usr/local/etc/php/conf.d/z21-php-additional.ini

RUN mkdir -p /usr/local/bin \
    && curl -LsS https://symfony.com/installer -o /usr/local/bin/symfony \
    && chmod a+x /usr/local/bin/symfony


FROM dev as review
RUN rm -f /tmp/*.zip
COPY  dist/*.zip /tmp/
RUN unzip -qq /tmp/*.zip -d /var/www/html/current \
    && chown -R www-data:www-data /var/www/html/current
