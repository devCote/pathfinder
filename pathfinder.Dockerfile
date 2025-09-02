# ---------------------------
# Build stage
# ---------------------------
FROM php:8.2-fpm-alpine3.18 AS build

# Устанавливаем зависимости и расширения
RUN apk update \
  && apk add --no-cache libpng-dev git $PHPIZE_DEPS bash curl \
  && docker-php-ext-install gd pdo_mysql \
  && pecl install redis \
  && docker-php-ext-enable redis \
  && echo "extension=redis.so" > /usr/local/etc/php/conf.d/redis.ini \
  && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Копируем Pathfinder в контейнер
COPY pathfinder /app
WORKDIR /app

# Устанавливаем зависимости Composer
RUN composer install --no-interaction --prefer-dist --optimize-autoloader

# ---------------------------
# Production stage
# ---------------------------
FROM alpine:3.18

# Устанавливаем PHP, Nginx, Supervisor и нужные пакеты

RUN apk update && apk add --no-cache \
  php82 php82-fpm php82-pdo php82-pdo_mysql php82-mbstring php82-gd \
  php82-json php82-ctype php82-openssl php82-curl \
  php82-redis bash nginx supervisor curl gettext busybox-suid sudo logrotate ca-certificates \
  apache2-utils \
  && rm -rf /var/cache/apk/*

WORKDIR /var/www/html

# Копируем собранное приложение из build stage
COPY --from=build /app pathfinder

# Копируем конфиги и скрипты
COPY static/crontab.txt /var/crontab.txt
COPY static/crontab.txt /crontab.txt
COPY static/nginx/site.conf /etc/nginx/sites_enabled/templateSite.conf
COPY static/nginx/site.conf /etc/nginx/templateSite.conf
COPY static/nginx/nginx.conf /etc/nginx/templateNginx.conf
COPY static/nginx/nginx.conf /etc/nginx/nginx.conf
COPY static/pathfinder/environment.ini /pathfinder/app/templateEnvironment.ini
COPY static/pathfinder/environment.ini /pathfinder/app/environment.ini
COPY config/pathfinder/config.ini /pathfinder/app/templateConfig.ini
COPY config/pathfinder/config.ini /pathfinder/app/config.ini
COPY static/php/php.ini /etc/zzz_custom.ini
COPY static/php/php.ini /etc/php7/conf.d/zzz_custom.ini
#
COPY static/supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY static/php/fpm-pool.conf /etc/php82/php-fpm.d/zzz_custom.conf
COPY static/entrypoint.sh /

# Настраиваем права
RUN chmod -R 0777 pathfinder/logs pathfinder/tmp \
  && chmod +x /entrypoint.sh \
  && mkdir -p /var/run/php

# Экспонируем порт
EXPOSE 80

# Запуск
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
