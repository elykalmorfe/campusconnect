#!/bin/sh
set -e

php artisan migrate --force
# Seeders are run manually so production restarts do not create sample data.
php artisan config:cache

exec php artisan serve --host=0.0.0.0 --port="${PORT:-8000}"
