# Base Image (Debian Bookworm)
FROM php:8.4-fpm-bookworm

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Jakarta

# Set Working Directory
WORKDIR /var/www/html

# Install System Dependencies
RUN apt-get update && apt-get install -y \
    curl \
    gnupg \
    ca-certificates \
    zip \
    unzip \
    git \
    supervisor \
    nginx \
    libpng-dev \
    libjpeg-dev \
    libwebp-dev \
    libfreetype6-dev \
    libzip-dev \
    libicu-dev \
    libxml2-dev \
    nano \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Set Timezone
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Install PHP Extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install \
    pdo_mysql \
    pdo_sqlite \
    pdo_pgsql \
    gd \
    zip \
    bcmath \
    intl \
    opcache \
    pcntl \
    exif

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Install Node.js (for Vite / Vue 3) - Using Node 20 LTS
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g npm@latest

# Configure Nginx
COPY nginx.conf /etc/nginx/sites-available/default
RUN ln -sf /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default

# Configure Supervisor
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# PHP Configuration
COPY php.ini /usr/local/etc/php/conf.d/99-laravel.ini

# Set permissions
RUN chown -R www-data:www-data /var/www/html \
    && mkdir -p /var/log/supervisor \
    && chown -R www-data:www-data /var/log/supervisor \
    && mkdir -p /var/run/nginx \
    && chown -R www-data:www-data /var/run/nginx \
    && chmod -R 775 /var/www/html/storage || true

# --- OPTIONAL: Production Build Steps ---
# Uncomment these lines if you want to include your code inside the image
# COPY . /var/www/html
# RUN composer install --no-dev --optimize-autoloader
# RUN npm install && npm run build
# RUN chown -R www-data:www-data /var/www/html
# ----------------------------------------

# Expose Port
EXPOSE 80

# Run Supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
