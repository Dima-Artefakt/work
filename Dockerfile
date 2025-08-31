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

# Установите Symfony CLI
RUN curl -1sLf 'https://dl.cloudsmith.io/public/symfony/stable/setup.deb.sh' | bash \
    && apt-get install -y symfony-cli

# Установите Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
    && chmod +x /usr/local/bin/composer

# Включите mod_rewrite для Apache
RUN a2enmod rewrite

# Установите рабочую директорию
WORKDIR /var/www/html

# Скопируйте composer.json и composer.lock
COPY composer.json composer.lock ./

# Установите зависимости PHP
RUN composer install --no-dev --no-interaction --optimize-autoloader

# Скопируйте весь код проекта
COPY . .

# Скопируйте конфигурацию Apache
COPY docker/apache.conf /etc/apache2/sites-available/000-default.conf

# Установите права доступа
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Укажите порт
EXPOSE 8080

# Запустите Apache
CMD ["apache2-foreground"]