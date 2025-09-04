############################################
# Stage 1: Build Pathfinder application
############################################
FROM php:7.4-fpm-alpine3.12 AS build

# Устанавливаем зависимости и PHP расширения
RUN apk update \
  && apk add --no-cache \
  libpng-dev zeromq-dev git \
  $PHPIZE_DEPS \
  pcre-dev zlib-dev \
  && pecl channel-update pecl.php.net \
  && docker-php-ext-install gd pdo_mysql \
  \
  # Redis (проверенная версия из архива)
  && curl -L https://pecl.php.net/get/redis-5.3.7.tgz -o /tmp/redis.tgz \
  && pecl install /tmp/redis.tgz \
  && docker-php-ext-enable redis \
  \
  # ZMQ из форка с поддержкой PHP 7.4
  && git clone https://github.com/zeromq/php-zmq.git /tmp/php-zmq \
  && cd /tmp/php-zmq \
  && phpize \
  && ./configure \
  && make -j$(nproc) && make install \
  && docker-php-ext-enable zmq \
  \
  # Чистим dev-зависимости и временные файлы
  && apk del $PHPIZE_DEPS pcre-dev zlib-dev \
  && rm -rf /tmp/pear /tmp/redis.tgz /tmp/php-zmq \
  \
  # Ставим composer
  && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Копируем Pathfinder
COPY pathfinder /app
WORKDIR /app

# Устанавливаем зависимости PHP
RUN composer install --no-dev --optimize-autoloader

############################################
# Stage 2: Nginx + PHP-FPM runtime
############################################
FROM php:7.4-fpm-alpine3.12

# Устанавливаем Nginx, bash и необходимые утилиты
RUN apk update && apk add --no-cache \
  nginx bash sudo busybox-suid shadow \
  gettext logrotate ca-certificates \
  apache2-utils supervisor


# Fix expired DST cert
RUN sed -i '/^mozilla\/DST_Root_CA_X3.crt$/ s/^/!/' /etc/ca-certificates.conf \
  && update-ca-certificates

# Symlink logs
RUN ln -sf /dev/stdout /var/log/nginx/access.log \
  && ln -sf /dev/stderr /var/log/nginx/error.log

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
# Копируем Pathfinder из билд-стейджа
WORKDIR /var/www/html
COPY --chown=nobody --from=build /app pathfinder

RUN chmod 0766 pathfinder/logs pathfinder/tmp/ \
  && rm -f index.php \
  && touch /etc/nginx/.setup_pass \
  && chmod +x /entrypoint.sh

COPY static/pathfinder/routes.ini /var/www/html/pathfinder/app/
COPY static/pathfinder/environment.ini /var/www/html/pathfinder/app/templateEnvironment.ini

WORKDIR /var/www/html
EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
