FROM php:8.0-apache

# Установите системные зависимости
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    libzip-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    && docker-php-ext-install \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    sockets \
    zip

# Установите Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Включите mod_rewrite для Apache
RUN a2enmod rewrite

# Установите рабочую директорию
WORKDIR /var/www/html

# Скопируйте только файлы необходимые для composer
COPY composer.json composer.lock ./

# Установите зависимости PHP
RUN composer install --no-dev --no-interaction --optimize-autoloader --no-scripts

# Скопируйте весь код проекта
COPY . .

# Настройка Apache для порта 10000 (Render)
RUN echo 'Listen 10000\n\
<VirtualHost *:10000>\n\
    DocumentRoot /var/www/html/public\n\
    \n\
    <Directory /var/www/html/public>\n\
        AllowOverride All\n\
        Options -Indexes +FollowSymLinks\n\
        DirectoryIndex index.php\n\
        Require all granted\n\
    </Directory>\n\
    \n\
    ErrorLog ${APACHE_LOG_DIR}/error.log\n\
    CustomLog ${APACHE_LOG_DIR}/access.log combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Обновление конфигурации портов
RUN echo "Listen 10000" > /etc/apache2/ports.conf

# Создаем необходимые директории
RUN mkdir -p var/cache var/log

# Установите права доступа
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html \
    && chmod -R 777 var/

# Очистка кеша Symfony
RUN php bin/console cache:clear --no-warmup --env=prod || true

# Укажите порт
EXPOSE 10000

# Запустите Apache
CMD ["apache2-foreground"]