FROM php:7.4-cli

# Установка зависимостей
RUN apt-get update && apt-get install -y \
    libzmq3-dev git unzip curl \
 && pecl install zmq-beta \
 && docker-php-ext-enable zmq

# Установка Composer
FROM composer:2.3.10
COPY websocket /app
WORKDIR /app

RUN composer install

ENTRYPOINT ["/usr/local/bin/php", "cmd.php"]
