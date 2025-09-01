# Базовый образ PHP с FPM и нужными расширениями
FROM php:8.1-fpm

# Установка system и PHP расширений, необходимых для Symfony
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libicu-dev \
    libonig-dev \
    libzip-dev \
    libpq-dev \
    && docker-php-ext-install intl pdo pdo_pgsql pdo_mysql zip opcache

# Установка Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Создание рабочей директории
WORKDIR /var/www/symfony

# Копируем весь проект в контейнер
COPY . .

# Установка зависимостей PHP через composer
RUN composer install --no-dev --optimize-autoloader

# Права на кеш и логи Symfony
RUN chown -R www-data:www-data var/cache var/log

# Открываем порт 9000 для PHP-FPM
EXPOSE 9000

# Команда запуска PHP-FPM сервера
php -S 0.0.0.0:$PORT -t public
