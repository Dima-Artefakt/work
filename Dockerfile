FROM php:8.0-cli

# Установка системных зависимостей
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip \
    unzip \
    libpq-dev \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip pdo pdo_pgsql

# Установка Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Установка рабочей директории
WORKDIR /var/www

# Копирование файлов проекта
COPY . .

# Установка зависимостей Composer
RUN composer install --no-dev --optimize-autoloader --no-interaction --no-progress

# Настройка прав для файлов
RUN chown -R www-data:www-data /var/www/var

# Expose порт
EXPOSE 8080

# Запуск PHP built-in server
CMD ["php", "-S", "0.0.0.0:8080", "-t", "public"]