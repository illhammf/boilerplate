# Image PHP untuk proyek Laravel. Dipakai bersama oleh service php, queue, dan scheduler.
FROM node:24-slim AS node

FROM php:8.3-fpm

ENV TZ="Asia/Jakarta" \
    COMPOSER_ALLOW_SUPERUSER=1 \
    COMPOSER_MEMORY_LIMIT=-1

# Paket sistem: pustaka untuk ekstensi PHP, ditambah git, unzip, dan nano
RUN apt-get update && apt-get install -y --no-install-recommends \
        git nano unzip \
        libfreetype6-dev libgmp-dev libicu-dev libjpeg62-turbo-dev libmagickwand-dev \
        libpng-dev libpq-dev libwebp-dev libxml2-dev libzip-dev && \
    rm -rf /var/lib/apt/lists/*

# Ekstensi PHP. gd dikonfigurasi dulu supaya JPEG, WebP, dan FreeType ikut aktif.
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp && \
    docker-php-ext-install -j"$(nproc)" bcmath exif gd gmp intl pcntl pdo_mysql pdo_pgsql soap zip

# Ekstensi PECL. Xdebug dipasang tetapi TIDAK diaktifkan di sini; entrypoint yang
# menyalakannya kalau XDEBUG=true. Butuh ekstensi lain? Tambahkan di dua baris ini.
RUN pecl install redis imagick xdebug && \
    docker-php-ext-enable redis imagick && \
    rm -rf /tmp/pear

# Composer dan Node.js diambil dari image resminya, bukan dari skrip unduhan
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Singkatan di dalam kontainer: art, migrate, dan t (menjalankan tes)
RUN printf '#!/bin/sh\nexec php /var/www/html/artisan "$@"\n' > /usr/local/bin/art && \
    printf '#!/bin/sh\nexec php /var/www/html/artisan migrate "$@"\n' > /usr/local/bin/migrate && \
    printf '#!/bin/sh\nexec php /var/www/html/artisan test "$@"\n' > /usr/local/bin/t && \
    chmod +x /usr/local/bin/art /usr/local/bin/migrate /usr/local/bin/t

WORKDIR /var/www/html

COPY local.ini /usr/local/etc/php/conf.d/zz-local.ini
COPY www.conf /usr/local/etc/php-fpm.d/www.conf
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
EXPOSE 9000
CMD ["php-fpm"]
