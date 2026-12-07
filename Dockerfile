FROM php:8.3-fpm-alpine

LABEL maintainer="Aatish Lamirand"
LABEL description="Image PHP-FPM avec Composer et Node.js pour Laravel"

RUN apk add --no-cache \
    bash \
    curl \
    git \
    icu-dev \
    libpng-dev \
    libzip-dev \
    nodejs \
    npm \
    oniguruma-dev \
    unzip \
    zip \
    && docker-php-ext-install pdo_mysql mbstring zip exif pcntl bcmath gd intl

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

COPY composer.json composer.lock* package.json package-lock.json* ./
RUN composer install --no-scripts --no-autoloader && npm install

COPY . .

RUN composer dump-autoload --optimize && npm run build

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

RUN echo "clear_env = no" >> /usr/local/etc/php-fpm.d/www.conf

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm"]
