FROM php:8.0-cli

# Установка зависимостей
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libpq-dev \
    zip unzip \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip pdo pdo_pgsql

# Установка Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

# Копирование файлов
COPY . .

# Установка зависимостей
RUN composer install --no-dev --optimize-autoloader --no-interaction --no-progress

# Настройка прав
RUN mkdir -p var/cache var/log
RUN chmod -R 777 var/

# Отладочная информация
RUN echo "PHP version:" && php --version
RUN echo "Public directory:" && ls -la public/

EXPOSE 8080

# Используйте shell форму команды
CMD php -S 0.0.0.0:8080 -t public