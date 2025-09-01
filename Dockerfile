FROM php:8.0-cli

# Установите системные зависимости и убедитесь что PHP остается
RUN apt-get update && apt-get install -y \
    curl \
    unzip \
    libzip-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    && docker-php-ext-install pdo_mysql mbstring zip gd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Устанавливаем Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

WORKDIR /var/www/html

# Копируем файлы для composer
COPY composer.json composer.lock ./

# Устанавливаем зависимости
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Копируем весь код
COPY . .

# Создаем директории и настраиваем права
RUN mkdir -p var/cache var/log && \
    chmod -R 777 var/

# Проверяем что PHP доступен
RUN which php && php --version

EXPOSE 10000

# Используем просто 'php' без пути
CMD ["php", "-S", "0.0.0.0:10000", "-t", "public"]