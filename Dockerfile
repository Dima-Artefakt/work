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

# Скопируйте composer.json и composer.lock
COPY composer.json composer.lock ./

# Установите зависимости PHP
RUN composer install --no-dev --no-interaction --optimize-autoloader --no-scripts

# Скопируйте весь код проекта
COPY . .

# Настройка Apache для Render (использует порт 10000)
RUN echo '<VirtualHost *:10000>\n\
    ServerAdmin webmaster@localhost\n\
    DocumentRoot /var/www/html/public\n\
    \n\
    <Directory /var/www/html/public>\n\
        AllowOverride All\n\
        Options -Indexes +FollowSymLinks\n\
        DirectoryIndex index.php index.html\n\
        \n\
        <RequireAll>\n\
            Require all granted\n\
        </RequireAll>\n\
    </Directory>\n\
    \n\
    ErrorLog /proc/self/fd/2\n\
    CustomLog /proc/self/fd/1 combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Настройка порта Apache для Render
RUN echo "Listen 10000" > /etc/apache2/ports.conf
RUN sed -i 's/Listen 80/Listen 10000/g' /etc/apache2/ports.conf

# Обновление конфигурации Apache
RUN sed -i 's|/var/www/html|/var/www/html/public|g' /etc/apache2/apache2.conf
RUN sed -i 's|/var/www/|/var/www/html/public/|g' /etc/apache2/conf-available/docker-php.conf

# Создаем var директорию если не существует
RUN mkdir -p var/cache var/log

# Установите права доступа
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html \
    && chmod -R 777 var/

# Очистка кеша Symfony (если нужно)
RUN php bin/console cache:clear --no-warmup --env=prod || true

# Укажите порт (Render использует порт 10000)
EXPOSE 10000

# Запустите Apache
CMD ["apache2-foreground"]