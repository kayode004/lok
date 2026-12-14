FROM node:24-alpine AS assets

WORKDIR /build
COPY package*.json ./
RUN npm ci
COPY resources ./resources
COPY public ./public
COPY vite.config.js postcss.config.js tailwind.config.js ./
RUN npm run build

FROM php:8.3-apache AS php-base

RUN apt-get update \
    && apt-get install -y --no-install-recommends libcurl4-openssl-dev libicu-dev libonig-dev libzip-dev \
    && docker-php-ext-install -j"$(nproc)" bcmath curl intl mbstring pdo_mysql zip opcache \
    && a2enmod rewrite headers \
    && sed -i 's|/var/run/apache2|/tmp/apache2|g; s|/var/lock/apache2|/tmp/apache2|g; s|/var/log/apache2|/tmp/apache2|g' /etc/apache2/envvars \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

FROM php-base AS vendor

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY . .
RUN mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader \
    && php artisan view:cache

FROM php-base AS runtime

WORKDIR /var/www/html
COPY --from=vendor /var/www/html /var/www/html
COPY --from=assets /build/public/build /var/www/html/public/build
COPY deploy/docker/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY deploy/docker/entrypoint.sh /usr/local/bin/lokaeyte-entrypoint

ENV PORT=80

RUN chmod +x /usr/local/bin/lokaeyte-entrypoint \
    && mkdir -p /tmp/apache2 \
    && mkdir -p storage/app/private storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache \
    && php artisan storage:link

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/lokaeyte-entrypoint"]
