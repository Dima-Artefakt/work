FROM php:8.0-cli

# Установите системные зависимости
RUN apt-get update && apt-get install -y \
    curl \
    unzip \
    libzip-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    && docker-php-ext-install pdo_mysql mbstring zip gd

WORKDIR /var/www/html

# Копируем файлы для composer
COPY composer.json composer.lock ./

# Устанавливаем Composer и зависимости
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer && \
    composer install --no-dev --optimize-autoloader --no-interaction

# Копируем весь код
COPY . .

# Создаем директории и настраиваем права
RUN mkdir -p var/cache var/log && \
    chmod -R 777 var/

# Очищаем кеш Symfony
RUN php bin/console cache:clear --env=prod --no-warmup || true

EXPOSE 10000

# Запускаем PHP built-in server (используем полный путь)
CMD ["/usr/local/bin/php", "-S", "0.0.0.0:10000", "-t", "public"]