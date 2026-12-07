#!/bin/sh
set -e

git config --global --add safe.directory /var/www/html || true

if [ ! -f "vendor/autoload.php" ]; then
    COMPOSER_PROCESS_TIMEOUT=0 composer install --no-interaction --optimize-autoloader
fi

if [ ! -d "public/build" ]; then
    npm install
    npm run build
fi

if grep -q "^APP_KEY=$" .env; then
    php artisan key:generate --force
fi

echo "Attente de la disponibilité TCP de MySQL..."
until php -r 'try { new PDO("mysql:host=db;port=3306;dbname=laravel", "laravel", "secret"); exit(0); } catch (Exception $e) { exit(1); }'; do
    sleep 2
done
echo "MySQL est prêt !"

if [ "$RUN_MIGRATIONS" = "true" ]; then
    php artisan migrate:fresh --seed --force
fi

chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

exec "$@"
