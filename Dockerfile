FROM php:8.0-apache

# Установка системных зависимостей
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    libzip-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libpq-dev

# Установка расширений PHP
RUN docker-php-ext-install \
    pdo \
    pdo_pgsql \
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

# Настройка Apache для Render.com
# Изменим порт Apache с 80 на 10000
RUN sed -i 's/80/10000/g' /etc/apache2/ports.conf
RUN sed -i 's/80/10000/g' /etc/apache2/sites-available/*.conf

# Создаем виртуальный хост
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
    ErrorLog ${APACHE_LOG_DIR}/error.log\n\
    CustomLog ${APACHE_LOG_DIR}/access.log combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Также обновите apache2.conf для Render
RUN sed -i 's|/var/www/html|/var/www/html/public|g' /etc/apache2/apache2.conf
RUN sed -i 's|/var/www/|/var/www/html/public/|g' /etc/apache2/conf-available/docker-php.conf

# Убедитесь, что index.php существует
RUN if [ ! -f /var/www/html/public/index.php ]; then \
    echo "<?php echo 'Application is running!'; ?>" > /var/www/html/public/index.php; \
    fi

# Установите права доступа
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# ПРОВЕРЯЕМ наличие миграций перед выполнением
RUN if [ -d "migrations" ] && [ "$(ls -A migrations)" ]; then \
    echo "Выполняем миграции..." && \
    php bin/console doctrine:migrations:migrate --no-interaction --env=prod; \
else \
    echo "Миграций нет, создаем схему..." && \
    php bin/console doctrine:schema:update --force --env=prod; \
fi

# Очищаем кеш
RUN php bin/console cache:clear --env=prod

# Укажите порт (Render использует порт 10000 по умолчанию)
EXPOSE 10000

# Запустите Apache
CMD ["apache2-foreground"]